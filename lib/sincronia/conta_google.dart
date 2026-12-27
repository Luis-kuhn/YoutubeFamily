/// A conta do Google que dá a chave do Drive.
///
/// Portado do AppAmamenta (`lib/sincronia/drive/conta_google.dart`), que
/// provou num celular de verdade (28/11/2026) o que vale aqui também:
///
///  * Só o escopo `drive.appdata`: a pasta escondida do app, que o pai não
///    vê no Drive e nenhum outro app lê. É escopo não sensível, então o
///    Google não exige a verificação completa do app.
///  * Sem `authenticate()` e sem `serverClientId`: autorizar escopo não
///    precisa de login de identidade. O e-mail vem do `about` do Drive.
///  * A autorização silenciosa NÃO fixa a conta. Num aparelho com duas
///    contas ela pode voltar com a outra, e aí dois aparelhos ficam "em
///    dia", cada um no Drive de uma conta, e os catálogos nunca se
///    encontram. Por isso o token é pedido pelo e-mail guardado.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:google_sign_in_platform_interface/google_sign_in_platform_interface.dart';

const escopoDoDrive = 'https://www.googleapis.com/auth/drive.appdata';

/// Por que [ContaDoGoogle.conectar] não trouxe a chave.
enum FalhaAoConectar {
  /// O pai fechou a escolha de conta. Não é erro; a tela só volta.
  desistiu,

  /// O Google recusou o app: falta o cliente OAuth deste pacote e desta
  /// assinatura no Google Cloud (o "código 10"). Coisa do desenvolvedor.
  configuracao,

  /// O aparelho não tem como mostrar a escolha de conta agora.
  semTela,

  /// Qualquer outra coisa, inclusive aparelho sem os serviços do Google.
  outra,
}

/// O resultado de um toque em "Conectar": a chave, ou o motivo de não vir.
class Conexao {
  const Conexao.ok(String this.token) : falha = null;
  const Conexao.falhou(FalhaAoConectar this.falha) : token = null;

  final String? token;
  final FalhaAoConectar? falha;
}

/// O número do erro do Google dentro da descrição do plugin.
///
/// Na autorização, o `google_sign_in_android` 7.2 devolve quase tudo como
/// `unknownError`, com a `ApiException` só no texto ("SDK reported an
/// exception: 10: ..."). Conferido no emulador em 17/12/2026: sair da tela
/// do Google pelo Voltar também chega assim.
int? codigoDoGoogle(String? descricao) {
  if (descricao == null) return null;
  final achado = RegExp(r'exception: (\d+)').firstMatch(descricao);
  return achado == null ? null : int.tryParse(achado.group(1)!);
}

/// O erro do plugin no que a tela sabe dizer.
FalhaAoConectar falhaDaAutorizacao(
  GoogleSignInExceptionCode codigo,
  String? descricao,
) {
  switch (codigo) {
    case GoogleSignInExceptionCode.canceled:
    case GoogleSignInExceptionCode.interrupted:
      return FalhaAoConectar.desistiu;
    case GoogleSignInExceptionCode.clientConfigurationError:
    case GoogleSignInExceptionCode.providerConfigurationError:
      return FalhaAoConectar.configuracao;
    case GoogleSignInExceptionCode.uiUnavailable:
      return FalhaAoConectar.semTela;
    default:
      return switch (codigoDoGoogle(descricao)) {
        // CommonStatusCodes.DEVELOPER_ERROR: pacote ou SHA-1 sem cliente
        // OAuth no Google Cloud (o "código 10" das lições).
        10 => FalhaAoConectar.configuracao,
        // CANCELED, e o SIGN_IN_CANCELLED antigo.
        16 || 12501 => FalhaAoConectar.desistiu,
        _ => FalhaAoConectar.outra,
      };
  }
}

/// Quem pede a chave (o token de acesso) ao Google. Os testes usam uma
/// conta falsa; nenhum teste fala com o Google de verdade.
abstract interface class ContaDoGoogle {
  /// Abre a escolha da conta e o pedido do Google. Só a partir de um toque.
  Future<Conexao> conectar();

  /// O token da conta [email], sem mostrar nada. Com [velho], esquece antes
  /// esse token (venceu ou foi recusado) para vir um novo. Nulo: o pai
  /// precisa conectar de novo.
  Future<String?> token(String email, {String? velho});

  /// Esquece a conta neste aparelho. A permissão no Google fica (tirá-la
  /// desligaria também os outros aparelhos da família); quem quiser tirar,
  /// tira em myaccount.google.com.
  Future<void> desconectar(String? token);
}

/// A conta de verdade, pelo `google_sign_in`. [token] e [desconectar] nunca
/// lançam: o que der errado vira nulo (e um aviso no log, sem e-mail nem
/// token).
class ContaGoogleReal implements ContaDoGoogle {
  Future<void>? _iniciando;

  Future<void> _iniciar() =>
      _iniciando ??= GoogleSignIn.instance.initialize().catchError((Object e) {
        _iniciando = null;
        throw e;
      });

  @override
  Future<Conexao> conectar() async {
    try {
      await _iniciar();
      final a = await GoogleSignIn.instance.authorizationClient.authorizeScopes(
        const [escopoDoDrive],
      );
      return Conexao.ok(a.accessToken);
    } on GoogleSignInException catch (e) {
      final falha = falhaDaAutorizacao(e.code, e.description);
      debugPrint(
        'conta do Google (conectar): ${e.code.name} '
        '${codigoDoGoogle(e.description) ?? ''} -> ${falha.name}',
      );
      return Conexao.falhou(falha);
    } catch (e) {
      debugPrint('conta do Google (conectar): ${e.runtimeType}');
      return const Conexao.falhou(FalhaAoConectar.outra);
    }
  }

  @override
  Future<String?> token(String email, {String? velho}) =>
      _seguro('token', () async {
        await _iniciar();
        if (velho != null) {
          await GoogleSignIn.instance.authorizationClient
              .clearAuthorizationToken(accessToken: velho);
        }
        final t = await GoogleSignInPlatform.instance
            .clientAuthorizationTokensForScopes(
              ClientAuthorizationTokensForScopesParameters(
                request: AuthorizationRequestDetails(
                  scopes: const [escopoDoDrive],
                  userId: null,
                  email: email,
                  // Nunca abre tela sozinho: a rodada roda sem ninguém
                  // olhando, às vezes com a criança no aparelho.
                  promptIfUnauthorized: false,
                ),
              ),
            );
        return t?.accessToken;
      });

  @override
  Future<void> desconectar(String? token) async {
    await _seguro('desconectar', () async {
      await _iniciar();
      if (token != null) {
        await GoogleSignIn.instance.authorizationClient.clearAuthorizationToken(
          accessToken: token,
        );
      }
      await GoogleSignIn.instance.signOut();
      return null;
    });
  }

  Future<String?> _seguro(String passo, Future<String?> Function() f) async {
    try {
      return await f();
    } on GoogleSignInException catch (e) {
      if (e.code != GoogleSignInExceptionCode.canceled) {
        debugPrint('conta do Google ($passo): ${e.code.name}');
      }
      return null;
    } catch (e) {
      debugPrint('conta do Google ($passo): ${e.runtimeType}');
      return null;
    }
  }
}
