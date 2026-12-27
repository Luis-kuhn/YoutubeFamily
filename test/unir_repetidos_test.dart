import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/dados/banco.dart';
import 'package:safeyoutube/dados/familia_local.dart';
import 'package:safeyoutube/dados/unir_repetidos.dart';

/// Perfis e categorias com o mesmo nome viram um só.
///
/// O caso de verdade: o pai criou a "Heloísa" no celular e de novo no
/// tablet, ligou o Drive, e ficou com duas Heloísas nos dois aparelhos. Os
/// apps liberados para uma não apareciam para a outra.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  const familia = FamiliaLocal.id;
  final ontem = DateTime.utc(2026, 12, 16, 12);
  final hoje = DateTime.utc(2026, 12, 17, 9);
  final agora = DateTime.utc(2026, 12, 17, 12);

  late Banco banco;

  setUp(() async {
    banco = Banco(NativeDatabase.memory());
    await FamiliaLocal.garantir(banco);
  });

  tearDown(() => banco.close());

  /// Um perfil com o id escolhido: quem fica é o de menor id.
  Future<void> perfil(String id, String nome) => banco
      .into(banco.perfisDeCrianca)
      .insert(
        PerfisDeCriancaCompanion.insert(
          id: id,
          familiaId: familia,
          nome: nome,
          atualizadoEm: Value(ontem),
        ),
      );

  Future<void> colecao(String id, String nome) => banco
      .into(banco.colecoes)
      .insert(
        ColecoesCompanion.insert(
          id: id,
          familiaId: familia,
          nome: nome,
          atualizadoEm: Value(ontem),
        ),
      );

  Future<void> video(String id) => banco
      .into(banco.videos)
      .insert(
        VideosCompanion.insert(
          id: id,
          youtubeId: id.padRight(11, 'x'),
          titulo: 'Vídeo $id',
          thumbUrl: 'https://i.ytimg.com/vi/$id/hqdefault.jpg',
        ),
      );

  Future<void> liberar(String perfilId, String colecaoId) => banco
      .into(banco.acessosDoPerfil)
      .insert(
        AcessosDoPerfilCompanion.insert(
          perfilId: perfilId,
          colecaoId: colecaoId,
          atualizadoEm: Value(ontem),
        ),
      );

  Future<List<String>> ativos() async => [
    for (final p in await banco.perfisDaFamilia(familia)) p.id,
  ];

  Future<Set<String>> acessosDe(String perfilId) async => {
    for (final a in await (banco.select(
      banco.acessosDoPerfil,
    )..where((a) => a.perfilId.equals(perfilId) & a.deletadoEm.isNull())).get())
      a.colecaoId,
  };

  group('o nome', () {
    test('maiúscula, acento e espaço não fazem outro nome', () {
      expect(chaveDoNome('Heloísa'), chaveDoNome('heloisa'));
      expect(chaveDoNome('  Heloísa '), chaveDoNome('HELOÍSA'));
      expect(chaveDoNome('Ana   Clara'), chaveDoNome('ana clara'));
      expect(chaveDoNome('João'), chaveDoNome('joao'));
    });

    test('nomes diferentes continuam diferentes', () {
      expect(chaveDoNome('Ana'), isNot(chaveDoNome('Ana Clara')));
      expect(chaveDoNome('Léo'), isNot(chaveDoNome('Leon')));
    });
  });

  group('perfis', () {
    test('sem repetido, nada muda', () async {
      await perfil('a', 'Heloísa');
      await perfil('b', 'Theo');

      expect(await UniaoDeRepetidos(banco).unir(familia, agora: agora), 0);
      expect(await ativos(), unorderedEquals(['a', 'b']));
    });

    test('duas Heloísas viram uma: fica a de menor id', () async {
      await perfil('b', 'Heloísa');
      await perfil('a', 'heloisa ');

      final mudou = await UniaoDeRepetidos(banco).unir(familia, agora: agora);

      expect(mudou, greaterThan(0));
      expect(await ativos(), ['a']);
      final saiu = await (banco.select(
        banco.perfisDeCrianca,
      )..where((p) => p.id.equals('b'))).getSingle();
      expect(saiu.ativo, isFalse);
      expect(
        saiu.deletadoEm?.isAtSameMomentAs(agora),
        isTrue,
        reason: 'a exclusão precisa viajar',
      );
      expect((await UniaoDeRepetidos(banco).substituto('b'))?.id, 'a');
      expect(await UniaoDeRepetidos(banco).substituto('a'), isNull);
    });

    test('os apps liberados passam para a que fica', () async {
      await perfil('a', 'Heloísa');
      await perfil('b', 'Heloísa');
      await banco.definirAppLiberado(
        perfilId: 'b',
        pacote: 'com.mojang.minecraftpe',
        liberado: true,
      );
      await banco.definirAppLiberado(
        perfilId: 'a',
        pacote: 'com.pintar',
        liberado: true,
      );

      await UniaoDeRepetidos(banco).unir(familia, agora: agora);

      expect(await banco.pacotesLiberados('a'), {
        'com.mojang.minecraftpe',
        'com.pintar',
      });
      expect(await banco.pacotesLiberados('b'), isEmpty);
    });

    test('quem tinha categoria restrita continua restrito', () async {
      // "a" vê tudo (nenhuma liberação); "b" só vê Músicas. Juntar as duas
      // não pode soltar o que o pai prendeu em "b".
      await colecao('c1', 'Músicas');
      await colecao('c2', 'Desenhos');
      await perfil('a', 'Heloísa');
      await perfil('b', 'Heloísa');
      await liberar('b', 'c1');

      await UniaoDeRepetidos(banco).unir(familia, agora: agora);

      expect(await acessosDe('a'), {'c1'});
      expect(await acessosDe('b'), isEmpty);
    });

    test('o fundo mais novo passa para a que fica', () async {
      await perfil('a', 'Heloísa');
      await perfil('b', 'Heloísa');
      await banco.escolherTemaDoPerfil('a', 'espaco', agora: ontem);
      await banco.escolherTemaDoPerfil('b', 'fundo-do-mar', agora: hoje);

      await UniaoDeRepetidos(banco).unir(familia, agora: agora);

      expect((await banco.fundoDoPerfil('a'))?.tema, 'fundo-do-mar');
      expect(await banco.fundoDoPerfil('b'), isNull);
    });

    test('o fundo mais velho não vence o da que fica', () async {
      await perfil('a', 'Heloísa');
      await perfil('b', 'Heloísa');
      await banco.escolherTemaDoPerfil('a', 'espaco', agora: hoje);
      await banco.escolherTemaDoPerfil('b', 'fundo-do-mar', agora: ontem);

      await UniaoDeRepetidos(banco).unir(familia, agora: agora);

      expect((await banco.fundoDoPerfil('a'))?.tema, 'espaco');
    });

    test('perfil que chegou já apagado de outro aparelho ainda passa os apps '
        'daqui', () async {
      // O outro aparelho juntou primeiro e mandou "b" apagado. Os apps
      // liberados para "b" neste aparelho não viajam: só daqui podem sair.
      await perfil('a', 'Heloísa');
      await perfil('b', 'Heloísa');
      await banco.definirAppLiberado(
        perfilId: 'b',
        pacote: 'com.mojang.minecraftpe',
        liberado: true,
      );
      await (banco.update(
        banco.perfisDeCrianca,
      )..where((p) => p.id.equals('b'))).write(
        PerfisDeCriancaCompanion(
          ativo: const Value(false),
          deletadoEm: Value(hoje),
        ),
      );

      await UniaoDeRepetidos(banco).unir(familia, agora: agora);

      expect(await banco.pacotesLiberados('a'), {'com.mojang.minecraftpe'});
    });

    test('rodar de novo não muda mais nada', () async {
      await perfil('a', 'Heloísa');
      await perfil('b', 'Heloísa');
      await UniaoDeRepetidos(banco).unir(familia, agora: agora);

      expect(await UniaoDeRepetidos(banco).unir(familia, agora: agora), 0);
    });
  });

  group('categorias', () {
    test('duas "Músicas" viram uma, com os vídeos das duas', () async {
      await video('v1');
      await video('v2');
      await video('v3');
      await colecao('m2', 'Músicas');
      await colecao('m1', 'musicas');
      await banco.porNaColecao(colecaoId: 'm1', videoId: 'v1', agora: ontem);
      await banco.porNaColecao(colecaoId: 'm2', videoId: 'v2', agora: ontem);
      await banco.porNaColecao(colecaoId: 'm2', videoId: 'v1', agora: ontem);
      await banco.porNaColecao(colecaoId: 'm2', videoId: 'v3', agora: ontem);

      await UniaoDeRepetidos(banco).unir(familia, agora: agora);

      final colecoes = await banco.colecoesDaFamilia(familia);
      expect([for (final c in colecoes) c.id], ['m1']);
      final itens = await (banco.select(
        banco.itensDaColecao,
      )..where((i) => i.colecaoId.equals('m1') & i.deletadoEm.isNull())).get();
      expect({for (final i in itens) i.videoId}, {'v1', 'v2', 'v3'});
    });

    test('quem via a categoria que saiu vê a que ficou', () async {
      await colecao('m1', 'Músicas');
      await colecao('m2', 'Músicas');
      await perfil('a', 'Heloísa');
      await liberar('a', 'm2');

      await UniaoDeRepetidos(banco).unir(familia, agora: agora);

      expect(await acessosDe('a'), {'m1'});
    });
  });
}
