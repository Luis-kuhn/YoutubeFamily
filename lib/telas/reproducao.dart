import 'dart:async';

import 'package:flutter/material.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../controle/pausa_dos_pais.dart';
import '../auth/porta_com_pin.dart';
import '../kid/cores.dart';
import '../dados/banco.dart';
import '../l10n/idioma.dart';
import '../player/limite_de_volume.dart';
import '../player/player_config.dart';
import '../player/safe_player.dart';
import '../tempo/contador_de_tempo.dart';
import '../tempo/politica_de_tempo.dart';
import '../ui/barras_do_sistema.dart';
import '../ui/icones.dart';

/// Tela de reprodução — §7, §11.3 e §11.4.
///
/// Tela cheia de verdade: sem rail, sem overscan, sem barra de sistema — é
/// exatamente como um app de vídeo se comporta na TV e no tablet deitado.
/// O vídeo ocupa a tela toda; os controles flutuam por cima dele.
///
/// **A fila roda sozinha, em loop.** Recebe a fileira inteira de onde o
/// vídeo foi tocado (a mesma prateleira) e o índice do vídeo escolhido; ao
/// terminar um vídeo — ou ao errar — avança para o próximo, e ao chegar no
/// fim da fila volta para o começo. Não existe "acabou, toque para
/// recomeçar": a reprodução nunca para sozinha esperando a criança.
class TelaDeReproducao extends StatefulWidget {
  const TelaDeReproducao({
    super.key,
    required this.banco,
    required this.perfilId,
    required this.fila,
    required this.indiceInicial,
  });

  final Banco banco;
  final String perfilId;

  /// A fileira de onde o vídeo foi tocado — nunca vazia (quem abre esta
  /// tela vem de uma prateleira que já tem pelo menos um vídeo).
  final List<Video> fila;
  final int indiceInicial;

  @override
  State<TelaDeReproducao> createState() => _TelaDeReproducaoState();
}

class _TelaDeReproducaoState extends State<TelaDeReproducao> {
  late final YoutubePlayerController _controller;
  late final ContadorDeTempo _contador;
  late int _indice;
  bool _carregando = true;

  /// O bloqueio de tempo em vigor — §9. Cobre o vídeo e trava os controles
  /// até um adulto liberar mais.
  ///
  /// Guarda a SITUAÇÃO, não um `bool`: o motivo decide o recado da cobertura
  /// e se "mais tempo" sequer faz sentido. Com um `bool`, a criança barrada
  /// pela faixa de horário lia "acabou o tempo de hoje" e o adulto digitava o
  /// PIN para creditar minutos que não abrem faixa nenhuma — o mesmo cuidado
  /// que o seletor de perfil já tomava.
  SituacaoDeTempo? _bloqueio;

  bool get _tempoEsgotado => _bloqueio != null;

  /// Repassado ao `SafePlayer` — sobe a cada avanço, mesmo quando o vídeo
  /// seguinte é o mesmo de antes (fila de 1 só item, dando a volta nela
  /// mesma). Ver o comentário de `rodada` em `SafePlayer`.
  int _rodada = 0;

  /// Daqui a quanto o vídeo será cortado, pela última reavaliação. Alimenta
  /// o "faltam 2 minutinhos". `null` = nada vai cortar.
  Duration? _proximoCorte;

  /// Quanto antes do corte o aviso aparece.
  ///
  /// O corte continua seco — é decisão de produto. O que muda é que ele
  /// deixa de ser surpresa: dois minutos é o bastante para a criança ver o
  /// aviso e terminar o que está vendo, e pouco para virar negociação.
  static const _antecedenciaDoAviso = Duration(minutes: 2);

  /// Pausa depois de N vídeos seguidos, da regra do perfil. `null` = a fila
  /// roda sem parar, como sempre rodou.
  int? _videosPorSessao;

  /// Quantos vídeos já começaram nesta sessão, contando o atual.
  int _tocadosNaSessao = 1;

  /// A fila chegou ao fim da sessão e pediu a pausa.
  bool _sessaoEncerrada = false;

  /// Leva a criança de volta à home depois que a cobertura da pausa ficou
  /// um tempo na tela.
  Timer? _saidaDaSessao;

  static const _esperaNaPausa = Duration(seconds: 8);

  bool get _ultimoDaSessao {
    final limite = _videosPorSessao;
    return limite != null && _tocadosNaSessao >= limite;
  }

