import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import 'end_guard.dart';
import 'preflight.dart';

/// Player travado — §7.2.
///
/// As quatro camadas, nesta ordem:
///   1. controles próprios (nada do YouTube);
///   2. camada sobre o vídeo capturando todo toque;
///   3. corte antes da tela final ([EndGuard]);
///   4. a fila do próximo vem do nosso banco — fora do escopo do spike, aqui
///      representada pelo card de fim.
///
/// **Correção crítica**: no caminho mobile, o pacote `youtube_player_iframe`
/// não desenha a WebView inline — o widget que fica na árvore normal é só um
/// `SizedBox.expand` placeholder, e a WebView de verdade é montada num
/// `OverlayPortal`, acima de TUDO na rota (verificado no código-fonte do
/// pacote 6.0.2: `youtube_player.dart:336-361` e `:499-552`). Qualquer
/// widget pendurado como irmão do `YoutubePlayer` num `Stack` — como um
/// overlay de erro ou o card de fim — fica visualmente EMBAIXO do vídeo no
/// aparelho, mesmo aparecendo por cima no código. O único lugar que o
/// próprio pacote compõe DENTRO do mesmo overlay é o `controlsBuilder`.
/// Por isso as camadas 2, 3 e 4 vivem lá, não como filhos soltos do Stack.
class SafePlayer extends StatefulWidget {
  const SafePlayer({
    super.key,
    required this.controller,
    required this.videoId,
    this.rodada = 0,
    this.corteAtivo = true,
    this.telaCheia = false,
    this.aoAvancar,
    this.tituloDoProximo,
  });

  final YoutubePlayerController controller;
  final String videoId;

  /// Muda a cada vez que quem chama quer (re)carregar o vídeo — mesmo que
  /// `videoId` seja o mesmo de antes.
  ///
  /// Uma fila com um só vídeo aprovado "avança" para ele mesmo (o índice
  /// dá a volta e cai nele de novo); comparar só `videoId` no
  /// `didUpdateWidget` faria esse loop de 1 vídeo nunca recarregar. É
  /// `rodada`, não `videoId`, que decide se chama `loadVideoById` de novo.
  final int rodada;

  /// Desliga a camada 3 para efeito de comparação.
  ///
  /// Com o corte ligado aparece o nosso card de fim; desligado, o YouTube
  /// desenha a grade de sugestões dele. É a prova A/B da §7.2.
  final bool corteAtivo;

  /// Vídeo ocupando a tela toda, controles flutuando por cima — o modo
  /// real de reprodução em TV/tablet (§11.3, §11.4). Sem isto, o player
  /// aparece em miniatura com os controles NUM RODAPÉ ABAIXO do vídeo, o
  /// que desperdiça a tela numa TV a 3 metros de distância.
  final bool telaCheia;

  /// A fila do próximo vem do nosso banco (§7.2, camada 4).
  ///
  /// Quando presente, o vídeo NUNCA para esperando toque: ao terminar (ou ao
  /// errar — §7.3 tempo 2), uma contagem curta roda sozinha e este callback
  /// avança para o próximo. Sem isto (`null`), o comportamento antigo se
  /// mantém — card de fim com botão "Ver de novo" — usado hoje só pelo spike.
  final VoidCallback? aoAvancar;

  /// Nome do vídeo que vem a seguir, só para mostrar na contagem.
  final String? tituloDoProximo;

  @override
  State<SafePlayer> createState() => _SafePlayerState();
}

class _SafePlayerState extends State<SafePlayer> {
  static const _tinta = Color(0xFF4A4458);
  static const _rosa = Color(0xFFFFB4C6);
  static const _rosaForte = Color(0xFFFF8FAE);

  StreamSubscription<YoutubeVideoState>? _posicoes;
  StreamSubscription<YoutubePlayerValue>? _valores;
  Timer? _esconderControles;
  Timer? _avancoAutomatico;

  Duration _posicao = Duration.zero;
  Duration _duracao = Duration.zero;
  bool _tocando = false;
  bool _chegouAoFim = false;
  bool _controlesVisiveis = true;
  ResultadoPreVoo? _falha;


