import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../auth/tela_inicial.dart';
import '../controle/pausa_dos_pais.dart';
import '../dados/banco.dart';
import 'politica_de_tempo.dart';

/// O que o Android fez com o pedido de trazer o Burrow para a frente.
enum Volta {
  trouxe,

  /// O Burrow não é a tela inicial: o Android não deixa um app comum abrir
  /// tela estando no fundo, e ali nem deve.
  naoEhTelaInicial,

  /// Tela apagada ou travada. Acesa, o Burrow volta.
  telaApagada,

  /// Uma ligação ou chamada de vídeo. Acabada, o Burrow volta.
  ligacao,

  falhou,
}

/// O app que o Android diz estar na tela.
class AppNaFrente {
  const AppNaFrente(this.pacote, {this.barravel = true});

  final String pacote;

  /// Um app que a criança usaria: tem ícone na gaveta do Android (a mesma
  /// lista que o pai libera), ou é a Play Store ou os ajustes do Android.
  /// Os outros são peças do sistema que aparecem por cima de um app — o
  /// pedido de permissão de um jogo, a escolha do "Compartilhar" —, e essas
  /// não são barradas.
  final bool barravel;
}

/// A ponte com o Android (`VoltaAoBurrow.kt`). Interface para os testes
/// entregarem um aparelho de mentira.
abstract class AparelhoDaVolta {
  const AparelhoDaVolta();

  /// Se o Burrow é a tela inicial deste aparelho. Só nele o tempo fora conta
  /// e o Burrow volta sozinho.
  Future<bool> ehATelaInicial();

  /// A tela acesa e destravada.
  Future<bool> telaEmUso();

  Future<Volta> trazer();

  /// Se o pai ligou o Burrow em "Acesso ao uso" nos ajustes do Android. Sem
  /// isso, [naFrente] não sabe, e nenhum app é barrado.
  Future<bool> podeVigiar();

  /// O app na tela agora. Nulo: o próprio Burrow, ou não há como saber.
  Future<AppNaFrente?> naFrente();

  /// Quantas vezes a tela apagou desde que o Burrow abriu. Só a diferença
  /// importa.
  Future<int> apagadas();
}

class CanalDaVolta extends AparelhoDaVolta {
  const CanalDaVolta();

  static const _canal = MethodChannel('safeyoutube/volta');

  @override
  Future<bool> ehATelaInicial() async =>
      await TelaInicial.situacao() == SituacaoDaTelaInicial.ligada;

  @override
  Future<bool> telaEmUso() async => await _chamar<bool>('telaEmUso') ?? false;

  @override
  Future<Volta> trazer() async {
    return switch (await _chamar<String>('trazer')) {
      'trouxe' => Volta.trouxe,
      'naoEhTelaInicial' => Volta.naoEhTelaInicial,
      'telaApagada' => Volta.telaApagada,
      'ligacao' => Volta.ligacao,
      _ => Volta.falhou,
    };
  }

  @override
  Future<bool> podeVigiar() async => await _chamar<bool>('podeVigiar') ?? false;

  @override
  Future<AppNaFrente?> naFrente() async {
    final mapa = await _chamar<Map<Object?, Object?>>('naFrente');
    final pacote = mapa?['pacote'];
    if (pacote is! String) return null;
    return AppNaFrente(pacote, barravel: mapa?['barravel'] != false);
  }

  @override
  Future<int> apagadas() async => await _chamar<int>('apagadas') ?? 0;

  static Future<T?> _chamar<T>(String metodo) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return null;
    try {
      return await _canal.invokeMethod<T>(metodo);
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }
}

