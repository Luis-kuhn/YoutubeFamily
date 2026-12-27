import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/controle/controle_do_pai.dart';
import 'package:safeyoutube/controle/guarda.dart';
import 'package:safeyoutube/controle/memoria.dart';
import 'package:safeyoutube/controle/mensagens.dart';
import 'package:safeyoutube/controle/pareamento.dart';
import 'package:safeyoutube/controle/receptor.dart';
import 'package:safeyoutube/controle/rede_local.dart';
import 'package:safeyoutube/telas/controle_por_perto.dart';

/// O aplicador de mentira: guarda o que pedirem.
class _Aplicador implements AplicadorDoEstado {
  @override
  EstadoDoTablet atual = const EstadoDoTablet(
    pausado: false,
    volumeMaximo: null,
  );

  @override
  Future<EstadoDoTablet> aplicar(EstadoDoTablet desejado) async =>
      atual = desejado;
}

/// Os dois aparelhos na mesma máquina, falando pela rede local de verdade
/// (sockets no 127.0.0.1), numa porta de busca própria do teste.
Future<({ReceptorDoControle tablet, ControleDoPai pai, _Aplicador aplicador})>
_montar({int porta = 47901, PedirSincronia? aoPedirSincronia}) async {
  RedeLocal rede() => RedeLocal(
    porta: porta,
    destinosDaBusca: () async => [InternetAddress.loopbackIPv4],
  );
  final aplicador = _Aplicador();
  final tablet = ReceptorDoControle(
    memoria: await MemoriaDoControle.abrir(GuardaDoControleNaMemoria()),
    meios: [rede()],
    aplicador: aplicador,
    nomeDoAparelho: 'Tablet da Ana',
    aoPedirSincronia: aoPedirSincronia,
  );
  final pai = ControleDoPai(
    memoria: await MemoriaDoControle.abrir(GuardaDoControleNaMemoria()),
    meios: [rede()],
    nomeDoAparelho: 'Celular do pai',
    duracaoDaBusca: const Duration(milliseconds: 600),
    prazoDaResposta: const Duration(seconds: 2),
  );
  addTearDown(tablet.desligar);
  return (tablet: tablet, pai: pai, aplicador: aplicador);
}

