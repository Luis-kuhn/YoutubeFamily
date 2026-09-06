import 'package:flutter/material.dart';

import '../dados/banco.dart';
import '../telas/area_de_pais.dart';
import '../telas/definir_pin.dart';
import '../telas/redefinir_pin.dart';
import '../telas/teclado_de_pin.dart';
import '../telas/tutorial_dos_pais.dart';
import 'pin.dart';

/// O fluxo completo dos 3 toques no coelho, do PIN até a área de pais — §5.
///
/// Compartilhado entre o seletor de perfil e a home da criança, que têm
/// cada um o seu coelho: sem isto, os dois caminhos até a área de pais
/// divergiam e só um deles pedia PIN.
Future<void> abrirAreaDePaisComPin(
  BuildContext context,
  Banco banco,
  String familiaId,
) async {
  final config = await banco.configuracaoDoPin();
  if (!context.mounted) return;

  if (config == null) {
    final criado = await DefinirPin.conduzir(context, banco);
    if (!context.mounted || !criado) return;
    // Único momento em que temos certeza de que é um adulto na tela — o
    // tutorial não mora em lugar nenhum acessível depois, para não ensinar
    // o gesto para quem estiver por perto.
    await TutorialDosPais.mostrar(context);
    if (!context.mounted) return;
    await _entrar(context, banco, familiaId);
    return;
  }

  final navigator = Navigator.of(context);
  final abriu = await navigator.push<bool>(
    MaterialPageRoute(
      builder: (_) => TecladoDePin(
        titulo: 'Digite o PIN',
        aoConferir: (pin) async {
          final ok = Pin.conferir(
            pin: pin,
            hashArmazenado: config.pinHash,
            saltArmazenado: config.pinSalt,
          );
          if (ok) Navigator.of(context).pop(true);
          return ok;
        },
        // Redefine e volta com o mesmo resultado de um PIN certo digitado
        // direto — quem chamou não precisa saber que houve um desvio.
        aoEsquecer: () async {
          final redefiniu = await RedefinirPin.conduzir(context, banco);
          if (redefiniu && context.mounted) Navigator.of(context).pop(true);
        },
      ),
    ),
  );
  if (abriu == true && context.mounted) await _entrar(context, banco, familiaId);
}

Future<void> _entrar(BuildContext context, Banco banco, String familiaId) {
  return Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => AreaDePais(banco: banco, familiaId: familiaId),
    ),
  );
}