/// O tempo da criança fora do Burrow, e a volta para ele quando ela não pode
/// mais ficar lá fora.
///
/// Com o Burrow como tela inicial, a criança sai dele para os jogos, a
/// câmera e a galeria que o pai liberou. Um app não fecha outro, mas a tela
/// inicial pode se abrir por cima de qualquer um (`VoltaAoBurrow.kt`). É o
/// que acontece quando:
///
///  * o tempo de tela acaba, ou a faixa de horário fecha: o tempo fora soma
///    ao dos vídeos, no mesmo limite do dia;
///  * o pai pausa o tablet pelo celular (`PausaDosPais`);
///  * a criança chega a um app que o pai não liberou para ela: a Play Store
///    aberta por um anúncio dentro do jogo, os ajustes do Android pela
///    cortina, um app pela notificação, o YouTube de verdade. A Play Store e
///    os ajustes nunca são liberados — só o pai os abre, pela área dos pais.
///
/// E enquanto estiver bloqueado, o Burrow não fica no fundo: se a criança
/// voltar ao jogo pelos apps recentes, ou chegar aos ajustes pela cortina, ele
/// se abre de novo, meio segundo depois. Para isso não é preciso saber QUAL
/// app está na frente — basta saber que não é o Burrow, e isso o próprio
/// ciclo de vida do app conta.
///
/// Para barrar um app pelo nome é preciso, e o Android só conta a quem tem o
/// "Acesso ao uso", que o pai liga nos ajustes dele. Ligado, uma vigia
/// pergunta a cada [vigilancia] qual app está na tela enquanto a criança está
/// fora; desligado, o tempo e a pausa continuam valendo, e os apps não.
///
/// Ficam de fora:
///  * o aparelho em que o Burrow não é a tela inicial. No celular do pai,
///    contar o tempo fora seria contar o WhatsApp dele;
///  * o tempo com a área dos pais aberta: dali o pai abre a Play Store e os
///    ajustes do Android, e o Burrow não pode se abrir por cima dele. Até a
///    tela apagar: o pai que largou o tablet com a loja aberta não a deixa
///    para quem acender a tela depois;
///  * a tela apagada ou travada, e as ligações (ver `VoltaAoBurrow.kt`).
///
/// O tempo conta para o perfil aberto quando a criança saiu, ou, saindo da
/// escolha de perfil (pelos apps recentes), para o último perfil que esteve
/// aberto: num tablet de criança, quem está nos recentes é quem jogou.
///
/// O limite que nenhum app passa: se o Android encerrar o Burrow enquanto a
/// criança joga, nada conta até ela voltar a ele. A tela inicial é dos
/// últimos processos que o Android encerra, e o botão de início a recria.
class ForaDoBurrow with WidgetsBindingObserver {
  ForaDoBurrow({
    required this.banco,
    this.aparelho = const CanalDaVolta(),
    @visibleForTesting DateTime Function()? relogio,
    @visibleForTesting this.intervalo = const Duration(seconds: 10),
    @visibleForTesting this.insistencia = const Duration(seconds: 2),
    @visibleForTesting this.respiro = const Duration(milliseconds: 500),
    @visibleForTesting this.vigilancia = const Duration(milliseconds: 700),
  }) : _relogio = relogio ?? DateTime.now;

  /// A instância do app, criada quando o banco abre. Estática porque a home
  /// e a porta dos pais avisam daqui sem ter onde recebê-la.
  static ForaDoBurrow? doApp;

  final Banco banco;
  final AparelhoDaVolta aparelho;
  final DateTime Function() _relogio;

  /// De quanto em quanto tempo grava e reconfere a regra, como o
  /// `ContadorDeTempo` dos vídeos. Perto do fim do limite, a batida seguinte
  /// é marcada para o instante do corte, e não 10 s depois.
  final Duration intervalo;

  /// Bloqueado e ainda lá fora (o Android não trouxe, ou a criança saiu de
  /// novo): de quanto em quanto tempo tenta trazer.
  final Duration insistencia;

  /// A espera entre a saída e a primeira tentativa de volta. Abrir por cima
  /// no meio da animação dos apps recentes às vezes não pega.
  final Duration respiro;

