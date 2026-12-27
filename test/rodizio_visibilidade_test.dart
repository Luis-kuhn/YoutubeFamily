import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/dados/banco.dart';
import 'package:safeyoutube/dados/enums.dart';

/// O rodízio dentro da regra de visibilidade — docs/rodizio-automatico.md,
/// §2 e §3.3.
///
/// **A regra que este arquivo guarda:** o rodízio só tira de vista, nunca
/// põe. E o que ele tira some de todo lugar — não só da linha da categoria,
/// senão o vídeo guardado cairia em "Recomendados", que é justamente o que
/// nenhuma linha mostrou.
void main() {
  late Banco banco;
  // Segunda-feira, 23/11/2026, horário local.
  final agora = DateTime(2026, 11, 23, 10);
  final antigo = agora.subtract(const Duration(days: 40));

  Future<void> semearVideo(
    String id, {
    EstadoDoVideo estado = EstadoDoVideo.aprovado,
  }) async {
    await banco
        .into(banco.videos)
        .insert(
          VideosCompanion.insert(
            id: id,
            youtubeId: '${id}xxxxxxxxxxx'.substring(0, 11),
            titulo: 'Vídeo $id',
            thumbUrl: 'https://i.ytimg.com/vi/$id/hqdefault.jpg',
            aptidao: const Value(Aptidao.ok),
          ),
        );
    await banco
        .into(banco.videosDaFamilia)
        .insert(
          VideosDaFamiliaCompanion.insert(
            id: 'fv-$id',
            familiaId: 'f1',
            videoId: id,
            estado: estado,
            criadoEm: antigo,
          ),
        );
  }

  Future<String> categoria(String nome, List<String> videos) async {
    final id = await banco.criarColecao(familiaId: 'f1', nome: nome);
    for (final v in videos) {
      await banco.porNaColecao(colecaoId: id, videoId: v, agora: antigo);
    }
    return id;
  }

  Future<void> ligar(String colecaoId, int porVez) =>
      banco.definirRodizio(colecaoId: colecaoId, porVez: porVez, agora: antigo);

  List<String> ids(String prefixo, int n) => [
    for (var i = 0; i < n; i++) '$prefixo$i',
  ];

  setUp(() async {
    banco = Banco(NativeDatabase.memory());
    await banco
        .into(banco.familias)
        .insert(
          FamiliasCompanion.insert(id: 'f1', nome: 'Casa', criadaEm: antigo),
        );
    await banco
        .into(banco.perfisDeCrianca)
        .insert(
          PerfisDeCriancaCompanion.insert(
            id: 'p1',
            familiaId: 'f1',
            nome: 'Ana',
          ),
        );
  });

  tearDown(() => banco.close());

  test('guardado some do conjunto visível, não só da linha', () async {
    for (final v in ids('m', 12)) {
      await semearVideo(v);
    }
    final musica = await categoria('Música', ids('m', 12));
    await ligar(musica, 4);

    final visiveis = await banco.idsVisiveis('p1', agora: agora);
    expect(visiveis, hasLength(4));

    final linhas = await banco.colecoesComVideos(
      perfilId: 'p1',
      familiaId: 'f1',
      agora: agora,
    );
    expect(linhas.single.videos.map((v) => v.id).toSet(), visiveis);
    // É o que garante que "Recomendados" (visível − linhas) fica vazio.
  });

  test('o rodízio só tira: com ele é sempre subconjunto de sem ele', () async {
    for (final v in [...ids('m', 10), ...ids('s', 3)]) {
      await semearVideo(v);
    }
    final musica = await categoria('Música', ids('m', 10));
    await categoria('Sem rodízio', ['m0', 'm1', 's0']);
    final semRodizio = await banco.idsVisiveis('p1', agora: agora);
    await ligar(musica, 3);

    for (var s = 0; s < 8; s++) {
      final dia = agora.add(Duration(days: 7 * s + s % 3));
      final com = await banco.idsVisiveis('p1', agora: dia);
      expect(semRodizio.containsAll(com), isTrue, reason: 'semana $s');
      // Os sem categoria e os que estão numa categoria sem rodízio nunca
      // somem.
      expect(com, containsAll(['m0', 'm1', 's0', 's1', 's2']));
    }
  });

  test('guardado numa categoria e presente noutra sem rodízio fica, '
      'e aparece só na outra', () async {
    for (final v in ids('m', 12)) {
      await semearVideo(v);
    }
    final musica = await categoria('Música', ids('m', 12));
    await ligar(musica, 4);
    final antes = await banco.prateleirasDoRodizio('f1', agora: agora);
    final guardado = antes[musica]!.guardados.first;
    final favoritos = await categoria('Favoritos', [guardado]);

    expect(await banco.idsVisiveis('p1', agora: agora), contains(guardado));
    final linhas = await banco.colecoesComVideos(
      perfilId: 'p1',
      familiaId: 'f1',
      agora: agora,
    );
    final porNome = {
      for (final l in linhas) l.colecao.id: l.videos.map((v) => v.id),
    };
    expect(porNome[favoritos], [guardado]);
    expect(porNome[musica], isNot(contains(guardado)));
  });

  test('perfil restrito: categoria que ele não enxerga não segura o vídeo à '
      'vista', () async {
    for (final v in ids('m', 12)) {
      await semearVideo(v);
    }
    final musica = await categoria('Música', ids('m', 12));
    await ligar(musica, 4);
    final guardado = (await banco.prateleirasDoRodizio(
      'f1',
      agora: agora,
    ))[musica]!.guardados.first;
    await categoria('Dos pais', [guardado]); // não liberada para p1
    await banco
        .into(banco.acessosDoPerfil)
        .insert(
          AcessosDoPerfilCompanion.insert(perfilId: 'p1', colecaoId: musica),
        );

    final visiveis = await banco.idsVisiveis('p1', agora: agora);
    expect(visiveis, isNot(contains(guardado)));
    expect(visiveis, hasLength(4));
  });

  test('vídeo bloqueado não ocupa vaga na prateleira', () async {
    for (final v in ids('m', 4)) {
      await semearVideo(v);
    }
    await semearVideo('bloq', estado: EstadoDoVideo.bloqueado);
    final musica = await categoria('Música', [...ids('m', 4), 'bloq']);
    await ligar(musica, 4);

    final prateleira = (await banco.prateleirasDoRodizio(
      'f1',
      agora: agora,
    ))[musica]!;
    expect(prateleira.girando, isFalse, reason: 'só 4 aptos, 4 por vez');
    expect(await banco.idsVisiveis('p1', agora: agora), ids('m', 4).toSet());
  });

  test('vídeo recém-posto aparece por fora da conta', () async {
    for (final v in [...ids('m', 12), 'novo']) {
      await semearVideo(v);
    }
    final musica = await categoria('Música', ids('m', 12));
    await ligar(musica, 4);
    await banco.porNaColecao(
      colecaoId: musica,
      videoId: 'novo',
      agora: agora.subtract(const Duration(hours: 1)),
    );

    final visiveis = await banco.idsVisiveis('p1', agora: agora);
    expect(visiveis, contains('novo'));
    expect(visiveis, hasLength(5));
  });

  test('"Continuar assistindo" não mostra vídeo guardado', () async {
    for (final v in ids('m', 12)) {
      await semearVideo(v);
    }
    final musica = await categoria('Música', ids('m', 12));
    await ligar(musica, 4);
    final guardado = (await banco.prateleirasDoRodizio(
      'f1',
      agora: agora,
    ))[musica]!.guardados.first;
    await banco
        .into(banco.eventosDeReproducao)
        .insert(
          EventosDeReproducaoCompanion.insert(
            id: 'e1',
            perfilId: 'p1',
            videoId: guardado,
            iniciadoEm: agora.subtract(const Duration(days: 1)),
          ),
        );

    final visiveis = await banco.videosVisiveis('p1', agora: agora);
    final continuar = await banco.continuarAssistindo('p1', visiveis: visiveis);
    expect(continuar.map((v) => v.id), isNot(contains(guardado)));
  });

  test('"Trocar agora" mostra a prateleira da semana que vem', () async {
    for (final v in ids('m', 12)) {
      await semearVideo(v);
    }
    final musica = await categoria('Música', ids('m', 12));
    await ligar(musica, 4);
    final semanaQueVem = await banco.idsVisiveis(
      'p1',
      agora: agora.add(const Duration(days: 7)),
    );

    await banco.trocarRodizioAgora(musica, agora: agora);
    expect(await banco.idsVisiveis('p1', agora: agora), semanaQueVem);
  });

  test('desligar o rodízio devolve tudo', () async {
    for (final v in ids('m', 12)) {
      await semearVideo(v);
    }
    final musica = await categoria('Música', ids('m', 12));
    await ligar(musica, 4);
    await banco.definirRodizio(colecaoId: musica, porVez: null, agora: agora);

    expect(await banco.idsVisiveis('p1', agora: agora), hasLength(12));
    expect(await banco.prateleirasDoRodizio('f1', agora: agora), isEmpty);
  });

  test('ajustar o rodízio não reinicia o ciclo', () async {
    for (final v in ids('m', 12)) {
      await semearVideo(v);
    }
    final musica = await categoria('Música', ids('m', 12));
    await ligar(musica, 4);
    final antes = (await banco.colecoesDaFamilia('f1')).single.rodizioDesde;
    await banco.definirRodizio(colecaoId: musica, porVez: 6, agora: agora);
    final depois = (await banco.colecoesDaFamilia('f1')).single;
    expect(depois.rodizioDesde, antes);
    expect(depois.rodizioPorVez, 6);
  });
}
