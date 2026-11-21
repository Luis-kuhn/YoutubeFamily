import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

import 'dados/banco.dart';
import 'dados/familia_local.dart';
import 'telas/seletor_de_perfil.dart';
import 'ui/abertura.dart';
import 'ui/barras_do_sistema.dart';
import 'ui/modo_tv.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Começa primeiro e é esperado por último: abrir o decodificador é a
  // parte cara da subida, e não há razão para a orientação e a detecção de
  // TV ficarem na fila atrás dela.
  final abertura = Abertura.carregar();

  // Paisagem sempre, em todo aparelho — decisão de produto. Uma interface
  // só: celular deitado é uma TV pequena.
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  // Escondidas antes do primeiro quadro, para a abertura já nascer em tela
  // cheia. A escolha gravada pelo pai só chega quando o banco abrir — se for
  // "mostrar", as barras voltam ali.
  unawaited(BarrasDoSistema.aplicar());

  // Antes do primeiro quadro, senão a TV abre com um item focado e nenhum
  // anel desenhado.
  ModoTv.realceSempreVisivel();
  await ModoTv.detectar();

  runApp(SafeYoutubeApp(abertura: await abertura));
}

class SafeYoutubeApp extends StatelessWidget {
  const SafeYoutubeApp({super.key, required this.abertura});

  /// O vídeo de abertura, já decodificado no `main`. `null` quando não deu
  /// para carregar — o app abre sem abertura nenhuma.
  final VideoPlayerController? abertura;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SafeYoutube',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFFF8FAE)),
        scaffoldBackgroundColor: const Color(0xFFFFF7EC),
      ),
      // Observa a primeira tecla direcional para ligar o modo TV mesmo se a
      // checagem nativa não reconhecer o aparelho.
      builder: (context, child) =>
          ModoTv.observador(child: child ?? const SizedBox.shrink()),
      home: RaizDoApp(abertura: abertura),
    );
  }
}

/// Dona do [Banco] e ponto de entrada real.
///
/// O app abre **direto no modo criança**: a criança nunca vê uma porta para
/// a área de pais. O único caminho até lá são os três toques no coelho,
/// seguidos do PIN.
class RaizDoApp extends StatefulWidget {
  const RaizDoApp({super.key, required this.abertura});

  final VideoPlayerController? abertura;

  @override
  State<RaizDoApp> createState() => _RaizDoAppState();
}

class _RaizDoAppState extends State<RaizDoApp> {
  /// Quanto dura o corte da abertura para o app.
  static const _transicao = Duration(milliseconds: 400);

  late final Banco _banco;
  late final Future<void> _pronto;
  bool _aberturaTerminou = false;

  @override
  void initState() {
    super.initState();
    // Abre o banco agora, no mesmo instante em que a abertura começa a
    // tocar: os quase seis segundos de vídeo cobrem a preparação da família
    // com folga, e o app fica pronto antes de alguém notar que esperou.
    _banco = Banco();
    _pronto = Future.wait([
      FamiliaLocal.garantir(_banco),
      _banco.esconderBarrasDoSistema().then(
        (esconder) => BarrasDoSistema.definir(esconder: esconder),
      ),
    ]).then((_) {});
  }

  @override
  void dispose() {
    _banco.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: _transicao,
      // O padrão do `AnimatedSwitcher` empilha os dois filhos com restrições
      // frouxas, e aí a abertura encolheria para o tamanho do vídeo no meio
      // da tela durante o cruzamento. Com `expand` as duas telas ocupam a
      // tela inteira, que é o que faz o corte parecer um corte.
      layoutBuilder: (atual, anteriores) =>
          Stack(fit: StackFit.expand, children: [...anteriores, ?atual]),
      child: _aberturaTerminou ? _conteudo() : _abertura(),
    );
  }

  Widget _abertura() {
    return TelaDeAbertura(
      key: const ValueKey('abertura'),
      controlador: widget.abertura,
      aoTerminar: () => setState(() => _aberturaTerminou = true),
    );
  }

  Widget _conteudo() {
    return FutureBuilder<void>(
      key: const ValueKey('conteudo'),
      future: _pronto,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          // Na prática ninguém vê isto: o banco termina muito antes do
          // vídeo. Fica de pé para o caso do vídeo ter falhado e a abertura
          // ter durado um quadro só.
          return const Scaffold(
            backgroundColor: Color(0xFFFFF7EC),
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return SessaoDoApp(
          banco: _banco,
          familiaId: FamiliaLocal.id,
          child: const SeletorDePerfil(),
        );
      },
    );
  }
}

/// O [Banco] e a família ativa, disponíveis para toda a árvore.
///
/// Antes eram passados de tela em tela por parâmetro, o que já estava em
/// cinco lugares e ia piorar com as telas novas.
class SessaoDoApp extends InheritedWidget {
  const SessaoDoApp({
    super.key,
    required this.banco,
    required this.familiaId,
    required super.child,
  });

  final Banco banco;
  final String familiaId;

  static SessaoDoApp de(BuildContext context) {
    final encontrada = context
        .dependOnInheritedWidgetOfExactType<SessaoDoApp>();
    assert(encontrada != null, 'SessaoDoApp não encontrada acima desta tela.');
    return encontrada!;
  }

  @override
  bool updateShouldNotify(SessaoDoApp anterior) =>
      banco != anterior.banco || familiaId != anterior.familiaId;
}