  /// Espera até o avanço automático — §7.4 fixa 6s; aqui é mais curto (3s)
  /// porque não há botão manual para cancelar: quanto menor a espera, menos
  /// a criança sente que travou entre um vídeo e outro.
  static const _esperaParaAvancar = Duration(seconds: 3);

  @override
  void initState() {
    super.initState();
    _posicoes = widget.controller.videoStateStream.listen(_aoMudarPosicao);
    _valores = widget.controller.stream.listen(_aoMudarEstado);
    unawaited(_carregarECorrer(widget.videoId));
    _agendarOcultacao();
  }

  /// Carrega o vídeo já tocando — não confia no `autoplay` do pacote nem
  /// em `cueVideoById` seguido de `playVideo()`.
  ///
  /// Duas descobertas feitas no aparelho:
  ///
  ///  1. Sem chamar play explicitamente, `cueVideoById` às vezes fica
  ///     parado no estado "carregado, não tocando" — e nesse estado o
  ///     YouTube desenha por cima a SUA PRÓPRIA splash (título, foto do
  ///     canal, botão vermelho, "Watch on YouTube"), exatamente o que
  ///     `controls=0` deveria eliminar (§7.1).
  ///  2. A "correção" óbvia — `cueVideoById()` seguido de `playVideo()` —
  ///     tem uma corrida: o `Future` do cue resolve quando a chamada JS é
  ///     DISPARADA, não quando o player termina de processar o vídeo. Um
  ///     `playVideo()` imediato às vezes chega cedo demais e o player
  ///     devolve erro 2 ("parâmetro inválido") para um id perfeitamente
  ///     válido — visto ao vivo, reproduzido de forma intermitente.
  ///
  /// `loadVideoById` é o método da própria IFrame API para "carregar e
  /// tocar agora", sem exigir orquestrar duas chamadas separadas — resolve
  /// os dois problemas de uma vez.
  Future<void> _carregarECorrer(String videoId) =>
      widget.controller.loadVideoById(videoId: videoId);

  @override
  void didUpdateWidget(SafePlayer anterior) {
    super.didUpdateWidget(anterior);
    if (anterior.rodada != widget.rodada) {
      _avancoAutomatico?.cancel();
      _avancoAutomatico = null;
      setState(() {
        _posicao = Duration.zero;
        _duracao = Duration.zero;
        _chegouAoFim = false;
        _falha = null;
      });
      unawaited(_carregarECorrer(widget.videoId));
    }
  }

  @override
  void dispose() {
    unawaited(_posicoes?.cancel());
    unawaited(_valores?.cancel());
    _esconderControles?.cancel();
    _avancoAutomatico?.cancel();
    super.dispose();
  }

  /// Agenda o avanço para o próximo vídeo — chamada tanto quando o corte
  /// antes do fim acontece quanto quando o player erra (§7.3 tempo 2).
  /// Idempotente: uma espera já em curso não é reiniciada.
  ///
  /// Um `Timer` único de disparo único, não `Timer.periodic` com contagem
  /// visual: menos estado para coordenar é menos chance de travar. A
  /// primeira versão usava um tick a cada 1s decrementando um contador, e
  /// mediu-se ao vivo uma corrida separada (ver comentário em
  /// `_aoMudarPosicao`) que deixava esse contador preso para sempre.
  void _agendarAvanco() {
    if (widget.aoAvancar == null || _avancoAutomatico != null) return;
    _avancoAutomatico = Timer(_esperaParaAvancar, () {
      _avancoAutomatico = null;
      if (mounted) widget.aoAvancar!();
    });
  }

