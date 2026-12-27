import 'package:flutter/material.dart';

import '../dados/banco.dart';
import '../dados/enums.dart';
import '../telas/area_de_pais.dart';
import '../telas/definir_pin.dart';
import '../telas/redefinir_pin.dart';
import '../telas/teclado_de_pin.dart';
import '../telas/tutorial_dos_pais.dart';
import '../tempo/fora_do_burrow.dart';
import 'pin.dart';
import 'tentativas_da_porta.dart';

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
        tentativas: TentativasDaPorta(banco, PortaDoPin.pin),
        aoConferir: (pin) async {
          final ok = await Pin.conferir(
            pin: pin,
            hashArmazenado: config.pinHash,
            saltArmazenado: config.pinSalt,
          );
          if (ok) navigator.pop(true);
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
  if (abriu == true && context.mounted) {
    await _entrar(context, banco, familiaId);
  }
}

/// Confere o PIN sem entrar na área de pais — §5 e §9.
///
/// Reusa o mesmo [TecladoDePin], o mesmo [Pin.conferir] e o mesmo
/// contador de erros que a porta da área de pais já usa — o backoff
/// exponencial das tentativas erradas vem junto de graça. A única diferença
/// é o destino: aqui a resposta volta para quem chamou, em vez de abrir uma
/// tela.
///
/// Serve ao "mais 15 minutos" da §9, que aparece na frente da criança. Duas
/// consequências disso:
///
///  * aparelho SEM PIN definido devolve `false` e não oferece caminho
///    nenhum. Liberar tempo onde qualquer um libera seria liberar para a
///    própria criança;
///  * não existe "esqueci o PIN" aqui. O desafio de soma de [RedefinirPin] é
///    a saída de emergência do dono do aparelho, na porta dos pais — não um
///    atalho para quem está com o limite estourado.
Future<bool> confirmarComPin(
  BuildContext context,
  Banco banco, {
  String? titulo,
}) async {
  final config = await banco.configuracaoDoPin();
  if (!context.mounted || config == null) return false;

  final navigator = Navigator.of(context);
  final passou = await navigator.push<bool>(
    MaterialPageRoute(
      builder: (_) => TecladoDePin(
        titulo: titulo,
        // A mesma porta da área de pais: é o mesmo segredo. Contar à parte
        // daria à criança cinco tentativas a mais no "mais tempo".
        tentativas: TentativasDaPorta(banco, PortaDoPin.pin),
        aoConferir: (pin) async {
          final certo = await Pin.conferir(
            pin: pin,
            hashArmazenado: config.pinHash,
            saltArmazenado: config.pinSalt,
          );
          if (certo) navigator.pop(true);
          return certo;
        },
      ),
    ),
  );
  return passou == true;
}

/// Com a área dos pais aberta, o tempo fora do Burrow não conta, e o Burrow
/// não se abre por cima do que o pai abrir dali (`ForaDoBurrow`): a Play
/// Store, os ajustes do Android, a escolha de conta do Google.
Future<void> _entrar(
  BuildContext context,
  Banco banco,
  String familiaId,
) async {
  ForaDoBurrow.doApp?.adultoEntrou();
  try {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AreaDePais(banco: banco, familiaId: familiaId),
      ),
    );
  } finally {
    ForaDoBurrow.doApp?.adultoSaiu();
  }
}
