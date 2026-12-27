import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../dados/banco.dart';
import '../l10n/idioma.dart';
import 'porta_com_pin.dart';
import 'trava_no_app.dart';

/// O que a cena do cadeado mostra por cima do app (ver `CamadaDaTrava`).
enum CenaDaTrava {
  /// O cadeado aberto, logo depois do gesto: o adulto vê que o gesto pegou
  /// antes de a pergunta do Android abrir.
  fechando,

  /// O cadeado fechou: o app está fixado.
  travou,

  /// O PIN passou: o cadeado se abre, e o app se solta no fim da cena.
  destravou,
}

/// A "Trava rápida": segurar o cadeado dos Pais na tela "Quem vai assistir
/// hoje?" por um segundo trava o app na hora. O mesmo gesto, com o app
/// travado, pede o PIN e destrava.
///
/// Vem ligada de fábrica. Até 19/12 também valiam dois toques no volume para
/// baixo; o usuário pediu um gesto só, o do cadeado, e o lado nativo que
/// segurava a tecla saiu junto.
///
/// Não é uma trava nova: é um atalho para a "Sem sair do Burrow"
/// ([TravaNoApp]). Travar pelo atalho liga a mesma escolha que o cartão dos
/// ajustes liga, e destravar desliga — o cartão e o atalho nunca discordam.
///
/// Dois limites são do Android, não daqui:
///
///  * travar sempre passa pela pergunta "Fixar app?" do sistema. Sem ser dono
///    do aparelho (MDM), nenhum app fixa sem um adulto confirmar;
///  * destravar com a opção de pedir a senha para soltar ligada tranca o
///    aparelho em seguida, e a senha de tela é pedida também.
abstract final class AtalhoDaTrava {
  /// A escolha do pai, gravada no banco (ver `Banco.atalhoDaTrava`).
  static final ligado = ValueNotifier<bool>(true);

  /// Quanto o adulto segura o cadeado até a trava acontecer. Um anel se
  /// enche em volta dele nesse tempo: soltar antes não faz nada.
  static const tempoDeSegurar = Duration(seconds: 1);

  /// O que a camada do cadeado desenha agora. `null` = nada.
  static final cena = ValueNotifier<CenaDaTrava?>(null);

  static Banco? _banco;
  static GlobalKey<NavigatorState>? _navegador;

  /// Um gesto de cada vez: segurar de novo no meio de uma cena, ou com o
  /// teclado do PIN aberto, não começa outra.
  static bool _ocupado = false;

  /// Conta os pedidos de fixar. A espera de um pedido termina quando chega
  /// outro: o adulto que disse "não" e repetiu o gesto ganha uma pergunta
  /// nova na hora.
  static int _pedido = 0;

  /// De quanto em quanto tempo a fixação é conferida, e por quanto tempo.
  ///
  /// Não há aviso de resposta: no Android 16 a pergunta "Fixar app?" nem
  /// tira o foco do app, e um "Não" não deixa rastro nenhum. Por isso a
  /// espera é calada, sem nada na tela, e só a fixação acontecendo traz a
  /// cena de volta.
  static const _intervalo = Duration(milliseconds: 250);
  static const _conferidasNoMaximo = 120; // 30 s para responder.

  /// Quanto a cena do gesto fica na tela antes de a pergunta do Android
  /// abrir, e quanto as cenas de travar e destravar duram.
  static const duracaoDoGesto = Duration(milliseconds: 650);
  static const duracaoDoFecho = Duration(milliseconds: 1800);
  static const duracaoDaAbertura = Duration(milliseconds: 1500);

  /// Chamado uma vez, quando o banco abre, com o valor gravado nele.
  static void instalar({
    required Banco banco,
    required GlobalKey<NavigatorState> navegador,
    required bool ligado,
  }) {
    _banco = banco;
    _navegador = navegador;
    definir(ligado: ligado);
  }