  /// Some sozinho depois de 3s tocando, igual a qualquer app de vídeo em TV.
  /// Qualquer toque ou tecla traz de volta (ver `_mostrarControlesUmMomento`).
  void _agendarOcultacao() {
    _esconderControles?.cancel();
    if (!widget.telaCheia || !_tocando) return;
    _esconderControles = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _controlesVisiveis = false);
    });
  }

  void _mostrarControlesUmMomento() {
    if (!widget.telaCheia) return;
    setState(() => _controlesVisiveis = true);
    _agendarOcultacao();
  }

  Future<void> _aoMudarPosicao(YoutubeVideoState estado) async {
    if (!mounted) return;

    // A duração só é confiável depois que o metadata carrega; até lá o
    // EndGuard devolve null e nada é cortado.
    if (_duracao <= Duration.zero) {
      final segundos = await widget.controller.duration;
      if (!mounted) return;
      if (segundos > 0) {
        setState(
          () => _duracao = Duration(milliseconds: (segundos * 1000).round()),
        );
      }
    }

    if (!mounted) return;

    // `_posicao` só serve para DESENHAR a barra de tempo. Chamar `setState`
    // aqui a cada 250ms reconstruía a pilha inteira de camadas mesmo com os
    // controles escondidos — que é o estado normal enquanto a criança
    // assiste. E cada reconstrução dessas é composta POR CIMA da WebView do
    // player, o caminho caro no Android: num Fire Stick isso aparecia como
    // vídeo travando. Com os controles fora da tela, guardar o valor no
    // campo basta; ele é lido de novo quando a barra reaparecer.
    if (_controlesVisiveis) {
      setState(() => _posicao = estado.position);
    } else {
      _posicao = estado.position;
    }


    if (widget.corteAtivo && !_chegouAoFim) {
      final cortar = EndGuard.deveCortar(
        posicao: estado.position,
        duracao: _duracao,
      );
      if (cortar) {
        // `_chegouAoFim` precisa virar `true` ANTES do `await` seguinte, não
        // depois. O stream de posição emite a cada ~250ms; se o corte só é
        // marcado depois de `pauseVideo()` responder, cada evento que chega
        // NESSE meio-tempo ainda vê `_chegouAoFim == false`, entra de novo
        // aqui e chama `pauseVideo()` outra vez em paralelo. Medido ao vivo:
        // isso deixava o avanço automático preso, porque a contagem visual
        // da primeira versão recomeçava a cada chamada concorrente.
        setState(() => _chegouAoFim = true);
        _agendarAvanco();
        await widget.controller.pauseVideo();
      }
    }
  }

  /// Segura o vídeo parado até juntar alguns segundos de buffer — §7.
  ///
  /// O sintoma no Fire Stick: o vídeo começava a tocar enquanto ainda estava
  /// baixando, e engasgava o tempo todo. O player do YouTube começa assim que
  /// tem o mínimo, o que é razoável num computador e ruim num aparelho fraco
  /// numa rede doméstica.
  ///
  /// Aqui a regra é: pausa, espera encher, toca. O alvo não é uma fração fixa
  /// do vídeo — `loadedFraction` é proporção do total, então 10% de um vídeo
  /// de 2 minutos são 12 segundos e de um de 20 minutos são 2 minutos de
  /// espera parada. O alvo é em SEGUNDOS e vira fração usando a duração real.
  ///
  /// A pausa só acontece depois do primeiro evento de estado, nunca logo após
  /// `loadVideoById`: mexer no player antes de ele responder foi exatamente o
  /// que causou o erro 2 ("id inválido") num vídeo válido, medido no
  /// aparelho.


  void _aoMudarEstado(YoutubePlayerValue valor) {
    if (!mounted) return;

    if (valor.hasError) {
      // §7.3 tempo 2: marcar a aptidão, pular para o próximo da fila e avisar
      // o pai. Com a fila vazia, o card de fim aparece pelo mesmo caminho —
      // a tela nunca fica travada sem mensagem (§16.4).
      setState(() => _falha = PreVoo.traduzirErro(valor.error));
      _agendarAvanco();
      return;
    }

    final tocando = valor.playerState == PlayerState.playing;
    if (tocando != _tocando) {
      setState(() => _tocando = tocando);
      _agendarOcultacao();
    }

    // Rede de proteção: se o vídeo chegar ao fim mesmo assim, o card entra.
    if (valor.playerState == PlayerState.ended && !_chegouAoFim) {
      setState(() => _chegouAoFim = true);
      _agendarAvanco();
    }
  }

  Future<void> _alternar() async {
    // Pergunta o estado ao player em vez de confiar no nosso `_tocando`.
    //
    // `_tocando` é atualizado pelo stream de valores, e medido no emulador
    // ele pode estar atrasado no momento do clique: o OK do controle caía no
    // ramo do "play" com o vídeo já tocando, e nada acontecia — o episódio
    // simplesmente não pausava.
    final estadoAgora = widget.controller.value.playerState;
    final tocandoAgora =
        estadoAgora == PlayerState.playing ||
        estadoAgora == PlayerState.buffering;

    if (tocandoAgora) {
      await widget.controller.pauseVideo();
    } else {
      if (_chegouAoFim) {
        // Sem isto, um toque em "play" durante a contagem tocaria de novo
        // E o avanço automático dispararia por cima alguns instantes depois.
        _avancoAutomatico?.cancel();
        _avancoAutomatico = null;
        await widget.controller.seekTo(seconds: 0, allowSeekAhead: true);
        setState(() => _chegouAoFim = false);
      }
      await widget.controller.playVideo();
    }
    _mostrarControlesUmMomento();
  }

  @override
  Widget build(BuildContext context) {
    final player = ClipRRect(
      borderRadius: widget.telaCheia
          ? BorderRadius.zero
          : BorderRadius.circular(26),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: YoutubePlayer(
          controller: widget.controller,
          // O pacote liga dois gestos por padrão que devolvem à criança um
          // controle que a §7.2 dizia ter tirado:
          //   enableFullScreenOnVerticalDrag — arrastar entra na tela cheia
          //     DO PACOTE, fora dos nossos controles;
          //   autoFullScreen — girar o aparelho entra em tela cheia do
          //     pacote.
          // A tela cheia tem que ser só a nossa — trocando `telaCheia`, não
          // o mecanismo do YouTube.
          enableFullScreenOnVerticalDrag: false,
          autoFullScreen: false,
          // Por padrão o player absorve arrasto vertical e horizontal.
          // Conjunto vazio devolve o gesto para a nossa camada de toque.
          gestureRecognizers: const {},
          // Único ponto do pacote que compõe DENTRO do mesmo overlay da
          // WebView — é aqui, e só aqui, que algo nosso fica visualmente
          // por cima do vídeo no aparelho.
          controlsBuilder: (context, _) => _camadas(),
        ),
      ),
    );

    // A WebView é uma `View` nativa do Android, focável por padrão. Se ela
    // capturar o foco do D-pad, as teclas do controle passam a ir para
    // dentro dela e o app para de responder ao controle remoto — a criança
    // fica presa numa tela que não reage a nada.
    final playerProtegido = ExcludeFocus(child: player);

    // As teclas do controle remoto entram AQUI, por fora do `ExcludeFocus`.
    //
    // Sem isto era impossível pausar num Fire Stick, e o motivo é estrutural:
    // tudo que se podia acionar no player era `GestureDetector`, que só
    // responde a dedo, e o player inteiro está dentro de um `ExcludeFocus`
    // (que precisa continuar existindo — se a WebView pegar o foco, as teclas
    // vão para dentro dela e o app inteiro para de responder ao controle).
    // O resultado é que num aparelho sem tela sensível NÃO EXISTIA caminho
    // nenhum: apertar OK não fazia nada.
    //
    // Este `Focus` fica por fora daquele `ExcludeFocus`, então pode receber
    // foco sem devolver nada para a WebView, e traduz as teclas para os
    // mesmos comandos que o dedo já usava.
    final comTeclado = Focus(
      autofocus: true,
      onKeyEvent: _aoTeclar,
      child: playerProtegido,
    );

    if (widget.telaCheia) return comTeclado;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [comTeclado, const SizedBox(height: 12), _controles()],
    );
  }

  /// Traduz as teclas do controle remoto — §12.
  ///
  /// O botão OK do controle da Fire TV chega como `select`; teclados e
  /// controles de jogo mandam `enter`, `space` ou `gameButtonA`. Alguns
  /// controles têm ainda a tecla dedicada de play/pause. Todos fazem a mesma
  /// coisa que o toque na tela já fazia.
  ///
  /// As setas ← → pulam 10 segundos: numa TV é o gesto óbvio, e sem isso elas
  /// ficavam mortas na tela de vídeo.
  KeyEventResult _aoTeclar(FocusNode no, KeyEvent evento) {
    if (evento is! KeyDownEvent) return KeyEventResult.ignored;

    final tecla = evento.logicalKey;

    if (tecla == LogicalKeyboardKey.select ||
        tecla == LogicalKeyboardKey.enter ||
        tecla == LogicalKeyboardKey.space ||
        tecla == LogicalKeyboardKey.gameButtonA ||
        tecla == LogicalKeyboardKey.mediaPlayPause) {
      unawaited(_alternar());
      return KeyEventResult.handled;
    }

    if (tecla == LogicalKeyboardKey.mediaPlay) {
      unawaited(widget.controller.playVideo());
      _mostrarControlesUmMomento();
      return KeyEventResult.handled;
    }

    if (tecla == LogicalKeyboardKey.mediaPause) {
      unawaited(widget.controller.pauseVideo());
      _mostrarControlesUmMomento();
      return KeyEventResult.handled;
    }

    if (tecla == LogicalKeyboardKey.arrowLeft) {
      unawaited(_pular(const Duration(seconds: -10)));
      return KeyEventResult.handled;
    }

    if (tecla == LogicalKeyboardKey.arrowRight) {
      unawaited(_pular(const Duration(seconds: 10)));
      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }

  /// Pula para frente ou para trás, sem sair do vídeo.
  Future<void> _pular(Duration quanto) async {
    final destino = _posicao + quanto;
    final limitado = destino < Duration.zero ? Duration.zero : destino;
    await widget.controller.seekTo(
      seconds: limitado.inMilliseconds / 1000,
      allowSeekAhead: true,
    );
    _mostrarControlesUmMomento();
  }

  /// As camadas 2, 3 e 4 — tudo que precisa ficar VISUALMENTE acima do
  /// vídeo. Ver o comentário de topo da classe: isto só funciona por estar
  /// pendurado em `controlsBuilder`, não como filho solto de um `Stack`.
  Widget _camadas() {
    return SizedBox.expand(
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Camada 2: todo toque morre aqui e é roteado para os nossos
          // controles. Nenhum card clicável do YouTube recebe o dedo.
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.telaCheia ? _mostrarControlesUmMomento : _alternar,
          ),
          if (_falha != null) _Cobertura(child: _erro()),
          if (_falha == null && _chegouAoFim) _Cobertura(child: _cardDeFim()),
          if (widget.telaCheia &&
              _falha == null &&
              !_chegouAoFim &&
              _controlesVisiveis)
            _barraFlutuante(),
        ],
      ),
    );
  }

  Widget _erro() {
    final falha = _falha!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('🐰', style: TextStyle(fontSize: 44)),
        const SizedBox(height: 8),
        const Text(
          'Esse vídeo não está disponível',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '${falha.aptidao.rotulo} · ${falha.motivo}',
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
        if (widget.aoAvancar != null) ...[
          const SizedBox(height: 12),
          _selosDeContagem(),
        ],
      ],
    );
  }

  Widget _cardDeFim() {
    // Com fila (aoAvancar != null), não existe "não há mais vídeos": a
    // reprodução avança sozinha e, ao esgotar a lista, recomeça do começo
    // (§7.2, camada 4 — "roda infinito", na descrição do produto). O card
    // manual com "Ver de novo" só sobrevive para quem chama o SafePlayer
    // sem fila (hoje, só o spike).
    if (widget.aoAvancar != null) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🐰', style: TextStyle(fontSize: 44)),
          const SizedBox(height: 8),
          if (widget.tituloDoProximo != null) ...[
            const Text(
              'A seguir',
              style: TextStyle(color: Colors.white70, fontSize: 12),
            ),
            const SizedBox(height: 2),
            Text(
              widget.tituloDoProximo!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
          ],
          _selosDeContagem(),
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('🐰', style: TextStyle(fontSize: 44)),
        const SizedBox(height: 8),
        const Text(
          'Não há mais vídeos por aqui',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'cortado em ${_mmss(EndGuard.pontoDeCorte(_duracao) ?? Duration.zero)}'
          ' de ${_mmss(_duracao)} — a grade do YouTube nunca foi desenhada',
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: _alternar,
          style: FilledButton.styleFrom(backgroundColor: _rosaForte),
          child: const Text('Ver de novo'),
        ),
      ],
    );
  }

  /// Indicador de "já vai começar" — três pontos pulsando, sem depender de
  /// nenhum estado externo por tick. A primeira versão contava segundos
  /// visualmente e foi o que escondia a corrida corrigida em
  /// `_aoMudarPosicao`; um indicador autocontido não tem esse risco.
  Widget _selosDeContagem() => const _PulsandoTresPontos(cor: _rosaForte);

  /// Barra de controles flutuando sobre o vídeo, no rodapé — o modo tela
  /// cheia. Some sozinha depois de 3s, volta a qualquer toque.
  Widget _barraFlutuante() {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: _controles(sobreVideo: true),
      ),
    );
  }

  Widget _controles({bool sobreVideo = false}) {
    final total = _duracao.inMilliseconds;
    final progresso = total <= 0
        ? 0.0
        : (_posicao.inMilliseconds / total).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      constraints: const BoxConstraints(maxWidth: 640),
      decoration: BoxDecoration(
        color: sobreVideo
            ? Colors.black.withValues(alpha: 0.55)
            : Colors.white,
        borderRadius: BorderRadius.circular(999),
        boxShadow: sobreVideo
            ? null
            : const [
                BoxShadow(
                  color: Color(0x22A08CB4),
                  offset: Offset(0, 6),
                  blurRadius: 0,
                ),
              ],
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: _alternar,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: sobreVideo ? Colors.white : _rosa,
                shape: BoxShape.circle,
              ),
              child: Icon(
                _tocando ? Icons.pause_rounded : Icons.play_arrow_rounded,
                color: _tinta,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: LinearProgressIndicator(
              value: progresso,
              minHeight: 8,
              borderRadius: BorderRadius.circular(999),
              backgroundColor: sobreVideo
                  ? Colors.white.withValues(alpha: 0.3)
                  : const Color(0xFFF0EAF5),
              valueColor: AlwaysStoppedAnimation(
                sobreVideo ? Colors.white : _rosaForte,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '${_mmss(_posicao)} / ${_mmss(_duracao)}',
            style: TextStyle(
              color: sobreVideo ? Colors.white : _tinta,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _Cobertura extends StatelessWidget {
  const _Cobertura({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xE6221E2B),
      padding: const EdgeInsets.all(16),
      child: Center(child: child),
    );
  }
}

String _mmss(Duration d) {
  final m = d.inMinutes;
  final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  return '$m:$s';
}

/// Três pontos que pulsam em sequência, com sua própria animação — nenhum
/// estado externo controla o ritmo. Puramente decorativo: indica "algo vai
/// acontecer", sem prometer um número de segundos exato.
class _PulsandoTresPontos extends StatefulWidget {
  const _PulsandoTresPontos({required this.cor});
  final Color cor;

  @override
  State<_PulsandoTresPontos> createState() => _PulsandoTresPontosState();
}

class _PulsandoTresPontosState extends State<_PulsandoTresPontos>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controlador;

  @override
  void initState() {
    super.initState();
    _controlador = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controlador,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 3; i++) _ponto(i),
          ],
        );
      },
    );
  }

  Widget _ponto(int indice) {
    // Cada ponto pulsa 1/3 de ciclo defasado do anterior.
    final fase = (_controlador.value + indice / 3) % 1.0;
    final opacidade = 0.25 + 0.75 * (1 - (fase - 0.5).abs() * 2).clamp(0, 1);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: widget.cor.withValues(alpha: opacidade),
      ),
    );
  }
}
