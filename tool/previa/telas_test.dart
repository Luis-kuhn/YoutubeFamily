// Fotografa as telas principais em tamanho de celular deitado e de TV, para
// conferir o visual sem aparelho.
//
// Fica fora de `test/` para não rodar com o `flutter test` normal. Para gerar:
//
//     flutter test tool/previa/telas_test.dart
//
// Saída em `build/previa/` (ou na pasta de `PREVIA_SAIDA`). Usa as mesmas
// fontes da captura da loja (Roboto do SDK e Apple Color Emoji), então só
// roda num Mac. Os vídeos e as miniaturas são inventados aqui.
//
// A língua é o português; `PREVIA_LINGUA=en` (ou es, hi, ar) fotografa em
// outra. Hindi e árabe pegam as letras das fontes do macOS, como o Android
// pega das Noto dele.
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:drift/drift.dart' hide Column;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/controle/controle_do_pai.dart';
import 'package:safeyoutube/controle/controle_por_perto.dart';
import 'package:safeyoutube/controle/guarda.dart';
import 'package:safeyoutube/controle/memoria.dart';
import 'package:safeyoutube/controle/mensagens.dart';
import 'package:safeyoutube/controle/pausa_dos_pais.dart';
import 'package:safeyoutube/controle/receptor.dart';
import 'package:safeyoutube/controle/rede_local.dart';
import 'package:safeyoutube/dados/banco.dart';
import 'package:safeyoutube/apps/apps_da_crianca.dart';
import 'package:safeyoutube/auth/trava_no_app.dart';
import 'package:safeyoutube/dados/enums.dart';
import 'package:safeyoutube/ingestao/recebidos.dart';
import 'package:safeyoutube/kid/temas.dart';
import 'package:safeyoutube/l10n/idioma.dart';
import 'package:safeyoutube/main.dart';
import 'package:safeyoutube/player/limite_de_volume.dart';
import 'package:safeyoutube/telas/area_de_pais.dart';
import 'package:safeyoutube/telas/colecoes.dart';
import 'package:safeyoutube/telas/home_crianca.dart';
import 'package:safeyoutube/telas/perfis.dart';
import 'package:safeyoutube/telas/seletor_de_perfil.dart';
import 'package:safeyoutube/telas/temas_da_crianca.dart';
import 'package:safeyoutube/telas/tempo_de_tela.dart';
import 'package:safeyoutube/ui/abertura.dart';
import 'package:safeyoutube/ui/modo_tv.dart';

final _saida = Platform.environment['PREVIA_SAIDA'] ?? 'build/previa';
final _lingua =
    Lingua.doCodigo(Platform.environment['PREVIA_LINGUA'] ?? 'pt') ??
    Lingua.portugues;

/// Os vídeos, canais, categorias e apps de exemplo em inglês, para as
/// capturas da ficha en-US da Play (`PREVIA_LINGUA=en`). As outras línguas
/// ficam com os nomes em português.
const _emIngles = <String, String>{
  'Dinossauros': 'Dinosaurs',
  'Músicas': 'Songs',
  'Bichos': 'Animals',
  'Como o T-Rex andava?': 'How did T. rex walk?',
  'Ovos de dinossauro': 'Dinosaur eggs',
  'O maior de todos': 'The biggest of all',
  'Fósseis no quintal': 'Fossils in the backyard',
  'Canção das cores': 'The color song',
  'Bateria de panela': 'Pots and pans drums',
  'A dança do sapo': 'The frog dance',
  'Um dia com os pinguins': 'A day with penguins',
  'Por que o gato ronrona?': 'Why do cats purr?',
  'Elefantes no banho': 'Elephants at bath time',
  'Viagem até a Lua': 'Trip to the Moon',
  'Vulcão de bicarbonato': 'Baking soda volcano',
  'Pequenos Exploradores': 'Little Explorers',
  'Blocos': 'Blocks',
  'Pintar': 'Paint',
  'Quebra-cabeça': 'Puzzle',
  'Fazendinha': 'Little Farm',
  'Câmera': 'Camera',
  'Galeria': 'Gallery',
};