  Video get _atual => widget.fila[_indice];
  Video get _proximo => widget.fila[(_indice + 1) % widget.fila.length];

  @override
  void initState() {
    super.initState();
    _indice = widget.indiceInicial;
    _controller = YoutubePlayerController(params: kParametrosSeguros);
    _contador = ContadorDeTempo(
      banco: widget.banco,
      perfilId: widget.perfilId,
      aoBloquear: _aoEsgotarTempo,
      aoReavaliar: _aoReavaliar,
    );
    _entrarEmTelaCheia();
    _abrir();
    PausaDosPais.ativa.addListener(_aoMudarPausaDosPais);
  }

  /// O pai pausou pelo celular: o vídeo para junto com a tela de pausa, e o
  /// tempo de tela para de contar (o contador só anda com o vídeo tocando).
  /// Ao liberar, o vídeo não volta sozinho: a criança aperta o play.
  void _aoMudarPausaDosPais() {
    if (PausaDosPais.ativa.value) unawaited(_controller.pauseVideo());
  }

  @override
  void dispose() {
    PausaDosPais.ativa.removeListener(_aoMudarPausaDosPais);
    _saidaDaSessao?.cancel();
    _sairDaTelaCheia();
    // `dispose` não pode esperar: o último flush e o fechamento do evento
    // seguem sozinhos. O contador já é seguro depois de encerrado.
    unawaited(_contador.encerrar());
    _controller.close();
    super.dispose();
  }

  /// Junto com a tela cheia, o teto de volume dos ajustes — antes de o
  /// player existir, para o volume já estar no teto quando o som começar.
  void _entrarEmTelaCheia() {
    BarrasDoSistema.entrarNoVideo();
    unawaited(LimiteDeVolume.entrarNoVideo());
  }

  void _sairDaTelaCheia() {
    BarrasDoSistema.sairDoVideo();
    unawaited(LimiteDeVolume.sairDoVideo());
  }

  /// Revalida a visibilidade do vídeo inicial antes de montar o player pela
  /// primeira vez — §11.5.
  ///
  /// Entre a home carregar a lista e a criança tocar no card, o vídeo pode
  /// ter sido bloqueado num aparelho do pai, ou a sincronização pode ter
  /// chegado. Reler o banco aqui é o que impede um vídeo já proibido de
  /// tocar mesmo assim.
  ///
  /// Só roda uma vez, em `initState` — antes do `SafePlayer` existir. Os
  /// avanços seguintes usam `_avancar`, que NUNCA desmonta o player (ver o
  /// comentário lá).
  /// Gate de tempo antes de qualquer coisa — §9.
  ///
  /// Entre a home carregar e a criança tocar no card, o limite do dia pode
  /// ter estourado noutro perfil aberto, ou a janela de horário pode ter
  /// fechado. Sair aqui é mais barato do que montar a WebView para cobri-la
  /// no quadro seguinte — e quem recebe o `pop` (a home) reconfere e devolve
  /// a criança ao seletor, onde a mensagem é mostrada.
  Future<void> _abrir() async {
    final situacao = await widget.banco.situacaoDeTempo(widget.perfilId);
    if (!mounted) return;
    if (situacao.bloqueado) {
      Navigator.of(context).pop();
      return;
    }
    // Sem esperar o primeiro tick de 10 s: quem abre um vídeo com 1 minuto
    // sobrando precisa ver o aviso desde o começo.
    _aoReavaliar(situacao);
    final regra = await widget.banco.regraDeTempo(widget.perfilId);
    if (!mounted) return;
    _videosPorSessao = regra?.videosPorSessao;
    await _carregarInicial();
  }

  void _aoReavaliar(SituacaoDeTempo situacao) {
    final corte = situacao.proximoCorte;
    if (!mounted || corte == _proximoCorte) return;
    setState(() => _proximoCorte = corte);
  }

  /// O texto do selo por cima do vídeo, ou `null` quando não é hora dele.
  ///
  /// Arredonda para cima, como o "Espere Ns" do PIN: com 1 min 10 s
  /// faltando, "falta 1 minutinho" faria o corte chegar antes do prometido.
  String? get _aviso {
    final corte = _proximoCorte;
    if (corte == null || corte > _antecedenciaDoAviso) return null;
    if (_tempoEsgotado || _sessaoEncerrada) return null;
    final minutos = (corte.inSeconds / 60).ceil();
    return context.textos.playerFaltamMinutos(minutos <= 1 ? 1 : minutos);
  }

