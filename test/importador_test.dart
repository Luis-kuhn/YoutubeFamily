import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:safeyoutube/dados/banco.dart';
import 'package:safeyoutube/dados/enums.dart';
import 'package:safeyoutube/ingestao/cliente_youtube.dart';
import 'package:safeyoutube/ingestao/importador.dart';

void main() {
  const bom = 'dQw4w9WgXcQ';
  const outro = 'jNQXAC9IVRw';
  late Banco banco;

  String json200(String titulo) => jsonEncode({
    'title': titulo,
    'author_name': 'Canal',
    'thumbnail_url': 'https://i2.ytimg.com/vi/x/hqdefault.jpg',
  });

  Importador comRespostas(Map<String, http.Response> porId) {
    return Importador(
      banco: banco,
      cliente: ClienteYoutube(
        http_: MockClient((req) async {
          final alvo = req.url.queryParameters['url'] ?? '';
          for (final e in porId.entries) {
            if (alvo.contains(e.key)) return e.value;
          }
          return http.Response('', 404);
        }),
        esperaEntreRequisicoes: Duration.zero,
      ),
    );
  }

  setUp(() async {
    banco = Banco(NativeDatabase.memory());
    await banco
        .into(banco.familias)
        .insert(
          FamiliasCompanion.insert(
            id: 'f1',
            nome: 'Casa',
            criadaEm: DateTime.utc(2026),
          ),
        );
  });
  tearDown(() => banco.close());

  group('importar um vídeo', () {
    test('entra no catálogo como PENDENTE', () async {
      final i = comRespostas({bom: http.Response(json200('Coelho'), 200)});
      final r = await i.importar('https://youtu.be/$bom', familiaId: 'f1');

      expect(r.importado, isTrue);
      final v = await banco.select(banco.videos).getSingle();
      expect(v.titulo, 'Coelho');
      final fv = await banco.select(banco.videosDaFamilia).getSingle();
      expect(fv.estado, EstadoDoVideo.pendente);
      expect(fv.aprovadoEm, isNull);
    });

    test('A INVARIANTE: importar nunca deixa o vídeo apto', () async {
      // Se o import escrevesse OK, o vídeo ficaria a um clique de "aprovar"
      // da criança, sem nunca ter passado pelo pré-voo.
      final i = comRespostas({bom: http.Response(json200('Coelho'), 200)});
      await i.importar(bom, familiaId: 'f1');
      final v = await banco.select(banco.videos).getSingle();
      expect(v.aptidao, Aptidao.naoVerificado);
    });

    test('canal de confiança entra PENDENTE e marcado, não APROVADO', () async {
      // Entrar APROVADO com a aptidão não verificada era a armadilha de
      // `filas_do_pai_test`: invisível para a criança e fora de todas as
      // filas do pai. Quem promove é o pré-voo, como em qualquer vídeo.
      await banco
          .into(banco.fontes)
          .insert(
            FontesCompanion.insert(
              id: 'canal',
              familiaId: 'f1',
              tipo: TipoDeFonte.canal,
              youtubeId: 'UCxxxxxxxxxxxxxxxxxxxxxx',
              urlOriginal: 'x',
              autoAprovar: const Value(true),
              criadoEm: DateTime.utc(2026),
            ),
          );
      final i = comRespostas({bom: http.Response(json200('Coelho'), 200)});
      await i.importar(
        bom,
        familiaId: 'f1',
        fonteId: 'canal',
        autoAprovar: true,
      );

      final fv = await banco.select(banco.videosDaFamilia).getSingle();
      expect(fv.estado, EstadoDoVideo.pendente);
      expect(fv.liberadoSozinho, isTrue);
      expect(fv.aprovadoEm, isNull);
      expect((await banco.pendentes('f1')).map((i) => i.permissao.id), [fv.id]);
      expect(await banco.paraRevisar('f1'), isEmpty);

      await banco
          .into(banco.perfisDeCrianca)
          .insert(
            PerfisDeCriancaCompanion.insert(
              id: 'p1',
              familiaId: 'f1',
              nome: 'Ana',
            ),
          );
      expect(await banco.idsVisiveis('p1'), isEmpty);
    });

    test('sem fonte não há em quem confiar: autoAprovar é ignorado', () async {
      final i = comRespostas({bom: http.Response(json200('Coelho'), 200)});
      await i.importar(bom, familiaId: 'f1', autoAprovar: true);

      final fv = await banco.select(banco.videosDaFamilia).getSingle();
      expect(fv.estado, EstadoDoVideo.pendente);
      expect(fv.liberadoSozinho, isFalse);
    });
  });

  group('recolar o mesmo link não pode desfazer decisão', () {
    test('vídeo já aprovado não volta para pendentes', () async {
      final i = comRespostas({bom: http.Response(json200('Coelho'), 200)});
      await i.importar(bom, familiaId: 'f1');
      await banco
          .update(banco.videosDaFamilia)
          .write(
            const VideosDaFamiliaCompanion(
              estado: Value(EstadoDoVideo.aprovado),
            ),
          );
      await i.importar(bom, familiaId: 'f1');

      final fv = await banco.select(banco.videosDaFamilia).getSingle();
      expect(fv.estado, EstadoDoVideo.aprovado);
    });

    test('vídeo bloqueado não é desbloqueado por recolagem', () async {
      final i = comRespostas({bom: http.Response(json200('Coelho'), 200)});
      await i.importar(bom, familiaId: 'f1');
      await banco
          .update(banco.videosDaFamilia)
          .write(
            const VideosDaFamiliaCompanion(
              estado: Value(EstadoDoVideo.bloqueado),
            ),
          );
      await i.importar(bom, familiaId: 'f1');

      final fv = await banco.select(banco.videosDaFamilia).getSingle();
      expect(fv.estado, EstadoDoVideo.bloqueado);
    });

    test('não duplica o vídeo no catálogo', () async {
      final i = comRespostas({bom: http.Response(json200('Coelho'), 200)});
      await i.importar('https://youtu.be/$bom', familiaId: 'f1');
      await i.importar('https://www.youtube.com/watch?v=$bom', familiaId: 'f1');
      expect((await banco.select(banco.videos).get()).length, 1);
    });
  });

  group('evolução da aptidão ao reconsultar', () {
    test('oEmbed não rebaixa um OK já conquistado no pré-voo', () {
      expect(
        Importador.aptidaoResultante(Aptidao.ok, Aptidao.naoVerificado),
        Aptidao.ok,
      );
    });

    test('mas falha definitiva derruba o OK', () {
      expect(
        Importador.aptidaoResultante(Aptidao.ok, Aptidao.indisponivel),
        Aptidao.indisponivel,
      );
      expect(
        Importador.aptidaoResultante(Aptidao.ok, Aptidao.semEmbed),
        Aptidao.semEmbed,
      );
    });

    test('primeiro contato adota o que veio', () {
      expect(
        Importador.aptidaoResultante(null, Aptidao.naoVerificado),
        Aptidao.naoVerificado,
      );
    });
  });

  group('nada some em silêncio — §13.4', () {
    test('404 vira linha no catálogo com o motivo', () async {
      final i = comRespostas({bom: http.Response('', 404)});
      final r = await i.importar(bom, familiaId: 'f1');

      expect(r.importado, isFalse);
      final v = await banco.select(banco.videos).getSingle();
      expect(v.aptidao, Aptidao.indisponivel);
      expect(v.motivoInapto, isNotNull);

      expect(await banco.pendentes('f1'), isEmpty);
      expect((await banco.naoFoiPossivel('f1')).single.video.id, v.id);
    });

    test('vídeo bom aparece em pendentes, não em não-foi-possível', () async {
      final i = comRespostas({bom: http.Response(json200('Coelho'), 200)});
      await i.importar(bom, familiaId: 'f1');
      expect((await banco.pendentes('f1')).length, 1);
      expect(await banco.naoFoiPossivel('f1'), isEmpty);
    });
  });

  group('encaminhamento por tipo de link', () {
    test('link ambíguo pede a pergunta em vez de decidir', () async {
      final i = comRespostas({bom: http.Response(json200('Coelho'), 200)});
      final r = await i.importar(
        'https://www.youtube.com/watch?v=$bom&list=PLabc',
        familiaId: 'f1',
      );
      expect(r.precisaPerguntar, isTrue);
      expect(await banco.select(banco.videos).get(), isEmpty);
    });

    test('canal é encaminhado para cadastro de fonte', () async {
      final i = comRespostas({});
      final r = await i.importar(
        'https://www.youtube.com/@GalinhaPintadinha',
        familiaId: 'f1',
      );
      expect(r.ehFonte, isTrue);
      expect(r.importado, isFalse);
    });

    test('link inválido devolve motivo legível', () async {
      final i = comRespostas({});
      final r = await i.importar('https://vimeo.com/1', familiaId: 'f1');
      expect(r.motivo, contains('vimeo.com'));
    });
  });

  group('colagem em massa — §6.2', () {
    test('importa várias linhas e ignora repetidas e vazias', () async {
      final i = comRespostas({
        bom: http.Response(json200('Coelho'), 200),
        outro: http.Response(json200('Zoológico'), 200),
      });

      final texto =
          '''
https://youtu.be/$bom

https://www.youtube.com/watch?v=$outro
https://youtu.be/$bom
''';
      final rs = await i.importarColagem(texto, familiaId: 'f1').toList();

      // A linha repetida some antes de virar requisição: colar a mesma URL
      // duas vezes não gasta duas idas ao YouTube.
      expect(rs.length, 2);
      expect(rs.where((r) => r.importado).length, 2);
      expect((await banco.select(banco.videos).get()).length, 2);
    });

    test('uma linha ruim não derruba as boas', () async {
      final i = comRespostas({bom: http.Response(json200('Coelho'), 200)});
      final rs = await i
          .importarColagem(
            'https://youtu.be/$bom\nlixo aqui\nhttps://vimeo.com/1',
            familiaId: 'f1',
          )
          .toList();

      expect(rs.where((r) => r.importado).length, 1);
      expect(rs.where((r) => !r.importado).length, 2);
    });

    test('ponto-e-vírgula separa igual a quebra de linha', () async {
      final i = comRespostas({
        bom: http.Response(json200('Coelho'), 200),
        outro: http.Response(json200('Zoológico'), 200),
      });

      // O caso real: no controle da TV não se digita quebra de linha, então
      // o pai cola tudo grudado num campo só.
      final rs = await i
          .importarColagem(
            'https://youtu.be/$bom;https://youtu.be/$outro',
            familiaId: 'f1',
          )
          .toList();

      expect(rs.length, 2);
      expect(rs.where((r) => r.importado).length, 2);
      expect((await banco.select(banco.videos).get()).length, 2);
    });

    test('os dois separadores misturados, com espaço sobrando', () async {
      final i = comRespostas({
        bom: http.Response(json200('Coelho'), 200),
        outro: http.Response(json200('Zoológico'), 200),
      });

      final rs = await i
          .importarColagem(
            ' https://youtu.be/$bom ; \n; https://youtu.be/$outro ;;\n ',
            familiaId: 'f1',
          )
          .toList();

      // Separador repetido e espaço em volta não viram linha vazia nem
      // requisição desperdiçada.
      expect(rs.length, 2);
      expect(rs.where((r) => r.importado).length, 2);
    });

    test('na colagem, &list=… não trava pedindo pergunta', () async {
      final i = comRespostas({bom: http.Response(json200('Coelho'), 200)});
      final rs = await i
          .importarColagem(
            'https://www.youtube.com/watch?v=$bom&list=PLabc',
            familiaId: 'f1',
          )
          .toList();
      expect(rs.single.precisaPerguntar, isFalse);
      expect(rs.single.importado, isTrue);
    });
  });
}