String _tr(String texto) =>
    _lingua == Lingua.ingles ? (_emIngles[texto] ?? texto) : texto;

/// As fontes de reserva: o emoji e as letras que a Roboto não tem.
const _reservas = ['Emoji', 'Devanagari', 'Arabe'];

/// Os aparelhos: celular pequeno, celular grande e a Fire TV (1080p a 2x).
const _aparelhos = <(String, Size, double, bool)>[
  ('celular', Size(800, 360), 2.5, false),
  ('celular-grande', Size(915, 412), 2.6, false),
  ('tablet', Size(1280, 800), 2.0, false),
  ('tv', Size(960, 540), 2.0, true),
];

const _cenas = <(String, String, String, int)>[
  ('Dinossauros', '🦖', 'Como o T-Rex andava?', 412),
  ('Dinossauros', '🥚', 'Ovos de dinossauro', 365),
  ('Dinossauros', '🦕', 'O maior de todos', 498),
  ('Dinossauros', '🦴', 'Fósseis no quintal', 301),
  ('Músicas', '🌈', 'Canção das cores', 154),
  ('Músicas', '🥁', 'Bateria de panela', 203),
  ('Músicas', '🐸', 'A dança do sapo', 176),
  ('Bichos', '🐧', 'Um dia com os pinguins', 433),
  ('Bichos', '🐱', 'Por que o gato ronrona?', 287),
  ('Bichos', '🐘', 'Elefantes no banho', 352),
  ('', '🚀', 'Viagem até a Lua', 540),
  ('', '🌋', 'Vulcão de bicarbonato', 275),
];

const _cores = <String, Color>{
  'Dinossauros': Color(0xFFB7EAC0),
  'Músicas': Color(0xFFFFD866),
  'Bichos': Color(0xFFFFB4C6),
  '': Color(0xFF9FE0E8),
};

/// Apps inventados para a home com seções — o nome, o desenho do ícone e a
/// cor de fundo dele.
const _appsInventados = <(String, String, TipoDeApp, Color)>[
  ('Blocos', '🧱', TipoDeApp.jogo, Color(0xFF7BC67E)),
  ('Pintar', '🎨', TipoDeApp.jogo, Color(0xFFFFFFFF)),
  ('Quebra-cabeça', '🧩', TipoDeApp.jogo, Color(0xFF6FA8F5)),
  ('Fazendinha', '🐄', TipoDeApp.jogo, Color(0xFFFFE08A)),
  ('Piano', '🎹', TipoDeApp.jogo, Color(0xFF3A3550)),
  ('Câmera', '📷', TipoDeApp.camera, Color(0xFF4A4458)),
  ('Galeria', '🖼️', TipoDeApp.galeria, Color(0xFFFFFFFF)),
];

/// Desenha o ícone de cada app: emoji sobre um quadrado arredondado, como um
/// ícone de Android. Precisa de tempo real (`runAsync`) para virar PNG.
Future<List<AppDaCrianca>> _appsDaPrevia() async {
  const lado = 192.0;
  final apps = <AppDaCrianca>[];
  for (final (nome, emoji, tipo, cor) in _appsInventados) {
    final gravador = ui.PictureRecorder();
    final tela = Canvas(gravador);
    tela.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 0, lado, lado),
        const Radius.circular(lado * 0.24),
      ),
      Paint()..color = cor,
    );
    final texto = TextPainter(
      text: TextSpan(
        text: emoji,
        style: const TextStyle(fontSize: lado * 0.56, fontFamily: 'Emoji'),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    texto.paint(
      tela,
      Offset((lado - texto.width) / 2, (lado - texto.height) / 2),
    );
    final imagem = await gravador.endRecording().toImage(
      lado.toInt(),
      lado.toInt(),
    );
    final png = await imagem.toByteData(format: ui.ImageByteFormat.png);
    apps.add(
      AppDaCrianca(
        pacote: 'previa.${nome.toLowerCase()}',
        nome: _tr(nome),
        tipo: tipo,
        icone: png!.buffer.asUint8List(),
      ),
    );
  }
  return apps;
}