  /// De quanto em quanto tempo a vigia pergunta qual app está na tela. É o
  /// tempo máximo que um app não liberado fica à vista antes de o Burrow
  /// voltar; a pergunta é barata (o Android responde da memória).
  final Duration vigilancia;

  bool _comecou = false;
  bool _fechado = false;

  /// O Burrow na tela. Começa na frente: é aberto na frente.
  bool _naFrente = true;

  String? _perfilAberto;
  String? _ultimoPerfil;

  /// O app que a home acabou de abrir, para a linha do banco dizer onde foi.
  String? _pacote;

  /// Área dos pais aberta (contador: o PIN pode empilhar duas vezes).
  int _adultos = 0;

  /// A saída em curso. Nula com o Burrow na frente.
  _Saida? _saida;

  void comecar() {
    if (_comecou) return;
    _comecou = true;
    WidgetsBinding.instance.addObserver(this);
    PausaDosPais.ativa.addListener(_aoMudarAPausa);
  }

  void fechar() {
    _fechado = true;
    _saida?.encerrar();
    if (_comecou) {
      WidgetsBinding.instance.removeObserver(this);
      PausaDosPais.ativa.removeListener(_aoMudarAPausa);
    }
  }

  /// A home de um perfil abriu.
  void entrouNoPerfil(String perfilId) {
    _perfilAberto = perfilId;
    _ultimoPerfil = perfilId;
  }

  /// A home de um perfil fechou.
  void saiuDoPerfil(String perfilId) {
    if (_perfilAberto == perfilId) _perfilAberto = null;
  }

  /// A home vai abrir um app por cima do Burrow.
  void abrindoApp(String perfilId, String pacote) {
    _ultimoPerfil = perfilId;
    _pacote = pacote;
  }

  /// A área dos pais abriu (`porta_com_pin.dart`).
  void adultoEntrou() => _adultos++;

