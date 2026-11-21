import '../dados/banco.dart';
import '../dados/enums.dart';

/// O contador de erros de uma [PortaDoPin], do jeito que o teclado o usa.
///
/// O teclado não fala com o banco direto: recebe isto pronto de quem o
/// abre, que é quem sabe qual pergunta está sendo feita.
class TentativasDaPorta {
  const TentativasDaPorta(this.banco, this.porta);

  final Banco banco;
  final PortaDoPin porta;

  Future<Duration?> espera() => banco.esperaDaPorta(porta);
  Future<void> errou() => banco.registrarErroNaPorta(porta);
  Future<void> acertou() => banco.registrarAcertoNaPorta(porta);
}
