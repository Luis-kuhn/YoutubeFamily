import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/dados/banco.dart';
import 'package:safeyoutube/dados/enums.dart';

/// Escrita de categorias — o lado que nunca existiu.
///
/// As tabelas `Colecoes` e `ItensDaColecao` estavam no schema desde o
/// começo e a home da criança já sabia desenhá-las como prateleiras, mas
/// **nada no app escrevia nelas**: uma varredura no `lib/` inteiro achou
/// zero inserções. Na prática, prateleira de categoria era um recurso que
/// não podia existir.
void main() {
  late Banco banco;
  final agora = DateTime.utc(2026, 9, 5, 12);

  Future<void> semear() async {
    await banco
        .into(banco.familias)
        .insert(
          FamiliasCompanion.insert(id: 'f1', nome: 'Casa', criadaEm: agora),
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
  }

  /// Um vídeo que a criança PODE ver: §8 exige os dois lados.
  Future<void> semearVideo(
    String id, {
    EstadoDoVideo estado = EstadoDoVideo.aprovado,
    Aptidao aptidao = Aptidao.ok,
  }) async {
    await banco
        .into(banco.videos)
        .insert(
          VideosCompanion.insert(
            id: id,
            youtubeId: '${id}xxxxxxxxxx'.substring(0, 11),
            titulo: 'Vídeo $id',
            thumbUrl: 'https://i2.ytimg.com/vi/$id/hqdefault.jpg',
            aptidao: Value(aptidao),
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
            criadoEm: agora,
          ),
        );
  }

  setUp(() async {
    banco = Banco(NativeDatabase.memory());
    await semear();
  });

  tearDown(() => banco.close());

  group('categorias', () {
    test('criar devolve o id e a categoria aparece para o pai', () async {
      final id = await banco.criarColecao(
        familiaId: 'f1',
        nome: 'Música',
        icone: '🎵',
      );

      final lista = await banco.colecoesDaFamilia('f1');
      expect(lista.single.id, id);
      expect(lista.single.nome, 'Música');
      expect(lista.single.icone, '🎵');
    });

    test(
      'categoria vazia aparece para o pai — senão ele acha que falhou',
      () async {
        await banco.criarColecao(familiaId: 'f1', nome: 'Música');

        // Nenhum vídeo dentro ainda.
        expect(await banco.colecoesDaFamilia('f1'), hasLength(1));

        // Mas na visão da criança ela não aparece: prateleira vazia é ruído.
        final daCrianca = await banco.colecoesComVideos(
          perfilId: 'p1',
          familiaId: 'f1',
        );
        expect(daCrianca, isEmpty);
      },
    );

    test('a ordem segue a criação', () async {
      await banco.criarColecao(familiaId: 'f1', nome: 'Música');
      await banco.criarColecao(familiaId: 'f1', nome: 'Desenhos');

      final lista = await banco.colecoesDaFamilia('f1');
      expect(lista.map((c) => c.nome), ['Música', 'Desenhos']);
    });

    test(
      'remover é lógico, não físico — o servidor precisa do rastro',
      () async {
        final id = await banco.criarColecao(familiaId: 'f1', nome: 'Música');
        await banco.removerColecao(id);

        expect(await banco.colecoesDaFamilia('f1'), isEmpty);

        // A linha continua no banco, marcada. Apagar de verdade faria o outro
        // aparelho devolver a categoria na sincronização seguinte.
        final crua = await banco.select(banco.colecoes).getSingle();
        expect(crua.deletadoEm, isNotNull);
      },
    );

    test('remover a categoria leva os itens junto', () async {
      final id = await banco.criarColecao(familiaId: 'f1', nome: 'Música');
      await semearVideo('v1');
      await banco.porNaColecao(colecaoId: id, videoId: 'v1');

      await banco.removerColecao(id);

      // Item órfão apontando para categoria morta seria lixo que a
      // sincronização carregaria para sempre.
      expect(await banco.colecoesDoVideo('v1'), isEmpty);
    });
  });

  group('vídeos dentro da categoria', () {
    test('pôr e tirar', () async {
      final id = await banco.criarColecao(familiaId: 'f1', nome: 'Música');
      await semearVideo('v1');

      await banco.porNaColecao(colecaoId: id, videoId: 'v1');
      expect(await banco.colecoesDoVideo('v1'), {id});

      await banco.tirarDaColecao(colecaoId: id, videoId: 'v1');
      expect(await banco.colecoesDoVideo('v1'), isEmpty);
    });

    test('pôr duas vezes não duplica nem estoura a chave', () async {
      final id = await banco.criarColecao(familiaId: 'f1', nome: 'Música');
      await semearVideo('v1');

      await banco.porNaColecao(colecaoId: id, videoId: 'v1');
      await banco.porNaColecao(colecaoId: id, videoId: 'v1');

      expect(await banco.colecoesDoVideo('v1'), {id});
    });

    test('repor depois de tirar RESSUSCITA em vez de estourar', () async {
      // A chave primária é o par (coleção, vídeo). Como a remoção é lógica,
      // a linha continua lá: um insert cru daria conflito de chave.
      final id = await banco.criarColecao(familiaId: 'f1', nome: 'Música');
      await semearVideo('v1');

      await banco.porNaColecao(colecaoId: id, videoId: 'v1');
      await banco.tirarDaColecao(colecaoId: id, videoId: 'v1');
      await banco.porNaColecao(colecaoId: id, videoId: 'v1');

      expect(await banco.colecoesDoVideo('v1'), {id});
    });

    test('a categoria vira prateleira para a criança', () async {
      final id = await banco.criarColecao(
        familiaId: 'f1',
        nome: 'Música',
        icone: '🎵',
      );
      await semearVideo('v1');
      await banco.porNaColecao(colecaoId: id, videoId: 'v1');

      final prateleiras = await banco.colecoesComVideos(
        perfilId: 'p1',
        familiaId: 'f1',
      );
      expect(prateleiras.single.colecao.nome, 'Música');
      expect(prateleiras.single.videos.single.id, 'v1');
    });

    test('vídeo bloqueado não vaza pela categoria — §8', () async {
      final id = await banco.criarColecao(familiaId: 'f1', nome: 'Música');
      await semearVideo('v1', estado: EstadoDoVideo.bloqueado);
      await banco.porNaColecao(colecaoId: id, videoId: 'v1');

      // O vazamento que a spec documenta: a coleção é montada a partir do
      // conjunto visível, nunca lendo `ItemDaColecao` direto.
      final prateleiras = await banco.colecoesComVideos(
        perfilId: 'p1',
        familiaId: 'f1',
      );
      expect(prateleiras, isEmpty);
    });
  });

  group('adicionar em lote', () {
    test('lista só aprovados que não estão em categoria nenhuma', () async {
      final musica = await banco.criarColecao(familiaId: 'f1', nome: 'Música');
      await semearVideo('v1');
      await semearVideo('v2');
      await semearVideo('v3', estado: EstadoDoVideo.pendente);
      await semearVideo('v4', aptidao: Aptidao.semEmbed);
      await banco.porNaColecao(colecaoId: musica, videoId: 'v1');

      final soltos = await banco.videosSemCategoria('f1');
      // v1 já tem categoria; v3 e v4 a criança não vê, então não há o que
      // organizar neles.
      expect(soltos.map((v) => v.id), ['v2']);
    });

    test('vídeo de categoria removida volta a estar solto', () async {
      final musica = await banco.criarColecao(familiaId: 'f1', nome: 'Música');
      await semearVideo('v1');
      await banco.porNaColecao(colecaoId: musica, videoId: 'v1');
      await banco.removerColecao(musica);

      expect((await banco.videosSemCategoria('f1')).map((v) => v.id), ['v1']);
    });

    test('vídeo tirado da categoria volta a estar solto', () async {
      final musica = await banco.criarColecao(familiaId: 'f1', nome: 'Música');
      await semearVideo('v1');
      await banco.porNaColecao(colecaoId: musica, videoId: 'v1');
      await banco.tirarDaColecao(colecaoId: musica, videoId: 'v1');

      expect((await banco.videosSemCategoria('f1')).map((v) => v.id), ['v1']);
    });

    test('põe vários de uma vez e a contagem acompanha', () async {
      final musica = await banco.criarColecao(familiaId: 'f1', nome: 'Música');
      final desenhos = await banco.criarColecao(
        familiaId: 'f1',
        nome: 'Desenhos',
      );
      await semearVideo('v1');
      await semearVideo('v2');
      await semearVideo('v3');

      await banco.porVariosNaColecao(colecaoId: musica, videoIds: ['v1', 'v2']);

      expect(await banco.quantosPorColecao('f1'), {musica: 2});
      expect(await banco.quantosPorColecao('f1'), isNot(contains(desenhos)));
      expect((await banco.videosSemCategoria('f1')).map((v) => v.id), ['v3']);
    });
  });

  group('lista de aprovados do pai', () {
    test('mostra o que a criança realmente vê', () async {
      await semearVideo('v1');
      final lista = await banco.aprovados('f1');
      expect(lista.single.video.id, 'v1');
    });

    test('aprovado mas sem embed NÃO conta como aprovado', () async {
      // Estaria mentindo: o pai marcaria como resolvido um vídeo que a
      // criança não acha, porque a §8 exige aptidao OK também.
      await semearVideo('v1', aptidao: Aptidao.semEmbed);

      expect(await banco.aprovados('f1'), isEmpty);
      expect(await banco.naoFoiPossivel('f1'), hasLength(1));
    });

    test('pendente não aparece em aprovados', () async {
      await semearVideo('v1', estado: EstadoDoVideo.pendente);
      expect(await banco.aprovados('f1'), isEmpty);
    });
  });
}
