import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/testing.dart';
import 'package:safeyoutube/sincronia/conta_google.dart';
import 'package:safeyoutube/sincronia/drive_google.dart';
import 'package:safeyoutube/sincronia/provedor.dart';

/// O cliente REST do Drive, contra um servidor de mentira. O que importa
/// aqui é o que a rodada recebe: erros já traduzidos e a chave renovada uma
/// vez em silêncio antes de pedir ao pai para conectar de novo.
void main() {
  http.Response json(Object corpo, [int codigo = 200]) => http.Response(
    jsonEncode(corpo),
    codigo,
    headers: {'content-type': 'application/json'},
  );

  String erroDoGoogle(int codigo, String motivo) => jsonEncode({
    'error': {
      'code': codigo,
      'errors': [
        {'reason': motivo},
      ],
    },
  });

  group('falhaDaAutorizacao', () {
    // O plugin Android devolve quase tudo como unknownError; o número do
    // Google só vem no texto.
    test('código 10 é configuração faltando no Google Cloud', () {
      expect(
        falhaDaAutorizacao(
          GoogleSignInExceptionCode.unknownError,
          'SDK reported an exception: 10: Developer console is not set up',
        ),
        FalhaAoConectar.configuracao,
      );
    });

    test('código 16 é o pai saindo da tela do Google', () {
      expect(
        falhaDaAutorizacao(
          GoogleSignInExceptionCode.unknownError,
          'SDK reported an exception: 16: Cancelled by user.',
        ),
        FalhaAoConectar.desistiu,
      );
      expect(
        falhaDaAutorizacao(GoogleSignInExceptionCode.canceled, null),
        FalhaAoConectar.desistiu,
      );
    });

    test('o resto é outra falha', () {
      expect(
        falhaDaAutorizacao(GoogleSignInExceptionCode.unknownError, 'oops'),
        FalhaAoConectar.outra,
      );
      expect(
        falhaDaAutorizacao(GoogleSignInExceptionCode.uiUnavailable, null),
        FalhaAoConectar.semTela,
      );
    });
  });

  group('traduzirErro', () {
    test('403 de espaço é Drive cheio, não "conectar de novo"', () {
      expect(
        traduzirErro(403, erroDoGoogle(403, 'storageQuotaExceeded')).tipo,
        TipoDeErro.driveCheio,
      );
    });

    test('limite de chamadas é pausa, por 429 ou 403', () {
      expect(traduzirErro(429, '').tipo, TipoDeErro.limite);
      expect(
        traduzirErro(403, erroDoGoogle(403, 'userRateLimitExceeded')).tipo,
        TipoDeErro.limite,
      );
    });

    test('o resto de 401/403 é a chave recusada', () {
      expect(traduzirErro(401, '').tipo, TipoDeErro.reconectar);
      expect(
        traduzirErro(403, erroDoGoogle(403, 'insufficientPermissions')).tipo,
        TipoDeErro.reconectar,
      );
    });

    test('404 e 5xx', () {
      expect(traduzirErro(404, '').tipo, TipoDeErro.naoExiste);
      expect(traduzirErro(503, 'não é json').tipo, TipoDeErro.desconhecido);
    });
  });

  test(
    'procura na pasta escondida, pelo mais antigo, com o nome escapado',
    () async {
      late Uri pedida;
      final drive = DriveDoGoogle(
        MockClient((pedido) async {
          pedida = pedido.url;
          expect(pedido.headers['Authorization'], 'Bearer t1');
          return json({
            'files': [
              {
                'id': 'abc',
                'name': "it's",
                'createdTime': '2026-12-01T10:00:00.000Z',
                'version': '7',
              },
            ],
          });
        }),
        (_) async => 't1',
      );

      final achado = await drive.procurar("it's");

      expect(achado!.id, 'abc');
      expect(achado.versao, 7);
      expect(pedida.queryParameters['spaces'], 'appDataFolder');
      expect(pedida.queryParameters['orderBy'], 'createdTime');
      expect(
        pedida.queryParameters['q'],
        r"name = 'it\'s' and trashed = false",
      );
    },
  );

  test('chave recusada: pede outra uma vez e repete a chamada', () async {
    final pedidosDeToken = <String?>[];
    var chamadas = 0;
    final drive = DriveDoGoogle(
      MockClient((pedido) async {
        chamadas++;
        if (pedido.headers['Authorization'] == 'Bearer velho') {
          return http.Response('', 401);
        }
        return json({
          'user': {'emailAddress': 'pai@gmail.com'},
        });
      }),
      (velho) async {
        pedidosDeToken.add(velho);
        return velho == null ? 'velho' : 'novo';
      },
    );

    expect(await drive.email(), 'pai@gmail.com');
    expect(pedidosDeToken, [null, 'velho']);
    expect(chamadas, 2);
    expect(drive.tokenAtual, 'novo');
  });

  test('chave recusada duas vezes: o pai precisa conectar de novo', () async {
    final drive = DriveDoGoogle(
      MockClient((_) async => http.Response('', 401)),
      (velho) async => velho == null ? 'a' : 'b',
    );

    await expectLater(
      drive.email(),
      throwsA(
        isA<ErroDoDrive>().having((e) => e.tipo, 'tipo', TipoDeErro.reconectar),
      ),
    );
  });

  test('sem chave nenhuma nem chega a chamar o Google', () async {
    var chamadas = 0;
    final drive = DriveDoGoogle(
      MockClient((_) async {
        chamadas++;
        return json({});
      }),
      (_) async => null,
    );

    await expectLater(
      drive.procurar('catalogo.jsonl'),
      throwsA(
        isA<ErroDoDrive>().having((e) => e.tipo, 'tipo', TipoDeErro.reconectar),
      ),
    );
    expect(chamadas, 0);
  });

  test('rede caída vira "sem internet"', () async {
    final drive = DriveDoGoogle(
      MockClient((_) async => throw const SocketException('sem rede')),
      (_) async => 't',
    );

    await expectLater(
      drive.procurar('catalogo.jsonl'),
      throwsA(
        isA<ErroDoDrive>().having(
          (e) => e.tipo,
          'tipo',
          TipoDeErro.semInternet,
        ),
      ),
    );
  });

  test('criar manda os metadados com a pasta escondida e o conteúdo', () async {
    late http.Request enviado;
    final drive = DriveDoGoogle(
      MockClient((pedido) async {
        enviado = pedido;
        return json({
          'id': 'novo',
          'name': 'catalogo.jsonl',
          'createdTime': '2026-12-17T12:00:00.000Z',
          'version': '1',
        });
      }),
      (_) async => 't',
    );

    final criado = await drive.criar(
      'catalogo.jsonl',
      Uint8List.fromList(utf8.encode('{"formato":"safeyoutube/1"}')),
    );

    expect(criado.id, 'novo');
    expect(enviado.method, 'POST');
    expect(enviado.url.path, '/upload/drive/v3/files');
    expect(enviado.url.queryParameters['uploadType'], 'multipart');
    final corpo = enviado.body;
    expect(corpo, contains('"parents":["appDataFolder"]'));
    expect(corpo, contains('{"formato":"safeyoutube/1"}'));
  });
}
