import 'dart:async';

import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../dados/enums.dart';

/// Resultado de um pré-voo — §7.3, tempo 1.
class ResultadoPreVoo {
  const ResultadoPreVoo({
    required this.aptidao,
    required this.motivo,
    this.erro,
    this.duracao,
    this.decorrido,
    this.esgotouTempo = false,
  });

  final Aptidao aptidao;
  final String motivo;
  final YoutubeError? erro;

  /// Duração lida do player já no cue.
  ///
  /// A §6.6 supõe que a duração só pode ser capturada na primeira reprodução,
  /// no aparelho da criança. Mas o pré-voo carrega o vídeo no aparelho do PAI,
  /// e `getDuration()` já responde com o vídeo apenas em cue — então a duração
  /// chega junto com a aprovação, num aparelho que pode escrever no catálogo.
  final Duration? duracao;

  final Duration? decorrido;

  /// `true` quando o veredito veio do teto de espera, não do player.
  final bool esgotouTempo;

  /// Só `OK` libera. Qualquer outra coisa segura o vídeo no lado do adulto.
  bool get liberado => aptidao == Aptidao.ok;
}

/// Pré-voo na aprovação — §7.3, tempo 1.
///
/// Carrega o vídeo sem reproduzir e espera o veredito. A falha acontece no
/// adulto, nunca na criança.
class PreVoo {
  PreVoo({
    this.limite = const Duration(seconds: 8),
    this.limiteFrio = const Duration(seconds: 45),
  });

  /// Teto de espera.
  ///
  /// A especificação não previa timeout, e é justamente o caso mais
  /// importante que fica preso sem ele: vídeo com restrição de idade não
  /// dispara 101/150 — ele simplesmente não carrega, pedindo login para
  /// confirmar a idade. Sem teto, o botão "Aprovar" gira para sempre.
  final Duration limite;

  /// Teto da primeira verificação de cada controller.
  ///
  /// Medido no spike: a primeira chamada levou 30 s e as seguintes ~350 ms.
  /// O custo é a ponte JS do webview subindo, e é pago uma vez por sessão.
  /// Com teto único de 8 s o primeiro vídeo da fila seria reprovado por
  /// impaciência — o erro da §16.1 outra vez, só que com outra roupa.
  final Duration limiteFrio;

  bool _aquecido = false;

  Future<ResultadoPreVoo> verificar(
    YoutubePlayerController controller,
    String videoId,
  ) async {
    final relogio = Stopwatch()..start();
    final resultado = Completer<ResultadoPreVoo>();
    late final StreamSubscription<YoutubePlayerValue> assinatura;

    assinatura = controller.stream.listen((valor) async {
      if (resultado.isCompleted) return;

      if (valor.hasError) {
        resultado.complete(
          traduzirErro(valor.error, decorrido: relogio.elapsed),
        );
        return;
      }

      if (valor.playerState == PlayerState.cued) {
        // O controller é reaproveitado entre verificações, então um `cued`
        // remanescente do vídeo anterior chegaria como falso positivo.
        // Conferir o id carregado descarta esse evento velho.
        final dados = await controller.videoData;
        if (dados.videoId != videoId || resultado.isCompleted) return;

        final segundos = await controller.duration;
        resultado.complete(
          ResultadoPreVoo(
            aptidao: Aptidao.ok,
            motivo: 'Carregou em cue e aceita incorporação.',
            duracao: segundos > 0
                ? Duration(milliseconds: (segundos * 1000).round())
                : null,
            decorrido: relogio.elapsed,
          ),
        );
      }
    });

    final teto = _aquecido ? limite : limiteFrio;

    try {
      // O `cueVideoById` precisa estar DENTRO do timeout: ele fica preso até
      // a ponte JS do webview existir, e um teto que cobre só a espera pelo
      // veredito não protege contra isso.
      final trabalho = Future(() async {
        await controller.cueVideoById(videoId: videoId);
        return resultado.future;
      });

      final r = await trabalho.timeout(
        teto,
        onTimeout: () => ResultadoPreVoo(
          aptidao: Aptidao.naoVerificado,
          motivo:
              'Não confirmou em ${teto.inSeconds}s. Costuma ser restrição de '
              'idade, que não dispara erro — o player apenas fica parado.',
          decorrido: relogio.elapsed,
          esgotouTempo: true,
        ),
      );

      if (!r.esgotouTempo) _aquecido = true;
      return r;
    } finally {
      await assinatura.cancel();
    }
  }

  /// Tradução dos códigos da IFrame API — §7.3, tempo 2.
  ///
  /// Pública e estática porque os dois tempos usam a mesma tabela: o pré-voo
  /// no aparelho do pai e o `onError` durante a reprodução.
  ///
  /// A tabela da especificação lista 2, 5, 100, 101 e 150. O enum do pacote
  /// traz ainda 105 e 152, que faltam no documento.
  static ResultadoPreVoo traduzirErro(
    YoutubeError erro, {
    Duration? decorrido,
  }) {
    final (Aptidao aptidao, String motivo) = switch (erro) {
      YoutubeError.invalidParam => (
        Aptidao.indisponivel,
        'Parâmetro inválido (2): o id não tem 11 caracteres válidos.',
      ),
      YoutubeError.html5Error => (
        // Erro transitório do player. Reprovar aqui repetiria o erro da §16.1
        // com outra roupa: falha inconclusiva virando bloqueio permanente.
        Aptidao.naoVerificado,
        'Erro do player HTML5 (5). Inconclusivo — vale um retry.',
      ),
      YoutubeError.videoNotFound => (
        Aptidao.indisponivel,
        'Vídeo inexistente ou privado (100).',
      ),
      YoutubeError.cannotFindVideo => (
        Aptidao.indisponivel,
        'Vídeo não encontrado (105).',
      ),
      YoutubeError.notEmbeddable => (
        Aptidao.semEmbed,
        'O dono desativou a incorporação (101).',
      ),
      YoutubeError.sameAsNotEmbeddable => (
        // Cuidado: 150 é sobrecarregado. Medido no spike, um id de 11
        // caracteres inexistente ("AAAAAAAAAAA") também devolve 150, e para
        // esse mesmo id o oEmbed devolveu 404. Quando os dois sinais
        // discordam, o oEmbed é o mais específico — cruzar os dois é o que
        // dá ao pai um motivo verdadeiro em vez de um plausível.
        Aptidao.semEmbed,
        'Incorporação recusada (150). Pode ser bloqueio do dono ou id '
            'inexistente — confira o resultado do oEmbed.',
      ),
      YoutubeError.sameAsNotEmbeddable2 => (
        Aptidao.semEmbed,
        'O dono desativou a incorporação (152).',
      ),
      YoutubeError.unknown || YoutubeError.none => (
        Aptidao.naoVerificado,
        'Código de erro não reconhecido. Inconclusivo.',
      ),
    };

    return ResultadoPreVoo(
      aptidao: aptidao,
      motivo: motivo,
      erro: erro,
      decorrido: decorrido,
    );
  }
}
