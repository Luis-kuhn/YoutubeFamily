import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../dados/banco.dart';
import '../dados/enums.dart';
import '../l10n/idioma.dart';
import 'cliente_youtube.dart';
import 'link.dart';

/// O que aconteceu com uma linha colada — §13.4.
///
/// Toda entrada produz um resultado, inclusive as que falharam. A tela de
/// catálogo tem uma seção "Não foi possível adicionar" justamente para que
/// nada suma em silêncio.
class ResultadoDeImportacao {
  const ResultadoDeImportacao({
    required this.entrada,
    required this.motivo,
    this.videoId,
    this.aptidao,
    this.importado = false,
    this.precisaPerguntar = false,
    this.ehFonte = false,
  });

  final String entrada;
  final String motivo;
  final String? videoId;
  final Aptidao? aptidao;

  /// Entrou no catálogo — ainda que como inapto, para aparecer com o motivo.
  final bool importado;

  /// Link de vídeo que trazia `&list=`: a tela precisa perguntar se é o
  /// vídeo avulso ou a playlist inteira (§6.5).
  final bool precisaPerguntar;

  /// É canal ou playlist: vira Fonte, não vídeo solto.
  final bool ehFonte;
}

/// Importa vídeos para o catálogo — §15, item 2.
class Importador {
  Importador({required this.banco, required this.cliente, Uuid? geradorDeId})
    : _uuid = geradorDeId ?? const Uuid();

  final Banco banco;
  final ClienteYoutube cliente;
  final Uuid _uuid;

  /// Importa uma entrada avulsa.
  ///
  /// [aceitarPlaylistDoLink] resolve a ambiguidade de `watch?v=X&list=Y`:
  /// nulo significa "ainda não perguntei".
  ///
  /// [autoAprovar] é o "canal de confiança" de [fonteId]: o vídeo dispensa
  /// o "sim" do pai, mas não o pré-voo — entra PENDENTE, marcado como
  /// `liberadoSozinho`, e quem o promove é o `Aprovador`. Sem fonte não há
  /// em quem confiar, e a flag é ignorada.
  Future<ResultadoDeImportacao> importar(
    String entrada, {
    required String familiaId,
    String? fonteId,
    bool autoAprovar = false,
    bool? aceitarPlaylistDoLink,
  }) async {
    final link = LeitorDeLink.ler(entrada);

    switch (link) {
      case LinkRecusado(:final motivo):
        return ResultadoDeImportacao(entrada: entrada, motivo: motivo);

      case LinkDePlaylist() || LinkDeCanal() || LinkDeCanalPorNome():
        return ResultadoDeImportacao(
          entrada: entrada,
          motivo: Idioma.textos.ingestaoEhFonte,
          ehFonte: true,
        );

      case LinkDeVideo(:final videoId, :final ambiguo, :final aoVivo):
        if (ambiguo && aceitarPlaylistDoLink == null) {
          return ResultadoDeImportacao(
            entrada: entrada,
            motivo: Idioma.textos.ingestaoVideoEPlaylist,
            videoId: videoId,
            precisaPerguntar: true,
          );
        }
        return _importarVideo(
          entrada: entrada,
          videoId: videoId,
          familiaId: familiaId,
          fonteId: fonteId,
          autoAprovar: autoAprovar,
          aoVivo: aoVivo,
        );
    }
  }

  /// Colagem em massa — §6.2.
  ///
  /// Existe porque o RSS tem teto de 15 itens e não pagina: acervo antigo de
  /// canal não tem outro caminho. Vem como Stream para a tela mostrar o
  /// progresso; o espaçamento entre requisições é do [ClienteYoutube].
  Stream<ResultadoDeImportacao> importarColagem(
    String texto, {
    required String familiaId,
    String? fonteId,
    bool autoAprovar = false,
  }) async* {
    final linhas = texto
        // Ponto-e-vírgula além da quebra de linha: colar de um bloco de
        // notas dá uma URL por linha, mas colar de um campo de uma linha
        // só (ou do teclado da TV) dá tudo grudado — o `;` é o separador
        // que sobra. Nenhum dos dois aparece dentro de uma URL do
        // YouTube, então nenhum link legítimo é partido ao meio.
        .split(RegExp(r'[\r\n;]+'))
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toSet(); // colar duas vezes a mesma URL não gasta duas requisições

    for (final linha in linhas) {
      yield await importar(
        linha,
        familiaId: familiaId,
        fonteId: fonteId,
        autoAprovar: autoAprovar,
        // Numa colagem em massa não há como perguntar linha a linha; o
        // vídeo é o que o pai quis, e a lista é ruído da barra de endereço.
        aceitarPlaylistDoLink: false,
      );
    }
  }