/// Pareia os dois, confirmando no tablet quando o pedido aparecer.
Future<Pareado> _parear(
  ReceptorDoControle tablet,
  ControleDoPai pai, {
  bool confirmar = true,
}) async {
  final esperando = tablet.esperarPareamento();
  // Dá tempo de o anúncio subir.
  await Future<void>.delayed(const Duration(milliseconds: 50));
  final achado = await pai.buscar().firstWhere((e) => e.apresentacao.pareando);
  final pareamento = await pai.parear(achado);

  // O código aparece no tablet: confere com o do celular.
  while (tablet.pedido.value == null) {
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
  expect(tablet.pedido.value!.codigo, pareamento.codigo);
  expect(tablet.pedido.value!.nomeDoCelular, 'Celular do pai');
  if (confirmar) {
    tablet.pedido.value!.confirmar();
  } else {
    tablet.pedido.value!.recusar();
  }
  final pareado = await pareamento.concluido;
  expect(await esperando, isTrue);
  return pareado;
}

void main() {
  test(
    'o código do pareamento é o mesmo nos dois lados, e a chave também',
    () async {
      final a = await LadoDoPareamento.comecar();
      final b = await LadoDoPareamento.comecar();
      final deA = await a.concluir(b.publica);
      final deB = await b.concluir(a.publica);
      expect(deA.codigo, deB.codigo);
      expect(deA.codigo, matches(RegExp(r'^\d{6}$')));
      expect(deA.chave, deB.chave);

      // Alguém no meio: cada lado fala com o intruso e os códigos não batem.
      final intruso = await LadoDoPareamento.comecar();
      final comIntrusoA = await a.concluir(intruso.publica);
      final comIntrusoB = await b.concluir(intruso.publica);
      expect(comIntrusoA.codigo, isNot(comIntrusoB.codigo));
    },
  );

  test(
    'assinatura não depende da ordem das chaves e pega qualquer mudança',
    () {
      final chave = List<int>.generate(32, (i) => i);
      final assinada = Assinatura.assinar({
        'tipo': 'estado',
        'seq': 3,
        'desejado': {'volumeMaximo': 40, 'pausado': true},
      }, chave);
      final reordenada = {
        'desejado': {'pausado': true, 'volumeMaximo': 40},
        'seq': 3,
        'tipo': 'estado',
        'mac': assinada['mac'],
      };
      expect(Assinatura.confere(reordenada, chave), isTrue);
      expect(Assinatura.confere({...reordenada, 'seq': 4}, chave), isFalse);
      expect(Assinatura.confere(reordenada, List<int>.filled(32, 7)), isFalse);
    },
  );

  test('pareia pela rede local e o pai pausa e muda o volume', () async {
    final (:tablet, :pai, :aplicador) = await _montar();
    final pareado = await _parear(tablet, pai);
    expect(pareado.nome, 'Tablet da Ana');
    expect(tablet.memoria.atual.quemControlaEste.single.nome, 'Celular do pai');
    expect(tablet.pareando.value, isFalse);

    final ficou = await pai.enviar(
      pareado,
      desejado: const EstadoDoTablet(pausado: true, volumeMaximo: 40),
    );
    expect(ficou, const EstadoDoTablet(pausado: true, volumeMaximo: 40));
    expect(aplicador.atual, ficou);

    // Só perguntar devolve o estado sem mudar nada.
    aplicador.atual = const EstadoDoTablet(pausado: false, volumeMaximo: 40);
    expect(
      await pai.enviar(pareado),
      const EstadoDoTablet(pausado: false, volumeMaximo: 40),
    );
  });

  test('o pai manda o tablet atualizar, e o estado fica como estava', () async {
    var pedidos = 0;
    final (:tablet, :pai, :aplicador) = await _montar(
      porta: 47906,
      aoPedirSincronia: () async {
        pedidos++;
        return true;
      },
    );
    final pareado = await _parear(tablet, pai);
    aplicador.atual = const EstadoDoTablet(pausado: true, volumeMaximo: 30);

    final avisos = await pai.pedirSincronia();

    expect(avisos, hasLength(1));
    expect(avisos.single.tablet.id, pareado.id);
    expect(avisos.single.vai, isTrue);
    expect(avisos.single.falha, isNull);
    expect(pedidos, 1);
    expect(
      aplicador.atual,
      const EstadoDoTablet(pausado: true, volumeMaximo: 30),
      reason: 'pedir para atualizar não pode despausar a criança',
    );
    expect(
      fraseDoAvisoDeSincronia(avisos.single),
      '"Tablet da Ana" está atualizando.',
    );
  });

  test('tablet sem Google Drive responde que não vai atualizar', () async {
    final (:tablet, :pai, aplicador: _) = await _montar(
      porta: 47907,
      aoPedirSincronia: () async => false,
    );
    await _parear(tablet, pai);

    final avisos = await pai.pedirSincronia();

    expect(avisos.single.vai, isFalse);
    expect(fraseDoAvisoDeSincronia(avisos.single), contains('Google Drive'));
  });

  test('pedido de estado comum não faz o tablet atualizar', () async {
    var pedidos = 0;
    final (:tablet, :pai, aplicador: _) = await _montar(
      porta: 47908,
      aoPedirSincronia: () async {
        pedidos++;
        return true;
      },
    );
    final pareado = await _parear(tablet, pai);

    await pai.enviar(
      pareado,
      desejado: const EstadoDoTablet(pausado: true, volumeMaximo: null),
    );

    expect(pedidos, 0);
  });

  test(
    'sem tablet pareado, pedir para atualizar não procura ninguém',
    () async {
      final pai = ControleDoPai(
        memoria: await MemoriaDoControle.abrir(GuardaDoControleNaMemoria()),
        meios: const [],
        nomeDoAparelho: 'Celular',
      );
      expect(await pai.pedirSincronia(), isEmpty);
    },
  );

  test('o tablet recusa quem não foi pareado e pedido repetido', () async {
    final (:tablet, :pai, :aplicador) = await _montar(porta: 47902);
    final pareado = await _parear(tablet, pai);

    // Um celular com chave inventada, se passando pelo pareado.
    final falso = Pareado(
      id: pareado.id,
      nome: pareado.nome,
      chave: List<int>.filled(32, 1),
      papel: Papel.controladoPorEste,
      pareadoEm: DateTime(2026),
    );
    await expectLater(
      pai.enviar(
        falso,
        desejado: const EstadoDoTablet(pausado: true, volumeMaximo: null),
      ),
      throwsA(
        isA<ErroDoControle>().having(
          (e) => e.falha,
          'falha',
          FalhaDoControle.recusado,
        ),
      ),
    );
    expect(aplicador.atual.pausado, isFalse);

    // O tablet esqueceu este celular: o pai precisa parear de novo.
    await tablet.esquecer(pai.memoria.atual.aparelhoId);
    await expectLater(
      pai.enviar(pareado),
      throwsA(
        isA<ErroDoControle>().having(
          (e) => e.falha,
          'falha',
          FalhaDoControle.desconhecido,
        ),
      ),
    );
  });

  test('pedido gravado e repetido por quem ouviu a rede é recusado', () async {
    final (:tablet, :pai, :aplicador) = await _montar(porta: 47903);
    final pareado = await _parear(tablet, pai);
    await pai.enviar(
      pareado,
      desejado: const EstadoDoTablet(pausado: true, volumeMaximo: null),
    );
    final seq = pai.memoria.atual.ultimaSequenciaEnviada;
    aplicador.atual = const EstadoDoTablet(pausado: false, volumeMaximo: null);

    // Reenvia a mesma mensagem, com a assinatura certa e a mesma sequência.
    final rede = RedeLocal(
      porta: 47903,
      destinosDaBusca: () async => [InternetAddress.loopbackIPv4],
    );
    final achado = await rede
        .buscar(duracao: const Duration(milliseconds: 600))
        .first;
    final conexao = await rede.conectar(achado);
    conexao.enviar(
      Assinatura.assinar({
        'tipo': Tipo.estado,
        'v': versaoDoProtocolo,
        'de': pai.memoria.atual.aparelhoId,
        'seq': seq,
        'desejado': const EstadoDoTablet(
          pausado: true,
          volumeMaximo: null,
        ).paraJson(),
      }, pareado.chave),
    );
    final resposta = await conexao.mensagens.first;
    await conexao.fechar();
    expect(resposta['tipo'], Tipo.recusado);
    expect(aplicador.atual.pausado, isFalse);
  });

  test('recusar o código no tablet não pareia ninguém', () async {
    final (:tablet, :pai, aplicador: _) = await _montar(porta: 47904);
    final esperando = tablet.esperarPareamento();
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final achado = await pai.buscar().first;
    final pareamento = await pai.parear(achado);
    while (tablet.pedido.value == null) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    tablet.pedido.value!.recusar();
    await expectLater(pareamento.concluido, throwsA(isA<ErroDoControle>()));
    expect(pai.tablets, isEmpty);
    expect(tablet.memoria.atual.quemControlaEste, isEmpty);
    tablet.encerrarPareamento();
    expect(await esperando, isFalse);
  });

  test('sem tablet na rede, o pai fica sabendo que não achou', () async {
    final pai = ControleDoPai(
      memoria: await MemoriaDoControle.abrir(GuardaDoControleNaMemoria()),
      meios: [
        RedeLocal(
          porta: 47905,
          destinosDaBusca: () async => [InternetAddress.loopbackIPv4],
        ),
      ],
      nomeDoAparelho: 'Celular',
      duracaoDaBusca: const Duration(milliseconds: 300),
    );
    final tablet = Pareado(
      id: 'sumido',
      nome: 'Tablet',
      chave: List<int>.filled(32, 0),
      papel: Papel.controladoPorEste,
      pareadoEm: DateTime(2026),
    );
    await expectLater(
      pai.enviar(tablet),
      throwsA(
        isA<ErroDoControle>().having(
          (e) => e.falha,
          'falha',
          FalhaDoControle.naoAchou,
        ),
      ),
    );
  });

  test('o estado do controle sobrevive a ida e volta pelo JSON', () {
    final estado = EstadoDoControle(
      aparelhoId: 'abc',
      pausado: true,
      ultimaSequenciaEnviada: 9,
      pareados: [
        Pareado(
          id: 'x',
          nome: 'Tablet',
          chave: const [1, 2, 3],
          papel: Papel.controladoPorEste,
          pareadoEm: DateTime.utc(2026, 12, 18),
          ultimaSequencia: 4,
        ),
      ],
    );
    final volta = EstadoDoControle.deJson(estado.paraJson())!;
    expect(volta.aparelhoId, 'abc');
    expect(volta.pausado, isTrue);
    expect(volta.ultimaSequenciaEnviada, 9);
    expect(volta.pareados.single.chave, [1, 2, 3]);
    expect(volta.pareados.single.ultimaSequencia, 4);
    expect(EstadoDoControle.deJson('lixo'), isNull);
  });

  test('estado com volume fora da faixa é recusado inteiro', () {
    expect(
      EstadoDoTablet.deJson({'pausado': true, 'volumeMaximo': 100}),
      isNull,
    );
    expect(EstadoDoTablet.deJson({'pausado': 'sim'}), isNull);
    expect(
      EstadoDoTablet.deJson({'pausado': false, 'volumeMaximo': 30}),
      const EstadoDoTablet(pausado: false, volumeMaximo: 30),
    );
  });

  test(
    'voltar para o app no meio do pareamento não derruba o anúncio',
    () async {
      final (:tablet, :pai, aplicador: _) = await _montar(porta: 47906);
      // É o que acontece de verdade: a pergunta de permissão do Android fecha,
      // o app volta para a frente e o "religar ao voltar" roda junto com o
      // começo do pareamento.
      final esperando = tablet.esperarPareamento();
      final voltou = tablet.acompanhar(reiniciar: true);
      await voltou;
      await Future<void>.delayed(const Duration(milliseconds: 50));
      final achado = await pai.buscar().firstWhere(
        (e) => e.apresentacao.pareando,
      );
      expect(achado.apresentacao.nome, 'Tablet da Ana');
      tablet.encerrarPareamento();
      expect(await esperando, isFalse);
    },
  );
}
