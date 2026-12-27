import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../telas/home_crianca.dart';

/// Se o Burrow é a tela inicial deste aparelho.
enum SituacaoDaTelaInicial {
  /// TV, iOS, web, ou build sem o canal: daqui não há como ser a tela
  /// inicial.
  indisponivel,
  desligada,
  ligada,
}

/// Como terminou o pedido para o Burrow virar a tela inicial.
enum PedidoDaTelaInicial {
  /// Virou. O app fecha e reabre como tela inicial, com a abertura do coelho.
  ligada,

  /// Alguém disse não na caixa do Android.
  recusada,

  /// Antes do Android 10 não há caixa: abriu a lista de telas iniciais nos
  /// ajustes do Android, e o resultado aparece na volta para o app.
  ajustes,

  /// O app está fixado na tela ("Travar no Burrow"), e o Android não mostra
  /// a caixa de outro app por cima de uma fixação.
  travado,

  /// Sem como pedir.
  indisponivel,
}

/// O "Usar como tela inicial" dos ajustes: o Burrow no lugar da tela inicial
/// do Android, no aparelho em que o pai escolher.
///
/// O botão de início sempre volta para o Burrow, o Voltar na primeira tela não
/// sai dele, e o resto do aparelho (ajustes do Android, Play Store, os outros
/// apps) some da vista da criança sem deixar de existir. Quem chegar a um app
/// não liberado por outro caminho — a cortina de notificações, um anúncio
/// dentro do jogo — é trazido de volta pelo `ForaDoBurrow`, se o pai deu ao
/// Burrow o "Acesso ao uso". Prender a criança no Burrow é o papel da
/// [TravaNoApp].
///
/// Cada aparelho decide por si. A escolha mora no Android (`TelaInicial.kt`),
/// não no banco — no celular do pai, onde ninguém liga, o Burrow continua um
/// app comum, e a troca de catálogo não a leva para lá.
abstract final class TelaInicial {
  /// Canal próprio, e não o `safeyoutube/dispositivo` das outras funções:
  /// aqui o Android também chama o Dart (o botão de início), e um canal só
  /// aceita um ouvinte do lado Dart.
  static const _canal = MethodChannel('safeyoutube/tela_inicial');

  /// O navegador do app inteiro: o botão de início chega sem tela nenhuma
  /// por perto, e precisa achar a home da criança a partir de qualquer uma.
  static final navegador = GlobalKey<NavigatorState>();

  /// Sobe a cada toque no botão de início com o Burrow já na tela. A home da
  /// criança ouve e volta para a seção principal, como a página inicial de
  /// um launcher.
  static final toquesComOBurrowNaFrente = ValueNotifier<int>(0);

  /// Chamado uma vez, no `main`.
  static void ouvirOBotaoDeInicio() {
    _canal.setMethodCallHandler((chamada) async {
      if (chamada.method != 'botaoHome') return;
      final argumentos = chamada.arguments;
      voltarParaACrianca(
        jaNaFrente: argumentos is Map && argumentos['naFrente'] == true,
      );
    });
  }

  /// O botão de início: volta para a home do perfil que está aberto — saindo
  /// do vídeo, do teclado do PIN e da área de pais.
  ///
  /// Sem perfil aberto, volta para a escolha de perfil. Fechar a área de pais
  /// é de propósito: o adulto que entrega o aparelho com ela aberta não deixa
  /// a criança a um toque dos ajustes.
  ///
  /// [jaNaFrente]: o Burrow já estava na tela (e não voltando de um jogo).
  /// Aí a home também volta para a seção principal.
  static void voltarParaACrianca({
    bool jaNaFrente = false,
    @visibleForTesting NavigatorState? navegadorDoTeste,
  }) {
    final nav = navegadorDoTeste ?? navegador.currentState;
    if (nav != null) {
      nav.popUntil(
        (rota) => rota.isFirst || rota.settings.name == HomeCrianca.nomeDaRota,
      );
    }
    if (jaNaFrente) toquesComOBurrowNaFrente.value++;
  }

  static Future<SituacaoDaTelaInicial> situacao() async {
    return switch (await _chamar<String>('situacao')) {
      'ligada' => SituacaoDaTelaInicial.ligada,
      'desligada' => SituacaoDaTelaInicial.desligada,
      _ => SituacaoDaTelaInicial.indisponivel,
    };
  }

  /// Pede ao Android para o Burrow virar a tela inicial. Ele mostra a caixa
  /// dele; quem estiver com o aparelho confirma ou não.
  static Future<PedidoDaTelaInicial> ligar() async {
    return switch (await _chamar<String>('ligar')) {
      'ligada' => PedidoDaTelaInicial.ligada,
      'recusada' => PedidoDaTelaInicial.recusada,
      'ajustes' => PedidoDaTelaInicial.ajustes,
      'travado' => PedidoDaTelaInicial.travado,
      _ => PedidoDaTelaInicial.indisponivel,
    };
  }

  /// Devolve o aparelho à tela inicial de antes. Se o Burrow era a tela
  /// inicial, o Android leva o pai até ela na hora.
  static Future<void> desligar() => _chamar<void>('desligar');

  static bool get _noAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Num widget test o canal sem handler nunca responde: quem chama de uma
  /// tela não espera por isto no carregamento.
  static Future<T?> _chamar<T>(String metodo) async {
    if (!_noAndroid) return null;
    try {
      return await _canal.invokeMethod<T>(metodo);
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }
}
