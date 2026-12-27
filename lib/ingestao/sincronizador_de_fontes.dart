import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../dados/banco.dart';
import '../dados/enums.dart';
import '../l10n/idioma.dart';
import 'cliente_youtube.dart';
import 'feed_rss.dart';
import 'importador.dart';
import 'link.dart';

/// O que aconteceu ao sincronizar uma fonte — §13.3 e tabela `SyncLog`.
class ResultadoDeSync {
  const ResultadoDeSync({
    required this.fonteId,
    required this.novos,
    required this.recusados,
    this.erro,
    this.usouCache = false,
  });

  final String fonteId;
  final int novos;
  final int recusados;
  final String? erro;

  /// O servidor devolveu 304 — nada novo desde a última vez.
  ///
  /// Não existe aqui: medido contra o RSS real, o YouTube não manda ETag
  /// nenhum, só `Cache-Control: max-age=900`. A §6.2 supunha
  /// `If-None-Match`/304 como parte do protocolo — o campo `rssEtag` fica na
  /// tabela para o dia em que isso mudar, mas hoje nunca é preenchido, e todo
  /// sync de fato baixa o feed inteiro.
  final bool usouCache;

  bool get ok => erro == null;
}

/// Cadastra e sincroniza canais e playlists — §15, item 3.
///
/// Quem chama isto é o app de PAI, ao abrir (§14): o servidor continua
/// burro, só guarda o que o pai já decidiu trazer.
class SincronizadorDeFontes {
  SincronizadorDeFontes({
    required this.banco,
    required this.cliente,
    required this.importador,
    Uuid? geradorDeId,
  }) : _uuid = geradorDeId ?? const Uuid();

  final Banco banco;
  final ClienteYoutube cliente;
  final Importador importador;
  final Uuid _uuid;

  /// Cadastra uma fonte a partir de um link já lido pelo [LeitorDeLink].
  ///
  /// [autoAprovar] é a `Source.autoAprovar` da §4 — o "canal de
  /// confiança": uploads novos vão direto para o pré-voo em vez de esperar
  /// o pai em "Novos dos canais" (ver `Importador.importar`). O primeiro
  /// sync roda em seguida.
  Future<(Fonte, ResultadoDeSync)?> cadastrar({
    required Link link,
    required String familiaId,
    required String urlOriginal,
    bool autoAprovar = false,
  }) async {
    final String youtubeId;
    final TipoDeFonte tipo;

    switch (link) {
      case LinkDeCanal(:final canalId):
        youtubeId = canalId;
        tipo = TipoDeFonte.canal;

      case LinkDeCanalPorNome(:final nome):
        final resolvido = await cliente.resolverCanal(nome);
        if (resolvido == null) return null;
        youtubeId = resolvido;
        tipo = TipoDeFonte.canal;

      case LinkDePlaylist(:final playlistId):
        youtubeId = playlistId;
        tipo = TipoDeFonte.playlist;

      case LinkDeVideo() || LinkRecusado():
        return null;
    }

    // Colar de novo o link de um canal já seguido só o sincroniza. Sem
    // isto viravam duas fontes do mesmo canal, cada vídeo novo chegava duas
    // vezes ao feed e "Parar de seguir" numa deixava a outra trazendo tudo.
    final jaSeguida =
        await (banco.select(banco.fontes)..where(
              (f) =>
                  f.familiaId.equals(familiaId) &
                  f.youtubeId.equals(youtubeId) &
                  f.ativo.equals(true) &
                  f.deletadoEm.isNull(),
            ))
            .getSingleOrNull();
    if (jaSeguida != null) {
      final resultado = await sincronizar(jaSeguida);
      final atualizada = await (banco.select(
        banco.fontes,
      )..where((f) => f.id.equals(jaSeguida.id))).getSingle();
      return (atualizada, resultado);
    }

    final agora = DateTime.now();
    final id = _uuid.v4();
    await banco
        .into(banco.fontes)
        .insert(
          FontesCompanion.insert(
            id: id,
            familiaId: familiaId,
            tipo: tipo,
            youtubeId: youtubeId,
            urlOriginal: urlOriginal,
            autoAprovar: Value(autoAprovar),
            criadoEm: agora,
          ),
        );

    final fonte = await (banco.select(
      banco.fontes,
    )..where((f) => f.id.equals(id))).getSingle();

    final resultado = await sincronizar(fonte);

    // O sync pode ter preenchido `titulo` e `ultimoSyncEm` — devolver a
    // `fonte` capturada antes disso mostraria a fonte sempre sem título
    // logo depois de cadastrada, até a tela recarregar por outro motivo.
    final fonteAtualizada = await (banco.select(
      banco.fontes,
    )..where((f) => f.id.equals(id))).getSingle();

    return (fonteAtualizada, resultado);
  }