  /// A fila chegou ao número de vídeos da regra — pausa a sessão.
  ///
  /// Não é bloqueio: nada fica trancado, não pede PIN, não conta como
  /// tempo esgotado. A cobertura aparece no lugar do próximo vídeo e, um
  /// pouco depois, a criança volta sozinha para a home, de onde pode
  /// escolher outra coisa. O que muda é que a sequência não emenda para
  /// sempre sem ninguém decidir.
  void _encerrarSessao() {
    if (!mounted || _sessaoEncerrada) return;
    setState(() => _sessaoEncerrada = true);
    unawaited(_controller.pauseVideo());
    unawaited(_contador.concluirVideoAtual());
    _saidaDaSessao = Timer(_esperaNaPausa, () {
      if (mounted) Navigator.of(context).pop();
    });
  }

  Future<void> _carregarInicial({int tentativas = 0}) async {
    if (tentativas >= widget.fila.length) {
      if (mounted) Navigator.of(context).pop();
      return;
    }

    bool ok;
    try {
      ok = await widget.banco.visivel(widget.perfilId, _atual.id);
    } catch (e) {
      // Uma consulta que falha aqui não pode deixar o loop girando para
      // sempre em silêncio — sai para a home em vez de travar a criança
      // numa tela sem saída.
      if (mounted) Navigator.of(context).pop();
      return;
    }
    if (!mounted) return;

    if (!ok) {
      setState(() => _indice = (_indice + 1) % widget.fila.length);
      return _carregarInicial(tentativas: tentativas + 1);
    }

    setState(() => _carregando = false);
    await _contador.aoTrocarDeVideo(_atual.id);
  }

