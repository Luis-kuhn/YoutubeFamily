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

  Future<void> montar(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: AreaDePais(
          banco: banco,
          familiaId: 'f1',
          superficieDoPreVoo: const SizedBox.shrink(),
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

    expect(find.text('🆕 Novos dos canais (1)'), findsOneWidget);
    // Nada disto é pré-voo: o vídeo do canal não pode ter entrado em
    // "Ainda verificando", que liberaria sozinho.
    expect(find.text('⏳ Ainda verificando (0)'), findsOneWidget);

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
    expect(vistos, contains('parar-de-seguir-canal'));
    // A seção dos canais é a última da lista e só é construída quando o
    // foco rola até ela — por isso a conferência vem depois da varredura.
    expect(
      find.text('Galinha Pintadinha', skipOffstage: false),
      findsOneWidget,
    );
  });

  testWidgets('o controle alcança Adicionar e o menu lateral', (tester) async {
    await montar(tester);

    final vistos = await varrer(tester, LogicalKeyboardKey.arrowDown);
    vistos.addAll(await varrer(tester, LogicalKeyboardKey.arrowLeft));
    vistos.addAll(await varrer(tester, LogicalKeyboardKey.arrowUp));

    expect(vistos, contains('adicionar'));
    expect(
      vistos.where((v) => v.startsWith('rail-')),
      isNotEmpty,
      reason:
          'sem chegar no rail não há como sair da área de pais nem '
          'abrir Categorias e Perfis',
    );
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
