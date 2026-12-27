// ignore_for_file: avoid_print
// O "celular do pai" rodando no Mac, contra o Burrow no emulador, para
// conferir o controle por perto de ponta a ponta. Não faz parte da suíte:
// fica em tool/ e só roda à mão, com o emulador preparado:
//
//   adb emu redir add udp:47851:47851
//   CELULAR_DE_TESTE=/caminho/da/pasta flutter test tool/controle/celular_de_teste_test.dart
//
// O emulador fica atrás de um NAT: a busca chega pelo redirecionamento UDP,
// e a porta TCP que o tablet responder é aberta com `adb forward` antes de
// conectar. A pasta recebe `codigo.txt`; o teste segue quando aparecer
// `continuar` nela.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/controle/controle_do_pai.dart';
import 'package:safeyoutube/controle/guarda.dart';
import 'package:safeyoutube/controle/memoria.dart';
import 'package:safeyoutube/controle/meio.dart';
import 'package:safeyoutube/controle/mensagens.dart';
import 'package:safeyoutube/controle/rede_local.dart';

const _adb = '/opt/homebrew/share/android-commandlinetools/platform-tools/adb';

class _PeloEmulador extends RedeLocal {
  _PeloEmulador()
    : super(destinosDaBusca: () async => [InternetAddress.loopbackIPv4]);

  @override
  Future<Conexao> conectar(Encontrado tablet) async {
    final (_, porta) = tablet.endereco as (InternetAddress, int);
    final r = await Process.run(_adb, ['forward', 'tcp:$porta', 'tcp:$porta']);
    if (r.exitCode != 0) throw StateError('adb forward: ${r.stderr}');
    return super.conectar(
      Encontrado(
        apresentacao: tablet.apresentacao,
        meio: this,
        endereco: (InternetAddress.loopbackIPv4, porta),
      ),
    );
  }
}

Future<void> _esperarArquivo(String pasta) async {
  final f = File('$pasta/continuar');
  while (!await f.exists()) {
    await Future<void>.delayed(const Duration(milliseconds: 300));
  }
  await f.delete();
}

void main() {
  final pasta = Platform.environment['CELULAR_DE_TESTE'];

  test(
    'celular de teste contra o emulador',
    () async {
      final pai = ControleDoPai(
        memoria: await MemoriaDoControle.abrir(GuardaDoControleNaMemoria()),
        meios: [_PeloEmulador()],
        nomeDoAparelho: 'Mac fingindo celular',
      );
      final achado = await pai.buscar().firstWhere(
        (e) => e.apresentacao.pareando,
      );
      print('ACHOU ${achado.apresentacao.nome}');
      final pareamento = await pai.parear(achado);
      File('$pasta/codigo.txt').writeAsStringSync(pareamento.codigo);
      print('CODIGO ${pareamento.codigo}');
      final tablet = await pareamento.concluido;
      print('PAREADO ${tablet.nome}');

      final pausado = await pai.enviar(
        tablet,
        desejado: const EstadoDoTablet(pausado: true, volumeMaximo: 30),
      );
      print('APLICADO $pausado');
      await _esperarArquivo(pasta!);

      final liberado = await pai.enviar(
        tablet,
        desejado: const EstadoDoTablet(pausado: false, volumeMaximo: 60),
      );
      print('APLICADO $liberado');
    },
    skip: pasta == null,
    timeout: const Timeout(Duration(minutes: 5)),
  );
}