  /// Avança para o próximo vídeo da fila — §7.2.
  ///
  /// **Nunca desmonta o `SafePlayer`.** A primeira versão revalidava a
  /// visibilidade trocando `_carregando` para `true`, o que tirava o
  /// `SafePlayer` da árvore e o recriava depois — e recriar o widget
  /// recria a WebView por baixo (nova navegação: `www-widgetapi.js`,
  /// `player_embed_es6.js` de novo do zero). Na segunda troca isso colidia
  /// com a limpeza de armazenamento da WebView anterior e o próprio player
  /// do YouTube lançava `Uncaught OperationError: Internal Error` e nunca
  /// mais saía do "carregando" — confirmado no logcat.
  ///
  /// A troca de vídeo tem que ser só uma chamada de `loadVideoById` na
  /// WebView que já está viva — exatamente o que o `didUpdateWidget` do
  /// `SafePlayer` já faz quando o `videoId` muda. Por isso aqui só
  /// revalidamos o candidato (sem tocar em `_indice`/`_carregando`, sem
  /// tirar o player da árvore) e só então mudamos `_indice` — o player
  /// continua montado o tempo todo, a WebView nunca é recriada.
  Future<void> _avancar() async {
    if (!mounted) return;

    // O limite conferido AQUI, e não só no relógio de 10 s do contador, é o
    // que impede a fila de emendar mais um vídeo inteiro quando o tempo
    // acabou entre um e outro.
    final situacao = await widget.banco.situacaoDeTempo(widget.perfilId);
    if (!mounted) return;
    if (situacao.bloqueado) {
      _aoEsgotarTempo(situacao);
      return;
    }
    _aoReavaliar(situacao);

    // Depois do tempo, não antes: se o dia também acabou, o motivo que a
    // criança precisa ler é o do tempo, que é o que de fato tranca.
    if (_ultimoDaSessao) {
      _encerrarSessao();
      return;
    }

    var candidato = (_indice + 1) % widget.fila.length;

    for (var tentativas = 0; tentativas < widget.fila.length; tentativas++) {
      bool ok;
      try {
        ok = await widget.banco.visivel(
          widget.perfilId,
          widget.fila[candidato].id,
        );
      } catch (e) {
        if (mounted) Navigator.of(context).pop();
        return;
      }
      if (!mounted) return;
      if (ok) {
        setState(() {
          _indice = candidato;
          _rodada++;
          _tocadosNaSessao++;
        });
        await _contador.aoTrocarDeVideo(widget.fila[candidato].id);
        return;
      }
      candidato = (candidato + 1) % widget.fila.length;
    }

    // Todos os vídeos da fila foram bloqueados enquanto a criança assistia
    // (extremamente raro) — sai para a home em vez de girar para sempre.
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (_, _) => _sairDaTelaCheia(),
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: _carregando
              ? const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                )
              : _player(),
        ),
      ),
    );
  }

  /// O tempo acabou no meio do vídeo — §9.
  ///
  /// Pausa e cobre. A decisão do produto é cortar na hora: o vídeo para onde
  /// estiver. O que avisa antes é o selo de [_aviso], dois minutos antes —
  /// o corte é seco, mas não é surpresa.
  void _aoEsgotarTempo(SituacaoDeTempo situacao) {
    if (!mounted || _tempoEsgotado) return;
    setState(() => _bloqueio = situacao);
    unawaited(_controller.pauseVideo());
  }

  /// "Mais 15 minutos", atrás do PIN.
  ///
  /// Só chega aqui pela tecla OK (ver `SafePlayer._aoTeclar`), porque a
  /// cobertura vive dentro do `ExcludeFocus` do player e não pode ter botão.
  Future<void> _pedirMaisTempo() async {
    final liberou = await confirmarComPin(
      context,
      widget.banco,
      titulo: context.textos.seletorPinMaisTempo,
    );
    if (!liberou || !mounted) return;

    await widget.banco.concederTempoExtra(
      perfilId: widget.perfilId,
      minutos: _minutosExtras,
    );
    if (!mounted) return;

    // Reavalia antes de destravar, como o seletor de perfil já fazia. Soltar
    // o vídeo direto o deixaria tocar por baixo de uma regra que continua
    // barrando, até o próximo tick de 10 s do contador cobri-lo de novo.
    final agora = await widget.banco.situacaoDeTempo(widget.perfilId);
    if (!mounted) return;
    if (agora.bloqueado) {
      setState(() => _bloqueio = agora);
      return;
    }

    setState(() => _bloqueio = null);
    _aoReavaliar(agora);
    _contador.rearmar();
    await _controller.playVideo();
  }

  /// Quanto cada liberação vale. Curto de propósito: um adulto que quer dar
  /// mais tarde pode liberar de novo, e o pai que quer mudar o limite de
  /// verdade tem a tela de tempo na área de pais.
  static const _minutosExtras = 15;

  Widget _player() {
    return Stack(
      children: [
        Center(
          child: SafePlayer(
            controller: _controller,
            videoId: _atual.youtubeId,
            rodada: _rodada,
            telaCheia: true,
            aoAvancar: _avancar,
            // No último vídeo da sessão não há "a seguir" para prometer.
            tituloDoProximo: _ultimoDaSessao ? null : _proximo.titulo,
            aoTocarOuPausar: _contador.aoTocarOuPausar,
            aoProgredir: _contador.aoProgredir,
            // A pausa da sessão reusa a cobertura do tempo: mesma tela por
            // cima do vídeo, mesmos controles travados. Muda o recado, e não
            // há "mais tempo" a pedir.
            tempoEsgotado: _tempoEsgotado || _sessaoEncerrada,
            tituloDoBloqueio: _sessaoEncerrada && !_tempoEsgotado
                ? context.textos.playerHoraDeUmaPausa
                : switch (_bloqueio?.motivo) {
                    MotivoDoBloqueio.foraDoDia =>
                      context.textos.bloqueioForaDoDia,
                    MotivoDoBloqueio.foraDaJanela =>
                      context.textos.bloqueioForaDaJanela,
                    _ => context.textos.bloqueioAcabouOTempo,
                  },
            // `null` quando minuto extra não resolve: a tecla OK fica inerte
            // e a cobertura para de mandar chamar um adulto que não teria o
            // que fazer.
            aoPedirMaisTempo: (_bloqueio?.extraResolve ?? false)
                ? _pedirMaisTempo
                : null,
            aviso: _aviso,
          ),
        ),
        PositionedDirectional(
          top: 16,
          start: 16,
          child: _BotaoVoltar(onTap: () => Navigator.of(context).pop()),
        ),
      ],
    );
  }
}

class _BotaoVoltar extends StatelessWidget {
  const _BotaoVoltar({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // 64 px e branco: é a saída do vídeo para a criança, e precisa ser
    // fácil de achar e de acertar. O preto translúcido de antes sumia sobre
    // vídeo escuro.
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: CoresCrianca.sombra(y: 4, opacidade: 0.3),
        ),
        child: IconeBurrow(
          Icone.voltar,
          tamanho: 38,
          rotulo: context.textos.comumVoltar,
        ),
      ),
    );
  }
}
