import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Se o app está fixado na tela agora.
enum SituacaoDaTrava {
  /// TV, iOS, web, ou build sem o canal: não há como fixar daqui.
  indisponivel,
  solta,
  travada,
}

/// O que segura a criança dentro da fixação, segundo o Android.
@immutable
class ProtecaoDaTrava {
  const ProtecaoDaTrava({
    required this.temSenhaDeTela,
    required this.pedeSenhaParaSoltar,
  });

  /// Se o aparelho tem PIN, senha ou padrão na tela de bloqueio.
  final bool temSenhaDeTela;

  /// Se soltar a fixação pede a senha de tela. `null` = o Android não deixou
  /// ler a opção, e o pai precisa conferir ele mesmo.
  final bool? pedeSenhaParaSoltar;
}

/// A "Trava no Burrow" dos ajustes: com ela ligada, o app se fixa na tela
/// sempre que abre, e a criança não sai dele sozinha.
///
/// É a fixação de tela do Android (`startLockTask`). Fixado, o botão de
/// início e o de apps recentes param de funcionar e nenhum outro app abre por
/// cima. Quem fixa é um adulto: o Android pergunta antes ("Fixar app?"), toda
/// vez, e não existe jeito de pular a pergunta sem ser dono do aparelho.
///
/// Soltar tem dois caminhos, e os dois pedem senha quando o aparelho está bem
/// configurado:
///
///  * o do sistema — segurar Voltar e Visão geral, ou deslizar para cima e
///    segurar. Nenhum app consegue desligar esse gesto; o que o tranca é a
///    opção do Android de pedir a senha de tela para soltar
///    ([ProtecaoDaTrava.pedeSenhaParaSoltar]);
///  * o do app — desligar a trava nos ajustes, atrás do PIN dos pais.
///
/// Quando fixa sozinho: ao abrir o app ([comecar]) e ao voltar do fundo
/// (alguém trocou de app e voltou). Não fixa ao voltar do bloqueio de tela:
/// soltar a fixação pela senha de tela tranca o aparelho, e o app voltaria da
/// senha pedindo para fixar de novo na cara de quem acabou de soltar.
abstract final class TravaNoApp {
  static const _canal = MethodChannel('safeyoutube/dispositivo');

  static bool _ligada = false;
  static AppLifecycleListener? _ciclo;
  static bool _foiProFundo = false;

  /// A escolha do pai (ver `Banco.travarNoApp`).
  static bool get ligada => _ligada;

  /// Chamado com o valor gravado no banco, antes de [comecar].
  static void carregar({required bool ligada}) => _ligada = ligada;

  /// Chamado uma vez, quando o app termina de abrir: fixa, se a trava
  /// estiver ligada, e passa a acompanhar as idas e voltas do fundo.
  static Future<void> comecar() {
    _ciclo ??= AppLifecycleListener(
      // A caixa "Fixar app?" do sistema só tira o foco do app (inactive),
      // sem esconder: não conta como ir para o fundo. Se contasse, um "Não"
      // nela faria a caixa voltar na hora, para sempre.
      onHide: () => _foiProFundo = true,
      onResume: () {
        if (!_foiProFundo) return;
        _foiProFundo = false;
        unawaited(_aoVoltarDoFundo());
      },
    );
    return _ligada ? travar() : Future.value();
  }

  /// Muda a escolha. Ligar pede para fixar na hora; desligar solta.
  static Future<void> definir({required bool ligada}) {
    _ligada = ligada;
    return ligada ? travar() : soltar();
  }

  /// Pede ao Android para fixar. Ele mostra a caixa de confirmação; quem
  /// estiver com o aparelho confirma ou não.
  ///
  /// Devolve se o pedido saiu — o pedido, não a fixação. `false` = nem houve
  /// pergunta (app fora da frente, TV, o sistema recusou).
  static Future<bool> travar() async =>
      await _chamar<bool>('travarNoApp') ?? false;

  /// Solta a fixação, se estiver fixado. Com a opção de pedir a senha para
  /// soltar ligada, o Android tranca o aparelho também — é dele, não nosso.
  static Future<void> soltar() => _chamar<void>('soltarDoApp');

  static Future<SituacaoDaTrava> situacao() async {
    if (!_noAndroid) return SituacaoDaTrava.indisponivel;
    final disponivel = await _chamar<bool>('travaDisponivel') ?? false;
    if (!disponivel) return SituacaoDaTrava.indisponivel;
    final travada = await _chamar<bool>('travadoNoApp') ?? false;
    return travada ? SituacaoDaTrava.travada : SituacaoDaTrava.solta;
  }

  /// `null` fora do Android ou sem o canal.
  static Future<ProtecaoDaTrava?> protecao() async {
    if (!_noAndroid) return null;
    final mapa = await _chamar<Map<Object?, Object?>>('protecaoDaTrava');
    if (mapa == null) return null;
    return ProtecaoDaTrava(
      temSenhaDeTela: mapa['temSenhaDeTela'] == true,
      pedeSenhaParaSoltar: mapa['pedeSenhaParaSoltar'] as bool?,
    );
  }

  static Future<void> _aoVoltarDoFundo() async {
    if (!_ligada) return;
    if (await _chamar<bool>('voltouDoBloqueio') ?? false) return;
    await travar();
  }

  static bool get _noAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Num widget test o canal sem handler nunca responde: quem chama de uma
  /// tela não espera por isto no carregamento.
  static Future<T?> _chamar<T>(String metodo) async {
    if (!_noAndroid) return null;
    try {
      return await _canal.invokeMethod<T>(metodo);
    } on PlatformException {
      // O sistema recusou, ou build antigo sem o método. O app segue solto:
      // perder a trava não pode custar o app.
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  /// Volta ao estado de antes de [comecar], para cada teste começar limpo.
  @visibleForTesting
  static void reiniciar() {
    _ciclo?.dispose();
    _ciclo = null;
    _ligada = false;
    _foiProFundo = false;
  }
}