  /// Sincroniza uma fonte já cadastrada — botão "Sincronizar tudo agora"
  /// (§13.3), e também o que o app de pai chama sozinho ao abrir (§14).
  Future<ResultadoDeSync> sincronizar(Fonte fonte) async {
    final inicio = DateTime.now();
    final registroId = _uuid.v4();
    await banco
        .into(banco.registrosDeSync)
        .insert(
          RegistrosDeSyncCompanion.insert(
            id: registroId,
            fonteId: fonte.id,
            iniciadoEm: inicio,
          ),
        );

    final resposta = await _buscarFeed(fonte);

    if (resposta == null) {
      final r = ResultadoDeSync(
        fonteId: fonte.id,
        novos: 0,
        recusados: 0,
        erro: Idioma.textos.ingestaoSemConexao,
      );
      await _fecharRegistro(registroId, r, inicio);
      return r;
    }

    final feed = resposta;
    if (!feed.ok && feed.itens.isEmpty) {
      final r = ResultadoDeSync(
        fonteId: fonte.id,
        novos: 0,
        recusados: 0,
        erro: feed.erro,
      );
      await _fecharRegistro(registroId, r, inicio);
      return r;
    }

    var novos = 0;
    var recusados = 0;

    for (final item in feed.itens) {
      // Shorts não entram: nem para revisão, nem com `autoAprovar`. Na
      // lista `UULF…` eles já não vêm; isto cobre a playlist (que pode
      // misturar) e o canal quando a lista só de vídeos não existe.
      if (item.ehShort) continue;
      final resultado = await importador.importar(
        item.videoId,
        familiaId: fonte.familiaId,
        fonteId: fonte.id,
        autoAprovar: fonte.autoAprovar,
      );
      if (resultado.importado) {
        novos++;
        await _registrarPosicao(fonte.id, resultado.videoId!, item.posicao);
      } else {
        recusados++;
      }
    }

    await (banco.update(
      banco.fontes,
    )..where((f) => f.id.equals(fonte.id))).write(
      FontesCompanion(
        ultimoSyncEm: Value(inicio),
        titulo: fonte.titulo == null && _tituloDaFonte(fonte, feed) != null
            ? Value(_tituloDaFonte(fonte, feed))
            : const Value.absent(),
      ),
    );

    // Feed batendo no teto de 15 é sinal de acervo maior existindo lá fora —
    // a tela precisa avisar o pai que a colagem em massa é o caminho para o
    // resto (§13.3).
    final r = ResultadoDeSync(
      fonteId: fonte.id,
      novos: novos,
      recusados: recusados,
    );
    await _fecharRegistro(registroId, r, inicio);
    return r;
  }

  /// O feed já lido da fonte, ou `null` em falha de rede.
  ///
  /// Para canal, pede primeiro a lista de uploads SEM Shorts: o id do canal
  /// com `UC` trocado por `UULF`. Medido em 2026-11-21 contra três canais:
  /// ela devolve 15 vídeos longos e nenhum Short, enquanto o feed do canal
  /// gastava até 9 das suas 15 vagas com Shorts — filtrar só o feed do
  /// canal deixaria o pai com 6 vídeos. Se a lista não existir (o YouTube
  /// responde 404 em HTML, que o leitor não aceita como feed), volta ao
  /// feed do canal, e o filtro de [ItemDoFeed.ehShort] faz o resto.
  Future<ResultadoDoFeed?> _buscarFeed(Fonte fonte) async {
    if (fonte.tipo == TipoDeFonte.canal) {
      if (fonte.youtubeId.startsWith('UC')) {
        final soVideos = await cliente.buscarFeed(
          'playlist_id',
          'UULF${fonte.youtubeId.substring(2)}',
        );
        if (soVideos != null) {
          final feed = LeitorDeFeed.ler(soVideos);
          if (feed.itens.isNotEmpty) return feed;
        }
      }
      final corpo = await cliente.buscarFeed('channel_id', fonte.youtubeId);
      return corpo == null ? null : LeitorDeFeed.ler(corpo);
    }
    final corpo = await cliente.buscarFeed('playlist_id', fonte.youtubeId);
    return corpo == null ? null : LeitorDeFeed.ler(corpo);
  }

  /// O nome a mostrar para a fonte.
  ///
  /// A lista `UULF…` se chama "Videos", não pelo nome do canal; o autor de
  /// cada entrada é que é o canal.
  String? _tituloDaFonte(Fonte fonte, ResultadoDoFeed feed) {
    if (fonte.tipo == TipoDeFonte.canal) {
      final autor = feed.itens.firstOrNull?.canalTitulo;
      if (autor != null && autor.isNotEmpty) return autor;
    }
    return feed.titulo;
  }

  Future<void> _registrarPosicao(
    String fonteId,
    String videoId,
    int posicao,
  ) async {
    final existente =
        await (banco.select(banco.videosDaFonte)..where(
              (v) => v.fonteId.equals(fonteId) & v.videoId.equals(videoId),
            ))
            .getSingleOrNull();
    if (existente != null) return;
    await banco
        .into(banco.videosDaFonte)
        .insert(
          VideosDaFonteCompanion.insert(
            fonteId: fonteId,
            videoId: videoId,
            posicao: posicao,
          ),
        );
  }

  Future<void> _fecharRegistro(
    String registroId,
    ResultadoDeSync r,
    DateTime inicio,
  ) async {
    await (banco.update(
      banco.registrosDeSync,
    )..where((t) => t.id.equals(registroId))).write(
      RegistrosDeSyncCompanion(
        terminadoEm: Value(DateTime.now()),
        novos: Value(r.novos),
        recusados: Value(r.recusados),
        erro: Value(r.erro),
      ),
    );
  }
}
