import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../dados/banco.dart';
import '../player/player_config.dart';
import '../player/safe_player.dart';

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
  late int _indice;
  bool _carregando = true;

  /// Repassado ao `SafePlayer` — sobe a cada avanço, mesmo quando o vídeo
  /// seguinte é o mesmo de antes (fila de 1 só item, dando a volta nela
  /// mesma). Ver o comentário de `rodada` em `SafePlayer`.
  int _rodada = 0;

  Video get _atual => widget.fila[_indice];
  Video get _proximo => widget.fila[(_indice + 1) % widget.fila.length];

  @override
  void initState() {
    super.initState();
    _indice = widget.indiceInicial;
    _controller = YoutubePlayerController(params: kParametrosSeguros);
    _entrarEmTelaCheia();
    _carregarInicial();
  }

  @override
  void dispose() {
    _sairDaTelaCheia();
    _controller.close();
    super.dispose();
  }

  void _entrarEmTelaCheia() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  void _sairDaTelaCheia() {
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: SystemUiOverlay.values,
    );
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
    var candidato = (_indice + 1) % widget.fila.length;

    for (var tentativas = 0; tentativas < widget.fila.length; tentativas++) {
      bool ok;
      try {
        ok = await widget.banco.visivel(widget.perfilId, widget.fila[candidato].id);
      } catch (e) {
        if (mounted) Navigator.of(context).pop();
        return;
      }
      if (!mounted) return;
      if (ok) {
        setState(() {
          _indice = candidato;
          _rodada++;
        });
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
            tituloDoProximo: _proximo.titulo,
          ),
        ),
        Positioned(
          top: 12,
          left: 12,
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
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.5),
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.arrow_back, color: Colors.white),
      ),
    );
  }
}
