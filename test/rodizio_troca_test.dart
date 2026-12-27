import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/dados/banco.dart';
import 'package:safeyoutube/dados/enums.dart';
import 'package:safeyoutube/troca/exportador.dart';
import 'package:safeyoutube/troca/formato.dart';
import 'package:safeyoutube/troca/importador_de_catalogo.dart';
import 'package:safeyoutube/troca/partes.dart';
import 'package:safeyoutube/troca/validador.dart';

/// O rodízio na troca de catálogo — docs/rodizio-automatico.md, §4.2.
///
/// Só a configuração viaja; a prateleira é calculada. O teste que importa
/// é o de ida e volta: a TV da avó mostra os MESMOS vídeos que o tablet.
void main() {
  const familia = 'f1';
  final agora = DateTime.utc(2026, 11, 21, 18);
  final antigo = DateTime.utc(2026, 10, 1, 12);

  group('validador', () {
    Object ler(String linha) {
      final lida = lerLinhaDeDados(1, linha);
      if (lida is Recusa) return lida;
      return validarLinha(lida as LinhaLida, agora: agora);
    }

    test('categoria sem as chaves vem sem rodízio', () {
      final r = ler('{"t":"colecao","id":"c1","nome":"Música","ordem":0}');
      expect(r, isA<RegistroDeColecao>());
      expect((r as RegistroDeColecao).rodizioPorVez, isNull);
      expect(r.rodizioDia, 1);
    });

    test('categoria com rodízio é lida inteira', () {
      final r = ler(
        '{"t":"colecao","id":"c1","nome":"Música","ordem":0,'
        '"rodizioPorVez":8,"rodizioDia":3,'
        '"rodizioDesde":"2026-11-02T12:00:00.000Z"}',
      );
      expect(r, isA<RegistroDeColecao>());
      final c = r as RegistroDeColecao;
      expect(c.rodizioPorVez, 8);
      expect(c.rodizioDia, 3);
      expect(c.rodizioDesde, DateTime.utc(2026, 11, 2, 12));
    });

    test('valores absurdos são recusados', () {
      for (final linha in [
        '{"t":"colecao","id":"c1","nome":"X","rodizioPorVez":0}',
        '{"t":"colecao","id":"c1","nome":"X","rodizioPorVez":9999}',
        '{"t":"colecao","id":"c1","nome":"X","rodizioPorVez":8,'
            '"rodizioDia":9}',
        '{"t":"colecao","id":"c1","nome":"X","rodizioPorVez":"8"}',
      ]) {
        expect(ler(linha), isA<Recusa>(), reason: linha);
      }
    });

    test('categoria sem rodízio não ganha chave nenhuma no arquivo', () {
      const sem = RegistroDeColecao(id: 'c1', nome: 'X', ordem: 0);
      expect(sem.proprios.keys, isNot(contains('rodizioPorVez')));
    });
  });

  test('ida e volta: a prateleira é a mesma dos dois lados', () async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    Future<Banco> banco() async {
      final b = Banco(NativeDatabase.memory());
      await b
          .into(b.familias)
          .insert(
            FamiliasCompanion.insert(
              id: familia,
              nome: 'Casa',
              criadaEm: antigo,
            ),
          );
      return b;
    }

    final de = await banco();
    final para = await banco();
    addTearDown(de.close);
    addTearDown(para.close);

    await de
        .into(de.perfisDeCrianca)
        .insert(
          PerfisDeCriancaCompanion.insert(
            id: 'p-helo',
            familiaId: familia,
            nome: 'Heloisa',
            atualizadoEm: Value(antigo),
          ),
        );
    final musica = await de.criarColecao(familiaId: familia, nome: 'Música');
    for (var i = 0; i < 10; i++) {
      final yt = 'video${i.toString().padLeft(2, '0')}abcd';
      await de
          .into(de.videos)
          .insert(
            VideosCompanion.insert(
              id: 'v$i',
              youtubeId: yt,
              titulo: 'Vídeo $i',
              thumbUrl: 'https://i.ytimg.com/vi/$yt/hqdefault.jpg',
              aptidao: const Value(Aptidao.ok),
              atualizadoEm: Value(antigo),
            ),
          );
      await de
          .into(de.videosDaFamilia)
          .insert(
            VideosDaFamiliaCompanion.insert(
              id: 'fv$i',
              familiaId: familia,
              videoId: 'v$i',
              estado: EstadoDoVideo.aprovado,
              aprovadoEm: Value(antigo),
              criadoEm: antigo,
              atualizadoEm: Value(antigo),
            ),
          );
      await de.porNaColecao(colecaoId: musica, videoId: 'v$i', agora: antigo);
    }
    await de.definirRodizio(
      colecaoId: musica,
      porVez: 3,
      dia: 4,
      agora: antigo,
    );

    final texto = await Exportador(de).texto(familiaId: familia, agora: agora);
    final montador = MontadorDePartes(esquemaLocal: para.schemaVersion);
    expect(montador.aceitar(texto), isA<ParteAceita>());
    final importador = ImportadorDeCatalogo(banco: para);
    final conferencia = await importador.conferir(
      montador.corpo() as List<String>,
      familiaId: familia,
      agora: agora,
    );
    expect(conferencia.recusas, isEmpty);
    await importador.aplicar(conferencia, familiaId: familia, agora: agora);

    final colecao = (await para.colecoesDaFamilia(familia)).single;
    expect(colecao.rodizioPorVez, 3);
    expect(colecao.rodizioDia, 4);

    Future<Set<String>> yt(Banco b, DateTime quando) async {
      final ids = await b.idsVisiveis('p-helo', agora: quando);
      return (await (b.select(
        b.videos,
      )..where((v) => v.id.isIn(ids))).get()).map((v) => v.youtubeId).toSet();
    }

    for (var s = 0; s < 5; s++) {
      final quando = DateTime(2026, 11, 23 + 7 * s, 9);
      final la = await yt(de, quando);
      expect(la, hasLength(3), reason: 'semana $s');
      expect(await yt(para, quando), la, reason: 'semana $s');
    }
  });
}