/// Uma galeria que existe, para a prévia mostrar o botão da foto.
class _GaleriaDaPrevia extends FotosDeFundo {
  const _GaleriaDaPrevia();

  @override
  bool get disponivel => true;

  @override
  Future<String?> escolher(String perfilId) async => null;

  @override
  Future<File?> arquivo(String nome) async => null;

  @override
  Future<void> apagar(String nome) async {}
}

class _Apps extends FonteDeApps {
  const _Apps(this.apps);

  final List<AppDaCrianca> apps;

  @override
  Future<List<AppDaCrianca>> liberados(String perfilId) async => apps;

  @override
  Future<void> abrir(AppDaCrianca app) async {}
}

Future<void> _fonte(String familia, List<String> arquivos) async {
  final l = FontLoader(familia);
  for (final a in arquivos) {
    l.addFont(Future.value(ByteData.sublistView(File(a).readAsBytesSync())));
  }
  await l.load();
}

class _SoLocal extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    final cliente = super.createHttpClient(context);
    cliente.connectionFactory = (uri, proxyHost, proxyPort) {
      if (uri.host != InternetAddress.loopbackIPv4.address) {
        return Future.error(SocketException('rede bloqueada: ${uri.host}'));
      }
      return Socket.startConnect(uri.host, uri.port);
    };
    return cliente;
  }
}

