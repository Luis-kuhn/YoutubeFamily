import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/troca/formato.dart';
import 'package:safeyoutube/troca/partes.dart';
import 'package:safeyoutube/troca/pasta_de_troca.dart';

/// O arquivo no disco — §7 do plano.
///
/// O conteúdo já é guardado pelos testes de formato e de importação. O que
/// sobra para cá é o que o disco acrescenta: o nome, a ordem da lista, e o
/// arquivo estranho que tem que virar frase em vez de exceção.
void main() {
  late Directory temporaria;
  late PastaDeTroca pasta;

  setUp(() async {
    temporaria = await Directory.systemTemp.createTemp('troca_');
    pasta = PastaDeTroca(temporaria);
  });

  tearDown(() async {
    await temporaria.delete(recursive: true);
  });

  String catalogo(List<String> linhas) => [
    linhaDeCabecalho(
      Cabecalho(
        esquema: 3,
        gerado: DateTime.utc(2026, 9, 6),
        registros: linhas.length,
        soma: somaDe(linhas),
      ),
    ),
    ...linhas,
  ].join('\n');

  test(
    'o nome leva a data local, e a ida e volta não muda um caractere',
    () async {
      // Título com tudo que costuma estragar no caminho: acento, aspas,
      // emoji e barra invertida.
      final texto = catalogo([
        r'{"t":"colecao","id":"c1","nome":"Músicas \"da vó\" 🐔 \\o/","atualizadoEm":"2026-09-05T12:00:00Z"}',
      ]);

      final salvo = await pasta.salvar(
        texto,
        agora: DateTime(2026, 9, 6, 23, 30),
      );
      expect(salvo.uri.pathSegments.last, 'safeyoutube-2026-09-06.txt');

      final lista = await pasta.listar();
      expect(lista.single.nome, 'safeyoutube-2026-09-06.txt');
      expect(await pasta.ler(lista.single), texto);
    },
  );

  test('salvar de novo no mesmo dia substitui, sem deixar rascunho', () async {
    final dia = DateTime(2026, 9, 6, 10);
    await pasta.salvar('primeiro', agora: dia);
    await pasta.salvar('segundo', agora: dia);

    final nomes = temporaria.listSync().map((e) => e.uri.pathSegments.last);
    expect(nomes, ['safeyoutube-2026-09-06.txt']);
    expect(await pasta.ler((await pasta.listar()).single), 'segundo');
  });

  test('a lista traz só .txt, o mais recente primeiro', () async {
    final velho = File('${temporaria.path}/velho.txt')..writeAsStringSync('a');
    velho.setLastModifiedSync(DateTime(2026, 9, 1));
    final novo = File('${temporaria.path}/NOVO.TXT')..writeAsStringSync('b');
    novo.setLastModifiedSync(DateTime(2026, 9, 5));
    File('${temporaria.path}/foto.jpg').writeAsStringSync('c');
    File('${temporaria.path}/meio.txt.parcial').writeAsStringSync('d');
    Directory('${temporaria.path}/pasta.txt').createSync();

    final nomes = (await pasta.listar()).map((a) => a.nome);
    expect(nomes, ['NOVO.TXT', 'velho.txt']);
  });

  test('link simbólico não entra na lista', () async {
    final fora = await Directory.systemTemp.createTemp('fora_');
    addTearDown(() => fora.delete(recursive: true));
    File('${fora.path}/segredo.txt').writeAsStringSync('não é daqui');
    Link('${temporaria.path}/atalho.txt')
        .createSync('${fora.path}/segredo.txt');

    expect(await pasta.listar(), isEmpty);
  });

  test('pasta que ainda não existe é lista vazia, e salvar cria ela', () async {
    final nova = PastaDeTroca(Directory('${temporaria.path}/files'));
    expect(await nova.listar(), isEmpty);

    await nova.salvar('x', agora: DateTime(2026, 9, 6));
    expect((await nova.listar()).single.nome, 'safeyoutube-2026-09-06.txt');
  });

  group('arquivo estranho vira frase, nunca exceção', () {
    test('grande demais é recusado sem ser lido', () async {
      // Arquivo esparso: ocupa nada no disco, mas diz ter o tamanho.
      final enorme = File('${temporaria.path}/enorme.txt');
      final acesso = enorme.openSync(mode: FileMode.write);
      acesso.truncateSync(PastaDeTroca.limiteDeBytes + 1);
      acesso.closeSync();

      final lido = await pasta.ler((await pasta.listar()).single);
      expect(lido, isA<Recusa>());
      expect((lido as Recusa).motivo, contains('grande demais'));
    });

    test('binário que não é UTF-8 é recusado', () async {
      File('${temporaria.path}/foto.txt')
          .writeAsBytesSync([0xFF, 0xD8, 0xFF, 0xE0]);

      final lido = await pasta.ler((await pasta.listar()).single);
      expect(lido, isA<Recusa>());
      expect((lido as Recusa).motivo, contains('não é texto'));
    });

    test('arquivo que sumiu entre listar e abrir é recusado', () async {
      final arquivo = File('${temporaria.path}/sumiu.txt')
        ..writeAsStringSync('x');
      final listado = (await pasta.listar()).single;
      arquivo.deleteSync();

      expect(await pasta.ler(listado), isA<Recusa>());
    });
  });

  test('salvo pelo Bloco de Notas (BOM e CRLF) ainda é aceito', () async {
    // O Windows grava UTF-8 com BOM e quebra de linha \r\n. Quem abriu o
    // arquivo só para olhar e salvou não pode ter estragado ele.
    final texto = catalogo([
      '{"t":"colecao","id":"c1","nome":"Músicas","atualizadoEm":"2026-09-05T12:00:00Z"}',
    ]);
    File('${temporaria.path}/editado.txt')
        .writeAsStringSync('\uFEFF${texto.replaceAll('\n', '\r\n')}\r\n');

    final lido = await pasta.ler((await pasta.listar()).single);
    final montador = MontadorDePartes(esquemaLocal: 3);
    expect(montador.aceitar(lido as String), isA<ParteAceita>());
    expect(montador.corpo(), isA<List<String>>());
  });
}