  Future<ResultadoDeImportacao> _importarVideo({
    required String entrada,
    required String videoId,
    required String familiaId,
    required String? fonteId,
    required bool autoAprovar,
    required bool aoVivo,
  }) async {
    final oembed = await cliente.oembed(videoId);
    final agora = DateTime.now();

    final existente = await (banco.select(
      banco.videos,
    )..where((v) => v.youtubeId.equals(videoId))).getSingleOrNull();

    final aptidao = aptidaoResultante(existente?.aptidao, oembed.aptidao);

    final idInterno = existente?.id ?? _uuid.v4();
    final dados = oembed.dados;

    if (existente == null) {
      // Falha do oEmbed também vira linha no catálogo. Sem isso o vídeo
      // simplesmente sumiria, e a tela "Não foi possível adicionar" (§13.4)
      // não teria o que mostrar — o pai ficaria sem saber por que o link
      // que ele colou não apareceu em lugar nenhum.
      await banco
          .into(banco.videos)
          .insert(
            VideosCompanion.insert(
              id: idInterno,
              youtubeId: videoId,
              titulo:
                  dados?.titulo ??
                  Idioma.textos.ingestaoTituloProvisorio(videoId),
              thumbUrl: dados?.thumbUrl ?? ClienteYoutube.thumb(videoId),
              canalTitulo: Value(dados?.canalTitulo),
              aptidao: Value(aptidao),
              motivoInapto: Value(aptidao == Aptidao.ok ? null : oembed.motivo),
              ultimaCheckEm: Value(agora),
            ),
          );
    } else {
      await (banco.update(
        banco.videos,
      )..where((v) => v.id.equals(idInterno))).write(
        VideosCompanion(
          titulo: dados == null ? const Value.absent() : Value(dados.titulo),
          thumbUrl: dados == null
              ? const Value.absent()
              : Value(dados.thumbUrl),
          aptidao: Value(aptidao),
          motivoInapto: Value(aptidao == Aptidao.ok ? null : oembed.motivo),
          ultimaCheckEm: Value(agora),
        ),
      );
    }

    await _garantirPermissao(
      familiaId: familiaId,
      videoId: idInterno,
      fonteId: fonteId,
      autoAprovar: autoAprovar,
      agora: agora,
    );

    return ResultadoDeImportacao(
      entrada: entrada,
      videoId: idInterno,
      aptidao: aptidao,
      importado: aptidao != Aptidao.semEmbed && aptidao != Aptidao.indisponivel,
      motivo: aoVivo ? Idioma.textos.ingestaoAoVivo : oembed.motivo,
    );
  }

  Future<void> _garantirPermissao({
    required String familiaId,
    required String videoId,
    required String? fonteId,
    required bool autoAprovar,
    required DateTime agora,
  }) async {
    final ja =
        await (banco.select(banco.videosDaFamilia)..where(
              (f) => f.familiaId.equals(familiaId) & f.videoId.equals(videoId),
            ))
            .getSingleOrNull();

    // Recolar um link não pode desfazer decisão já tomada: sem isto, colar
    // de novo um vídeo aprovado o devolveria para a fila de pendentes, e
    // colar um bloqueado o desbloquearia.
    //
    // Pendente não é decisão, e de onde ele veio decide quem o libera (ver
    // `Banco.paraRevisar`). Upload de canal esperando revisão que o pai
    // cola à mão foi escolhido por ele: perde a origem e segue para o
    // pré-voo. Sem isto, a tela diria "1 link adicionado" e o vídeo ficaria
    // parado na revisão, esperando um segundo "sim" do mesmo pai.
    if (ja != null && ja.deletadoEm == null) {
      if (ja.estado == EstadoDoVideo.pendente &&
          ja.origemFonteId != null &&
          fonteId == null) {
        await (banco.update(
          banco.videosDaFamilia,
        )..where((f) => f.id.equals(ja.id))).write(
          VideosDaFamiliaCompanion(
            origemFonteId: const Value(null),
            atualizadoEm: Value(agora),
          ),
        );
      }
      return;
    }

    if (ja != null) {
      await (banco.update(
        banco.videosDaFamilia,
      )..where((f) => f.id.equals(ja.id))).write(
        VideosDaFamiliaCompanion(
          deletadoEm: const Value(null),
          // Um pendente que volta herda a origem de quem o trouxe AGORA. O
          // canal de antes pode já ter sido deixado de seguir — e foi isso
          // que o apagou.
          origemFonteId: ja.estado == EstadoDoVideo.pendente
              ? Value(fonteId)
              : const Value.absent(),
          liberadoSozinho: ja.estado == EstadoDoVideo.pendente
              ? Value(autoAprovar && fonteId != null)
              : const Value.absent(),
        ),
      );
      return;
    }

    await banco
        .into(banco.videosDaFamilia)
        .insert(
          VideosDaFamiliaCompanion.insert(
            id: _uuid.v4(),
            familiaId: familiaId,
            videoId: videoId,
            // Nunca APROVADO direto, nem com confiança: aprovado com
            // aptidão não verificada fica invisível para a criança e fora
            // de todas as filas do pai (ver o teste "A ARMADILHA").
            estado: EstadoDoVideo.pendente,
            origemFonteId: Value(fonteId),
            liberadoSozinho: Value(autoAprovar && fonteId != null),
            criadoEm: agora,
          ),
        );
  }

  /// Como a aptidão evolui quando um vídeo é reconsultado.
  ///
  /// O oEmbed nunca devolve [Aptidao.ok] — o melhor que ele produz é
  /// [Aptidao.naoVerificado]. Sobrescrever cegamente apagaria o resultado do
  /// pré-voo e devolveria à fila um vídeo já verificado, toda vez que alguém
  /// recolasse o link.
  ///
  /// Falha definitiva, ao contrário, sempre vence: um vídeo que virou privado
  /// depois de aprovado precisa cair.
  static Aptidao aptidaoResultante(Aptidao? atual, Aptidao nova) {
    if (nova == Aptidao.semEmbed || nova == Aptidao.indisponivel) return nova;
    if (atual == Aptidao.ok && nova == Aptidao.naoVerificado) return Aptidao.ok;
    return atual == null ? nova : (nova == Aptidao.ok ? nova : atual);
  }
}
