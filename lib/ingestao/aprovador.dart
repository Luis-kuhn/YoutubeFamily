import 'package:drift/drift.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../dados/banco.dart';
import '../dados/enums.dart';
import '../player/player_config.dart';
import '../player/preflight.dart';

/// Aprova um vídeo pendente — §7.3 tempo 1, ligado à tela de pais (§13.2).
///
/// Reaproveita UM controller oculto entre aprovações, porque o spike mediu
/// que a primeira chamada de cada controller custa 13-30s (a ponte JS do
/// webview subindo) e as seguintes ~350ms. Criar um controller por vídeo
/// pagaria esse custo a cada aprovação de uma fila inteira.
class Aprovador {
  Aprovador({required this.banco}) : _preVoo = PreVoo();

  final Banco banco;
  final PreVoo _preVoo;
  YoutubePlayerController? _controller;

  /// A WebView do pré-voo, criada só no primeiro uso.
  ///
  /// Antes nascia no construtor, e isso significava subir uma WebView toda
  /// vez que a área de pais abria — mesmo quando o pai só ia olhar a lista.
  /// Preguiçoso, a tela abre sem esse custo e só paga quando há de fato
  /// algo para verificar.
  ///
  /// De quebra, é o que torna a tela testável fora do aparelho: em teste de
  /// unidade não existe implementação de plataforma para `webview_flutter`,
  /// e construir o controller cedo derrubava a árvore antes de qualquer
  /// asserção.
  YoutubePlayerController get controller =>
      _controller ??= YoutubePlayerController(params: kParametrosPreVoo);

  void fechar() => _controller?.close();

  /// Roda o pré-voo e grava o veredito — o vídeo nunca fica preso sem
  /// resposta (§16.4): mesmo o timeout escreve NAO_VERIFICADO e devolve.
  Future<ResultadoPreVoo> aprovar({
    required Video video,
    required String videoDaFamiliaId,
  }) async {
    final r = await _preVoo.verificar(controller, video.youtubeId);
    final agora = DateTime.now();

    await (banco.update(
      banco.videos,
    )..where((v) => v.id.equals(video.id))).write(
      VideosCompanion(
        aptidao: Value(r.aptidao),
        motivoInapto: Value(r.aptidao == Aptidao.ok ? null : r.motivo),
        duracaoSeg: r.duracao == null
            ? const Value.absent()
            : Value(r.duracao!.inSeconds),
        ultimaCheckEm: Value(agora),
        // O carimbo é o que faz a mudança viajar: na troca de catálogo e na
        // sincronização pelo Drive vence o `atualizadoEm` mais novo, e uma
        // mudança sem carimbo novo perde para a versão que já estava lá.
        atualizadoEm: Value(agora),
      ),
    );

    // Só um pré-voo bem-sucedido move a permissão para aprovado. Falha
    // inconclusiva (NAO_VERIFICADO) deixa o vídeo em pendente para tentar de
    // novo depois — não é reprovação (§16.1).
    if (r.aptidao == Aptidao.ok) {
      await (banco.update(
        banco.videosDaFamilia,
      )..where((f) => f.id.equals(videoDaFamiliaId))).write(
        VideosDaFamiliaCompanion(
          estado: const Value(EstadoDoVideo.aprovado),
          aprovadoEm: Value(agora),
          atualizadoEm: Value(agora),
        ),
      );
    }

    return r;
  }

  /// Bloquear não depende de pré-voo: é decisão do pai, não do YouTube.
  ///
  /// Carimba `atualizadoEm`: sem isso o bloqueio não vencia a mescla, e o
  /// vídeo continuava liberado no aparelho da criança depois da troca de
  /// catálogo ou da sincronização pelo Drive.
  Future<void> bloquear(String videoDaFamiliaId, {DateTime? agora}) async {
    await (banco.update(
      banco.videosDaFamilia,
    )..where((f) => f.id.equals(videoDaFamiliaId))).write(
      VideosDaFamiliaCompanion(
        estado: const Value(EstadoDoVideo.bloqueado),
        atualizadoEm: Value(agora ?? DateTime.now()),
      ),
    );
  }
}
