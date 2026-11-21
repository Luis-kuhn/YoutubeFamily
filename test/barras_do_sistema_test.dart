import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/dados/banco.dart';
import 'package:safeyoutube/ui/barras_do_sistema.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Banco banco;
  final chamadas = <MethodCall>[];

  setUp(() {
    banco = Banco(NativeDatabase.memory());
    chamadas.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (chamada) async {
          if (chamada.method.startsWith('SystemChrome.setEnabledSystemUI')) {
            chamadas.add(chamada);
          }
          return null;
        });
  });

  tearDown(() async {
    await BarrasDoSistema.definir(esconder: true);
    await banco.close();
  });

  test('sem nada gravado, as barras ficam escondidas', () async {
    expect(await banco.esconderBarrasDoSistema(), isTrue);
  });

  test('a escolha de mostrar fica gravada', () async {
    await banco.definirEsconderBarrasDoSistema(false);
    expect(await banco.esconderBarrasDoSistema(), isFalse);
    await banco.definirEsconderBarrasDoSistema(true);
    expect(await banco.esconderBarrasDoSistema(), isTrue);
  });

  test('escondidas: o app inteiro fica em tela cheia', () async {
    await BarrasDoSistema.definir(esconder: true);
    expect(chamadas.last.method, 'SystemChrome.setEnabledSystemUIMode');
    expect(chamadas.last.arguments, 'SystemUiMode.immersiveSticky');
  });

  test('sair do vídeo volta para a escolha, não para tudo visível', () async {
    await BarrasDoSistema.definir(esconder: true);
    await BarrasDoSistema.entrarNoVideo();
    await BarrasDoSistema.sairDoVideo();
    expect(chamadas.last.arguments, 'SystemUiMode.immersiveSticky');
  });

  test('mostrando: o vídeo esconde e a saída mostra de novo', () async {
    await BarrasDoSistema.definir(esconder: false);
    await BarrasDoSistema.entrarNoVideo();
    expect(chamadas.last.arguments, 'SystemUiMode.immersiveSticky');
    await BarrasDoSistema.sairDoVideo();
    expect(chamadas.last.method, 'SystemChrome.setEnabledSystemUIOverlays');
  });
}
