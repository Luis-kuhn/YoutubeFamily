/// O controle por perto do app: quem liga o tablet para ouvir o celular do
/// pai, e o que a aba Controle da área dos pais usa dos dois lados.
///
/// Todo aparelho tem os dois lados. Qualquer um pode controlar outro (o
/// celular do pai) e ser controlado (o tablet, a TV); quem decide é o
/// pareamento feito na tela "Controle por perto".
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../dados/banco.dart';
import '../l10n/idioma.dart';
import 'controle_do_pai.dart';
import 'guarda.dart';
import 'memoria.dart';
import 'meio.dart';
import 'nearby.dart';
import 'pausa_dos_pais.dart';
import 'receptor.dart';
import 'rede_local.dart';

class ControlePorPerto with WidgetsBindingObserver {
  ControlePorPerto._({
    required this.memoria,
    required this.receptor,
    required this.pai,
    required this.pausa,
  });

  /// Com as peças prontas, sem o lado nativo nem o observador do app: para
  /// os testes e a prévia das telas mostrarem a aba Controle.
  @visibleForTesting
  ControlePorPerto.comPecas({
    required MemoriaDoControle memoria,
    required ReceptorDoControle receptor,
    required ControleDoPai pai,
    required PausaDosPais pausa,
  }) : this._(memoria: memoria, receptor: receptor, pai: pai, pausa: pausa);

  /// O do app aberto. Nulo no web e em testes que não montam o app.
  static ControlePorPerto? doApp;

  final MemoriaDoControle memoria;
  final ReceptorDoControle receptor;
  final ControleDoPai pai;
  final PausaDosPais pausa;

  static const _canal = MethodChannel('safeyoutube/dispositivo');

  /// [aoPedirSincronia]: o que este aparelho faz quando o celular pareado
  /// pede "sincronize agora" (a rodada do Google Drive, ligada no `main`).
  static Future<ControlePorPerto> abrir(
    Banco banco, {
    PedirSincronia? aoPedirSincronia,
  }) async {
    final memoria = await MemoriaDoControle.abrir(GuardaDoControleEmArquivo());
    final nome = await _nomeDoAparelho();
    final List<MeioDoControle> meios = [RedeLocal(), Nearby()];
    final pausa = PausaDosPais(banco: banco, memoria: memoria);
    final controle = ControlePorPerto._(
      memoria: memoria,
      pausa: pausa,
      receptor: ReceptorDoControle(
        memoria: memoria,
        meios: meios,
        aplicador: pausa,
        nomeDoAparelho: nome,
        aoPedirSincronia: aoPedirSincronia,
      ),
      pai: ControleDoPai(memoria: memoria, meios: meios, nomeDoAparelho: nome),
    );
    WidgetsBinding.instance.addObserver(controle);
    await controle.acompanhar();
    return controle;
  }

  /// Anuncia só se algum celular controla este aparelho (ou se está
  /// esperando um pareamento): o celular do pai, que só controla, não fica
  /// respondendo à rede à toa.
  Future<void> acompanhar() => receptor.acompanhar();

  Future<List<AvisoDeSincronia>>? _avisando;

  /// Pede aos aparelhos que este controla uma rodada do Google Drive agora.
  /// Um pedido por vez: quem chama durante um aviso recebe o resultado dele.
  /// Sem aparelho pareado, não procura nada.
  Future<List<AvisoDeSincronia>> avisarAparelhos() {
    if (pai.tablets.isEmpty) return Future.value(const []);
    return _avisando ??= pai.pedirSincronia().whenComplete(
      () => _avisando = null,
    );
  }

  /// Ao voltar para o app, o anúncio sobe de novo: em segundo plano o
  /// Android pode ter cortado a rede do app.
  @override
  void didChangeAppLifecycleState(AppLifecycleState estado) {
    if (estado == AppLifecycleState.resumed) {
      unawaited(receptor.acompanhar(reiniciar: true));
    }
  }

  Future<void> fechar() async {
    WidgetsBinding.instance.removeObserver(this);
    await receptor.desligar();
  }

  static Future<String> _nomeDoAparelho() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return Idioma.textos.controleAparelhoSemNome;
    }
    try {
      return await _canal
              .invokeMethod<String>('nomeDoAparelho')
              .timeout(const Duration(seconds: 2)) ??
          Idioma.textos.controleAparelhoSemNome;
    } on TimeoutException {
      return Idioma.textos.controleAparelhoSemNome;
    } on PlatformException {
      return Idioma.textos.controleAparelhoSemNome;
    } on MissingPluginException {
      return Idioma.textos.controleAparelhoSemNome;
    }
  }
}
