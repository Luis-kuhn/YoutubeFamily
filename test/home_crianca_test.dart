import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/dados/banco.dart';
import 'package:safeyoutube/dados/enums.dart';

/// Testes das consultas que alimentam a home do modo criança — §11.2.
///
/// Mesmo padrão de teste da §8: cada seção precisa respeitar a regra de
/// visibilidade, não ler o banco por conta própria.
void main() {
  late Banco banco;
  final agora = DateTime.utc(2026, 8, 30, 12);

  Future<void> sembrarFamiliaEPerfil() async {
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

  Future<void> sembrarVideo(
    String id, {
    EstadoDoVideo estado = EstadoDoVideo.aprovado,
    Aptidao aptidao = Aptidao.ok,
  }) async {
    await banco
        .into(banco.videos)
        .insert(
          VideosCompanion.insert(
            id: id,
            youtubeId: '${id}yyyyyyyyy'.substring(0, 11),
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
    await sembrarFamiliaEPerfil();
  });
  tearDown(() => banco.close());

  group('colecoesComVideos', () {
    test('sem coleção nenhuma, devolve lista vazia', () async {
      await sembrarVideo('v1');
      expect(
        await banco.colecoesComVideos(perfilId: 'p1', familiaId: 'f1'),
        isEmpty,
      );
    });

    test('coleção com vídeo visível aparece', () async {
      await sembrarVideo('v1');
      await banco
          .into(banco.colecoes)
          .insert(
            ColecoesCompanion.insert(id: 'c1', familiaId: 'f1', nome: 'Bichos'),
          );
      await banco
          .into(banco.itensDaColecao)
          .insert(
            ItensDaColecaoCompanion.insert(colecaoId: 'c1', videoId: 'v1'),
          );

      final resultado = await banco.colecoesComVideos(
        perfilId: 'p1',
        familiaId: 'f1',
      );
      expect(resultado, hasLength(1));
      expect(resultado.single.colecao.nome, 'Bichos');
      expect(resultado.single.videos.single.id, 'v1');
    });

    test('VAZAMENTO 2 revisitado: coleção com vídeo bloqueado depois não '
        'aparece', () async {
      await sembrarVideo('v1', estado: EstadoDoVideo.pendente);
      await banco
          .into(banco.colecoes)
          .insert(
            ColecoesCompanion.insert(id: 'c1', familiaId: 'f1', nome: 'Bichos'),
          );
      await banco
          .into(banco.itensDaColecao)
          .insert(
            ItensDaColecaoCompanion.insert(colecaoId: 'c1', videoId: 'v1'),
          );

      // Coleção existe e tem o item, mas o vídeo não está aprovado —
      // a coleção some inteira, não aparece vazia.
      expect(
        await banco.colecoesComVideos(perfilId: 'p1', familiaId: 'f1'),
        isEmpty,
      );
    });

    test('perfil com acesso restrito só vê a coleção liberada', () async {
      await sembrarVideo('v1');
      await sembrarVideo('v2');
      await banco
          .into(banco.colecoes)
          .insert(
            ColecoesCompanion.insert(
              id: 'c1',
              familiaId: 'f1',
              nome: 'Liberada',
            ),
          );
      await banco
          .into(banco.colecoes)
          .insert(
            ColecoesCompanion.insert(
              id: 'c2',
              familiaId: 'f1',
              nome: 'Trancada',
            ),
          );
      await banco
          .into(banco.itensDaColecao)
          .insert(
            ItensDaColecaoCompanion.insert(colecaoId: 'c1', videoId: 'v1'),
          );
      await banco
          .into(banco.itensDaColecao)
          .insert(
            ItensDaColecaoCompanion.insert(colecaoId: 'c2', videoId: 'v2'),
          );
      await banco
          .into(banco.acessosDoPerfil)
          .insert(
            AcessosDoPerfilCompanion.insert(perfilId: 'p1', colecaoId: 'c1'),
          );

      final resultado = await banco.colecoesComVideos(
        perfilId: 'p1',
        familiaId: 'f1',
      );
      expect(resultado.map((c) => c.colecao.nome), ['Liberada']);
    });
  });

  group('continuarAssistindo', () {
    test('sem histórico, devolve lista vazia', () async {
      await sembrarVideo('v1');
      expect(await banco.continuarAssistindo('p1'), isEmpty);
    });

    test('vídeo com evento não concluído aparece', () async {
      await sembrarVideo('v1');
      await banco
          .into(banco.eventosDeReproducao)
          .insert(
            EventosDeReproducaoCompanion.insert(
              id: 'e1',
              perfilId: 'p1',
              videoId: 'v1',
              iniciadoEm: agora,
            ),
          );
      final resultado = await banco.continuarAssistindo('p1');
      expect(resultado.single.id, 'v1');
    });

    test('vídeo concluído não entra em continuar assistindo', () async {
      await sembrarVideo('v1');
      await banco
          .into(banco.eventosDeReproducao)
          .insert(
            EventosDeReproducaoCompanion.insert(
              id: 'e1',
              perfilId: 'p1',
              videoId: 'v1',
              iniciadoEm: agora,
              concluido: const Value(true),
            ),
          );
      expect(await banco.continuarAssistindo('p1'), isEmpty);
    });

    test('VAZAMENTO 1 revisitado: vídeo bloqueado depois de assistido some do '
        'continuar assistindo', () async {
      await sembrarVideo('v1');
      await banco
          .into(banco.eventosDeReproducao)
          .insert(
            EventosDeReproducaoCompanion.insert(
              id: 'e1',
              perfilId: 'p1',
              videoId: 'v1',
              iniciadoEm: agora,
            ),
          );
      await banco
          .update(banco.videosDaFamilia)
          .write(
            const VideosDaFamiliaCompanion(
              estado: Value(EstadoDoVideo.bloqueado),
            ),
          );

      expect(await banco.continuarAssistindo('p1'), isEmpty);
    });

    test('mesmo vídeo com dois eventos aparece só uma vez', () async {
      await sembrarVideo('v1');
      await banco
          .into(banco.eventosDeReproducao)
          .insert(
            EventosDeReproducaoCompanion.insert(
              id: 'e1',
              perfilId: 'p1',
              videoId: 'v1',
              iniciadoEm: agora,
            ),
          );
      await banco
          .into(banco.eventosDeReproducao)
          .insert(
            EventosDeReproducaoCompanion.insert(
              id: 'e2',
              perfilId: 'p1',
              videoId: 'v1',
              iniciadoEm: agora.add(const Duration(minutes: 5)),
            ),
          );
      expect(await banco.continuarAssistindo('p1'), hasLength(1));
    });
  });
}
