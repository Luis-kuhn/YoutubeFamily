// Gera os gráficos da página da loja (Play Console) a partir das telas de
// verdade do app.
//
// Fica fora de `test/` para não rodar com o `flutter test` normal. Para gerar:
//
//     flutter test tool/loja/capturas_test.dart
//     sh tool/loja/converter.sh
//
// Saída em `build/loja/` (PNG com alfa); o `converter.sh` tira o alfa e
// copia para `docs/loja/`, nos formatos que o Play aceita.
//
// Os vídeos, canais e miniaturas são inventados e desenhados aqui: nada de
// miniatura de canal real na loja, que é conteúdo de terceiro.
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:drift/drift.dart' hide Column;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/dados/banco.dart';
import 'package:safeyoutube/dados/enums.dart';
import 'package:safeyoutube/ingestao/recebidos.dart';
import 'package:safeyoutube/kid/cores.dart';
import 'package:safeyoutube/kid/mascote.dart';
import 'package:safeyoutube/main.dart';
import 'package:safeyoutube/telas/area_de_pais.dart';
import 'package:safeyoutube/telas/home_crianca.dart';
import 'package:safeyoutube/telas/seletor_de_perfil.dart';
import 'package:safeyoutube/telas/tempo_de_tela.dart';

const _bruto = 'build/loja/bruto';
const _final = 'build/loja/png';

/// Celular deitado 16:9 — 960×540 lógicos a 2x = 1920×1080.
const _logico = Size(960, 540);
const _dpr = 2.0;

class _Cena {
  const _Cena(this.categoria, this.emoji, this.titulo, this.canal, this.seg);
  final String categoria;
  final String emoji;
  final String titulo;
  final String canal;
  final int seg;
}

const _categorias = <String, (String, Color, Color)>{
  'Dinossauros': ('🦕', Color(0xFFB7EAC0), Color(0xFF6FCB86)),
  'Músicas': ('🎵', Color(0xFFFFD866), Color(0xFFFFA94D)),
  'Bichos': ('🐾', Color(0xFFFFB4C6), Color(0xFFFF7FA0)),
  'Ciência': ('🔬', Color(0xFF9FE0E8), Color(0xFF5FB4E0)),
};

const _cenas = <_Cena>[
  _Cena(
    'Dinossauros',
    '🦖',
    'Como o T-Rex andava?',
    'Pequenos Exploradores',
    412,
  ),
  _Cena(
    'Dinossauros',
    '🥚',
    'Ovos de dinossauro',
    'Pequenos Exploradores',
    365,
  ),
  _Cena('Dinossauros', '🦕', 'O maior de todos', 'Toca da Ciência', 498),
  _Cena('Dinossauros', '🦴', 'Fósseis no quintal', 'Toca da Ciência', 301),
  _Cena('Músicas', '🌈', 'Canção das cores', 'Lá-Lá Cantorias', 154),
  _Cena('Músicas', '🥁', 'Bateria de panela', 'Lá-Lá Cantorias', 203),
  _Cena('Músicas', '🐸', 'A dança do sapo', 'Coral da Lagoa', 176),
  _Cena('Músicas', '🎸', 'Violão para pequenos', 'Coral da Lagoa', 260),
  _Cena('Bichos', '🐧', 'Um dia com os pinguins', 'Bicho Curioso', 433),
  _Cena('Bichos', '🐱', 'Por que o gato ronrona?', 'Bicho Curioso', 287),
  _Cena('Bichos', '🐘', 'Elefantes no banho', 'Bicho Curioso', 352),
  _Cena('Bichos', '🐝', 'A casa da abelha', 'Jardim Falante', 318),
  _Cena('Ciência', '🚀', 'Viagem até a Lua', 'Toca da Ciência', 540),
  _Cena('Ciência', '🌋', 'Vulcão de bicarbonato', 'Toca da Ciência', 275),
  _Cena('Ciência', '🌧️', 'De onde vem a chuva?', 'Pequenos Exploradores', 329),
  _Cena('Ciência', '🧲', 'Ímãs mágicos', 'Pequenos Exploradores', 241),
];

/// Ainda esperando o pai: aparecem na área de pais.
const _pendentes = <_Cena>[
  _Cena('Ciência', '🔺', 'Aprendendo as formas', 'Pequenos Exploradores', 222),
  _Cena('Bichos', '🐢', 'A tartaruga e o mar', 'Bicho Curioso', 381),
];

