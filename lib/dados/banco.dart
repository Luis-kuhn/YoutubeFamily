import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:uuid/uuid.dart';

import 'enums.dart';
import 'tabelas.dart';

part 'banco.g.dart';

@DriftDatabase(
  tables: [
    Familias,
    Responsaveis,
    PerfisDeCrianca,
    Fontes,
    Videos,
    VideosDaFamilia,
    VideosDaFonte,
    Colecoes,
    ItensDaColecao,
    AcessosDoPerfil,
    RegrasDeTempo,
    EventosDeReproducao,
    RegistrosDeSync,
    ConfiguracaoLocal,
  ],
)
class Banco extends _$Banco {
  Banco([QueryExecutor? executor]) : super(executor ?? _conexaoPadrao());

  /// Um único arquivo SQLite no aparelho — a fonte de verdade do dia a dia.
  ///
  /// §3: o servidor é memória e sincronismo; o aparelho é quem manda no
  /// catálogo do dia a dia. `driftDatabase` escolhe sozinho o backend certo
  /// por plataforma (nativo em Android/iOS/Fire OS, IndexedDB no web).
  static QueryExecutor _conexaoPadrao() =>
      driftDatabase(name: 'safeyoutube');

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, de, para) async {
      if (de < 2) await m.createTable(configuracaoLocal);
    },
  );

  /// PIN gravado neste aparelho, se algum já foi definido.
  Future<ConfiguracaoLocalData?> configuracaoDoPin() =>
      (select(configuracaoLocal)..where((c) => c.id.equals(_idConfig)))
          .getSingleOrNull();

  Future<void> definirPin({
    required String hash,
    required String salt,
  }) async {
    await into(configuracaoLocal).insertOnConflictUpdate(
      ConfiguracaoLocalCompanion.insert(
        id: _idConfig,
        pinHash: hash,
        pinSalt: salt,
        criadoEm: DateTime.now(),
      ),
    );
  }

  static const _idConfig = 'pin-do-aparelho';

  /// **A regra de visibilidade — §8.**
  ///
  /// Fonte única de verdade sobre o que uma criança pode ver. Nenhuma tela
  /// monta consulta própria: home, coleções, continuar assistindo, fila do
  /// próximo e busca local carregam ESTE conjunto e filtram contra ele.
  ///
  /// Dois vazamentos reais aconteceram por telas que liam o banco direto —
  /// "continuar assistindo" mostrando vídeo já bloqueado, e a linha de
  /// coleção mostrando vídeo bloqueado depois de já estar na coleção.
  ///
  /// A regra escrita na especificação estava incompleta em três pontos, todos
  /// corrigidos aqui:
  ///
  ///  * não conferia `deletadoEm`, embora a §4 estabeleça exclusão marcada —
  ///    um vídeo ou coleção excluído continuaria passando, que é exatamente a
  ///    terceira variação do mesmo vazamento;
  ///  * não conferia se o perfil está ativo;
  ///  * não conferia se a coleção que libera o vídeo ainda existe.
  Future<Set<String>> idsVisiveis(String perfilId) async {
    final linhas = await customSelect(
      '''
      SELECT v.id AS id
      FROM videos v
      JOIN videos_da_familia fv ON fv.video_id = v.id
      JOIN perfis_de_crianca p  ON p.familia_id = fv.familia_id
      WHERE p.id = :perfil
        AND p.ativo = 1
        AND p.deletado_em IS NULL
        AND fv.estado = :aprovado
        AND fv.deletado_em IS NULL
        AND v.aptidao = :apto
        AND v.deletado_em IS NULL
        AND (
          NOT EXISTS (
            SELECT 1 FROM acessos_do_perfil ap
            WHERE ap.perfil_id = p.id AND ap.deletado_em IS NULL
          )
          OR EXISTS (
            SELECT 1
            FROM itens_da_colecao ic
            JOIN acessos_do_perfil ap2 ON ap2.colecao_id = ic.colecao_id
            JOIN colecoes c            ON c.id = ic.colecao_id
            WHERE ic.video_id = v.id
              AND ap2.perfil_id = p.id
              AND ic.deletado_em IS NULL
              AND ap2.deletado_em IS NULL
              AND c.deletado_em IS NULL
          )
        )
      ''',
      variables: [
        Variable<String>(perfilId),
        Variable<String>(EstadoDoVideo.aprovado.name),
        Variable<String>(Aptidao.ok.name),
      ],
      readsFrom: {
        videos,
        videosDaFamilia,
        perfisDeCrianca,
        acessosDoPerfil,
        itensDaColecao,
        colecoes,
      },
    ).get();

    return linhas.map((l) => l.read<String>('id')).toSet();
  }

  /// Os vídeos que o perfil pode ver, já como registros completos.
  Future<List<Video>> videosVisiveis(String perfilId) async {
    final permitidos = await idsVisiveis(perfilId);
    if (permitidos.isEmpty) return const [];
    return (select(videos)..where((v) => v.id.isIn(permitidos))).get();
  }

  /// Coleções liberadas para o perfil, cada uma já com os vídeos dela —
  /// modo criança, §11.2.
  ///
  /// Mesmo padrão da §8: carrega o conjunto visível UMA vez e filtra as
  /// coleções contra ele, em vez de cada coleção ler `ItemDaColecao` direto.
  /// É exatamente o vazamento 2 documentado na spec, evitado de novo aqui.
  /// Coleção sem nenhum vídeo visível não aparece — a tela não mostra
  /// pílula vazia.
  Future<List<ColecaoComVideos>> colecoesComVideos({
    required String perfilId,
    required String familiaId,
  }) async {
    final visiveis = await videosVisiveis(perfilId);
    if (visiveis.isEmpty) return const [];
    final porId = {for (final v in visiveis) v.id: v};

    final temRestricao =
        await (select(acessosDoPerfil)
              ..where((a) => a.perfilId.equals(perfilId) & a.deletadoEm.isNull()))
            .get()
        .then((l) => l.isNotEmpty);

    var query = select(colecoes)
      ..where(
        (c) => c.familiaId.equals(familiaId) & c.deletadoEm.isNull(),
      )
      ..orderBy([(c) => OrderingTerm.asc(c.ordem)]);

    if (temRestricao) {
      final liberadas = await (select(acessosDoPerfil)
            ..where((a) => a.perfilId.equals(perfilId) & a.deletadoEm.isNull()))
          .map((a) => a.colecaoId)
          .get();
      query = select(colecoes)
        ..where(
          (c) =>
              c.familiaId.equals(familiaId) &
              c.deletadoEm.isNull() &
              c.id.isIn(liberadas),
        )
        ..orderBy([(c) => OrderingTerm.asc(c.ordem)]);
    }

    final todasAsColecoes = await query.get();
    final resultado = <ColecaoComVideos>[];

    for (final colecao in todasAsColecoes) {
      final itens = await (select(itensDaColecao)
            ..where(
              (i) => i.colecaoId.equals(colecao.id) & i.deletadoEm.isNull(),
            )
            ..orderBy([(i) => OrderingTerm.asc(i.ordem)]))
          .get();

      final videosDaColecao = itens
          .map((i) => porId[i.videoId])
          .whereType<Video>()
          .toList();

      if (videosDaColecao.isNotEmpty) {
        resultado.add(ColecaoComVideos(colecao: colecao, videos: videosDaColecao));
      }
    }

    return resultado;
  }

  /// "Continuar assistindo" — modo criança, §11.2.
  ///
  /// Lê o histórico local (que nunca sincroniza, §3) e filtra contra o
  /// conjunto visível. É o vazamento 1 da §8: sem esse filtro, um vídeo
  /// bloqueado depois de assistido continuaria aparecendo aqui.
  Future<List<Video>> continuarAssistindo(String perfilId) async {
    final visiveis = await videosVisiveis(perfilId);
    if (visiveis.isEmpty) return const [];
    final porId = {for (final v in visiveis) v.id: v};

    final eventos =
        await (select(eventosDeReproducao)
              ..where(
                (e) =>
                    e.perfilId.equals(perfilId) & e.concluido.equals(false),
              )
              ..orderBy([(e) => OrderingTerm.desc(e.iniciadoEm)]))
            .get();

    final vistos = <String>{};
    final resultado = <Video>[];
    for (final evento in eventos) {
      if (!vistos.add(evento.videoId)) continue;
      final video = porId[evento.videoId];
      if (video != null) resultado.add(video);
      if (resultado.length >= 10) break;
    }
    return resultado;
  }

  /// Fila de pendentes — a tela inicial da área de pais (§13.2).
  ///
  /// Só o que ainda pode dar certo. Vídeo já reprovado tecnicamente não é
  /// decisão do pai — não adianta oferecer "Aprovar" para quem não tem embed.
  Future<List<ItemDaFila>> pendentes(String familiaId) async {
    final q = select(videos).join([
      innerJoin(videosDaFamilia, videosDaFamilia.videoId.equalsExp(videos.id)),
    ])
      ..where(
        videosDaFamilia.familiaId.equals(familiaId) &
            videosDaFamilia.estado.equalsValue(EstadoDoVideo.pendente) &
            videosDaFamilia.deletadoEm.isNull() &
            videos.deletadoEm.isNull() &
            videos.aptidao.isNotIn([
              Aptidao.semEmbed.name,
              Aptidao.indisponivel.name,
            ]),
      );
    final linhas = await q.get();
    return linhas
        .map(
          (l) => ItemDaFila(
            video: l.readTable(videos),
            permissao: l.readTable(videosDaFamilia),
          ),
        )
        .toList();
  }

  /// "Não foi possível adicionar", com o motivo — §13.4.
  ///
  /// Existe para que nada suma em silêncio. Um link que o pai colou e que
  /// não deu certo precisa aparecer em algum lugar dizendo por quê.
  Future<List<ItemDaFila>> naoFoiPossivel(String familiaId) async {
    final q = select(videos).join([
      innerJoin(videosDaFamilia, videosDaFamilia.videoId.equalsExp(videos.id)),
    ])
      ..where(
        videosDaFamilia.familiaId.equals(familiaId) &
            videosDaFamilia.deletadoEm.isNull() &
            videos.deletadoEm.isNull() &
            videos.aptidao.isIn([
              Aptidao.semEmbed.name,
              Aptidao.indisponivel.name,
            ]),
      );
    final linhas = await q.get();
    return linhas
        .map(
          (l) => ItemDaFila(
            video: l.readTable(videos),
            permissao: l.readTable(videosDaFamilia),
          ),
        )
        .toList();
  }

  /// O que já está liberado para as crianças — §13.3.
  ///
  /// Irmã de [pendentes] e [naoFoiPossivel]: sem ela o pai não tem onde ver
  /// o que acabou de adicionar, nem onde escolher a categoria do vídeo.
  ///
  /// Exige `aptidao=OK` além de `estado=APROVADO` porque é isso que a §8
  /// exige para a criança ver. Uma lista chamada "Aprovados" que mostrasse
  /// vídeo invisível seria mentira: o pai marcaria como resolvido algo que
  /// a criança não acha.
  Future<List<ItemDaFila>> aprovados(String familiaId) async {
    final q = select(videos).join([
      innerJoin(videosDaFamilia, videosDaFamilia.videoId.equalsExp(videos.id)),
    ])
      ..where(
        videosDaFamilia.familiaId.equals(familiaId) &
            videosDaFamilia.estado.equalsValue(EstadoDoVideo.aprovado) &
            videosDaFamilia.deletadoEm.isNull() &
            videos.deletadoEm.isNull() &
            videos.aptidao.equals(Aptidao.ok.name),
      );
    final linhas = await q.get();
    return linhas
        .map(
          (l) => ItemDaFila(
            video: l.readTable(videos),
            permissao: l.readTable(videosDaFamilia),
          ),
        )
        .toList();
  }

  /// Todas as categorias da família — visão do pai, sem filtro de perfil.
  ///
  /// Diferente de [colecoesComVideos], que é a visão da criança e esconde
  /// coleção sem vídeo visível. Aqui uma categoria recém-criada e ainda
  /// vazia precisa aparecer, senão o pai cria e acha que não funcionou.
  Future<List<Colecao>> colecoesDaFamilia(String familiaId) {
    return (select(colecoes)
          ..where((c) => c.familiaId.equals(familiaId) & c.deletadoEm.isNull())
          ..orderBy([(c) => OrderingTerm.asc(c.ordem)]))
        .get();
  }

  /// Cria uma categoria e devolve o id.
  ///
  /// O id é UUID gerado aqui, não auto-incremento: vários aparelhos criam
  /// categoria offline e só depois empurram para o servidor (§14) — com
  /// inteiro local os dois gerariam o mesmo id para categorias diferentes.
  Future<String> criarColecao({
    required String familiaId,
    required String nome,
    String? icone,
  }) async {
    final id = const Uuid().v4();
    final ordem = (await colecoesDaFamilia(familiaId)).length;
    await into(colecoes).insert(
      ColecoesCompanion.insert(
        id: id,
        familiaId: familiaId,
        nome: nome,
        icone: Value(icone),
        ordem: Value(ordem),
        atualizadoEm: Value(DateTime.now()),
      ),
    );
    return id;
  }

  Future<void> renomearColecao({
    required String colecaoId,
    required String nome,
    String? icone,
  }) {
    return (update(colecoes)..where((c) => c.id.equals(colecaoId))).write(
      ColecoesCompanion(
        nome: Value(nome),
        icone: Value(icone),
        atualizadoEm: Value(DateTime.now()),
      ),
    );
  }

  /// Remoção é lógica, não física — `deletadoEm`.
  ///
  /// Apagar a linha de verdade impediria o servidor de contar a outro
  /// aparelho que a categoria sumiu: sem registro, o outro aparelho
  /// devolveria a categoria na sincronização seguinte, achando que é nova.
  Future<void> removerColecao(String colecaoId) async {
    final agora = DateTime.now();
    await (update(colecoes)..where((c) => c.id.equals(colecaoId))).write(
      ColecoesCompanion(
        deletadoEm: Value(agora),
        atualizadoEm: Value(agora),
      ),
    );
    // Os itens vão junto, senão sobram apontando para uma categoria morta.
    await (update(itensDaColecao)
          ..where((i) => i.colecaoId.equals(colecaoId)))
        .write(
      ItensDaColecaoCompanion(
        deletadoEm: Value(agora),
        atualizadoEm: Value(agora),
      ),
    );
  }

  /// Põe um vídeo numa categoria.
  ///
  /// A chave primária é o par (coleção, vídeo), então repetir é idempotente.
  /// Um par que foi removido antes é RESSUSCITADO em vez de duplicado —
  /// mesmo cuidado que `Importador._garantirPermissao` já toma com as
  /// permissões: sem isto, tirar e repor um vídeo estouraria a chave.
  Future<void> porNaColecao({
    required String colecaoId,
    required String videoId,
  }) async {
    final agora = DateTime.now();
    await into(itensDaColecao).insertOnConflictUpdate(
      ItensDaColecaoCompanion.insert(
        colecaoId: colecaoId,
        videoId: videoId,
        deletadoEm: const Value(null),
        atualizadoEm: Value(agora),
      ),
    );
  }

  Future<void> tirarDaColecao({
    required String colecaoId,
    required String videoId,
  }) {
    final agora = DateTime.now();
    return (update(itensDaColecao)..where(
          (i) => i.colecaoId.equals(colecaoId) & i.videoId.equals(videoId),
        ))
        .write(
      ItensDaColecaoCompanion(
        deletadoEm: Value(agora),
        atualizadoEm: Value(agora),
      ),
    );
  }

  /// Em que categorias este vídeo está — para a tela do pai marcar quais.
  Future<Set<String>> colecoesDoVideo(String videoId) async {
    final itens = await (select(itensDaColecao)
          ..where((i) => i.videoId.equals(videoId) & i.deletadoEm.isNull()))
        .get();
    return itens.map((i) => i.colecaoId).toSet();
  }

  /// Um vídeo específico é visível para o perfil?
  ///
  /// Usado antes de abrir o player, para o caso da §11.5: a criança volta a
  /// um vídeo que foi bloqueado depois de ela tê-lo visto na tela.
  Future<bool> visivel(String perfilId, String videoId) async {
    final permitidos = await idsVisiveis(perfilId);
    return permitidos.contains(videoId);
  }
}

/// Um vídeo junto da sua permissão numa família — o par que a tela de
/// aprovação precisa: os dados para mostrar (Video) e o id para agir
/// (VideoDaFamilia.id, alvo do Aprovar/Bloquear).
class ItemDaFila {
  const ItemDaFila({required this.video, required this.permissao});
  final Video video;
  final VideoDaFamilia permissao;
}

/// Uma coleção já resolvida com os vídeos visíveis dela — modo criança.
class ColecaoComVideos {
  const ColecaoComVideos({required this.colecao, required this.videos});
  final Colecao colecao;
  final List<Video> videos;
}
