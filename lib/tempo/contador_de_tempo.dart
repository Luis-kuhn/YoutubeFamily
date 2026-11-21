import 'dart:async';

import 'package:flutter/widgets.dart';

import '../dados/banco.dart';
import 'politica_de_tempo.dart';

/// Quem conta o tempo de tela enquanto o vídeo roda — §9.
///
/// Não é widget: vive dentro da `TelaDeReproducao`, que é quem tem o banco e
/// o `perfilId`. O `SafePlayer` continua sem conhecer nenhum dos dois — ele
/// só avisa "comecei a tocar" e "estou nesta posição", e é este objeto que
/// traduz isso em linhas de `EventosDeReproducao`.
///
/// **Conta tempo de PAREDE, nunca `getCurrentTime()`.** A coluna
/// `segundosAssistidos` documenta o porquê: arrastar a barra até o fim
/// consumiria o dia inteiro de uma vez. Aqui o relógio só anda entre um
/// `aoTocarOuPausar(true)` e o pause seguinte.
class ContadorDeTempo with WidgetsBindingObserver {
  ContadorDeTempo({
    required this.banco,
    required this.perfilId,
    required this.aoBloquear,
    this.aoReavaliar,
  }) {
    WidgetsBinding.instance.addObserver(this);
    _relogio = Timer.periodic(_intervalo, (_) => unawaited(_bater()));
  }

  final Banco banco;
  final String perfilId;

  /// Chamado UMA vez, na transição para bloqueado — quem recebe pausa o
  /// vídeo e sobe a cobertura.
  final void Function(SituacaoDeTempo situacao) aoBloquear;

  /// Chamado a cada tick em que o tempo continua liberado — é daqui que a
  /// tela tira o "faltam 2 minutinhos". Mesmo ritmo de 10 s do resto, pelo
  /// mesmo motivo: reavaliar a regra 4x/s por cima da WebView custaria caro
  /// no Fire Stick, e um aviso de minutos não precisa de precisão de
  /// segundos.
  final void Function(SituacaoDeTempo situacao)? aoReavaliar;

  /// Grava a cada 10 s, não a cada evento de posição do player (que chega 4
  /// vezes por segundo).
  ///
  /// É o mesmo cuidado com custo por quadro que `SafePlayer._aoMudarPosicao`
  /// já documenta para o Fire Stick: escrever no SQLite e reavaliar a regra
  /// 4x/s durante o vídeo inteiro é trabalho por cima da composição da
  /// WebView, que é o caminho caro no Android. O preço é o corte acontecer
  /// com até 10 s de atraso — invisível para quem assiste.
  static const _intervalo = Duration(seconds: 10);

  Timer? _relogio;

  /// Evento aberto no banco, e o dia a que ele pertence.
  String? _eventoId;
  DateTime? _diaDoEvento;
  String? _videoId;

  /// Quando o trecho atual de reprodução começou. `null` = parado.
  DateTime? _desde;

  /// Sobra de segundos que ainda não coube num flush inteiro.
  ///
  /// Sem isto, um `round()` por tick jogaria fora frações e o consumo medido
  /// ficaria sistematicamente abaixo do real ao longo de uma tarde.
  double _pendentes = 0;

  Duration _posicao = Duration.zero;
  bool _encerrado = false;
  bool _jaBloqueou = false;

  /// Troca o evento aberto: fecha o anterior e abre um do vídeo novo.
  ///
  /// Chamado no primeiro vídeo e a cada avanço da fila. O evento anterior é
  /// fechado com a posição em que parou, que é o que alimenta o "Continuar
  /// assistindo" (§11.2).
  Future<void> aoTrocarDeVideo(String videoId) async {
    if (_encerrado) return;
    await _descarregar();
    await _fecharEvento(concluido: true);
    _videoId = videoId;
    _posicao = Duration.zero;
    final agora = DateTime.now();
    _diaDoEvento = Banco.inicioDoDia(agora);
    _eventoId = await banco.iniciarEvento(
      perfilId: perfilId,
      videoId: videoId,
      agora: agora,
    );
  }

  /// O vídeo atual chegou ao fim e nenhum outro vai começar depois dele.
  ///
  /// É o caso da pausa por sessão: a fila para no fim de um vídeo, sem
  /// [aoTrocarDeVideo] — que é quem normalmente fecha o evento como
  /// concluído. Sem isto, o vídeo em que a sessão parou ficava em
  /// "Continuar assistindo" parado no último segundo, e tocá-lo de novo
  /// começava já no fim.
  Future<void> concluirVideoAtual() async {
    if (_encerrado) return;
    _acumular();
    await _descarregar();
    await _fecharEvento(concluido: true);
    // Sem vídeo em curso, a virada do dia não tem evento para partir ao
    // meio — e não deve abrir um novo.
    _videoId = null;
  }