Future<Uint8List> _miniatura(String emoji, Color cor, int semente) async {
  const w = 640.0, h = 360.0;
  final gravador = ui.PictureRecorder();
  final canvas = Canvas(gravador);
  canvas.drawRect(
    const Rect.fromLTWH(0, 0, w, h),
    Paint()
      ..shader = ui.Gradient.linear(Offset.zero, const Offset(w, h), [
        Color.lerp(cor, Colors.white, 0.35)!,
        cor,
      ]),
  );
  final r = math.Random(semente);
  for (var i = 0; i < 12; i++) {
    canvas.drawCircle(
      Offset(r.nextDouble() * w, r.nextDouble() * h * 0.7),
      6 + r.nextDouble() * 22,
      Paint()..color = Colors.white.withValues(alpha: 0.4),
    );
  }
  final tp = TextPainter(
    text: TextSpan(
      text: emoji,
      style: const TextStyle(fontSize: 190, fontFamily: 'Emoji'),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  tp.paint(canvas, Offset((w - tp.width) / 2, (h - tp.height) / 2 - 10));
  final imagem = await gravador.endRecording().toImage(w.toInt(), h.toInt());
  final png = await imagem.toByteData(format: ui.ImageByteFormat.png);
  return png!.buffer.asUint8List();
}

/// O tablet da criança na prévia: guarda o que o celular pedir.
class _Aplicador implements AplicadorDoEstado {
  @override
  EstadoDoTablet atual = const EstadoDoTablet(pausado: false, volumeMaximo: 60);

  @override
  Future<EstadoDoTablet> aplicar(EstadoDoTablet desejado) async =>
      atual = desejado;
}

/// Um "Tablet da Ana" de verdade, nesta máquina, falando pela rede local
/// (127.0.0.1) e já pareado com o controle devolvido — para a aba Controle
/// aparecer com o botão de pausar e o volume, como no celular do pai.
Future<(ControlePorPerto, ReceptorDoControle)> _controleDaPrevia(
  Banco banco,
) async {
  RedeLocal rede() => RedeLocal(
    porta: 47931,
    destinosDaBusca: () async => [InternetAddress.loopbackIPv4],
  );
  final tablet = ReceptorDoControle(
    memoria: await MemoriaDoControle.abrir(GuardaDoControleNaMemoria()),
    meios: [rede()],
    aplicador: _Aplicador(),
    nomeDoAparelho: 'Tablet da Ana',
  );
  final memoria = await MemoriaDoControle.abrir(GuardaDoControleNaMemoria());
  final pai = ControleDoPai(
    memoria: memoria,
    meios: [rede()],
    nomeDoAparelho: 'Celular do pai',
    duracaoDaBusca: const Duration(milliseconds: 600),
    prazoDaResposta: const Duration(seconds: 2),
  );
  final esperando = tablet.esperarPareamento();
  await Future<void>.delayed(const Duration(milliseconds: 50));
  final achado = await pai.buscar().firstWhere((e) => e.apresentacao.pareando);
  final pareamento = await pai.parear(achado);
  while (tablet.pedido.value == null) {
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
  tablet.pedido.value!.confirmar();
  await pareamento.concluido;
  await esperando;
  final pausa = PausaDosPais(banco: banco, memoria: memoria);
  // A prévia é um teste fora de `test/`, e o analisador não sabe disso.
  // ignore: invalid_use_of_visible_for_testing_member
  final controle = ControlePorPerto.comPecas(
    memoria: memoria,
    receptor: ReceptorDoControle(
      memoria: memoria,
      meios: const [],
      aplicador: pausa,
      nomeDoAparelho: 'Celular do pai',
    ),
    pai: pai,
    pausa: pausa,
  );
  return (controle, tablet);
}

class _CaixaVazia implements CaixaDeRecebidos {
  const _CaixaVazia();
  @override
  Future<List<Recebido>> ler() async => const [];
  @override
  Future<void> esquecer(Iterable<String> ids) async {}
}

void main() {
  late Banco banco;
  late HttpServer servidor;
  final miniaturas = <String, Uint8List>{};
  final chave = GlobalKey();

  setUpAll(() async {
    final sdk =
        '${Platform.environment['FLUTTER_ROOT'] ?? '/opt/homebrew/share/flutter'}'
        '/bin/cache/artifacts/material_fonts';
    // Os ícones do app (lib/ui/icones.dart) vêm desta fonte; sem ela, cada
    // um sai como um quadrado.
    await _fonte('MaterialIcons', ['$sdk/MaterialIcons-Regular.otf']);
    await _fonte('Roboto', [
      for (final p in ['Thin', 'Light', 'Regular', 'Medium', 'Bold', 'Black'])
        '$sdk/Roboto-$p.ttf',
    ]);
    await _fonte('Emoji', ['/System/Library/Fonts/Apple Color Emoji.ttc']);
    await _fonte('Devanagari', ['/System/Library/Fonts/Kohinoor.ttc']);
    await _fonte('Arabe', ['/System/Library/Fonts/SFArabic.ttf']);
    Idioma.definir(_lingua);
    for (var i = 0; i < _cenas.length; i++) {
      miniaturas['/t$i.png'] = await _miniatura(
        _cenas[i].$2,
        _cores[_cenas[i].$1]!,
        i,
      );
    }
    HttpOverrides.global = _SoLocal();
    servidor = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    servidor.listen((req) {
      final corpo = miniaturas[req.uri.path];
      if (corpo == null) {
        req.response.statusCode = 404;
      } else {
        req.response.headers.contentType = ContentType('image', 'png');
        req.response.add(corpo);
      }
      req.response.close();
    });
    Directory(_saida).createSync(recursive: true);
  });

  tearDownAll(() => servidor.close(force: true));

  setUp(() async {
    banco = Banco(NativeDatabase.memory());
    final agora = DateTime.now();
    await banco
        .into(banco.familias)
        .insert(
          FamiliasCompanion.insert(id: 'f1', nome: 'Casa', criadaEm: agora),
        );
    await banco.definirPin(hash: 'x', salt: 'y');
    for (final (id, nome, cor) in const [
      ('p1', 'Ana', '#FF715B'),
      ('p2', 'Theo', '#4E3BB8'),
      ('p3', 'Bia', '#FFD13B'),
    ]) {
      await banco
          .into(banco.perfisDeCrianca)
          .insert(
            PerfisDeCriancaCompanion.insert(
              id: id,
              familiaId: 'f1',
              nome: nome,
              corTema: Value(cor),
            ),
          );
    }
    final categorias = ['Dinossauros', 'Músicas', 'Bichos'];
    for (var i = 0; i < categorias.length; i++) {
      await banco
          .into(banco.colecoes)
          .insert(
            ColecoesCompanion.insert(
              id: 'c$i',
              familiaId: 'f1',
              nome: _tr(categorias[i]),
              icone: Value(['🌳', '🎵', '🐾'][i]),
              ordem: Value(i),
            ),
          );
    }
    for (var i = 0; i < _cenas.length; i++) {
      final (categoria, _, titulo, seg) = _cenas[i];
      await banco
          .into(banco.videos)
          .insert(
            VideosCompanion.insert(
              id: 'v$i',
              youtubeId: 'demo${i.toString().padLeft(7, '0')}',
              titulo: _tr(titulo),
              thumbUrl: 'http://127.0.0.1:${servidor.port}/t$i.png',
              duracaoSeg: Value(seg),
              canalTitulo: Value(_tr('Pequenos Exploradores')),
              aptidao: const Value(Aptidao.ok),
            ),
          );
      await banco
          .into(banco.videosDaFamilia)
          .insert(
            VideosDaFamiliaCompanion.insert(
              id: 'fv$i',
              familiaId: 'f1',
              videoId: 'v$i',
              estado: i == _cenas.length - 1
                  ? EstadoDoVideo.pendente
                  : EstadoDoVideo.aprovado,
              origemFonteId: Value(i == _cenas.length - 1 ? 'canal' : null),
              criadoEm: agora.subtract(Duration(minutes: i)),
              aprovadoEm: Value(agora),
            ),
          );
      if (categoria.isEmpty) continue;
      await banco
          .into(banco.itensDaColecao)
          .insert(
            ItensDaColecaoCompanion.insert(
              colecaoId: 'c${categorias.indexOf(categoria)}',
              videoId: 'v$i',
              ordem: Value(i),
            ),
          );
    }
    // Dois vídeos começados: o "Continuar assistindo" e a barra coral.
    for (final (video, posicao) in const [('v1', 240), ('v4', 70)]) {
      await banco
          .into(banco.eventosDeReproducao)
          .insert(
            EventosDeReproducaoCompanion.insert(
              id: 'e$video',
              perfilId: 'p1',
              videoId: video,
              iniciadoEm: agora.subtract(const Duration(hours: 1)),
              posicaoSeg: Value(posicao),
            ),
          );
    }
    await banco
        .into(banco.fontes)
        .insert(
          FontesCompanion.insert(
            id: 'canal',
            familiaId: 'f1',
            tipo: TipoDeFonte.canal,
            youtubeId: 'UCxxxxxxxxxxxxxxxxxxxxxx',
            urlOriginal: 'x',
            titulo: Value(_tr('Pequenos Exploradores')),
            ultimoSyncEm: Value(agora),
            criadoEm: agora,
          ),
        );
    await banco.definirRegraDeTempo(
      perfilId: 'p1',
      minutosPorDia: 60,
      horaInicio: 8,
      horaFim: 19,
      videosPorSessao: 3,
    );
  });

  tearDown(() async {
    ModoTv.ativo.value = false;
    await banco.close();
  });

  Widget app(Widget home) => SessaoDoApp(
    banco: banco,
    familiaId: 'f1',
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: _lingua.locale,
      localizationsDelegates: Textos.localizationsDelegates,
      supportedLocales: Textos.supportedLocales,
      theme: temaDoApp().copyWith(
        textTheme: temaDoApp().textTheme.apply(
          fontFamily: 'Roboto',
          fontFamilyFallback: _reservas,
        ),
      ),
      builder: (context, child) => RepaintBoundary(
        key: chave,
        child: DefaultTextStyle.merge(
          style: const TextStyle(
            fontFamily: 'Roboto',
            fontFamilyFallback: _reservas,
          ),
          child: child!,
        ),
      ),
      home: home,
    ),
  );

  Future<void> assentar(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await tester.pump(const Duration(milliseconds: 400));
    }
  }

  Future<void> fotografar(
    WidgetTester tester,
    String aparelho,
    String nome,
    Widget home, {
    Future<void> Function()? antes,
  }) async {
    final (_, tamanho, dpr, ehTv) = _aparelhos.firstWhere(
      (a) => a.$1 == aparelho,
    );
    tester.view.physicalSize = tamanho * dpr;
    tester.view.devicePixelRatio = dpr;
    addTearDown(tester.view.reset);
    ModoTv.ativo.value = ehTv;
    FocusManager.instance.highlightStrategy = ehTv
        ? FocusHighlightStrategy.alwaysTraditional
        : FocusHighlightStrategy.alwaysTouch;

    await tester.pumpWidget(app(home));
    await assentar(tester);
    if (antes != null) {
      await antes();
      await assentar(tester);
    }
    await tester.runAsync(() async {
      final ro =
          chave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final img = await ro.toImage(pixelRatio: 1);
      final png = await img.toByteData(format: ui.ImageByteFormat.png);
      File('$_saida/$aparelho-$nome.png')
          .writeAsBytesSync(png!.buffer.asUint8List());
    });
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(minutes: 5));
  }

  /// O "Android" de mentira das telas de proteção do aparelho: tela inicial,
  /// trava e volume disponíveis, cada um no estado pedido.
  Future<void> simularProtecoes(
    WidgetTester tester, {
    bool telaInicial = false,
    bool trava = false,
    bool travado = false,
    int? limite,
  }) async {
    final mensageiro = tester.binding.defaultBinaryMessenger;
    const aparelhoCanal = MethodChannel('safeyoutube/dispositivo');
    const telaInicialCanal = MethodChannel('safeyoutube/tela_inicial');
    const voltaCanal = MethodChannel('safeyoutube/volta');
    // Com o Acesso ao uso já dado: o passo que falta é outra foto.
    mensageiro.setMockMethodCallHandler(
      voltaCanal,
      (chamada) async => chamada.method == 'podeVigiar' ? true : null,
    );
    mensageiro.setMockMethodCallHandler(aparelhoCanal, (chamada) async {
      switch (chamada.method) {
        case 'volumeLimitavel':
        case 'travaDisponivel':
          return true;
        case 'travadoNoApp':
          return travado;
        case 'protecaoDaTrava':
          return {'temSenhaDeTela': true, 'pedeSenhaParaSoltar': true};
      }
      return null;
    });
    mensageiro.setMockMethodCallHandler(
      telaInicialCanal,
      (chamada) async => chamada.method == 'situacao'
          ? (telaInicial ? 'ligada' : 'desligada')
          : null,
    );
    TravaNoApp.carregar(ligada: trava);
    await LimiteDeVolume.definir(limite);
    addTearDown(() {
      mensageiro.setMockMethodCallHandler(aparelhoCanal, null);
      mensageiro.setMockMethodCallHandler(telaInicialCanal, null);
      mensageiro.setMockMethodCallHandler(voltaCanal, null);
      TravaNoApp.carregar(ligada: false);
      LimiteDeVolume.definir(null);
    });
  }

  Future<PerfilDeCrianca> ana(WidgetTester tester) async =>
      (await tester.runAsync(
        () => (banco.select(
          banco.perfisDeCrianca,
        )..where((p) => p.id.equals('p1'))).getSingle(),
      ))!;

  for (final (aparelho, _, _, ehTv) in _aparelhos) {
    // Os apps liberados são do celular e do tablet: a TV não tem seções.
    if (!ehTv) {
      Future<void> secao(
        WidgetTester tester,
        String nome,
        String? rotuloDaSecao,
      ) async {
        final perfil = await ana(tester);
        final apps = await tester.runAsync(_appsDaPrevia);
        await fotografar(
          tester,
          aparelho,
          nome,
          HomeCrianca(banco: banco, perfil: perfil, apps: _Apps(apps!)),
          antes: rotuloDaSecao == null
              ? null
              : () async {
                  // Pelo foco, e não pelo texto: no celular a pílula é só
                  // o ícone.
                  await tester.tap(
                    find.byWidgetPredicate(
                      (w) =>
                          w is Focus &&
                          w.focusNode?.debugLabel == 'secao-$rotuloDaSecao',
                    ),
                  );
                },
        );
      }

      testWidgets('$aparelho: home com seções', (tester) async {
        await secao(tester, '2b-home-secoes', null);
      });
      testWidgets('$aparelho: jogos', (tester) async {
        await secao(tester, '2c-jogos', 'jogos');
      });
      testWidgets('$aparelho: fotos', (tester) async {
        await secao(tester, '2d-fotos', 'fotos');
      });
    }

    testWidgets('$aparelho: abertura', (tester) async {
      await fotografar(
        tester,
        aparelho,
        '0-abertura',
        TelaDeAbertura(aoTerminar: () {}, parado: true),
      );
    });

    testWidgets('$aparelho: seletor', (tester) async {
      await fotografar(tester, aparelho, '1-seletor', const SeletorDePerfil());
    });

    testWidgets('$aparelho: home', (tester) async {
      final perfil = await ana(tester);
      await fotografar(
        tester,
        aparelho,
        '2-home',
        HomeCrianca(banco: banco, perfil: perfil),
      );
    });

    // Um tema escuro e um claro: é onde a leitura dos títulos se prova.
    for (final tema in const ['espaco', 'gatinhos']) {
      testWidgets('$aparelho: home com o tema $tema', (tester) async {
        final perfil = await ana(tester);
        await fotografar(
          tester,
          aparelho,
          '2e-home-tema-$tema',
          HomeCrianca(
            banco: banco,
            perfil: perfil,
            fundo: FundoDeTema(TemaDeFundo.porId(tema)!),
          ),
        );
      });
    }

    testWidgets('$aparelho: temas', (tester) async {
      final perfil = await ana(tester);
      await tester.runAsync(() => banco.escolherTemaDoPerfil('p1', 'gatinhos'));
      await fotografar(
        tester,
        aparelho,
        '2f-temas',
        TelaDeTemas(
          banco: banco,
          perfil: perfil,
          fotos: const _GaleriaDaPrevia(),
        ),
      );
    });

    testWidgets('$aparelho: pais', (tester) async {
      await simularProtecoes(tester, limite: 60);
      await fotografar(
        tester,
        aparelho,
        '3-pais',
        AreaDePais(
          banco: banco,
          familiaId: 'f1',
          superficieDoPreVoo: const SizedBox.shrink(),
          caixaDeRecebidos: const _CaixaVazia(),
          abaInicial: AbaDosPais.videos,
        ),
      );
    });

    testWidgets('$aparelho: pais rolada', (tester) async {
      await fotografar(
        tester,
        aparelho,
        '4-pais-rolada',
        AreaDePais(
          banco: banco,
          familiaId: 'f1',
          superficieDoPreVoo: const SizedBox.shrink(),
          caixaDeRecebidos: const _CaixaVazia(),
          abaInicial: AbaDosPais.videos,
        ),
        antes: () async {
          await tester.drag(
            find.byType(Scrollable).first,
            const Offset(0, -420),
          );
        },
      );
    });

    // As outras abas da área dos pais. A de vídeos é a "3-pais", acima.
    for (final (nome, aba) in const [
      ('3b-pais-criancas', AbaDosPais.criancas),
      ('3c-pais-controle', AbaDosPais.controle),
      ('3d-pais-sincronizar', AbaDosPais.sincronizar),
      ('3e-pais-ajustes', AbaDosPais.ajustes),
    ]) {
      testWidgets('$aparelho: aba ${aba.rotulo}', (tester) async {
        // O painel do controle só aparece se houver um tablet pareado.
        await simularProtecoes(tester, telaInicial: true, limite: 60);
        ReceptorDoControle? tablet;
        if (aba == AbaDosPais.controle || aba == AbaDosPais.sincronizar) {
          final (controle, t) = (await tester.runAsync(
            () => _controleDaPrevia(banco),
          ))!;
          ControlePorPerto.doApp = controle;
          tablet = t;
        }
        addTearDown(() async {
          ControlePorPerto.doApp = null;
          await tester.runAsync(() async => tablet?.desligar());
        });
        await fotografar(
          tester,
          aparelho,
          nome,
          AreaDePais(
            banco: banco,
            familiaId: 'f1',
            superficieDoPreVoo: const SizedBox.shrink(),
            caixaDeRecebidos: const _CaixaVazia(),
            abaInicial: aba,
          ),
          // O painel pergunta ao tablet como ele está assim que abre: dá
          // tempo de a resposta chegar pela rede antes da foto.
          antes: tablet == null
              ? null
              : () async {
                  for (var i = 0; i < 12; i++) {
                    await tester.runAsync(
                      () => Future<void>.delayed(
                        const Duration(milliseconds: 250),
                      ),
                    );
                    await tester.pump(const Duration(milliseconds: 250));
                  }
                },
        );
      });
    }

    // "Este aparelho" não existe na TV: a TV não vira tela inicial.
    final semTv = aparelho == 'tv';
    Widget esteAparelho() => AreaDePais(
      banco: banco,
      familiaId: 'f1',
      superficieDoPreVoo: const SizedBox.shrink(),
      caixaDeRecebidos: const _CaixaVazia(),
      abaInicial: AbaDosPais.esteAparelho,
    );

    testWidgets('$aparelho: este aparelho', skip: semTv, (tester) async {
      await simularProtecoes(tester, trava: false, limite: 60);
      await fotografar(tester, aparelho, '5b-este-aparelho', esteAparelho());
    });

    testWidgets('$aparelho: este aparelho rolada', skip: semTv, (tester) async {
      await simularProtecoes(tester, trava: false, limite: 60);
      await fotografar(
        tester,
        aparelho,
        '5d-este-aparelho-rolada',
        esteAparelho(),
        antes: () async {
          await tester.drag(
            find.byType(Scrollable).first,
            const Offset(0, -700),
          );
        },
      );
    });

    testWidgets('$aparelho: este aparelho ligado', skip: semTv, (tester) async {
      await simularProtecoes(
        tester,
        telaInicial: true,
        trava: true,
        travado: true,
        limite: 30,
      );
      await fotografar(
        tester,
        aparelho,
        '5c-este-aparelho-ligado',
        esteAparelho(),
      );
    });

    testWidgets('$aparelho: categorias', (tester) async {
      await fotografar(
        tester,
        aparelho,
        '6-categorias',
        TelaColecoes(banco: banco, familiaId: 'f1'),
      );
    });

    testWidgets('$aparelho: perfis', (tester) async {
      await fotografar(
        tester,
        aparelho,
        '7-perfis',
        TelaPerfis(banco: banco, familiaId: 'f1'),
      );
    });

    testWidgets('$aparelho: tempo', (tester) async {
      await fotografar(
        tester,
        aparelho,
        '8-tempo',
        TelaTempoDeTela(banco: banco, familiaId: 'f1'),
      );
    });
  }
}
