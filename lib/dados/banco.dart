import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:uuid/uuid.dart';

import '../auth/pin.dart';
import '../tempo/politica_de_tempo.dart';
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
    ExtrasDeTempo,
    RegistrosDeSync,
    ConfiguracaoLocal,
    TentativasDoPin,
    AjustesDoAparelho,
  ],
)
class Banco extends _$Banco {
  Banco([QueryExecutor? executor]) : super(executor ?? _conexaoPadrao());

  /// Um único arquivo SQLite no aparelho — a fonte de verdade do dia a dia.
  ///
  /// §3: o servidor é memória e sincronismo; o aparelho é quem manda no
  /// catálogo do dia a dia. `driftDatabase` escolhe sozinho o backend certo
  /// por plataforma (nativo em Android/iOS/Fire OS, IndexedDB no web).
  static QueryExecutor _conexaoPadrao() => driftDatabase(name: 'safeyoutube');

  @override
  int get schemaVersion => 6;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, de, para) async {
      if (de < 2) await m.createTable(configuracaoLocal);
      if (de < 3) {
        await m.createTable(extrasDeTempo);
        await m.createIndex(idxEventosPerfilInicio);
      }
      if (de < 4) await m.createTable(tentativasDoPin);
      if (de < 5) {
        await m.addColumn(regrasDeTempo, regrasDeTempo.videosPorSessao);
      }
      if (de < 6) await m.createTable(ajustesDoAparelho);
    },
  );

  static const _idAjustes = 'aparelho';

  /// Se as barras do Android ficam escondidas. Sem linha gravada, vale o
  /// padrão da coluna — escondidas.
  Future<bool> esconderBarrasDoSistema() async {
    final linha = await (select(
      ajustesDoAparelho,
    )..where((a) => a.id.equals(_idAjustes))).getSingleOrNull();
    return linha?.esconderBarras ?? true;
  }

  Future<void> definirEsconderBarrasDoSistema(bool esconder) {
    return into(ajustesDoAparelho).insertOnConflictUpdate(
      AjustesDoAparelhoCompanion.insert(
        id: _idAjustes,
        esconderBarras: Value(esconder),
      ),
    );
  }

  /// PIN gravado neste aparelho, se algum já foi definido.
  Future<ConfiguracaoLocalData?> configuracaoDoPin() => (select(
    configuracaoLocal,
  )..where((c) => c.id.equals(_idConfig))).getSingleOrNull();

  /// Grava o PIN e zera os erros acumulados contra o PIN anterior.
  ///
  /// Quem chega aqui pelo "Esqueci o PIN" acabou de errar o PIN antigo
  /// várias vezes — sem zerar, o PIN novo já nasceria bloqueado.
  Future<void> definirPin({required String hash, required String salt}) {
    return transaction(() async {
      await into(configuracaoLocal).insertOnConflictUpdate(
        ConfiguracaoLocalCompanion.insert(
          id: _idConfig,
          pinHash: hash,
          pinSalt: salt,
          criadoEm: DateTime.now(),
        ),
      );
      await registrarAcertoNaPorta(PortaDoPin.pin);
    });
  }

  /// Quanto falta para a [porta] aceitar outra tentativa. `null` = já pode.
  Future<Duration?> esperaDaPorta(PortaDoPin porta, {DateTime? agora}) async {
    final linha = await (select(
      tentativasDoPin,
    )..where((t) => t.porta.equalsValue(porta))).getSingleOrNull();
    final ate = linha?.bloqueadoAte;
    if (ate == null) return null;
    final falta = ate.difference(agora ?? DateTime.now());
    return falta > Duration.zero ? falta : null;
  }

  Future<void> registrarErroNaPorta(PortaDoPin porta, {DateTime? agora}) {
    return transaction(() async {
      final linha = await (select(
        tentativasDoPin,
      )..where((t) => t.porta.equalsValue(porta))).getSingleOrNull();
      final erros = (linha?.erros ?? 0) + 1;
      final bloqueio = LimiteDeTentativas.bloqueioDepoisDe(erros);
      await into(tentativasDoPin).insertOnConflictUpdate(
        TentativasDoPinCompanion.insert(
          porta: porta,
          erros: Value(erros),
          bloqueadoAte: Value(
            bloqueio == null ? null : (agora ?? DateTime.now()).add(bloqueio),
          ),
        ),
      );
    });
  }

  Future<void> registrarAcertoNaPorta(PortaDoPin porta) async {
    await (delete(
      tentativasDoPin,
    )..where((t) => t.porta.equalsValue(porta))).go();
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
    List<Video>? visiveis,
  }) async {
    // `visiveis` deixa a home passar o conjunto que ela já leu — a regra da
    // §8 é a mesma, só não roda três vezes por abertura da tela.
    final conjunto = visiveis ?? await videosVisiveis(perfilId);
    if (conjunto.isEmpty) return const [];
    final porId = {for (final v in conjunto) v.id: v};

    final temRestricao =
        await (select(acessosDoPerfil)..where(
              (a) => a.perfilId.equals(perfilId) & a.deletadoEm.isNull(),
            ))
            .get()
            .then((l) => l.isNotEmpty);

    var query = select(colecoes)
      ..where((c) => c.familiaId.equals(familiaId) & c.deletadoEm.isNull())
      ..orderBy([(c) => OrderingTerm.asc(c.ordem)]);

    if (temRestricao) {
      final liberadas =
          await (select(acessosDoPerfil)..where(
                (a) => a.perfilId.equals(perfilId) & a.deletadoEm.isNull(),
              ))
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
    if (todasAsColecoes.isEmpty) return const [];

    // Uma consulta para os itens de todas as coleções, não uma por coleção:
    // no Fire Stick cada ida ao SQLite custa, e a home faz isto sempre que
    // a criança volta de um vídeo.
    final itensDeTodas =
        await (select(itensDaColecao)
              ..where(
                (i) =>
                    i.colecaoId.isIn(todasAsColecoes.map((c) => c.id)) &
                    i.deletadoEm.isNull(),
              )
              ..orderBy([(i) => OrderingTerm.asc(i.ordem)]))
            .get();
    final itensPorColecao = <String, List<ItemDaColecao>>{};
    for (final item in itensDeTodas) {
      (itensPorColecao[item.colecaoId] ??= []).add(item);
    }

    final resultado = <ColecaoComVideos>[];
    for (final colecao in todasAsColecoes) {
      final itens = itensPorColecao[colecao.id] ?? const <ItemDaColecao>[];

      final videosDaColecao = itens
          .map((i) => porId[i.videoId])
          .whereType<Video>()
          .toList();

      if (videosDaColecao.isNotEmpty) {
        resultado.add(
          ColecaoComVideos(colecao: colecao, videos: videosDaColecao),
        );
      }
    }

    return resultado;
  }

  /// "Continuar assistindo" — modo criança, §11.2.
  ///
  /// Lê o histórico local (que nunca sincroniza, §3) e filtra contra o
  /// conjunto visível. É o vazamento 1 da §8: sem esse filtro, um vídeo
  /// bloqueado depois de assistido continuaria aparecendo aqui.
  Future<List<Video>> continuarAssistindo(
    String perfilId, {
    List<Video>? visiveis,
  }) async {
    final conjunto = visiveis ?? await videosVisiveis(perfilId);
    if (conjunto.isEmpty) return const [];
    final porId = {for (final v in conjunto) v.id: v};

    // Lê os concluídos também, e decide pelo evento MAIS RECENTE de cada
    // vídeo. Filtrar só os não concluídos no SQL fazia um evento velho
    // interrompido valer para sempre: a criança parava um vídeo na terça,
    // assistia até o fim na quarta, e ele continuava aqui.
    //
    // O teto de linhas existe porque agora a leitura inclui o histórico
    // inteiro, que nunca é podado. Os 200 eventos mais recentes são semanas
    // de uso, muito além das 10 vagas da prateleira; o índice
    // `(perfilId, iniciadoEm)` serve esta ordem.
    final eventos =
        await (select(eventosDeReproducao)
              ..where((e) => e.perfilId.equals(perfilId))
              ..orderBy([(e) => OrderingTerm.desc(e.iniciadoEm)])
              ..limit(200))
            .get();

    final vistos = <String>{};
    final resultado = <Video>[];
    for (final evento in eventos) {
      if (!vistos.add(evento.videoId)) continue;
      if (evento.concluido) continue;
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
    final q =
        select(videos).join([
          innerJoin(
            videosDaFamilia,
            videosDaFamilia.videoId.equalsExp(videos.id),
          ),
        ])..where(
          videosDaFamilia.familiaId.equals(familiaId) &
              videosDaFamilia.estado.equalsValue(EstadoDoVideo.pendente) &
              // O que veio de canal ou playlist espera o pai em
              // [paraRevisar]: se entrasse aqui, a área de pais rodaria o
              // pré-voo nele sozinha e o liberaria sem ninguém olhar.
              videosDaFamilia.origemFonteId.isNull() &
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
    final q =
        select(videos).join([
          innerJoin(
            videosDaFamilia,
            videosDaFamilia.videoId.equalsExp(videos.id),
          ),
        ])..where(
          videosDaFamilia.familiaId.equals(familiaId) &
              videosDaFamilia.deletadoEm.isNull() &
              // Vídeo de canal que nunca foi revisado não foi pedido por
              // ninguém: listá-lo aqui seria cobrar do pai um link que ele
              // não colou.
              (videosDaFamilia.origemFonteId.isNull() |
                  videosDaFamilia.estado
                      .equalsValue(EstadoDoVideo.pendente)
                      .not()) &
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
    final q =
        select(videos).join([
          innerJoin(
            videosDaFamilia,
            videosDaFamilia.videoId.equalsExp(videos.id),
          ),
        ])..where(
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

  /// Vídeos novos de canais e playlists seguidos, esperando o pai — §13.2.
  ///
  /// A diferença para [pendentes] é quem decide. Link colado à mão já foi
  /// escolhido pelo pai, e só falta o pré-voo dizer se toca. Upload novo de
  /// um canal ninguém escolheu ainda: fica aqui até o pai liberar ou
  /// bloquear. Os mais novos primeiro.
  Future<List<ItemDaFila>> paraRevisar(String familiaId) async {
    final q =
        select(videos).join([
            innerJoin(
              videosDaFamilia,
              videosDaFamilia.videoId.equalsExp(videos.id),
            ),
          ])
          ..where(
            videosDaFamilia.familiaId.equals(familiaId) &
                videosDaFamilia.estado.equalsValue(EstadoDoVideo.pendente) &
                videosDaFamilia.origemFonteId.isNotNull() &
                videosDaFamilia.deletadoEm.isNull() &
                videos.deletadoEm.isNull() &
                videos.aptidao.isNotIn([
                  Aptidao.semEmbed.name,
                  Aptidao.indisponivel.name,
                ]),
          )
          ..orderBy([
            OrderingTerm.desc(videos.publicadoEm),
            OrderingTerm.desc(videosDaFamilia.criadoEm),
          ]);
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

  /// Canais e playlists que a família segue.
  Future<List<Fonte>> fontesDaFamilia(String familiaId) {
    return (select(fontes)
          ..where(
            (f) =>
                f.familiaId.equals(familiaId) &
                f.ativo.equals(true) &
                f.deletadoEm.isNull(),
          )
          ..orderBy([(f) => OrderingTerm.asc(f.criadoEm)]))
        .get();
  }

  /// Para de seguir um canal ou playlist.
  ///
  /// O que já foi liberado fica: o pai decidiu sobre cada um daqueles
  /// vídeos, e parar de seguir o canal não desfaz essa decisão. O que ainda
  /// esperava revisão sai junto — ninguém o pediu, e sem a fonte não
  /// sobraria tela nenhuma de onde liberá-lo.
  ///
  /// Remoção lógica, com `deletadoEm`, pelo motivo de [removerPerfil]:
  /// exclusão precisa viajar.
  Future<void> pararDeSeguir(String fonteId, {DateTime? agora}) {
    final momento = agora ?? DateTime.now();
    return transaction(() async {
      await (update(fontes)..where((f) => f.id.equals(fonteId))).write(
        FontesCompanion(
          ativo: const Value(false),
          deletadoEm: Value(momento),
          atualizadoEm: Value(momento),
        ),
      );
      await (update(videosDaFamilia)..where(
            (p) =>
                p.origemFonteId.equals(fonteId) &
                p.estado.equalsValue(EstadoDoVideo.pendente) &
                p.deletadoEm.isNull(),
          ))
          .write(
            VideosDaFamiliaCompanion(
              deletadoEm: Value(momento),
              atualizadoEm: Value(momento),
            ),
          );
    });
  }

  /// O que o perfil assistiu desde [desde], o mais recente primeiro — §13.
  ///
  /// **Não filtra pela visibilidade**, ao contrário de tudo que a criança
  /// vê. É a visão do pai sobre o que JÁ passou na tela: um vídeo bloqueado
  /// depois de assistido é exatamente o que ele precisa continuar vendo
  /// aqui.
  ///
  /// Evento com zero segundo (a criança abriu e voltou na hora) não entra:
  /// não é algo que ela assistiu.
  Future<List<ItemDoHistorico>> historico(
    String perfilId, {
    required DateTime desde,
  }) async {
    final perfil = await (select(
      perfisDeCrianca,
    )..where((p) => p.id.equals(perfilId))).getSingleOrNull();
    if (perfil == null) return const [];

    final q =
        select(eventosDeReproducao).join([
            innerJoin(videos, videos.id.equalsExp(eventosDeReproducao.videoId)),
            leftOuterJoin(
              videosDaFamilia,
              videosDaFamilia.videoId.equalsExp(videos.id) &
                  videosDaFamilia.familiaId.equals(perfil.familiaId),
            ),
          ])
          ..where(
            eventosDeReproducao.perfilId.equals(perfilId) &
                eventosDeReproducao.iniciadoEm.isBiggerOrEqualValue(desde) &
                eventosDeReproducao.segundosAssistidos.isBiggerThanValue(0),
          )
          ..orderBy([OrderingTerm.desc(eventosDeReproducao.iniciadoEm)]);
    final linhas = await q.get();
    return linhas
        .map(
          (l) => ItemDoHistorico(
            evento: l.readTable(eventosDeReproducao),
            video: l.readTable(videos),
            permissao: l.readTableOrNull(videosDaFamilia),
          ),
        )
        .toList();
  }

  /// Perfis de criança da família — visão do pai (§13.6).
  ///
  /// Filtra `ativo` além de `deletadoEm`, exatamente como o seletor da
  /// criança sempre filtrou. Sem isso as duas telas discordavam: o perfil
  /// removido sumia para a criança e continuava na lista do pai — no
  /// aparelho, o botão "Remover" parecia simplesmente não fazer nada.
  Future<List<PerfilDeCrianca>> perfisDaFamilia(String familiaId) {
    return (select(perfisDeCrianca)..where(
          (p) =>
              p.familiaId.equals(familiaId) &
              p.ativo.equals(true) &
              p.deletadoEm.isNull(),
        ))
        .get();
  }

  /// Cria um perfil e devolve o id.
  ///
  /// UUID gerado aqui pelo mesmo motivo de [criarColecao]: dois aparelhos
  /// offline gerariam o mesmo inteiro para crianças diferentes.
  Future<String> criarPerfil({
    required String familiaId,
    required String nome,
    String? corTema,
  }) async {
    final id = const Uuid().v4();
    await into(perfisDeCrianca).insert(
      PerfisDeCriancaCompanion.insert(
        id: id,
        familiaId: familiaId,
        nome: nome,
        corTema: Value(corTema),
        atualizadoEm: Value(DateTime.now()),
      ),
    );
    return id;
  }

  /// Remoção lógica, pelo mesmo motivo de [removerColecao].
  ///
  /// Marca `ativo` E `deletadoEm`. A tela antiga escrevia só `ativo`, e isso
  /// não viaja como exclusão nenhuma: o perfil sumiria desta TV e voltaria
  /// na sincronização do aparelho da avó, que nunca soube que ele acabou.
  Future<void> removerPerfil(String perfilId, {DateTime? agora}) async {
    final momento = agora ?? DateTime.now();
    await (update(perfisDeCrianca)..where((p) => p.id.equals(perfilId))).write(
      PerfisDeCriancaCompanion(
        ativo: const Value(false),
        deletadoEm: Value(momento),
        atualizadoEm: Value(momento),
      ),
    );
    // As liberações de categoria vão junto, senão sobram apontando para um
    // perfil morto — mesmo cuidado que [removerColecao] toma com os itens.
    await (update(
      acessosDoPerfil,
    )..where((a) => a.perfilId.equals(perfilId))).write(
      AcessosDoPerfilCompanion(
        deletadoEm: Value(momento),
        atualizadoEm: Value(momento),
      ),
    );
  }

  // -------------------------------------------------------------------
  // Tempo de tela — §9.
  // -------------------------------------------------------------------

  /// Meia-noite local do dia de [momento] — o recorte de "hoje".
  ///
  /// Um único lugar decide onde um dia começa. O consumo somado e o crédito
  /// extra PRECISAM concordar sobre isso: se cada um truncasse o dia à sua
  /// maneira, os 15 minutos liberados às 23h50 valeriam para um dia que a
  /// soma do consumo já considera o seguinte.
  static DateTime inicioDoDia(DateTime momento) =>
      DateTime(momento.year, momento.month, momento.day);

  /// A regra do perfil, ou `null` quando não há nenhuma.
  ///
  /// `null` é ausência de restrição, não ausência de acesso — a mesma
  /// leitura que [AcessosDoPerfil] já tem para as coleções.
  Future<RegraDeTempo?> regraDeTempo(String perfilId) {
    return (select(regrasDeTempo)
          ..where((r) => r.perfilId.equals(perfilId) & r.deletadoEm.isNull()))
        .getSingleOrNull();
  }

  /// Cria ou atualiza a regra do perfil.
  ///
  /// Não dá para usar `insertOnConflictUpdate` aqui: ele resolve conflito
  /// pela CHAVE PRIMÁRIA, que nesta tabela é `id` (um UUID novo a cada
  /// chamada, que nunca conflita). Quem é único é `perfilId` — então o
  /// caminho é procurar a linha do perfil e decidir entre inserir e
  /// atualizar.
  ///
  /// A busca ignora `deletadoEm` de propósito: uma linha apagada logicamente
  /// continua ocupando o `unique` de `perfilId`, e um insert novo estouraria
  /// a chave. Ela é RESSUSCITADA, mesmo cuidado que [porNaColecao] toma.
  Future<void> definirRegraDeTempo({
    required String perfilId,
    int? minutosPorDia,
    int? horaInicio,
    int? horaFim,
    int? videosPorSessao,
    DateTime? agora,
  }) async {
    final momento = agora ?? DateTime.now();
    final existente = await (select(
      regrasDeTempo,
    )..where((r) => r.perfilId.equals(perfilId))).getSingleOrNull();

    if (existente == null) {
      await into(regrasDeTempo).insert(
        RegrasDeTempoCompanion.insert(
          id: const Uuid().v4(),
          perfilId: perfilId,
          minutosPorDia: Value(minutosPorDia),
          horaInicio: Value(horaInicio),
          horaFim: Value(horaFim),
          videosPorSessao: Value(videosPorSessao),
          atualizadoEm: Value(momento),
        ),
      );
      return;
    }

    await (update(
      regrasDeTempo,
    )..where((r) => r.id.equals(existente.id))).write(
      RegrasDeTempoCompanion(
        minutosPorDia: Value(minutosPorDia),
        horaInicio: Value(horaInicio),
        horaFim: Value(horaFim),
        videosPorSessao: Value(videosPorSessao),
        deletadoEm: const Value(null),
        atualizadoEm: Value(momento),
      ),
    );
  }

  /// Segundos já assistidos hoje pelo perfil, somando todos os eventos.
  Future<int> segundosAssistidosHoje(String perfilId, {DateTime? agora}) async {
    final desde = inicioDoDia(agora ?? DateTime.now());
    final soma = eventosDeReproducao.segundosAssistidos.sum();
    final consulta = selectOnly(eventosDeReproducao)
      ..addColumns([soma])
      ..where(
        eventosDeReproducao.perfilId.equals(perfilId) &
            eventosDeReproducao.iniciadoEm.isBiggerOrEqualValue(desde),
      );
    // `sum` de conjunto vazio devolve NULL, não zero.
    return (await consulta.getSingle()).read(soma) ?? 0;
  }

  /// Minutos extras que o responsável liberou hoje para este perfil.
  Future<int> minutosExtrasHoje(String perfilId, {DateTime? agora}) async {
    final dia = inicioDoDia(agora ?? DateTime.now());
    final soma = extrasDeTempo.minutos.sum();
    final consulta = selectOnly(extrasDeTempo)
      ..addColumns([soma])
      ..where(
        extrasDeTempo.perfilId.equals(perfilId) & extrasDeTempo.dia.equals(dia),
      );
    return (await consulta.getSingle()).read(soma) ?? 0;
  }

  /// Registra tempo extra liberado com PIN — §9.
  Future<void> concederTempoExtra({
    required String perfilId,
    required int minutos,
    DateTime? agora,
  }) {
    final momento = agora ?? DateTime.now();
    return into(extrasDeTempo).insert(
      ExtrasDeTempoCompanion.insert(
        id: const Uuid().v4(),
        perfilId: perfilId,
        dia: inicioDoDia(momento),
        minutos: minutos,
        concedidoEm: momento,
      ),
    );
  }

  /// Abre um evento de reprodução e devolve o id, para o contador acumular
  /// nele — §11.2 e §9.
  Future<String> iniciarEvento({
    required String perfilId,
    required String videoId,
    DateTime? agora,
  }) async {
    final id = const Uuid().v4();
    await into(eventosDeReproducao).insert(
      EventosDeReproducaoCompanion.insert(
        id: id,
        perfilId: perfilId,
        videoId: videoId,
        iniciadoEm: agora ?? DateTime.now(),
      ),
    );
    return id;
  }

  /// Soma tempo ao evento e grava onde o vídeo está.
  ///
  /// `segundosAssistidos` é INCREMENTADO em SQL, não lido-somado-escrito em
  /// Dart: dois flushes que se cruzassem leriam o mesmo valor antigo e um
  /// sobrescreveria o outro, perdendo tempo assistido de verdade.
  ///
  /// `posicaoSeg`, ao contrário, é sobrescrito — são grandezas diferentes
  /// (ver o comentário da coluna em `tabelas.dart`): quando a criança volta
  /// o vídeo, o tempo gasto cresce e a posição diminui.
  Future<void> acumularNoEvento({
    required String eventoId,
    required int segundos,
    required int posicaoSeg,
  }) async {
    await customUpdate(
      'UPDATE eventos_de_reproducao '
      'SET segundos_assistidos = segundos_assistidos + ?, posicao_seg = ? '
      'WHERE id = ?',
      variables: [
        Variable<int>(segundos),
        Variable<int>(posicaoSeg),
        Variable<String>(eventoId),
      ],
      updates: {eventosDeReproducao},
    );
  }

  /// Fecha o evento. Vídeo concluído sai do "Continuar assistindo".
  Future<void> concluirEvento({
    required String eventoId,
    required int posicaoSeg,
  }) {
    return (update(
      eventosDeReproducao,
    )..where((e) => e.id.equals(eventoId))).write(
      EventosDeReproducaoCompanion(
        concluido: const Value(true),
        posicaoSeg: Value(posicaoSeg),
      ),
    );
  }

  /// **A regra de tempo — §9.**
  ///
  /// Irmã de [idsVisiveis]: junta as três leituras (regra, consumo do dia,
  /// extras do dia) e devolve a decisão pronta. Nenhuma tela monta essa
  /// conta sozinha — é o mesmo motivo pelo qual a visibilidade tem um método
  /// só, e os dois vazamentos que a §8 documenta nasceram de telas que
  /// montaram consulta própria.
  Future<SituacaoDeTempo> situacaoDeTempo(
    String perfilId, {
    DateTime? agora,
  }) async {
    final momento = agora ?? DateTime.now();
    final regra = await regraDeTempo(perfilId);

    if (regra == null) {
      return PoliticaDeTempo.avaliar(
        regraExiste: false,
        segundosHoje: 0,
        minutosExtras: 0,
        agora: momento,
      );
    }

    return PoliticaDeTempo.avaliar(
      regraExiste: true,
      minutosPorDia: regra.minutosPorDia,
      horaInicio: regra.horaInicio,
      horaFim: regra.horaFim,
      diasSemana: PoliticaDeTempo.diasDeCsv(regra.diasSemana),
      segundosHoje: await segundosAssistidosHoje(perfilId, agora: momento),
      minutosExtras: await minutosExtrasHoje(perfilId, agora: momento),
      agora: momento,
    );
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
      ColecoesCompanion(deletadoEm: Value(agora), atualizadoEm: Value(agora)),
    );
    // Os itens vão junto, senão sobram apontando para uma categoria morta.
    await (update(
      itensDaColecao,
    )..where((i) => i.colecaoId.equals(colecaoId))).write(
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

  /// Põe vários vídeos numa categoria de uma vez — a seleção em lote.
  ///
  /// Numa transação: se o app morrer no meio, a categoria não fica com
  /// metade do que o pai marcou e ele sem saber quais entraram.
  Future<void> porVariosNaColecao({
    required String colecaoId,
    required Iterable<String> videoIds,
  }) {
    return transaction(() async {
      for (final videoId in videoIds) {
        await porNaColecao(colecaoId: colecaoId, videoId: videoId);
      }
    });
  }

  /// Aprovados da família que não estão em NENHUMA categoria viva.
  ///
  /// É a lista que o pai percorre ao encher uma categoria nova: mostrar
  /// também os já categorizados afogaria os que faltam. Item de categoria
  /// removida não conta — a categoria morreu, o vídeo voltou a estar solto.
  /// Os aprovados mais recentes primeiro: são os que acabaram de chegar e
  /// ainda não foram organizados.
  Future<List<Video>> videosSemCategoria(String familiaId) async {
    final soltos = await aprovados(familiaId);
    final categorizados = await idsEmAlgumaCategoria(familiaId);
    final resultado =
        soltos.where((i) => !categorizados.contains(i.video.id)).toList()..sort(
          (a, b) => (b.permissao.aprovadoEm ?? b.permissao.criadoEm).compareTo(
            a.permissao.aprovadoEm ?? a.permissao.criadoEm,
          ),
        );
    return resultado.map((i) => i.video).toList();
  }

  /// Ids dos vídeos que estão em pelo menos uma categoria viva da família.
  Future<Set<String>> idsEmAlgumaCategoria(String familiaId) async {
    final linhas = await _itensVivos(familiaId).get();
    return linhas.map((l) => l.readTable(itensDaColecao).videoId).toSet();
  }

  /// Quantos vídeos cada categoria tem — para o pai ver que o lote entrou.
  Future<Map<String, int>> quantosPorColecao(String familiaId) async {
    final linhas = await _itensVivos(familiaId).get();
    final contagem = <String, int>{};
    for (final l in linhas) {
      final id = l.readTable(itensDaColecao).colecaoId;
      contagem[id] = (contagem[id] ?? 0) + 1;
    }
    return contagem;
  }

  JoinedSelectStatement<HasResultSet, dynamic> _itensVivos(String familiaId) {
    return select(itensDaColecao).join([
      innerJoin(colecoes, colecoes.id.equalsExp(itensDaColecao.colecaoId)),
    ])..where(
      colecoes.familiaId.equals(familiaId) &
          colecoes.deletadoEm.isNull() &
          itensDaColecao.deletadoEm.isNull(),
    );
  }

  /// Em que categorias este vídeo está — para a tela do pai marcar quais.
  Future<Set<String>> colecoesDoVideo(String videoId) async {
    final itens = await (select(
      itensDaColecao,
    )..where((i) => i.videoId.equals(videoId) & i.deletadoEm.isNull())).get();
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
class ItemDoHistorico {
  const ItemDoHistorico({
    required this.evento,
    required this.video,
    this.permissao,
  });

  final EventoDeReproducao evento;
  final Video video;

  /// A permissão da família sobre o vídeo — `null` se ela nem existe mais.
  final VideoDaFamilia? permissao;
}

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
