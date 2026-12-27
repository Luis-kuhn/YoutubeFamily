import 'dart:async';

import 'package:flutter/material.dart';

import '../auth/porta_com_pin.dart';
import '../auth/tela_inicial.dart';
import '../controle/controle_por_perto.dart';
import '../controle/pausa_dos_pais.dart';
import '../kid/cores.dart';
import '../kid/mascote.dart';
import '../l10n/idioma.dart';
import 'fofo.dart';

/// A tela que cobre o app inteiro quando o pai pausa o tablet pelo celular
/// (o controle por perto).
///
/// Mora na camada da trava, acima do navegador: cobre a home, o vídeo e
/// qualquer outra tela, e pega todo toque. Sai quando o pai libera pelo
/// celular, ou aqui mesmo, segurando o botão "Pais" e digitando o PIN.
class TelaDePausa extends StatefulWidget {
  const TelaDePausa({super.key});

  @override
  State<TelaDePausa> createState() => _TelaDePausaState();
}

class _TelaDePausaState extends State<TelaDePausa> {
  /// Com o teclado do PIN aberto a tela sai da frente: ela fica acima do
  /// navegador, e o teclado abre dentro dele, por baixo.
  bool _pedindoPin = false;

  Future<void> _liberarComPin() async {
    final controle = ControlePorPerto.doApp;
    final contexto = TelaInicial.navegador.currentContext;
    if (controle == null || contexto == null || _pedindoPin) return;
    setState(() => _pedindoPin = true);
    try {
      final passou = await confirmarComPin(
        contexto,
        controle.pausa.banco,
        titulo: contexto.textos.pausaPinParaTirar,
      );
      if (passou) await controle.pausa.pausar(false);
    } finally {
      if (mounted) setState(() => _pedindoPin = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: PausaDosPais.ativa,
      builder: (context, pausado, _) {
        final mostrar = pausado && !_pedindoPin;
        return IgnorePointer(
          ignoring: !mostrar,
          child: AnimatedOpacity(
            opacity: mostrar ? 1 : 0,
            duration: const Duration(milliseconds: 300),
            child: mostrar ? _cena(context) : const SizedBox.shrink(),
          ),
        );
      },
    );
  }

  Widget _cena(BuildContext context) {
    final lado = MediaQuery.sizeOf(context).shortestSide;
    final diametro = (lado * 0.4).clamp(130.0, 300.0);
    return GestureDetector(
      // Pega todo toque: a criança não mexe no app por baixo.
      behavior: HitTestBehavior.opaque,
      onTap: () {},
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            radius: 0.95,
            colors: [Color(0xF25A46C7), Color(0xFF2A1E73)],
          ),
        ),
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Fofo(
                    circulo: true,
                    width: diametro,
                    height: diametro,
                    cor: const Color(0xFFFFF1DC),
                    aro: CoresCrianca.violeta,
                    larguraDoAro: diametro * 0.07,
                    labio: CoresCrianca.violetaFundo,
                    alturaDoLabio: diametro * 0.05,
                    child: MascoteAnimado(tamanho: diametro * 0.62),
                  ),
                  SizedBox(height: diametro * 0.12),
                  Semantics(
                    liveRegion: true,
                    label:
                        '${context.textos.pausaHora} '
                        '${context.textos.pausaOsPaisPediram}',
                    child: ExcludeSemantics(
                      child: Column(
                        children: [
                          TextoAdesivo(
                            context.textos.pausaHora,
                            textAlign: TextAlign.center,
                            contorno: diametro * 0.035,
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: diametro * 0.17,
                              color: CoresCrianca.violeta,
                              decoration: TextDecoration.none,
                            ),
                          ),
                          SizedBox(height: diametro * 0.05),
                          Text(
                            context.textos.pausaOsPaisPediram,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: diametro * 0.08,
                              color: CoresCrianca.cremeLavanda,
                              decoration: TextDecoration.none,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Discreto e de segurar, como o cadeado dos Pais na escolha de
            // perfil: um toque da criança não abre nada.
            PositionedDirectional(
              end: 16,
              bottom: 16,
              child: SafeArea(
                child: Semantics(
                  button: true,
                  label: context.textos.pausaSegureParaTirar(
                    context.textos.seletorBotaoPais,
                  ),
                  child: GestureDetector(
                    onLongPress: () => unawaited(_liberarComPin()),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.lock_rounded,
                            size: 18,
                            color: CoresCrianca.cremeLavanda,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            context.textos.seletorBotaoPais,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                              color: CoresCrianca.cremeLavanda,
                              decoration: TextDecoration.none,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
