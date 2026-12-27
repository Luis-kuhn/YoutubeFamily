import 'dart:math';

import 'package:flutter/material.dart';

import '../auth/tentativas_da_porta.dart';
import '../dados/banco.dart';
import '../dados/enums.dart';
import '../l10n/idioma.dart';
import 'definir_pin.dart';
import 'teclado_de_pin.dart';

/// "Esqueci o PIN" — §5.
///
/// O PIN é só local — não existe conta neste aparelho, e-mail e senha só
/// entram na sincronização (§1). Então não existe "recuperar por e-mail"
/// aqui, e uma "pergunta secreta" cadastrada na criação seria uma segunda
/// senha pra esquecer, não uma solução.
///
/// A trava que já resolve exatamente "criança não consegue, pai consegue
/// sem mistério" é a mesma que apps infantis usam há anos pra isso: uma
/// conta de somar que uma criança pequena não faz de cabeça, mas qualquer
/// adulto resolve olhando — sem cadastro prévio, sem nada pra lembrar
/// depois. Reaproveita o [TecladoDePin] já existente: os números somam
/// sempre dois dígitos, então a resposta cabe no mesmo teclado numérico do
/// PIN, só que com 2 dígitos em vez de 4.
class RedefinirPin {
  const RedefinirPin._();

  /// Conduz o desafio e, se acertado, o fluxo de criar um PIN novo.
  ///
  /// Devolve `true` só se as duas etapas terminarem com sucesso — quem
  /// chama trata isso do mesmo jeito que um PIN certo digitado direto.
  static Future<bool> conduzir(BuildContext context, Banco banco) async {
    final aleatorio = Random();
    final a = 10 + aleatorio.nextInt(35); // 10..44
    final b = 10 + aleatorio.nextInt(35); // soma sempre entre 20 e 88
    final soma = a + b;

    final acertou = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (rota) => TecladoDePin(
          titulo: rota.textos.pinQuantoE(a, b),
          tamanho: 2,
          mensagemDeErro: rota.textos.pinNaoFoiEssa,
          // Contado no banco como o PIN, e pelo mesmo motivo — mais ainda
          // aqui: a resposta tem só 2 dígitos (69 somas possíveis) e quem
          // acerta define um PIN novo. Com o contador preso à tela, reabrir
          // o desafio até acertar era um jeito de tomar a área de pais.
          tentativas: TentativasDaPorta(banco, PortaDoPin.desafio),
          aoConferir: (resposta) async {
            final ok = int.tryParse(resposta) == soma;
            if (ok) Navigator.of(context).pop(true);
            return ok;
          },
        ),
      ),
    );
    if (acertou != true || !context.mounted) return false;

    return DefinirPin.conduzir(context, banco);
  }
}