  /// O player entrou ou saiu de `playing`.
  void aoTocarOuPausar(bool tocando) {
    if (_encerrado) return;
    if (tocando) {
      _desde ??= DateTime.now();
    } else {
      _acumular();
    }
  }

  /// Só guarda a posição em memória — nada de banco.
  ///
  /// Chega a cada ~250 ms; o valor é gravado junto do próximo flush.
  void aoProgredir(Duration posicao) {
    if (!_encerrado) _posicao = posicao;
  }

  /// Fecha tudo: último flush, evento fechado, relógio e observador soltos.
  ///
  /// O evento NÃO é marcado como concluído aqui — sair do vídeo pelo botão
  /// voltar é exatamente o caso que o "Continuar assistindo" existe para
  /// atender.
  Future<void> encerrar() async {
    if (_encerrado) return;
    _encerrado = true;
    _relogio?.cancel();
    _relogio = null;
    WidgetsBinding.instance.removeObserver(this);
    _acumular();
    await _descarregar();
  }

  /// O app foi para segundo plano ou voltou.
  ///
  /// Sem isto o contador ficaria com `_desde` carimbado lá atrás e, na volta,
  /// creditaria como tempo assistido todas as horas em que o app esteve
  /// fechado — a criança perderia o dia inteiro por ter apertado Home.
  @override
  void didChangeAppLifecycleState(AppLifecycleState estado) {
    if (_encerrado) return;
    if (estado == AppLifecycleState.resumed) {
      // Não recarimba `_desde`: o player volta pausado e é o próprio evento
      // de `playing` que reabre a contagem.
      return;
    }
    _acumular();
    unawaited(_descarregar());
  }

  /// Volta a vigiar depois de o responsável liberar mais tempo.
  ///
  /// [aoBloquear] dispara uma vez só por bloqueio — senão, a cada 10 s a
  /// tela receberia de novo o mesmo aviso enquanto o adulto ainda está
  /// digitando o PIN. Quem concede o extra precisa rearmar.
  void rearmar() => _jaBloqueou = false;

  /// Fecha o trecho em curso e soma ao que está pendente de gravação.
  void _acumular() {
    final inicio = _desde;
    if (inicio == null) return;
    _desde = null;
    final decorrido = DateTime.now().difference(inicio);
    if (decorrido.isNegative) return;
    _pendentes += decorrido.inMilliseconds / 1000;
  }

  /// Grava no banco os segundos inteiros que já se acumularam.
  Future<void> _descarregar() async {
    final eventoId = _eventoId;
    if (eventoId == null) return;
    final inteiros = _pendentes.floor();
    if (inteiros <= 0) return;
    _pendentes -= inteiros;
    await banco.acumularNoEvento(
      eventoId: eventoId,
      segundos: inteiros,
      posicaoSeg: _posicao.inSeconds,
    );
  }

  Future<void> _fecharEvento({required bool concluido}) async {
    final eventoId = _eventoId;
    if (eventoId == null) return;
    _eventoId = null;
    if (concluido) {
      await banco.concluirEvento(
        eventoId: eventoId,
        posicaoSeg: _posicao.inSeconds,
      );
    }
  }

  /// Um tick: fecha o trecho, grava, vira o dia se for o caso e reavalia.
  Future<void> _bater() async {
    if (_encerrado) return;

    // Fechar e reabrir o trecho a cada tick, em vez de só somar 10 s fixos,
    // é o que mantém a conta honesta quando o aparelho engasga e o timer
    // atrasa — o que sobra é sempre diferença de relógio de verdade.
    final tocando = _desde != null;
    _acumular();
    await _virarODiaSePreciso();
    await _descarregar();
    if (tocando && !_encerrado) _desde = DateTime.now();

    if (_encerrado || _jaBloqueou) return;
    final situacao = await banco.situacaoDeTempo(perfilId);
    if (_encerrado) return;
    if (situacao.liberado) {
      aoReavaliar?.call(situacao);
      return;
    }
    _jaBloqueou = true;
    aoBloquear(situacao);
  }

  /// Passou da meia-noite com o app ligado: o evento aberto vira dois.
  ///
  /// Numa TV o app fica ligado a noite toda. Sem cortar o evento na virada,
  /// uma sessão que começou 23h50 jogaria todo o consumo da madrugada no dia
  /// anterior — e a criança acordaria com o limite de hoje intacto e o de
  /// ontem estourado.
  Future<void> _virarODiaSePreciso() async {
    final videoId = _videoId;
    final diaAnterior = _diaDoEvento;
    if (videoId == null || diaAnterior == null) return;

    final hoje = Banco.inicioDoDia(DateTime.now());
    if (hoje == diaAnterior) return;

    await _descarregar();
    await _fecharEvento(concluido: false);
    _diaDoEvento = hoje;
    _eventoId = await banco.iniciarEvento(perfilId: perfilId, videoId: videoId);
  }
}
