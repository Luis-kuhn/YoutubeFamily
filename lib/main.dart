import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'auth/atalho_da_trava.dart';
import 'auth/tela_inicial.dart';
import 'auth/trava_no_app.dart';
import 'controle/controle_por_perto.dart';
import 'dados/banco.dart';
import 'dados/familia_local.dart';
import 'kid/cores.dart';
import 'l10n/idioma.dart';
import 'l10n/lingua_do_android.dart';
import 'player/limite_de_volume.dart';
import 'sincronia/controle.dart';
import 'telas/seletor_de_perfil.dart';
import 'tempo/fora_do_burrow.dart';
import 'ui/abertura.dart';
import 'ui/barras_do_sistema.dart';
import 'ui/camada_da_trava.dart';
import 'ui/marca.dart';
import 'ui/modo_tv.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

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

  // Só faz algo no aparelho em que o Burrow é a tela inicial — nos outros o
  // botão de início nunca chega aqui.
  TelaInicial.ouvirOBotaoDeInicio();

  // Na língua do aparelho (ou em inglês, se o app não a tiver) para o que
  // roda antes do primeiro quadro. A que o pai escolheu nos Ajustes, se
  // houver, chega quando o banco abrir, ainda na abertura.
  Idioma.definir(
    Lingua.doAparelho(WidgetsBinding.instance.platformDispatcher.locales),
  );

  runApp(const BurrowApp());
}

/// O tema do app inteiro — as cores do Burrow em cima do Material.
///
/// Função, e não constante solta no `MaterialApp`, para os testes e as
/// ferramentas de captura montarem as telas com o mesmo tema do aparelho.
ThemeData temaDoApp() {
  final esquema = ColorScheme.fromSeed(
    seedColor: CoresCrianca.violeta,
    primary: CoresCrianca.violeta,
    secondary: CoresCrianca.coral,
    surface: Colors.white,
    onSurface: CoresCrianca.ink,
  );
  return ThemeData(
    colorScheme: esquema,
    scaffoldBackgroundColor: CoresCrianca.cream,
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: CoresCrianca.violeta,
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: CoresCrianca.violeta,
      selectionColor: CoresCrianca.lavanda.withValues(alpha: 0.45),
      selectionHandleColor: CoresCrianca.violeta,
    ),
  );
}

class BurrowApp extends StatelessWidget {
  const BurrowApp({super.key});

  @override
  Widget build(BuildContext context) {
    // A língua escolhida nos Ajustes ou, sem escolha, a do aparelho. Trocar
    // de língua refaz o app na hora, com as telas abertas onde estavam. O árabe vira a
    // tela da direita para a esquerda sozinho, pelos textos do Material.
    return ValueListenableBuilder<Lingua>(
      valueListenable: Idioma.atual,
      builder: (context, lingua, _) => MaterialApp(
        title: Marca.nome,
        debugShowCheckedModeBanner: false,
        theme: temaDoApp(),
        locale: lingua.locale,
        localizationsDelegates: Textos.localizationsDelegates,
        supportedLocales: Textos.supportedLocales,
        navigatorKey: TelaInicial.navegador,
        // Observa a primeira tecla direcional para ligar o modo TV mesmo se
        // a checagem nativa não reconhecer o aparelho. A camada da trava
        // fica acima do navegador: o cadeado da "Trava rápida" cobre
        // qualquer tela.
        builder: (context, child) => ModoTv.observador(
          child: CamadaDaTrava(child: child ?? const SizedBox.shrink()),
        ),
        home: const RaizDoApp(),
      ),
    );
  }
}

/// Dona do [Banco] e ponto de entrada real.
///
/// O app abre **direto no modo criança**: a criança nunca vê uma porta para
/// a área de pais. O único caminho até lá são os três toques no coelho,
/// seguidos do PIN.
class RaizDoApp extends StatefulWidget {
  const RaizDoApp({super.key});

  @override
  State<RaizDoApp> createState() => _RaizDoAppState();
}

class _RaizDoAppState extends State<RaizDoApp> with WidgetsBindingObserver {
  /// Quanto dura o corte da abertura para o app.
  static const _transicao = Duration(milliseconds: 400);

  late final Banco _banco;
  late final Future<void> _pronto;
  bool _aberturaTerminou = false;

