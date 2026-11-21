import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/dados/banco.dart';
import 'package:safeyoutube/dados/enums.dart';

/// Testes da §8 — a regra de visibilidade.
///
/// A especificação relata dois vazamentos reais que aconteceram por telas que
/// montavam consulta própria em vez de passar pela regra. Ambos estão aqui
/// como teste, junto das três brechas que a regra escrita ainda tinha.
void main() {
  late Banco banco;
  final agora = DateTime.utc(2026, 8, 29, 12);

  Future<void> sembrar({
    EstadoDoVideo estado = EstadoDoVideo.aprovado,
    Aptidao aptidao = Aptidao.ok,
    bool perfilAtivo = true,
  }) async {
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
            ativo: Value(perfilAtivo),
          ),
        );
    await banco
        .into(banco.videos)
        .insert(
          VideosCompanion.insert(
            id: 'v1',
            youtubeId: 'aaaaaaaaaaa',
            titulo: 'Coelho',
            thumbUrl: 'https://i2.ytimg.com/vi/aaaaaaaaaaa/hqdefault.jpg',
            aptidao: Value(aptidao),
          ),
        );
    await banco
        .into(banco.videosDaFamilia)
        .insert(
          VideosDaFamiliaCompanion.insert(
            id: 'fv1',
            familiaId: 'f1',
            videoId: 'v1',
            estado: estado,
            criadoEm: agora,
          ),
        );
  }

  /// Segundo vídeo, aprovado e apto, fora de qualquer coleção.
  Future<void> segundoVideo() async {
    await banco
        .into(banco.videos)
        .insert(
          VideosCompanion.insert(
            id: 'v2',
            youtubeId: 'bbbbbbbbbbb',
            titulo: 'Gato',
            thumbUrl: 'https://i4.ytimg.com/vi/bbbbbbbbbbb/hqdefault.jpg',
            aptidao: const Value(Aptidao.ok),
          ),
        );
    await banco
        .into(banco.videosDaFamilia)
        .insert(
          VideosDaFamiliaCompanion.insert(
            id: 'fv2',
            familiaId: 'f1',
            videoId: 'v2',
            estado: EstadoDoVideo.aprovado,
            criadoEm: agora,
          ),
        );
  }

  Future<void> colecaoCom(String videoId) async {
    await banco
        .into(banco.colecoes)
        .insert(
          ColecoesCompanion.insert(id: 'c1', familiaId: 'f1', nome: 'Bichos'),
        );
    await banco
        .into(banco.itensDaColecao)
        .insert(
          ItensDaColecaoCompanion.insert(colecaoId: 'c1', videoId: videoId),
        );
    await banco
        .into(banco.acessosDoPerfil)
        .insert(
          AcessosDoPerfilCompanion.insert(perfilId: 'p1', colecaoId: 'c1'),
        );
  }

  setUp(() => banco = Banco(NativeDatabase.memory()));
  tearDown(() => banco.close());

  group('permissão e aptidão', () {
    test('aprovado e apto é visível', () async {
      await sembrar();
      expect(await banco.idsVisiveis('p1'), {'v1'});
    });

    test('pendente não é visível', () async {
      await sembrar(estado: EstadoDoVideo.pendente);
      expect(await banco.idsVisiveis('p1'), isEmpty);
    });

    test('VAZAMENTO 1: bloqueado não pode voltar por nenhuma tela', () async {
      // "Continuar assistindo" lia o histórico direto e mostrava vídeo já
      // bloqueado. Passando pela regra, o bloqueio vale para toda tela.
      await sembrar(estado: EstadoDoVideo.bloqueado);
      expect(await banco.idsVisiveis('p1'), isEmpty);
    });

    test('sem embed não é visível mesmo aprovado', () async {
      await sembrar(aptidao: Aptidao.semEmbed);
      expect(await banco.idsVisiveis('p1'), isEmpty);
    });

    test('não verificado não é visível — aprovar não basta', () async {
      await sembrar(aptidao: Aptidao.naoVerificado);
      expect(await banco.idsVisiveis('p1'), isEmpty);
    });

    test('vídeo de outra família não vaza', () async {
      await sembrar();
      await banco
          .into(banco.familias)
          .insert(
            FamiliasCompanion.insert(
              id: 'f2',
              nome: 'Vizinho',
              criadaEm: agora,
            ),
          );
      await banco
          .into(banco.perfisDeCrianca)
          .insert(
            PerfisDeCriancaCompanion.insert(
              id: 'p2',
              familiaId: 'f2',
              nome: 'Bia',
            ),
          );
      expect(await banco.idsVisiveis('p2'), isEmpty);
    });
  });

  group('coleções liberadas', () {
    test('perfil sem acesso configurado vê tudo que está aprovado', () async {
      await sembrar();
      await segundoVideo();
      expect(await banco.idsVisiveis('p1'), {'v1', 'v2'});
    });

    test(
      'VAZAMENTO 2: com acesso configurado, só o da coleção aparece',
      () async {
        // A linha de coleção lia CollectionItem direto e mostrava vídeo
        // bloqueado depois de já estar na coleção.
        await sembrar();
        await segundoVideo();
        await colecaoCom('v1');
        expect(await banco.idsVisiveis('p1'), {'v1'});
      },
    );

    test('bloquear vence a coleção liberada', () async {
      await sembrar(estado: EstadoDoVideo.bloqueado);
      await colecaoCom('v1');
      expect(await banco.idsVisiveis('p1'), isEmpty);
    });
  });

  group('exclusão marcada — o que a regra da spec não conferia', () {
    test('permissão excluída deixa de valer', () async {
      await sembrar();
      await (banco.update(banco.videosDaFamilia)
            ..where((t) => t.id.equals('fv1')))
          .write(VideosDaFamiliaCompanion(deletadoEm: Value(agora)));
      expect(await banco.idsVisiveis('p1'), isEmpty);
    });

    test('vídeo excluído do catálogo some', () async {
      await sembrar();
      await (banco.update(banco.videos)..where((t) => t.id.equals('v1'))).write(
        VideosCompanion(deletadoEm: Value(agora)),
      );
      expect(await banco.idsVisiveis('p1'), isEmpty);
    });

    test('item removido da coleção deixa de liberar', () async {
      await sembrar();
      await segundoVideo();
      await colecaoCom('v1');
      await (banco.update(banco.itensDaColecao)
            ..where((t) => t.videoId.equals('v1')))
          .write(ItensDaColecaoCompanion(deletadoEm: Value(agora)));
      // Sobrou acesso a uma coleção, então a restrição continua valendo —
      // e nada mais está dentro dela.
      expect(await banco.idsVisiveis('p1'), isEmpty);
    });

    test('coleção excluída deixa de liberar', () async {
      await sembrar();
      await colecaoCom('v1');
      await (banco.update(banco.colecoes)..where((t) => t.id.equals('c1')))
          .write(ColecoesCompanion(deletadoEm: Value(agora)));
      expect(await banco.idsVisiveis('p1'), isEmpty);
    });
  });

  group('perfil', () {
    test('perfil inativo não vê nada', () async {
      await sembrar(perfilAtivo: false);
      expect(await banco.idsVisiveis('p1'), isEmpty);
    });

    test('perfil inexistente não vê nada', () async {
      await sembrar();
      expect(await banco.idsVisiveis('fantasma'), isEmpty);
    });
  });

  group('as três portas concordam entre si', () {
    test('visivel() e videosVisiveis() seguem idsVisiveis()', () async {
      await sembrar();
      await segundoVideo();
      await colecaoCom('v1');

      expect(await banco.visivel('p1', 'v1'), isTrue);
      expect(await banco.visivel('p1', 'v2'), isFalse);

      final registros = await banco.videosVisiveis('p1');
      expect(registros.map((v) => v.id), ['v1']);
      expect(registros.single.titulo, 'Coelho');
    });
  });
}