  void adultoSaiu() {
    if (_adultos > 0) _adultos--;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        if (!_naFrente) unawaited(_aoVoltar());
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        if (_naFrente) unawaited(_aoSair());
      case AppLifecycleState.inactive:
      // A cortina de notificações, uma caixa do sistema por cima: o Burrow
      // continua na tela.
      case AppLifecycleState.detached:
        break;
    }
  }

  Future<void> _aoSair() async {
    if (_fechado) return;
    _naFrente = false;
    final saida = _Saida(
      perfilId: _perfilAberto ?? _ultimoPerfil,
      pacote: _pacote,
      inicio: _relogio(),
      doAdulto: _adultos > 0,
    );
    _saida = saida;
    _pacote = null;

    if (!await aparelho.ehATelaInicial()) return;
    if (!_vale(saida)) return;
    if (saida.doAdulto) {
      saida.apagadasAoSair = await aparelho.apagadas();
    } else {
      saida.conta = saida.perfilId != null;
      _agendar(saida, respiro);
    }
    if (!_vale(saida)) return;
    if (await aparelho.podeVigiar()) _vigiarDaquiA(saida, vigilancia);
  }

  Future<void> _aoVoltar() async {
    _naFrente = true;
    final saida = _saida;
    _saida = null;
    if (saida == null) return;
    saida.encerrar();
    if (!saida.conta) return;
    // A tela estava em uso até agora: o Burrow acabou de aparecer nela.
    saida.contar(_desdeAUltimaBatida(saida));
    await _gravar(saida);
  }

  void _aoMudarAPausa() {
    final saida = _saida;
    if (!PausaDosPais.ativa.value || saida == null || saida.acabou) return;
    if (_fechado || saida.doAdulto) return;
    // Pausou com a criança lá fora: não espera a próxima batida.
    _agendar(saida, Duration.zero);
  }

  void _agendar(_Saida saida, Duration espera) {
    saida.batida?.cancel();
    saida.esperado = espera;
    saida.batida = Timer(espera, () => unawaited(_bater(saida)));
  }

  bool _vale(_Saida saida) =>
      !_fechado && !saida.acabou && identical(saida, _saida);

  Future<void> _bater(_Saida saida) async {
    if (!_vale(saida) || saida.doAdulto) return;

    if (saida.conta) {
      final passou = _desdeAUltimaBatida(saida);
      if (await aparelho.telaEmUso()) saida.contar(passou);
      await _gravar(saida);
      if (!_vale(saida)) return;
    }

    final perfil = saida.perfilId;
    final SituacaoDeTempo? situacao = saida.conta && perfil != null
        ? await banco.situacaoDeTempo(perfil, agora: _relogio())
        : null;
    if (!_vale(saida)) return;

    if (PausaDosPais.ativa.value || (situacao?.bloqueado ?? false)) {
      final volta = await aparelho.trazer();
      if (!_vale(saida)) return;
      // Não é a tela inicial (o pai desligou com a criança lá fora): segue
      // contando, sem tentar de novo a cada 2 s.
      if (volta == Volta.naoEhTelaInicial) {
        if (saida.conta) _agendar(saida, intervalo);
        return;
      }
      // Trouxe: a volta chega pelo ciclo de vida e encerra esta saída. Se
      // não chegar (a criança saiu de novo, a tela apagou, uma ligação),
      // tenta de novo.
      _agendar(saida, insistencia);
      return;
    }

    if (!saida.conta) return;
    var proxima = intervalo;
    final corte = situacao?.proximoCorte;
    if (corte != null) {
      final noCorte = corte + const Duration(seconds: 1);
      if (noCorte < proxima) proxima = noCorte;
    }
    _agendar(saida, proxima);
  }

  void _vigiarDaquiA(_Saida saida, Duration espera) {
    saida.vigia?.cancel();
    saida.vigia = Timer(espera, () => unawaited(_vigiar(saida)));
  }

  /// A vigia: o app na tela é um que o pai liberou para esta criança? Se
  /// não for, traz o Burrow.
  ///
  /// Corre à parte das batidas do tempo, e bem mais depressa: um anúncio que
  /// abre a Play Store não pode deixar a loja dez segundos na mão da
  /// criança.
  Future<void> _vigiar(_Saida saida) async {
    if (!_vale(saida)) return;

    if (saida.doAdulto) {
      final apagadas = await aparelho.apagadas();
      if (!_vale(saida)) return;
      if (apagadas == saida.apagadasAoSair) {
        return _vigiarDaquiA(saida, vigilancia);
      }
      // A tela apagou com o pai lá fora: quem acendê-la pode ser a criança.
      // Daqui em diante a saída é dela — conta tempo, obedece à pausa e
      // passa pela vigia. Ao trazer o Burrow, o botão de início fecha a área
      // dos pais (`TelaInicial.voltarParaACrianca`).
      saida.doAdulto = false;
      saida.conta = saida.perfilId != null;
      saida.ultimaBatida = _relogio();
      _agendar(saida, Duration.zero);
    }

    final frente = await aparelho.naFrente();
    if (!_vale(saida)) return;
    if (frente == null ||
        !frente.barravel ||
        (await _liberadosDa(saida)).contains(frente.pacote)) {
      if (_vale(saida)) _vigiarDaquiA(saida, vigilancia);
      return;
    }
    if (!_vale(saida)) return;

    final volta = await aparelho.trazer();
    if (!_vale(saida)) return;
    // O pai desligou a tela inicial com a criança lá fora: nada a vigiar.
    if (volta == Volta.naoEhTelaInicial) return;
    // Trouxe: a volta chega pelo ciclo de vida e encerra a saída. Pedir de
    // novo antes disso só repetiria o botão de início.
    _vigiarDaquiA(saida, volta == Volta.trouxe ? insistencia : vigilancia);
  }

  /// O que a criança desta saída pode usar fora do Burrow, lido uma vez por
  /// saída: só a área dos pais muda a lista, e ela fica dentro do Burrow.
  ///
  /// Sem perfil (o Burrow reabriu e ninguém escolheu ainda), vale o que
  /// algum perfil pode: a criança que volta ao jogo dela pelos recentes não
  /// é barrada por o Burrow não saber quem ela é.
  Future<Set<String>> _liberadosDa(_Saida saida) async {
    final perfil = saida.perfilId;
    return saida.liberados ??= perfil != null
        ? await banco.pacotesLiberados(perfil)
        : await banco.pacotesLiberadosEmAlgumPerfil();
  }

  /// O tempo desde a última batida, com teto.
  ///
  /// Com a tela apagada o processador dorme, e a batida marcada para daqui a
  /// 10 s pode chegar duas horas depois, com a tela acabando de acender. O
  /// teto impede que essas horas virem tempo de jogo.
  Duration _desdeAUltimaBatida(_Saida saida) {
    final agora = _relogio();
    final passou = agora.difference(saida.ultimaBatida);
    saida.ultimaBatida = agora;
    if (passou.isNegative) return Duration.zero;
    final teto = saida.esperado + const Duration(seconds: 5);
    return passou > teto ? teto : passou;
  }

  /// Grava os segundos inteiros, uma gravação por vez por saída: a batida e
  /// a volta podem querer gravar juntas, e duas criariam duas linhas.
  Future<void> _gravar(_Saida saida) {
    return saida.fila = saida.fila.then((_) => _gravarAgora(saida));
  }

  Future<void> _gravarAgora(_Saida saida) async {
    final perfil = saida.perfilId;
    if (perfil == null) return;
    final inteiros = saida.pendentes.floor();
    if (inteiros <= 0) return;
    saida.pendentes -= inteiros;

    final agora = _relogio();
    final hoje = Banco.inicioDoDia(agora);
    // Passou da meia-noite lá fora: o tempo de agora vai para o dia novo.
    if (saida.diaDoUso != hoje) saida.usoId = null;
    final uso = saida.usoId ??= await banco.iniciarUsoDeApp(
      perfilId: perfil,
      pacote: saida.pacote,
      agora: agora,
    );
    saida.diaDoUso = hoje;
    await banco.acumularNoUsoDeApp(usoId: uso, segundos: inteiros);
  }
}