/// Legendas das capturas, na ordem dos arquivos.
const _legendas = <String, List<String>>{
  'en-US': [
    'Only the videos you picked',
    'A profile for each child',
    'Add many videos at once',
    'Screen time, your way',
    "When time's up, the bunny says bye",
  ],
  'pt-BR': [
    'Só os vídeos que você escolheu',
    'Um perfil para cada criança',
    'Adicione vários vídeos de uma vez',
    'Tempo de tela do seu jeito',
    'Acabou o tempo? O coelho se despede',
  ],
};

const _slogan = <String, String>{
  'en-US': 'Only the videos\nyou picked.',
  'pt-BR': 'Só os vídeos que\nvocê escolheu.',
};

const _capturas = ['1-home', '2-perfis', '3-pais', '4-tempo', '5-acabou'];

Future<void> _fonte(String familia, List<String> arquivos) async {
  final l = FontLoader(familia);
  for (final a in arquivos) {
    l.addFont(Future.value(ByteData.sublistView(File(a).readAsBytesSync())));
  }
  await l.load();
}

/// Só deixa o HttpClient falar com o servidor local das miniaturas. Sem
/// isto, a área de pais sairia consultando o YouTube de dentro do gerador.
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

/// Uma miniatura 16:9 desenhada aqui: degradê, bolinhas, chão ondulado e o
/// emoji grande. Cada cena tem a cor da sua categoria.
Future<Uint8List> _miniatura(_Cena c, int semente) async {
  const w = 640.0, h = 360.0;
  final (_, claro, forte) = _categorias[c.categoria]!;
  final gravador = ui.PictureRecorder();
  final canvas = Canvas(gravador);
  canvas.drawRect(
    const Rect.fromLTWH(0, 0, w, h),
    Paint()
      ..shader = ui.Gradient.linear(Offset.zero, const Offset(w, h), [
        Color.lerp(claro, Colors.white, 0.35)!,
        claro,
      ]),
  );
  final r = math.Random(semente);
  for (var i = 0; i < 14; i++) {
    canvas.drawCircle(
      Offset(r.nextDouble() * w, r.nextDouble() * h * 0.7),
      6 + r.nextDouble() * 22,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.35 + r.nextDouble() * 0.3),
    );
  }
  final chao = Path()..moveTo(0, h * 0.78);
  for (var x = 0.0; x <= w; x += 20) {
    chao.lineTo(x, h * 0.78 + math.sin(x / 60 + semente) * 12);
  }
  chao
    ..lineTo(w, h)
    ..lineTo(0, h)
    ..close();
  canvas.drawPath(chao, Paint()..color = forte.withValues(alpha: 0.85));

  final tp = TextPainter(
    text: TextSpan(
      text: c.emoji,
      style: const TextStyle(fontSize: 190, fontFamily: 'Emoji'),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  tp.paint(canvas, Offset((w - tp.width) / 2, (h - tp.height) / 2 - 10));

  final imagem = await gravador.endRecording().toImage(w.toInt(), h.toInt());
  final png = await imagem.toByteData(format: ui.ImageByteFormat.png);
  return png!.buffer.asUint8List();
}

class _CaixaVazia implements CaixaDeRecebidos {
  const _CaixaVazia();
  @override
  Future<List<Recebido>> ler() async => const [];
  @override
  Future<void> esquecer(Iterable<String> ids) async {}
}

// ---------------------------------------------------------------------------
// A toca: o cenário do ícone e da imagem de destaque.
// ---------------------------------------------------------------------------

/// Céu, nuvens, morro e o buraco da toca. O coelho é desenhado por cima,
/// cortado na linha do buraco, para parecer que está saindo dele.
class _PintorDaToca extends CustomPainter {
  const _PintorDaToca({
    required this.topoDoMorro,
    required this.buraco,
    required this.larguraDoBuraco,
    this.nuvens = const [],
  });

  final double topoDoMorro;
  final Offset buraco;
  final double larguraDoBuraco;
  final List<(Offset, double)> nuvens;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.linear(Offset.zero, Offset(0, h), const [
          Color(0xFF8FD8E3),
          Color(0xFFD7F5F7),
        ]),
    );

    final branco = Paint()..color = Colors.white.withValues(alpha: 0.9);
    for (final (c, r) in nuvens) {
      canvas.drawOval(
        Rect.fromCenter(center: c, width: r * 2.6, height: r * 1.1),
        branco,
      );
      canvas.drawCircle(c.translate(-r * 0.35, -r * 0.35), r * 0.62, branco);
      canvas.drawCircle(c.translate(r * 0.35, -r * 0.2), r * 0.5, branco);
    }

    // Morro de trás, mais claro, e o da frente, onde fica a toca.
    final fundo = Path()
      ..moveTo(0, topoDoMorro + h * 0.06)
      ..quadraticBezierTo(w * 0.8, topoDoMorro - h * 0.08, w, topoDoMorro)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(fundo, Paint()..color = CoresCrianca.mint);

    final frente = Path()
      ..moveTo(0, topoDoMorro + h * 0.02)
      ..quadraticBezierTo(
        buraco.dx,
        topoDoMorro - h * 0.12,
        w,
        topoDoMorro + h * 0.10,
      )
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(frente, Paint()..color = CoresCrianca.mintDeep);

    final alturaDoBuraco = larguraDoBuraco * 0.3;
    canvas.drawOval(
      Rect.fromCenter(
        center: buraco,
        width: larguraDoBuraco,
        height: alturaDoBuraco,
      ),
      Paint()..color = const Color(0xFF5E4A5C),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: buraco.translate(0, alturaDoBuraco * 0.08),
        width: larguraDoBuraco * 0.86,
        height: alturaDoBuraco * 0.74,
      ),
      Paint()..color = const Color(0xFF3E3140),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Corta tudo que passa da linha [base] — só para baixo; as orelhas, que
/// saem por cima da caixa do mascote, continuam inteiras.
class _CorteEmbaixo extends CustomClipper<Rect> {
  const _CorteEmbaixo(this.base);
  final double base;
  @override
  Rect getClip(Size size) => Rect.fromLTRB(-9999, -9999, 9999, base);
  @override
  bool shouldReclip(covariant _CorteEmbaixo old) => old.base != base;
}

/// O coelho saindo da toca, com o centro do buraco em [buraco].
List<Widget> _toca({
  required Offset buraco,
  required double tamanhoDoCoelho,
  required double topoDoMorro,
  List<(Offset, double)> nuvens = const [],
}) {
  // Nas unidades do desenho do mascote (100×100), a linha y=80 passa logo
  // abaixo das bochechas: é onde o coelho "entra" no buraco.
  const linha = 80.0;
  final s = tamanhoDoCoelho / 100;
  return [
    Positioned.fill(
      child: CustomPaint(
        painter: _PintorDaToca(
          topoDoMorro: topoDoMorro,
          buraco: buraco,
          larguraDoBuraco: tamanhoDoCoelho * 0.82,
          nuvens: nuvens,
        ),
      ),
    ),
    Positioned(
      left: buraco.dx - tamanhoDoCoelho / 2,
      top: buraco.dy - linha * s,
      child: ClipRect(
        clipper: _CorteEmbaixo(linha * s),
        child: Mascote(tamanho: tamanhoDoCoelho),
      ),
    ),
  ];
}

Widget _icone() => SizedBox(
  width: 512,
  height: 512,
  child: Stack(
    clipBehavior: Clip.hardEdge,
    children: _toca(
      buraco: const Offset(256, 400),
      tamanhoDoCoelho: 360,
      topoDoMorro: 360,
      nuvens: const [(Offset(78, 120), 34), (Offset(452, 78), 26)],
    ),
  ),
);

Widget _destaque(String idioma) => SizedBox(
  width: 1024,
  height: 500,
  child: Stack(
    clipBehavior: Clip.hardEdge,
    children: [
      ..._toca(
        buraco: const Offset(240, 418),
        tamanhoDoCoelho: 330,
        topoDoMorro: 400,
        nuvens: const [(Offset(70, 70), 30), (Offset(960, 60), 26)],
      ),
      Positioned(
        left: 470,
        top: 92,
        right: 36,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Burrow',
              style: TextStyle(
                fontFamily: 'Roboto',
                fontSize: 132,
                height: 1.0,
                fontWeight: FontWeight.w900,
                color: CoresCrianca.ink,
                letterSpacing: -2,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              _slogan[idioma]!,
              style: const TextStyle(
                fontFamily: 'Roboto',
                fontSize: 44,
                height: 1.15,
                fontWeight: FontWeight.w800,
                color: CoresCrianca.ink,
              ),
            ),
          ],
        ),
      ),
    ],
  ),
);