  @override
  void initState() {
    super.initState();
    // Abre o banco agora, no mesmo instante em que a abertura começa: os
    // dois segundos e pouco do coelho saindo da toca cobrem a preparação da
    // família, e o app fica pronto antes de alguém notar que esperou.
    _banco = Banco();
    WidgetsBinding.instance.addObserver(this);
    _pronto = Future.wait([
      FamiliaLocal.garantir(_banco),
      _banco.lingua().then((escolhida) {
        _aplicarLingua(escolhida);
        LinguaDoAndroid.contar(escolhida);
      }),
      _banco.esconderBarrasDoSistema().then(
        (esconder) => BarrasDoSistema.definir(esconder: esconder),
      ),
      // Só guarda a escolha: a trava liga ao abrir um vídeo.
      _banco.volumeMaximo().then(LimiteDeVolume.definir),
      // Também só guarda: a trava fixa quando a abertura termina.
      _banco.travarNoApp().then(
        (travar) => TravaNoApp.carregar(ligada: travar),
      ),
      // O atalho já vale com o seletor de perfil na tela.
      _banco.atalhoDaTrava().then(
        (ligado) => AtalhoDaTrava.instalar(
          banco: _banco,
          navegador: TelaInicial.navegador,
          ligado: ligado,
        ),
      ),
    ]).then((_) {});

    // A sincronização pelo Google Drive. Só no Android: no iOS e no web o
    // `google_sign_in` pede configuração própria que ainda não existe. Na
    // Fire TV o controle nasce, mas nunca conecta: o cartão dos ajustes
    // pergunta antes se o aparelho tem os serviços do Google.
    // O controle por perto: o celular do pai pausa este aparelho e muda o
    // volume máximo dele, pela rede local ou pelo Nearby. Não entra no
    // `_pronto`: ele fala com o lado nativo, e um canal que não responde
    // (num widget test, por exemplo) não pode segurar o app. A pausa gravada
    // volta durante a abertura do coelho, antes de a criança chegar à home.
    if (!kIsWeb) {
      unawaited(
        _pronto.then((_) async {
          try {
            ControlePorPerto.doApp = await ControlePorPerto.abrir(
              _banco,
              // O celular do pai pediu "sincronize agora": uma rodada do
              // Drive na hora, se este aparelho estiver ligado a ele.
              aoPedirSincronia: () async {
                final drive = ControleDoDrive.doApp;
                if (drive == null || !drive.estado.conectado) return false;
                unawaited(drive.sincronizar());
                return true;
              },
            );
          } catch (erro) {
            // Sem o controle o app funciona igual; só o celular do pai não
            // alcança este aparelho.
            debugPrint('Controle por perto não abriu: $erro');
          }
        }),
      );
    }

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      final drive = ControleDoDrive(
        banco: _banco,
        familiaId: FamiliaLocal.id,
        fundos: ControleDoDrive.fotosDoAparelho(),
      );
      // Este aparelho mandou algo para o Drive (vídeos aprovados, um tema
      // novo): os aparelhos que ele controla por perto sincronizam na hora.
      drive.aoEnviar = () =>
          unawaited(ControlePorPerto.doApp?.avisarAparelhos());
      ControleDoDrive.doApp = drive;
      unawaited(_pronto.then((_) => drive.iniciar()));

      // O tempo nos jogos, e o Burrow se abrindo por cima deles quando o
      // tempo acaba ou o pai pausa. Só age onde o Burrow é a tela inicial.
      ForaDoBurrow.doApp = ForaDoBurrow(banco: _banco)..comecar();
    }
  }

  /// A escolhida nos Ajustes ou, sem escolha, a do aparelho.
  void _aplicarLingua(Lingua? escolhida) => Idioma.definir(
    escolhida ??
        Lingua.doAparelho(WidgetsBinding.instance.platformDispatcher.locales),
  );

  /// O pai trocou a língua do aparelho com o app aberto. Só muda o app se
  /// ele nunca escolheu uma nos Ajustes: a escolha dele vence o aparelho.
  @override
  void didChangeLocales(List<Locale>? locales) {
    unawaited(
      _banco.lingua().then((escolhida) {
        if (escolhida == null) _aplicarLingua(null);
      }),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(ControlePorPerto.doApp?.fechar());
    ControlePorPerto.doApp = null;
    ControleDoDrive.doApp?.fechar();
    ControleDoDrive.doApp = null;
    ForaDoBurrow.doApp?.fechar();
    ForaDoBurrow.doApp = null;
    _banco.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: _transicao,
      // O padrão do `AnimatedSwitcher` empilha os dois filhos com restrições
      // frouxas, e aí a abertura encolheria para o próprio tamanho no meio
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
      aoTerminar: () {
        setState(() => _aberturaTerminou = true);
        // Depois da abertura, e não junto com o banco: a pergunta "Fixar
        // app?" do Android cairia em cima do coelho saindo da toca.
        unawaited(_pronto.then((_) => TravaNoApp.comecar()));
      },
    );
  }

  Widget _conteudo() {
    return FutureBuilder<void>(
      key: const ValueKey('conteudo'),
      future: _pronto,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          // Na prática ninguém vê isto: o banco termina muito antes da
          // abertura. Fica de pé para um aparelho lento demais.
          return const Scaffold(
            backgroundColor: CoresCrianca.cream,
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