/// Uma ida da criança para fora do Burrow, da saída até a volta.
class _Saida {
  _Saida({
    required this.perfilId,
    required this.pacote,
    required this.inicio,
    required this.doAdulto,
  }) : ultimaBatida = inicio;

  /// A quem o tempo conta. Nulo: ninguém tinha aberto um perfil.
  final String? perfilId;
  final String? pacote;
  final DateTime inicio;

  /// Saiu com a área dos pais aberta: o pai vai aonde quiser, sem contar
  /// tempo, até a tela apagar ([apagadasAoSair]).
  bool doAdulto;
  int? apagadasAoSair;

  /// Se esta saída conta tempo. Falso com a área dos pais aberta, sem
  /// perfil, ou fora da tela inicial — aí ela só pode trazer de volta.
  bool conta = false;
  bool acabou = false;

  /// A vigia dos apps não liberados, e a lista que ela confere.
  Timer? vigia;
  Set<String>? liberados;

  /// A linha do banco. Só nasce quando há segundos a gravar: a tela apagando
  /// com o Burrow na frente também é uma "saída", e não deve deixar linha
  /// vazia.
  String? usoId;
  DateTime? diaDoUso;
  double pendentes = 0;

  DateTime ultimaBatida;
  Duration esperado = Duration.zero;
  Timer? batida;
  Future<void> fila = Future.value();

  void contar(Duration passou) => pendentes += passou.inMilliseconds / 1000;

  void encerrar() {
    acabou = true;
    batida?.cancel();
    batida = null;
    vigia?.cancel();
    vigia = null;
  }
}