/// Captura com moldura de aparelho e legenda em cima — 1920×1080.
Widget _quadro(ui.Image tela, String legenda) {
  Widget bolha(double d, Color c) => Container(
    width: d,
    height: d,
    decoration: BoxDecoration(color: c, shape: BoxShape.circle),
  );
  return SizedBox(
    width: 1920,
    height: 1080,
    child: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFF7EC), Color(0xFFFFE4EC)],
        ),
      ),
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Positioned(
            left: -150,
            top: -170,
            child: bolha(460, CoresCrianca.sky.withValues(alpha: 0.5)),
          ),
          Positioned(
            right: -170,
            bottom: -210,
            child: bolha(560, CoresCrianca.sun.withValues(alpha: 0.55)),
          ),
          Positioned(
            right: 120,
            top: -110,
            child: bolha(240, CoresCrianca.mint.withValues(alpha: 0.6)),
          ),
          Positioned(
            left: 90,
            bottom: -120,
            child: bolha(260, CoresCrianca.grape.withValues(alpha: 0.45)),
          ),
          Positioned.fill(
            child: Column(
              children: [
                const SizedBox(height: 52),
                Text(
                  legenda,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: 76,
                    height: 1.15,
                    fontWeight: FontWeight.w900,
                    color: CoresCrianca.ink,
                  ),
                ),
                const SizedBox(height: 40),
                Container(
                  width: 1424,
                  height: 812,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2E2A38),
                    borderRadius: BorderRadius.circular(48),
                    boxShadow: const [
                      BoxShadow(
                        color: Color.fromRGBO(160, 140, 180, 0.35),
                        offset: Offset(0, 18),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(36),
                    child: RawImage(image: tela, fit: BoxFit.cover),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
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

    final todas = [..._cenas, ..._pendentes];
    for (var i = 0; i < todas.length; i++) {
      miniaturas['/t$i.png'] = await _miniatura(todas[i], i);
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
    Directory(_bruto).createSync(recursive: true);
    Directory(_final).createSync(recursive: true);
  });

  tearDownAll(() => servidor.close(force: true));

  setUp(() async {
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTouch;
    banco = Banco(NativeDatabase.memory());
    final agora = DateTime.now();
    await banco
        .into(banco.familias)
        .insert(
          FamiliasCompanion.insert(id: 'f1', nome: 'Casa', criadaEm: agora),
        );
    // PIN qualquer: só precisa existir para a tela não mostrar a dica de
    // primeira vez e oferecer "Mais tempo".
    await banco.definirPin(hash: 'x', salt: 'y');

    const perfis = [
      ('p1', 'Ana', '#FFB4C6'),
      ('p2', 'Theo', '#9FE0E8'),
      ('p3', 'Bia', '#FFD866'),
    ];
    for (final (id, nome, cor) in perfis) {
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

    final nomes = _categorias.keys.toList();
    for (var i = 0; i < nomes.length; i++) {
      await banco
          .into(banco.colecoes)
          .insert(
            ColecoesCompanion.insert(
              id: 'c$i',
              familiaId: 'f1',
              nome: nomes[i],
              icone: Value(_categorias[nomes[i]]!.$1),
              ordem: Value(i),
            ),
          );
    }

    final todas = [..._cenas, ..._pendentes];
    for (var i = 0; i < todas.length; i++) {
      final c = todas[i];
      final pendente = i >= _cenas.length;
      await banco
          .into(banco.videos)
          .insert(
            VideosCompanion.insert(
              id: 'v$i',
              youtubeId: 'demo${i.toString().padLeft(7, '0')}',
              titulo: c.titulo,
              thumbUrl: 'http://127.0.0.1:${servidor.port}/t$i.png',
              duracaoSeg: Value(c.seg),
              canalTitulo: Value(c.canal),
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
              estado: pendente
                  ? EstadoDoVideo.pendente
                  : EstadoDoVideo.aprovado,
              criadoEm: agora.subtract(Duration(minutes: i)),
              aprovadoEm: Value(pendente ? null : agora),
            ),
          );
      if (pendente) continue;
      await banco
          .into(banco.itensDaColecao)
          .insert(
            ItensDaColecaoCompanion.insert(
              colecaoId: 'c${nomes.indexOf(c.categoria)}',
              videoId: 'v$i',
              ordem: Value(i),
            ),
          );
    }

    await banco.definirRegraDeTempo(
      perfilId: 'p1',
      minutosPorDia: 60,
      horaInicio: 8,
      horaFim: 19,
      videosPorSessao: 3,
    );
    await banco.definirRegraDeTempo(perfilId: 'p2', minutosPorDia: 45);
    await banco.definirRegraDeTempo(perfilId: 'p3', minutosPorDia: 30);
    // Theo já gastou o dia: é ele quem mostra a tela de "acabou". Ana usou
    // 25 minutos. Os dois eventos estão concluídos para a home abrir direto
    // nas categorias, sem "Continuar assistindo".
    for (final (id, perfilId, videoId, min) in [
      ('e-theo', 'p2', 'v8', 45),
      ('e-ana', 'p1', 'v12', 25),
    ]) {
      await banco
          .into(banco.eventosDeReproducao)
          .insert(
            EventosDeReproducaoCompanion.insert(
              id: id,
              perfilId: perfilId,
              videoId: videoId,
              iniciadoEm: agora,
              segundosAssistidos: Value(min * 60),
              concluido: const Value(true),
            ),
          );
    }
  });

  tearDown(() => banco.close());

  Widget app(Widget home) => SessaoDoApp(
    banco: banco,
    familiaId: 'f1',
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFFF8FAE)),
        scaffoldBackgroundColor: const Color(0xFFFFF7EC),
        fontFamily: 'Roboto',
        fontFamilyFallback: const ['Emoji'],
      ),
      builder: (context, child) => RepaintBoundary(key: chave, child: child),
      home: home,
    ),
  );

  /// Deixa as miniaturas chegarem do servidor e serem decodificadas.
  Future<void> assentar(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 250)),
      );
      await tester.pump(const Duration(milliseconds: 400));
    }
  }

  Future<void> salvar(
    WidgetTester tester,
    String caminho, {
    double pixelRatio = 1,
  }) async {
    await tester.runAsync(() async {
      final ro =
          chave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final img = await ro.toImage(pixelRatio: pixelRatio);
      final png = await img.toByteData(format: ui.ImageByteFormat.png);
      File(caminho).writeAsBytesSync(png!.buffer.asUint8List());
    });
  }

  Future<void> fotografar(WidgetTester tester, String nome) async {
    await assentar(tester);
    await salvar(tester, '$_bruto/$nome.png', pixelRatio: _dpr);
    // A home deixa um timer pendurado; desmontar e deixar o tempo correr
    // evita a falha de "Timer still pending" depois que a foto já saiu.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(minutes: 5));
  }

  Future<void> montar(WidgetTester tester, Widget home) async {
    tester.view.physicalSize = _logico * _dpr;
    tester.view.devicePixelRatio = _dpr;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app(home));
    await assentar(tester);
  }

  /// Desenha um widget solto, sem app em volta, num tamanho exato.
  Future<void> desenhar(
    WidgetTester tester,
    Size tamanho,
    Widget filho,
    String caminho,
  ) async {
    tester.view.physicalSize = tamanho;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: DefaultTextStyle(
          style: const TextStyle(fontFamilyFallback: ['Emoji']),
          child: RepaintBoundary(key: chave, child: filho),
        ),
      ),
    );
    await tester.pump();
    await salvar(tester, caminho);
  }

  testWidgets('1 home da criança', (tester) async {
    final perfil = await tester.runAsync(
      () => (banco.select(
        banco.perfisDeCrianca,
      )..where((p) => p.id.equals('p1'))).getSingle(),
    );
    await montar(tester, HomeCrianca(banco: banco, perfil: perfil!));
    await fotografar(tester, '1-home');
  });

  testWidgets('2 seletor de perfil', (tester) async {
    await montar(tester, const SeletorDePerfil());
    await fotografar(tester, '2-perfis');
  });

  testWidgets('3 área de pais', (tester) async {
    await montar(
      tester,
      AreaDePais(
        banco: banco,
        familiaId: 'f1',
        superficieDoPreVoo: const SizedBox.shrink(),
        caixaDeRecebidos: const _CaixaVazia(),
      ),
    );
    await fotografar(tester, '3-pais');
  });

  testWidgets('4 tempo de tela', (tester) async {
    await montar(tester, TelaTempoDeTela(banco: banco, familiaId: 'f1'));
    await fotografar(tester, '4-tempo');
  });

  testWidgets('5 acabou o tempo', (tester) async {
    await montar(tester, const SeletorDePerfil());
    await tester.tap(find.text('Theo'));
    await fotografar(tester, '5-acabou');
  });

  testWidgets('ícone e imagem de destaque', (tester) async {
    await desenhar(
      tester,
      const Size(512, 512),
      _icone(),
      '$_final/icone-512.png',
    );
    for (final idioma in _slogan.keys) {
      await desenhar(
        tester,
        const Size(1024, 500),
        _destaque(idioma),
        '$_final/destaque-$idioma.png',
      );
    }
  });

  testWidgets('capturas com legenda', (tester) async {
    for (final idioma in _legendas.keys) {
      Directory('$_final/$idioma').createSync(recursive: true);
      for (var i = 0; i < _capturas.length; i++) {
        final tela = await tester.runAsync(() async {
          final bytes = File('$_bruto/${_capturas[i]}.png').readAsBytesSync();
          final codec = await ui.instantiateImageCodec(bytes);
          return (await codec.getNextFrame()).image;
        });
        await desenhar(
          tester,
          const Size(1920, 1080),
          _quadro(tela!, _legendas[idioma]![i]),
          '$_final/$idioma/${_capturas[i]}.png',
        );
      }
    }
  });
}
