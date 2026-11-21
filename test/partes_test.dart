import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/troca/formato.dart';
import 'package:safeyoutube/troca/partes.dart';

/// A colagem em partes — §2.3 do plano.
///
/// É o caminho do Fire Stick: o QR abre no celular e o pai cola pedaço por
/// pedaço. O que este teste guarda é o conjunto ser o MESMO conjunto e estar
/// INTEIRO — porque quem cola não tem como perceber sozinho que faltou um
/// pedaço no meio.
void main() {
  final gerado = DateTime.utc(2026, 9, 6, 17);

  List<String> corpoCom(int quantos) => [
    for (var i = 0; i < quantos; i++)
      linhaDe(RegistroDePerfil(id: 'p$i', nome: 'Criança $i', ativo: true)),
  ];

  List<String> partesDe(
    List<String> corpo, {
    int max = 200,
    String lote = 'L1',
  }) => cortarEmPartes(
    corpo,
    esquema: 3,
    gerado: gerado,
    lote: lote,
    maxPorParte: max,
  );

  MontadorDePartes montador() => MontadorDePartes(esquemaLocal: 3);

  test('corta, remonta e devolve o corpo idêntico', () {
    final corpo = corpoCom(9);
    final partes = partesDe(corpo);
    expect(partes.length, greaterThan(1), reason: 'o teste precisa cortar');

    final m = montador();
    for (final p in partes) {
      expect(m.aceitar(p), isA<ParteAceita>());
    }
    expect(m.completo, isTrue);
    expect(m.corpo(), corpo);
  });

  test('o corte é sempre em quebra de linha: toda parte é JSONL válido', () {
    for (final p in partesDe(corpoCom(9))) {
      final linhas = normalizarLinhas(p);
      expect(lerCabecalho(linhas.first, esquemaLocal: 3), isA<Cabecalho>());
      for (final l in linhas.sublist(1)) {
        expect(lerLinhaDeDados(1, l), isA<LinhaLida>());
      }
    }
  });

  test('linha maior que a parte sai sozinha, nunca partida ao meio', () {
    final corpo = corpoCom(3);
    final partes = partesDe(corpo, max: 10);
    expect(partes.length, 3);
    final m = montador();
    for (final p in partes) {
      m.aceitar(p);
    }
    expect(m.corpo(), corpo);
  });

  test('a ordem de colagem não importa', () {
    final corpo = corpoCom(9);
    final partes = partesDe(corpo).reversed.toList();
    final m = montador();
    for (final p in partes) {
      m.aceitar(p);
    }
    expect(m.corpo(), corpo);
  });

  test('a tela sabe dizer o que falta', () {
    final partes = partesDe(corpoCom(9));
    final m = montador();
    final r = m.aceitar(partes.first) as ParteAceita;

    expect(r.parte, 1);
    expect(r.completo, isFalse);
    expect(r.faltando, [for (var i = 2; i <= r.total; i++) i]);
  });

  test('colar a mesma parte duas vezes não é erro', () {
    final partes = partesDe(corpoCom(9));
    final m = montador();
    m.aceitar(partes.first);
    final r = m.aceitar(partes.first) as ParteAceita;

    expect(r.repetida, isTrue);
    expect(r.recebidas, 1);
  });

  test('parte de outra exportação é recusada', () {
    // O erro silencioso mais provável desta tela: as duas partes colam, as
    // duas conferem sozinhas, e o resultado é um catálogo que nunca existiu.
    final a = partesDe(corpoCom(9), lote: 'L1');
    final b = partesDe(corpoCom(9), lote: 'L2');

    final m = montador();
    m.aceitar(a.first);
    final r = m.aceitar(b[1]);

    expect(r, isA<ParteRecusada>());
    expect((r as ParteRecusada).recusa.motivo, contains('outra exportação'));
  });

  test('parte truncada é pega na hora da colagem', () {
    final partes = partesDe(corpoCom(9));
    final cortada = partes.first.substring(0, partes.first.length - 30);

    final r = montador().aceitar(cortada);
    expect(r, isA<ParteRecusada>());
  });

  test('conjunto incompleto não entrega corpo', () {
    final partes = partesDe(corpoCom(9));
    final m = montador();
    m.aceitar(partes.first);
    expect(m.corpo(), isA<Recusa>());
  });

  test('arquivo de parte única dispensa lote e partes', () {
    final corpo = corpoCom(2);
    final unica = partesDe(corpo, max: 100000);
    expect(unica.length, 1);

    final m = montador();
    final r = m.aceitar(unica.single) as ParteAceita;
    expect(r.completo, isTrue);
    expect(m.corpo(), corpo);
  });

  test('colagem com \\r\\n e linha em branco continua conferindo', () {
    // O texto passa por uma ponte de digitação que não controlamos: ele
    // volta com quebras de linha do jeito que ela quiser.
    final corpo = corpoCom(4);
    final unica = partesDe(corpo, max: 100000).single;
    final sujo = '${unica.replaceAll('\n', '\r\n')}\r\n\r\n';

    final m = montador();
    expect(m.aceitar(sujo), isA<ParteAceita>());
    expect(m.corpo(), corpo);
  });
}
