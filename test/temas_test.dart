import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/auth/pin.dart';
import 'package:safeyoutube/dados/banco.dart';
import 'package:safeyoutube/kid/temas.dart';
import 'package:safeyoutube/main.dart';
import 'package:safeyoutube/telas/area_de_pais.dart';
import 'package:safeyoutube/telas/home_crianca.dart';
import 'package:safeyoutube/telas/temas_da_crianca.dart';
import 'package:safeyoutube/ui/modo_tv.dart';

/// Os temas de fundo da criança: o que fica gravado, o que a home mostra e
/// a tela de escolha — com uma galeria de mentira, numa pasta temporária.
/// O seletor de fotos de verdade (e a pasta do app) não rodam aqui.
class _GaleriaDeMentira extends FotosDeFundo {
  _GaleriaDeMentira(this.pasta);

  final Directory pasta;
  final escolhidas = <String>[];
  final apagadas = <String>[];

  @override
  bool get disponivel => true;

  // IO síncrono de propósito: dentro de um widget test, o IO assíncrono do
  // `dart:io` não termina sem `runAsync`.
  @override
  Future<String?> escolher(String perfilId) async {
    final nome = '$perfilId-${escolhidas.length}.png';
    File('${pasta.path}/$nome').writeAsBytesSync(_png);
    escolhidas.add(nome);
    return nome;
  }

  @override
  Future<File?> arquivo(String nome) async {
    final arquivo = File('${pasta.path}/$nome');
    return arquivo.existsSync() ? arquivo : null;
  }

  @override
  Future<void> apagar(String nome) async {
    apagadas.add(nome);
    final arquivo = File('${pasta.path}/$nome');
    if (arquivo.existsSync()) arquivo.deleteSync();
  }
}

/// Um PNG de 1×1.
final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGA'
  'hKmMIQAAAABJRU5ErkJggg==',
);

