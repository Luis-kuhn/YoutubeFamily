import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/dados/banco.dart';
import 'package:safeyoutube/dados/enums.dart';
import 'package:safeyoutube/telas/area_de_pais.dart';
import 'package:safeyoutube/ui/modo_tv.dart';

/// Navegação por controle na área de pais — §12, §13.
///
/// **O bug que este arquivo guarda.** Num Fire Stick de verdade era
/// impossível liberar um vídeo: os botões "Aprovar"/"Bloquear" eram
/// `GestureDetector` cru, que não é focável, então o controle simplesmente
/// nunca chegava neles. O pai colava o link e ficava preso — e o produto
/// inteiro depende deste passo.
///
/// O segundo bug era o campo de texto: focável o tempo todo, a seta caía
/// nele, o teclado de tela cheia da Fire OS abria por cima e não havia
/// saída.
void main() {
  late Banco banco;
  final agora = DateTime.utc(2026, 9, 5, 12);

  Future<void> semearVideoLiberado(String id) async {
    await banco
        .into(banco.videos)
        .insert(
          VideosCompanion.insert(
            id: id,
            youtubeId: '${id}xxxxxxxxxx'.substring(0, 11),
            titulo: 'Vídeo $id',
            thumbUrl: 'https://i2.ytimg.com/vi/$id/hqdefault.jpg',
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
            estado: EstadoDoVideo.aprovado,
            criadoEm: agora,
          ),
        );
  }

  setUp(() async {
    banco = Banco(NativeDatabase.memory());
    await banco
        .into(banco.familias)
        .insert(
          FamiliasCompanion.insert(id: 'f1', nome: 'Casa', criadaEm: agora),
        );
    ModoTv.ativo.value = true;
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
  });

  tearDown(() async {
    ModoTv.ativo.value = false;
    await banco.close();
  });

  /// Quase tudo aqui é da aba Vídeos; a área em si abre em Controle.
  Future<void> montar(
    WidgetTester tester, {
    AbaDosPais? aba = AbaDosPais.videos,
  }) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: AreaDePais(
          banco: banco,
          familiaId: 'f1',
          superficieDoPreVoo: const SizedBox.shrink(),
          abaInicial: aba ?? AbaDosPais.controle,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
  }

  String? focado() => FocusManager.instance.primaryFocus?.debugLabel;

  Future<void> tecla(WidgetTester tester, LogicalKeyboardKey k) async {
    await tester.sendKeyEvent(k);
    await tester.pump(const Duration(milliseconds: 300));
  }

  /// Percorre a tela toda com uma direção e devolve tudo que foi focado.
  Future<Set<String>> varrer(
    WidgetTester tester,
    LogicalKeyboardKey direcao, {
    int passos = 14,
  }) async {
    final vistos = <String>{};
    for (var i = 0; i < passos; i++) {
      await tecla(tester, direcao);
      final onde = focado();
      if (onde != null) vistos.add(onde);
    }
    return vistos;
  }

  /// Abre uma das listas da aba Vídeos (Para aprovar, Liberados, Canais,
  /// Playlists) pelo controle: desce até a fileira delas, anda até a
  /// pedida e dá OK.
  Future<void> abrirLista(WidgetTester tester, String rotulo) async {
    const listas = {
      'aba-Para aprovar',
      'aba-Liberados',
      'aba-Canais',
      'aba-Playlists',
    };
    for (var i = 0; i < 20 && !listas.contains(focado()); i++) {
      await tecla(tester, LogicalKeyboardKey.arrowDown);
    }
    for (var i = 0; i < 4 && focado() != 'aba-$rotulo'; i++) {
      await tecla(tester, LogicalKeyboardKey.arrowRight);
    }
    expect(focado(), 'aba-$rotulo', reason: 'a lista $rotulo é alcançável');
    await tecla(tester, LogicalKeyboardKey.select);
  }

  testWidgets('nenhuma seta cai dentro de um campo de texto', (tester) async {
    await semearVideoLiberado('v1');
    await montar(tester);

    // O sintoma no aparelho: descer abria o teclado de tela cheia da Fire OS
    // e a navegação morria ali.
    for (final direcao in [
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.arrowUp,
      LogicalKeyboardKey.arrowRight,
      LogicalKeyboardKey.arrowLeft,
    ]) {
      await varrer(tester, direcao, passos: 8);
      final campos = find.byType(EditableText).evaluate();
      expect(
        campos.any((e) => (e.widget as EditableText).focusNode.hasFocus),
        isFalse,
        reason: 'a seta $direcao entrou num campo de texto sem ninguém pedir',
      );
    }
  });

  testWidgets('o controle alcança as ações do vídeo — o bloqueador', (
    tester,
  ) async {
    await semearVideoLiberado('v1');
    await montar(tester);

    final vistos = await varrer(tester, LogicalKeyboardKey.arrowDown);
    vistos.addAll(await varrer(tester, LogicalKeyboardKey.arrowRight));

    // Se estes dois não forem alcançáveis, o pai não consegue fazer nada
    // com um vídeo — que era exatamente o estado quebrado.
    expect(
      vistos,
      contains('bloquear-v1'),
      reason: 'Bloquear inalcançável pelo controle',
    );
    expect(
      vistos,
      contains('categorias-v1'),
      reason: 'sem chegar em Categorias não dá para montar prateleira',
    );
  });

  testWidgets('o controle alcança Liberar, Bloquear e Parar de seguir', (
    tester,
  ) async {
    // Sincronizada agora: a tela só procura vídeo novo em fonte vencida, e
    // num teste de unidade a rede responde 400 para tudo.
    await banco
        .into(banco.fontes)
        .insert(
          FontesCompanion.insert(
            id: 'canal',
            familiaId: 'f1',
            tipo: TipoDeFonte.canal,
            youtubeId: 'UCxxxxxxxxxxxxxxxxxxxxxx',
            urlOriginal: 'x',
            titulo: const Value('Galinha Pintadinha'),
            ultimoSyncEm: Value(DateTime.now()),
            criadoEm: agora,
          ),
        );
    await banco
        .into(banco.videos)
        .insert(
          VideosCompanion.insert(
            id: 'novo',
            youtubeId: 'novoxxxxxxx',
            titulo: 'Vídeo novo do canal',
            thumbUrl: 'https://i2.ytimg.com/vi/novo/hqdefault.jpg',
          ),
        );
    await banco
        .into(banco.videosDaFamilia)
        .insert(
          VideosDaFamiliaCompanion.insert(
            id: 'fv-novo',
            familiaId: 'f1',
            videoId: 'novo',
            estado: EstadoDoVideo.pendente,
            origemFonteId: const Value('canal'),
            criadoEm: agora,
          ),
        );
    await montar(tester);

    expect(find.text('Novos dos canais (1)'), findsOneWidget);
    // Nada disto é pré-voo: o vídeo do canal não pode ter entrado em
    // "Ainda verificando", que liberaria sozinho. A seção só aparece
    // quando tem alguém dentro.
    expect(find.textContaining('Ainda verificando'), findsNothing);

    final vistos = await varrer(
      tester,
      LogicalKeyboardKey.arrowDown,
      passos: 20,
    );
    vistos.addAll(await varrer(tester, LogicalKeyboardKey.arrowRight));
    vistos.addAll(await varrer(tester, LogicalKeyboardKey.arrowUp, passos: 20));
    vistos.addAll(await varrer(tester, LogicalKeyboardKey.arrowRight));

    expect(vistos, contains('liberar-novo'));
    expect(vistos, contains('bloquear-novo'));
    expect(vistos, contains('aprovar-todos'));

    // Os canais moram na lista deles.
    await tecla(tester, LogicalKeyboardKey.arrowUp);
    for (var i = 0; i < 20 && focado() != 'voltar'; i++) {
      await tecla(tester, LogicalKeyboardKey.arrowUp);
    }
    await abrirLista(tester, 'Canais');
    expect(find.text('Galinha Pintadinha'), findsOneWidget);
    final nosCanais = await varrer(tester, LogicalKeyboardKey.arrowDown);
    nosCanais.addAll(await varrer(tester, LogicalKeyboardKey.arrowRight));
    expect(nosCanais, contains('parar-de-seguir-canal'));
    expect(nosCanais, contains('confianca-canal'));
  });

  testWidgets(
    '"Liberar sozinho" liga o canal de confiança e marca o liberado',
    (tester) async {
      await banco
          .into(banco.fontes)
          .insert(
            FontesCompanion.insert(
              id: 'canal',
              familiaId: 'f1',
              tipo: TipoDeFonte.canal,
              youtubeId: 'UCxxxxxxxxxxxxxxxxxxxxxx',
              urlOriginal: 'x',
              titulo: const Value('Galinha Pintadinha'),
              ultimoSyncEm: Value(DateTime.now()),
              criadoEm: agora,
            ),
          );
      await semearVideoLiberado('v1');
      await (banco.update(banco.videosDaFamilia)
            ..where((f) => f.id.equals('fv-v1')))
          .write(const VideosDaFamiliaCompanion(liberadoSozinho: Value(true)));
      await montar(tester);

      // O pai precisa achar, em "Liberados", o que entrou sem ele olhar.
      expect(find.text('Liberado sozinho'), findsOneWidget);

      await tester.tap(find.text('Canais'));
      await tester.pump(const Duration(milliseconds: 300));

      final botao = find.text('Liberar sozinho');
      await tester.scrollUntilVisible(
        botao,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Você revisa o que chegar'), findsOneWidget);
      // A rolagem para assim que o botão aparece na borda; sem trazê-lo
      // inteiro para dentro, o toque cai fora dele.
      await tester.ensureVisible(botao);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(botao);
      await tester.pump(const Duration(milliseconds: 300));

      final fonte = await banco.select(banco.fontes).getSingle();
      expect(fonte.autoAprovar, isTrue);
      expect(find.text('Revisar antes'), findsOneWidget);
      expect(find.text('Libera sozinho o que chegar'), findsOneWidget);
    },
  );

  testWidgets('o controle alcança Adicionar, as abas e Sair', (tester) async {
    await montar(tester);

    // A tela abre com o foco em "Sair", como as outras telas de pais.
    expect(focado(), 'voltar');

    // Desce até as abas, anda nelas de ponta a ponta e desce até a caixa
    // de links, como um pai procurando com o controle.
    final vistos = await varrer(
      tester,
      LogicalKeyboardKey.arrowDown,
      passos: 1,
    );
    vistos.addAll(
      await varrer(tester, LogicalKeyboardKey.arrowRight, passos: 5),
    );
    vistos.addAll(
      await varrer(tester, LogicalKeyboardKey.arrowLeft, passos: 5),
    );
    vistos.addAll(await varrer(tester, LogicalKeyboardKey.arrowDown));
    // E volta lá de baixo até o topo: Sair precisa ser alcançável de novo.
    vistos.addAll(await varrer(tester, LogicalKeyboardKey.arrowUp));

    expect(vistos, contains('adicionar'));
    expect(vistos, contains('voltar'), reason: 'sem Sair não há saída');
    // Na TV não existe "Este aparelho": a TV não vira tela inicial.
    for (final aba in AbaDosPais.values) {
      if (aba == AbaDosPais.esteAparelho) continue;
      expect(vistos, contains('aba-${aba.rotulo}'));
    }
    expect(vistos, isNot(contains('aba-${AbaDosPais.esteAparelho.rotulo}')));
  });

  testWidgets('OK numa aba troca o conteúdo, e passar por ela não', (
    tester,
  ) async {
    await montar(tester);
    await tecla(tester, LogicalKeyboardKey.arrowDown);
    expect(focado(), startsWith('aba-'));

    // Andar pelas abas não troca nada: o pai só está passando por elas.
    while (focado() != 'aba-Ajustes') {
      await tecla(tester, LogicalKeyboardKey.arrowRight);
    }
    expect(find.text('Adicionar vídeos'), findsOneWidget);

    await tecla(tester, LogicalKeyboardKey.select);
    expect(find.text('Senha dos pais (PIN)'), findsOneWidget);
    expect(find.text('Adicionar vídeos'), findsNothing);
    // O foco fica na aba: dá para seguir para a vizinha sem procurar.
    expect(focado(), 'aba-Ajustes');

    // E desce para dentro da aba nova: primeiro as bandeirinhas da língua,
    // depois o PIN.
    await tecla(tester, LogicalKeyboardKey.arrowDown);
    expect(focado(), startsWith('lingua-'));
    await tecla(tester, LogicalKeyboardKey.arrowDown);
    expect(focado(), 'trocar-pin');
  });

  testWidgets('ativar "colar links" é o único caminho até o teclado', (
    tester,
  ) async {
    await montar(tester);

    // Acha o ativador do campo navegando, como o pai faria.
    var achou = false;
    for (var i = 0; i < 12 && !achou; i++) {
      if (focado() == 'colar-links') {
        achou = true;
        break;
      }
      await tecla(tester, LogicalKeyboardKey.arrowDown);
    }
    expect(achou, isTrue, reason: 'o campo de colar links não é alcançável');

    await tecla(tester, LogicalKeyboardKey.select);

    expect(
      find
          .byType(EditableText)
          .evaluate()
          .any((e) => (e.widget as EditableText).focusNode.hasFocus),
      isTrue,
      reason:
          'ativar de propósito tem que abrir o teclado — senão não há '
          'como digitar nada',
    );
  });
}
