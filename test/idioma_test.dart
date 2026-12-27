import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/dados/banco.dart';
import 'package:safeyoutube/ingestao/link.dart';
import 'package:safeyoutube/l10n/idioma.dart';
import 'package:safeyoutube/telas/abas_da_area_de_pais.dart';
import 'package:safeyoutube/ui/shell_paisagem.dart';

void main() {
  tearDown(() => Idioma.definir(Lingua.portugues));

  group('Lingua', () {
    test('começa na primeira língua do celular que o app tem', () {
      expect(Lingua.doAparelho(const [Locale('pt', 'BR')]), Lingua.portugues);
      expect(Lingua.doAparelho(const [Locale('pt', 'PT')]), Lingua.portugues);
      expect(
        Lingua.doAparelho(const [Locale('de'), Locale('es', 'ES')]),
        Lingua.espanhol,
      );
      expect(Lingua.doAparelho(const [Locale('hi', 'IN')]), Lingua.hindi);
      expect(Lingua.doAparelho(const [Locale('ar', 'EG')]), Lingua.arabe);
      expect(Lingua.doAparelho(const [Locale('en', 'GB')]), Lingua.ingles);
    });

    test('num celular em língua que o app não tem, fala inglês', () {
      expect(Lingua.doAparelho(const [Locale('fr', 'FR')]), Lingua.ingles);
      expect(Lingua.doAparelho(const []), Lingua.ingles);
    });

    test('cada bandeirinha tem os textos e um código só dela', () {
      for (final lingua in Lingua.values) {
        expect(Textos.supportedLocales, contains(lingua.locale));
        expect(Lingua.doCodigo(lingua.codigo), lingua);
      }
      expect(Lingua.doCodigo(null), isNull);
      expect(Lingua.doCodigo('fr'), isNull);
      // O inglês da bandeira americana põe o mês antes do dia.
      expect(Lingua.ingles.locale, const Locale('en', 'US'));
    });
  });

  test('a escolha fica gravada no aparelho', () async {
    final banco = Banco(NativeDatabase.memory());
    addTearDown(banco.close);
    // Sem escolha, vale a do celular.
    expect(await banco.lingua(), isNull);
    await banco.definirLingua(Lingua.arabe);
    expect(await banco.lingua(), Lingua.arabe);
    // Trocar outro ajuste do aparelho não apaga a língua.
    await banco.definirEsconderBarrasDoSistema(false);
    expect(await banco.lingua(), Lingua.arabe);
  });

  test('cada língua tem os textos e põe dia e mês na ordem dela', () {
    final dia = DateTime(2026, 5, 9);
    final esperado = {
      const Locale('pt'): '09/05',
      const Locale('en'): '09/05',
      const Locale('en', 'US'): '05/09',
      const Locale('es'): '09/05',
      const Locale('hi'): '09/05',
      const Locale('ar'): '09/05',
    };
    for (final MapEntry(key: locale, value: data) in esperado.entries) {
      final t = lookupTextos(locale);
      expect(t.diaEMes(dia), data, reason: '$locale');
      expect(t.nomeDoDia(0), isNotEmpty, reason: '$locale');
      expect(t.paisTitulo, isNotEmpty, reason: '$locale');
    }
    expect(lookupTextos(const Locale('en')).nomeDoDia(1), 'Monday');
    expect(lookupTextos(const Locale('ar')).paisTitulo, 'منطقة الوالدين');
  });

  test('os plurais seguem as regras de cada língua', () {
    final pt = lookupTextos(const Locale('pt'));
    expect(pt.paisLinksAdicionados(1), '1 link adicionado.');
    expect(pt.paisLinksAdicionados(3), '3 links adicionados.');

    final en = lookupTextos(const Locale('en'));
    expect(en.paisLinksAdicionados(1), '1 link added.');
    expect(en.paisLinksAdicionados(2), '2 links added.');

    // O árabe tem formas para 1, 2, 3–10, 11–99 e o resto.
    final ar = lookupTextos(const Locale('ar'));
    expect(ar.paisLinksAdicionados(1), 'تمت إضافة رابط واحد.');
    expect(ar.paisLinksAdicionados(2), 'تمت إضافة رابطين.');
    expect(ar.paisLinksAdicionados(5), 'تمت إضافة 5 روابط.');
    expect(ar.paisLinksAdicionados(11), 'تمت إضافة 11 رابطًا.');
    expect(ar.paisLinksAdicionados(100), 'تمت إضافة 100 رابط.');
  });

  test('o código fora das telas fala a língua escolhida', () {
    Idioma.definir(Lingua.espanhol);
    expect((LeitorDeLink.ler('') as LinkRecusado).motivo, 'Enlace vacío.');
    expect(
      (LeitorDeLink.ler(
        'https://www.youtube.com/playlist?list=WL123',
      ) as LinkRecusado).motivo,
      contains('Ver más tarde'),
    );

    Idioma.definir(Lingua.portugues);
    expect((LeitorDeLink.ler('') as LinkRecusado).motivo, 'Link vazio.');
  });

  testWidgets('em árabe a tela vira da direita para a esquerda', (
    tester,
  ) async {
    late TextDirection direcao;
    late String titulo;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        localizationsDelegates: Textos.localizationsDelegates,
        supportedLocales: Textos.supportedLocales,
        home: Builder(
          builder: (context) {
            direcao = Directionality.of(context);
            titulo = context.textos.paisTitulo;
            return const SizedBox();
          },
        ),
      ),
    );
    expect(direcao, TextDirection.rtl);
    expect(titulo, 'منطقة الوالدين');
  });

  testWidgets('a bandeirinha troca o app inteiro na hora e fica gravada', (
    tester,
  ) async {
    final banco = Banco(NativeDatabase.memory());
    addTearDown(banco.close);
    late TextDirection direcao;

    // O mesmo arranjo do `BurrowApp`: o `MaterialApp` escuta a língua.
    await tester.pumpWidget(
      ValueListenableBuilder<Lingua>(
        valueListenable: Idioma.atual,
        builder: (context, lingua, _) => MaterialApp(
          locale: lingua.locale,
          localizationsDelegates: Textos.localizationsDelegates,
          supportedLocales: Textos.supportedLocales,
          home: ShellPaisagem(
            corpo: (context) {
              direcao = Directionality.of(context);
              return SingleChildScrollView(child: AbaDeAjustes(banco: banco));
            },
          ),
        ),
      ),
    );
    expect(find.text('Língua'), findsOneWidget);
    expect(find.text('Senha dos pais (PIN)'), findsOneWidget);
    // As cinco, cada uma com o nome na própria língua.
    for (final lingua in Lingua.values) {
      expect(find.text(lingua.nome), findsOneWidget);
    }

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('Parent PIN'), findsOneWidget);
    expect(Idioma.textos.ajustesLingua, 'Language');
    expect(await banco.lingua(), Lingua.ingles);
    // A escolhida fica marcada para quem usa leitor de tela.
    expect(
      tester.getSemantics(find.text('English')),
      isSemantics(isSelected: true, hasSelectedState: true),
    );

    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();
    expect(find.text('اللغة'), findsOneWidget);
    expect(direcao, TextDirection.rtl);
    expect(await banco.lingua(), Lingua.arabe);
  });
}