void main() {
  late Banco banco;
  late Directory pasta;
  final agora = DateTime.utc(2026, 12, 18, 12);
  final espaco = TemaDeFundo.porId('espaco')!;

  setUp(() async {
    banco = Banco(NativeDatabase.memory());
    pasta = Directory.systemTemp.createTempSync('fundos');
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
  });

  tearDown(() async {
    ModoTv.ativo.value = false;
    await banco.close();
    pasta.deleteSync(recursive: true);
  });

  group('os temas do app', () {
    test('cada tema tem fundo e miniatura, declarados no pubspec', () {
      final ids = [for (final t in temasDeFundo) t.id];
      expect(ids.toSet(), hasLength(ids.length), reason: 'id repetido');

      final pubspec = File('pubspec.yaml').readAsStringSync();
      final esperados = <String>{};
      for (final tema in temasDeFundo) {
        for (final arquivo in [tema.imagem, tema.miniatura]) {
          esperados.add(arquivo);
          expect(File(arquivo).existsSync(), isTrue, reason: arquivo);
          expect(pubspec, contains('- $arquivo\n'), reason: arquivo);
        }
      }
      // Nada sobrando: arquivo que nenhum tema usa só engordaria o APK.
      final naPasta = {
        for (final f in Directory('assets/temas').listSync(recursive: true))
          if (f is File) f.path,
      };
      expect(naPasta, esperados);
    });

    test('o gerar.sh e o app falam dos mesmos temas', () {
      final script = File('tool/temas/gerar.sh').readAsStringSync();
      final doScript = [
        for (final m in RegExp(
          r'^\d+\.jpg (\S+)$',
          multiLine: true,
        ).allMatches(script))
          m.group(1)!,
      ];
      expect(doScript, [for (final t in temasDeFundo) t.id]);
    });
  });

  group('no banco', () {
    Future<FundosGuardados> guardados(FotosDeFundo fotos) =>
        FundosGuardados.ler(banco, 'p1', fotos);

    test('sem nada escolhido, o cenário de sempre', () async {
      expect(await banco.fundoDoPerfil('p1'), isNull);
      expect((await guardados(const SemFotos())).atual, const FundoPadrao());
    });

    test('o tema escolhido é o fundo, e o Burrow volta ao de sempre', () async {
      await banco.escolherTemaDoPerfil('p1', 'espaco');
      expect((await guardados(const SemFotos())).atual, FundoDeTema(espaco));

      await banco.escolherTemaDoPerfil('p1', null);
      expect((await guardados(const SemFotos())).atual, const FundoPadrao());
    });

    test('a foto fica guardada quando a criança troca por um tema', () async {
      final galeria = _GaleriaDeMentira(pasta);
      final nome = (await galeria.escolher('p1'))!;
      expect(await banco.guardarFotoDoPerfil('p1', nome), isNull);
      var lido = await guardados(galeria);
      expect(lido.atual, isA<FundoDeFoto>());
      expect(lido.foto?.nome, nome);

      await banco.escolherTemaDoPerfil('p1', 'gatinhos');
      lido = await guardados(galeria);
      expect(lido.atual, FundoDeTema(TemaDeFundo.porId('gatinhos')!));
      expect(lido.foto?.nome, nome, reason: 'a foto continua à mão');

      await banco.usarFotoDoPerfil('p1');
      lido = await guardados(galeria);
      expect(lido.atual, FundoDeFoto(nome, File('x')));
    });

    test('foto nova devolve a anterior, para o arquivo ser apagado', () async {
      await banco.guardarFotoDoPerfil('p1', 'p1-0.png');
      expect(await banco.guardarFotoDoPerfil('p1', 'p1-1.png'), 'p1-0.png');
      expect(await banco.guardarFotoDoPerfil('p1', 'p1-1.png'), isNull);
    });

    test('usar a foto sem foto guardada não muda nada', () async {
      await banco.escolherTemaDoPerfil('p1', 'espaco');
      await banco.usarFotoDoPerfil('p1');
      final gravado = await banco.fundoDoPerfil('p1');
      expect(gravado!.usaFoto, isFalse);
      expect(gravado.tema, 'espaco');
    });

    test('tema que saiu do app e foto que sumiu viram o de sempre', () async {
      await banco.escolherTemaDoPerfil('p1', 'tema-que-nao-existe');
      expect((await guardados(const SemFotos())).atual, const FundoPadrao());

      // A foto em uso sumiu da pasta: vale o tema que estava antes.
      await banco.escolherTemaDoPerfil('p1', 'espaco');
      await banco.guardarFotoDoPerfil('p1', 'apagada.png');
      final lido = await guardados(_GaleriaDeMentira(pasta));
      expect(lido.atual, FundoDeTema(espaco));
      expect(lido.foto, isNull);
    });

    test('remover o perfil leva o fundo junto', () async {
      await banco.escolherTemaDoPerfil('p1', 'espaco');
      await banco.removerPerfil('p1');
      expect(await banco.fundoDoPerfil('p1'), isNull);
    });

    /// Os ajustes do aparelho como estavam na versão 12, com uma linha.
    void ajustesDaVersao12(dynamic bd) {
      bd.execute(
        'CREATE TABLE "ajustes_do_aparelho" ('
        '"id" TEXT NOT NULL, '
        '"esconder_barras" INTEGER NOT NULL DEFAULT 1 '
        'CHECK ("esconder_barras" IN (0, 1)), '
        '"volume_maximo" INTEGER NULL, '
        '"travar_no_app" INTEGER NOT NULL DEFAULT 0 '
        'CHECK ("travar_no_app" IN (0, 1)), '
        '"atalho_da_trava" INTEGER NOT NULL DEFAULT 0 '
        'CHECK ("atalho_da_trava" IN (0, 1)), '
        'PRIMARY KEY ("id"))',
      );
      bd.execute(
        "INSERT INTO ajustes_do_aparelho VALUES ('aparelho', 0, 30, 1, 1)",
      );
    }

    test(
      'quem vem da versão 12 ganha os fundos e a galeria bloqueada',
      () async {
        await banco.close();
        banco = Banco(
          NativeDatabase.memory(
            setup: (bd) {
              ajustesDaVersao12(bd);
              bd.execute('PRAGMA user_version = 12');
            },
          ),
        );
        final tabelas = await banco
            .customSelect(
              "SELECT name FROM sqlite_master WHERE name = 'fundos_dos_perfis'",
            )
            .get();
        expect(tabelas, hasLength(1));
        expect(await banco.galeriaLiberada(), isFalse);
        expect(await banco.atalhoDaTrava(), isTrue);
        expect(await banco.volumeMaximo(), 30);
      },
    );

    /// A tabela dos fundos como a versão 13 a criou: sem as colunas que a
    /// deixam viajar entre aparelhos.
    void fundosDaVersao13(dynamic bd) {
      bd.execute(
        'CREATE TABLE "fundos_dos_perfis" ('
        '"perfil_id" TEXT NOT NULL, '
        '"tema" TEXT NULL, '
        '"foto" TEXT NULL, '
        '"usa_foto" INTEGER NOT NULL DEFAULT 0 CHECK ("usa_foto" IN (0, 1)), '
        '"escolhido_em" INTEGER NOT NULL, '
        'PRIMARY KEY ("perfil_id"))',
      );
    }

    test('quem vem da versão 13 ganha a galeria, bloqueada', () async {
      await banco.close();
      banco = Banco(
        NativeDatabase.memory(
          setup: (bd) {
            ajustesDaVersao12(bd);
            fundosDaVersao13(bd);
            bd.execute('PRAGMA user_version = 13');
          },
        ),
      );
      expect(await banco.galeriaLiberada(), isFalse);
      await banco.definirGaleriaLiberada(true);
      expect(await banco.galeriaLiberada(), isTrue);
      expect(await banco.travarNoApp(), isTrue, reason: 'o resto fica');
    });

    test('quem vem da versão 14 tem o fundo pronto para viajar', () async {
      await banco.close();
      banco = Banco(
        NativeDatabase.memory(
          setup: (bd) {
            ajustesDaVersao12(bd);
            fundosDaVersao13(bd);
            bd.execute(
              "INSERT INTO fundos_dos_perfis VALUES ('p1', 'espaco', NULL, 0, 1700000000)",
            );
            bd.execute('PRAGMA user_version = 14');
          },
        ),
      );
      final linha = await banco.select(banco.fundosDosPerfis).getSingle();
      expect(linha.tema, 'espaco');
      expect(linha.deletadoEm, isNull);
      expect(
        linha.atualizadoEm,
        linha.escolhidoEm,
        reason: 'sem isto o fundo antigo perderia para qualquer outro aparelho',
      );
    });

    test('liberar a galeria não mexe nos outros ajustes', () async {
      expect(await banco.galeriaLiberada(), isFalse);
      await banco.definirVolumeMaximo(40);
      await banco.definirGaleriaLiberada(true);
      expect(await banco.galeriaLiberada(), isTrue);
      expect(await banco.volumeMaximo(), 40);
      await banco.definirGaleriaLiberada(false);
      expect(await banco.galeriaLiberada(), isFalse);
      expect(await banco.volumeMaximo(), 40);
    });
  });

  group('na tela', () {
    Future<PerfilDeCrianca> ana(WidgetTester tester) async =>
        (await tester.runAsync(
          () => (banco.select(
            banco.perfisDeCrianca,
          )..where((p) => p.id.equals('p1'))).getSingle(),
        ))!;

    Future<void> assentar(WidgetTester tester) async {
      for (var i = 0; i < 4; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 350));
      }
    }

    Future<void> montar(WidgetTester tester, Widget tela) async {
      tester.view.physicalSize = const Size(1600, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(home: tela));
      await assentar(tester);
    }

    Future<void> definirPin(WidgetTester tester, String pin) async {
      await tester.runAsync(() async {
        final gerado = await Pin.criarHash(pin);
        await banco.definirPin(hash: gerado.hash, salt: gerado.salt);
      });
    }

    /// Digita no teclado do PIN e deixa a conferência (num isolate à
    /// parte) terminar de verdade.
    Future<void> digitar(WidgetTester tester, String digitos) async {
      for (final d in digitos.split('')) {
        await tester.tap(find.text(d));
        await tester.pump();
      }
      for (var i = 0; i < 6; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 250)),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<FundoDoPerfil?> gravado(WidgetTester tester) async =>
        tester.runAsync<FundoDoPerfil?>(() => banco.fundoDoPerfil('p1'));

    String? asset(ImageProvider imagem) => switch (imagem) {
      ResizeImage(:final imageProvider) => asset(imageProvider),
      AssetImage(:final assetName) => assetName,
      _ => null,
    };

    /// O fundo que está cobrindo a tela agora — e não uma miniatura.
    Finder fundoDeAsset(String nome) => find.descendant(
      of: find.byType(FundoDaCrianca),
      matching: find.byWidgetPredicate(
        (w) => w is Image && asset(w.image) == nome,
      ),
    );

    Finder foco(String rotulo) => find.byWidgetPredicate(
      (w) => w is Focus && w.focusNode?.debugLabel == rotulo,
    );

    bool plaquinhas(WidgetTester tester) =>
        tester.widget<FundoEscolhido>(find.byType(FundoEscolhido)).ativo;

    testWidgets('a home abre com o tema da criança, e títulos com placa', (
      tester,
    ) async {
      await tester.runAsync(() => banco.escolherTemaDoPerfil('p1', 'espaco'));
      await montar(
        tester,
        HomeCrianca(banco: banco, perfil: await ana(tester)),
      );

      expect(fundoDeAsset(espaco.imagem), findsOneWidget);
      expect(fundoDeAsset('assets/cenarios/home.jpg'), findsNothing);
      expect(plaquinhas(tester), isTrue);
    });

    testWidgets('sem tema, a home é a de sempre, sem placas', (tester) async {
      await montar(
        tester,
        HomeCrianca(banco: banco, perfil: await ana(tester)),
      );

      expect(fundoDeAsset('assets/cenarios/home.jpg'), findsOneWidget);
      expect(plaquinhas(tester), isFalse);
    });

    testWidgets('Temas → Espaço → Voltar: a home fica com o espaço', (
      tester,
    ) async {
      await montar(
        tester,
        HomeCrianca(banco: banco, perfil: await ana(tester)),
      );

      await tester.tap(foco('topo-Temas'));
      await assentar(tester);
      expect(find.byType(TelaDeTemas), findsOneWidget);

      await tester.tap(find.text('Espaço'));
      await assentar(tester);
      expect((await gravado(tester))!.tema, 'espaco');
      // A própria tela de temas já mostra o escolhido.
      expect(fundoDeAsset(espaco.imagem), findsOneWidget);

      await tester.tap(find.text('Voltar'));
      await assentar(tester);
      expect(find.byType(TelaDeTemas), findsNothing);
      expect(fundoDeAsset(espaco.imagem), findsOneWidget);
      expect(plaquinhas(tester), isTrue);
    });

    testWidgets('o Burrow devolve o cenário de sempre', (tester) async {
      await tester.runAsync(() => banco.escolherTemaDoPerfil('p1', 'espaco'));
      await montar(
        tester,
        TelaDeTemas(banco: banco, perfil: await ana(tester)),
      );

      await tester.tap(find.text('Burrow'));
      await assentar(tester);
      final linha = await gravado(tester);
      expect(linha!.tema, isNull);
      expect(linha.usaFoto, isFalse);
      expect(fundoDeAsset('assets/cenarios/home.jpg'), findsOneWidget);
    });

    testWidgets('sem PIN definido, a galeria nem aparece', (tester) async {
      await montar(
        tester,
        TelaDeTemas(
          banco: banco,
          perfil: await ana(tester),
          fotos: _GaleriaDeMentira(pasta),
        ),
      );
      expect(find.text('Foto'), findsNothing);
    });

    testWidgets('na TV, a galeria nem aparece', (tester) async {
      await definirPin(tester, '1234');
      ModoTv.ativo.value = true;
      await montar(
        tester,
        TelaDeTemas(
          banco: banco,
          perfil: await ana(tester),
          fotos: _GaleriaDeMentira(pasta),
        ),
      );
      expect(find.text('Foto'), findsNothing);
      expect(find.text('Espaço'), findsOneWidget);
    });

    testWidgets('galeria liberada pelo pai: a foto vem sem PIN', (
      tester,
    ) async {
      // Sem PIN nenhum definido, até: quem liberou foi o pai, nos ajustes.
      await tester.runAsync(() => banco.definirGaleriaLiberada(true));
      final galeria = _GaleriaDeMentira(pasta);
      await montar(
        tester,
        TelaDeTemas(banco: banco, perfil: await ana(tester), fotos: galeria),
      );

      await tester.tap(find.text('Foto'));
      await assentar(tester);
      expect(find.text('PIN para usar uma foto'), findsNothing);
      expect(galeria.escolhidas, ['p1-0.png']);
      final linha = await gravado(tester);
      expect(linha!.foto, 'p1-0.png');
      expect(linha.usaFoto, isTrue);
      expect(find.text('Minha foto'), findsOneWidget);
    });

    testWidgets('galeria liberada, mas na TV: nem aparece', (tester) async {
      await tester.runAsync(() => banco.definirGaleriaLiberada(true));
      ModoTv.ativo.value = true;
      await montar(
        tester,
        TelaDeTemas(
          banco: banco,
          perfil: await ana(tester),
          fotos: _GaleriaDeMentira(pasta),
        ),
      );
      expect(find.text('Foto'), findsNothing);
    });

    /// A área dos pais aberta na aba Crianças, onde mora a galeria.
    Widget abaDasCriancas() => SessaoDoApp(
      banco: banco,
      familiaId: 'f1',
      child: AreaDePais(
        banco: banco,
        familiaId: 'f1',
        superficieDoPreVoo: const SizedBox.shrink(),
        abaInicial: AbaDosPais.criancas,
      ),
    );

    testWidgets('na aba Crianças, o pai libera e bloqueia a galeria', (
      tester,
    ) async {
      await montar(tester, abaDasCriancas());
      expect(find.text('Galeria nos temas'), findsOneWidget);
      expect(find.text('Bloqueada'), findsOneWidget);

      await tester.tap(find.text('Liberar a galeria'));
      await assentar(tester);
      expect(await tester.runAsync(banco.galeriaLiberada), isTrue);
      expect(find.text('Liberada'), findsOneWidget);

      await tester.tap(find.text('Bloquear a galeria'));
      await assentar(tester);
      expect(await tester.runAsync(banco.galeriaLiberada), isFalse);
      expect(find.text('Bloqueada'), findsOneWidget);
    });

    testWidgets('na TV, a chave da galeria não aparece', (tester) async {
      ModoTv.ativo.value = true;
      await montar(tester, abaDasCriancas());
      expect(find.text('Galeria nos temas'), findsNothing);
      // A aba está aberta: só a galeria é que fica de fora.
      expect(find.text('Tempo de tela'), findsOneWidget);
    });

    testWidgets('PIN errado não abre a galeria', (tester) async {
      await definirPin(tester, '1234');
      final galeria = _GaleriaDeMentira(pasta);
      await montar(
        tester,
        TelaDeTemas(banco: banco, perfil: await ana(tester), fotos: galeria),
      );

      await tester.tap(find.text('Foto'));
      await assentar(tester);
      expect(find.text('PIN para usar uma foto'), findsOneWidget);
      await digitar(tester, '0000');

      expect(galeria.escolhidas, isEmpty);
      expect(await gravado(tester), isNull);
    });

    testWidgets('com o PIN, a foto vira o fundo e fica guardada', (
      tester,
    ) async {
      await definirPin(tester, '1234');
      final galeria = _GaleriaDeMentira(pasta);
      await montar(
        tester,
        TelaDeTemas(banco: banco, perfil: await ana(tester), fotos: galeria),
      );

      await tester.tap(find.text('Foto'));
      await assentar(tester);
      await digitar(tester, '1234');
      await assentar(tester);

      expect(galeria.escolhidas, ['p1-0.png']);
      var linha = await gravado(tester);
      expect(linha!.foto, 'p1-0.png');
      expect(linha.usaFoto, isTrue);
      expect(find.text('Minha foto'), findsOneWidget);
      expect(find.text('Outra foto'), findsOneWidget);

      // Experimenta um tema e volta para a foto, sem PIN no caminho.
      await tester.tap(find.text('Gatinhos'));
      await assentar(tester);
      linha = await gravado(tester);
      expect(linha!.tema, 'gatinhos');
      expect(linha.usaFoto, isFalse);
      expect(linha.foto, 'p1-0.png');

      await tester.tap(find.text('Minha foto'));
      await assentar(tester);
      expect(find.text('PIN para usar uma foto'), findsNothing);
      expect((await gravado(tester))!.usaFoto, isTrue);

      // Outra foto: a primeira sai da pasta.
      await tester.tap(find.text('Outra foto'));
      await assentar(tester);
      await digitar(tester, '1234');
      await assentar(tester);
      expect((await gravado(tester))!.foto, 'p1-1.png');
      expect(galeria.apagadas, ['p1-0.png']);
    });
  });
}