  /// Muda a escolha na memória. Quem grava no banco é quem chama.
  static void definir({required bool ligado}) {
    AtalhoDaTrava.ligado.value = ligado;
  }

  /// O gesto aconteceu: trava se o app está solto, ou pede o PIN e destrava
  /// se está travado. Decide pelo que o Android diz agora, e não pela
  /// escolha gravada: o adulto pode ter soltado pelo gesto do sistema.
  ///
  /// Termina quando a pergunta do Android abre (travar) ou quando a cena de
  /// destravar acaba; a espera pela resposta da pergunta segue sozinha.
  static Future<void> acionar() async {
    final banco = _banco;
    final navegador = _navegador;
    if (!ligado.value || _ocupado || banco == null || navegador == null) {
      return;
    }
    _ocupado = true;
    try {
      switch (await TravaNoApp.situacao()) {
        case SituacaoDaTrava.indisponivel:
          return;
        case SituacaoDaTrava.solta:
          await _travar(banco);
        case SituacaoDaTrava.travada:
          await _destravar(banco, navegador);
      }
    } finally {
      _ocupado = false;
    }
  }

  static Future<void> _travar(Banco banco) async {
    final pedido = ++_pedido;
    unawaited(HapticFeedback.mediumImpact());
    cena.value = CenaDaTrava.fechando;
    await Future<void>.delayed(duracaoDoGesto);
    final pediu = await TravaNoApp.travar();
    // Some antes da pergunta: se a resposta for "não", nada fica na tela.
    cena.value = null;
    if (pediu) unawaited(_esperarAFixacao(banco, pedido));
  }

  /// Confere a fixação até o adulto responder, e então fecha o cadeado.
  static Future<void> _esperarAFixacao(Banco banco, int pedido) async {
    for (var i = 0; i < _conferidasNoMaximo; i++) {
      await Future<void>.delayed(_intervalo);
      // Outro gesto pediu de novo: a espera passa a ser dele.
      if (pedido != _pedido) return;
      if (await TravaNoApp.situacao() != SituacaoDaTrava.travada) continue;

      _ocupado = true;
      try {
        // Só grava depois de fixar: um "não" na pergunta do Android deixa a
        // escolha como estava.
        await banco.definirTravarNoApp(true);
        TravaNoApp.carregar(ligada: true);
        cena.value = CenaDaTrava.travou;
        unawaited(HapticFeedback.heavyImpact());
        await Future<void>.delayed(duracaoDoFecho);
      } finally {
        cena.value = null;
        _ocupado = false;
      }
      return;
    }
  }

  static Future<void> _destravar(
    Banco banco,
    GlobalKey<NavigatorState> navegador,
  ) async {
    final contexto = navegador.currentContext;
    if (contexto == null) return;
    // O mesmo PIN, a mesma contagem de erros e o mesmo atraso da porta dos
    // pais. Sem o "esqueci o PIN": quem esqueceu solta pelo gesto do
    // Android, com a senha de tela.
    final passou = await confirmarComPin(
      contexto,
      banco,
      titulo: contexto.textos.travaPinParaDestravar,
    );
    if (!passou) return;

    await banco.definirTravarNoApp(false);
    unawaited(HapticFeedback.mediumImpact());
    cena.value = CenaDaTrava.destravou;
    try {
      await Future<void>.delayed(duracaoDaAbertura);
    } finally {
      cena.value = null;
      // Só no fim da cena: com a senha para soltar ligada, o Android tranca
      // o aparelho aqui, e a animação ficaria escondida atrás do bloqueio.
      await TravaNoApp.definir(ligada: false);
    }
  }

  /// Volta ao estado de antes de [instalar], para cada teste começar limpo.
  @visibleForTesting
  static void reiniciar() {
    _banco = null;
    _navegador = null;
    _ocupado = false;
    _pedido++;
    ligado.value = true;
    cena.value = null;
  }
}
