import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/tempo/politica_de_tempo.dart';

/// A regra de tempo de tela, sem banco e sem relógio — §9.
///
/// `agora` entra por parâmetro justamente para estes testes existirem: com
/// `DateTime.now()` lá dentro, a janela noturna e a virada do dia só seriam
/// verificáveis esperando o relógio de verdade.
void main() {
  // 2026-09-06 é um DOMINGO — dia 0 na convenção do formato.
  SituacaoDeTempo avaliar({
    bool regraExiste = true,
    int? minutosPorDia,
    int? horaInicio,
    int? horaFim,
    List<int>? diasSemana,
    int segundosHoje = 0,
    int minutosExtras = 0,
    int hora = 12,
    int dia = 6,
  }) {
    return PoliticaDeTempo.avaliar(
      regraExiste: regraExiste,
      minutosPorDia: minutosPorDia,
      horaInicio: horaInicio,
      horaFim: horaFim,
      diasSemana: diasSemana,
      segundosHoje: segundosHoje,
      minutosExtras: minutosExtras,
      agora: DateTime(2026, 9, dia, hora, 30),
    );
  }

  group('sem regra é ausência de restrição', () {
    test('perfil sem regra nenhuma assiste à vontade', () {
      final s = avaliar(regraExiste: false);
      expect(s.liberado, isTrue);
      expect(s.restante, isNull);
    });

    test('regra existe mas sem limite nem janela também libera', () {
      final s = avaliar();
      expect(s.liberado, isTrue);
      expect(s.restante, isNull, reason: 'null é SEM limite, não zero');
    });
  });

  group('janela de horário', () {
    test('dentro da faixa 9h–20h', () {
      expect(avaliar(horaInicio: 9, horaFim: 20, hora: 15).liberado, isTrue);
    });

    test('antes de abrir', () {
      final s = avaliar(horaInicio: 9, horaFim: 20, hora: 7);
      expect(s.bloqueado, isTrue);
      expect(s.motivo, MotivoDoBloqueio.foraDaJanela);
    });

    test('o fim é exclusivo: 20h em ponto já está fora', () {
      expect(avaliar(horaInicio: 9, horaFim: 20, hora: 19).liberado, isTrue);
      expect(avaliar(horaInicio: 9, horaFim: 20, hora: 20).bloqueado, isTrue);
    });

    test('meia janela não é regra: só uma das pontas não barra ninguém', () {
      expect(avaliar(horaInicio: 9, hora: 3).liberado, isTrue);
      expect(avaliar(horaFim: 20, hora: 23).liberado, isTrue);
    });

    group('faixa que atravessa a meia-noite (20h–7h)', () {
      // A comparação óbvia `hora >= 20 && hora < 7` é falsa para TODA hora
      // do dia: o perfil ficaria trancado para sempre e o pai não teria como
      // entender por quê.
      test('23h, do lado de cá da virada, libera', () {
        expect(avaliar(horaInicio: 20, horaFim: 7, hora: 23).liberado, isTrue);
      });

      test('3h da manhã, do lado de lá, também libera', () {
        expect(avaliar(horaInicio: 20, horaFim: 7, hora: 3).liberado, isTrue);
      });

      test('8h da manhã, fora dos dois lados, barra', () {
        expect(avaliar(horaInicio: 20, horaFim: 7, hora: 8).bloqueado, isTrue);
      });
    });
  });

  group('limite diário', () {
    test('metade gasta: sobra a outra metade', () {
      final s = avaliar(minutosPorDia: 60, segundosHoje: 1800);
      expect(s.liberado, isTrue);
      expect(s.restante, const Duration(minutes: 30));
    });

    test('exatamente no limite já barra', () {
      final s = avaliar(minutosPorDia: 60, segundosHoje: 3600);
      expect(s.bloqueado, isTrue);
      expect(s.motivo, MotivoDoBloqueio.limiteDoDia);
    });

    test('estourado barra', () {
      expect(avaliar(minutosPorDia: 60, segundosHoje: 9999).bloqueado, isTrue);
    });

    test('extras somam ao limite e devolvem a criança ao vídeo', () {
      final s = avaliar(
        minutosPorDia: 60,
        segundosHoje: 3600,
        minutosExtras: 15,
      );
      expect(s.liberado, isTrue);
      expect(s.restante, const Duration(minutes: 15));
    });
  });

  group('dias da semana', () {
    // A coluna existe desde o começo, viaja no arquivo de troca e o resumo da
    // importação já mostrava "seg, ter, qua" para o pai — mas a regra não era
    // conferida em lugar nenhum. Um catálogo importado com "só nos dias de
    // semana" liberava o sábado inteiro, calado.
    test('a semana inteira não barra ninguém', () {
      expect(avaliar(diasSemana: const [0, 1, 2, 3, 4, 5, 6]).liberado, isTrue);
    });

    test('ausente é ausência de restrição, não de acesso', () {
      expect(avaliar(diasSemana: null).liberado, isTrue);
    });

    test('domingo fora da lista barra, com o motivo do DIA', () {
      // 6/9/2026 é domingo; a lista é de segunda a sexta.
      final s = avaliar(diasSemana: const [1, 2, 3, 4, 5]);
      expect(s.bloqueado, isTrue);
      expect(s.motivo, MotivoDoBloqueio.foraDoDia);
    });

    test('segunda-feira na lista libera', () {
      // 7/9/2026 é segunda.
      expect(
        avaliar(diasSemana: const [1, 2, 3, 4, 5], dia: 7).liberado,
        isTrue,
      );
    });

    test('0 é domingo e 6 é sábado — a ponte com DateTime.weekday', () {
      // O erro que este teste existe para pegar não estoura nada: trocar as
      // duas convenções só bloqueia a criança no dia errado, uma vez por
      // semana. 6/9 domingo … 12/9 sábado.
      for (var i = 0; i < 7; i++) {
        expect(
          PoliticaDeTempo.diaDaSemana(DateTime(2026, 9, 6 + i)),
          i,
          reason: '6/9 + $i dias deveria ser o dia $i',
        );
      }
    });

    test('o dia vence a janela: num dia barrado o motivo não é o horário', () {
      final s = avaliar(
        diasSemana: const [1, 2, 3, 4, 5],
        horaInicio: 9,
        horaFim: 20,
        hora: 3,
      );
      expect(s.motivo, MotivoDoBloqueio.foraDoDia);
    });
  });

  group('CSV da coluna diasSemana', () {
    test('lê a lista gravada', () {
      expect(PoliticaDeTempo.diasDeCsv('1,2,3,4,5'), [1, 2, 3, 4, 5]);
    });

    test('ordena e tira repetido', () {
      expect(PoliticaDeTempo.diasDeCsv('5,1,1,3'), [1, 3, 5]);
    });

    test('vazio ou ilegível vira a semana inteira, nunca dia nenhum', () {
      // O contrário trancaria a criança para sempre por causa de uma vírgula.
      expect(PoliticaDeTempo.diasDeCsv(''), [0, 1, 2, 3, 4, 5, 6]);
      expect(PoliticaDeTempo.diasDeCsv('x,9,-1'), [0, 1, 2, 3, 4, 5, 6]);
    });
  });

  group('minuto extra resolve?', () {
    // Quem decide se o botão "Mais tempo" aparece — no seletor de perfil e na
    // cobertura do player.
    test('sim, quando o que barrou foi o limite do dia', () {
      final s = avaliar(minutosPorDia: 30, segundosHoje: 1800);
      expect(s.motivo, MotivoDoBloqueio.limiteDoDia);
      expect(s.extraResolve, isTrue);
    });

    test('não, fora da janela de horário', () {
      expect(
        avaliar(horaInicio: 9, horaFim: 20, hora: 3).extraResolve,
        isFalse,
      );
    });

    test('não, num dia que a regra não cobre', () {
      expect(avaliar(diasSemana: const [1, 2, 3, 4, 5]).extraResolve, isFalse);
    });

    test('liberado não oferece nada', () {
      expect(avaliar().extraResolve, isFalse);
    });
  });

  group('precedência', () {
    test('fora da janela, o motivo é o horário mesmo com o dia estourado', () {
      // Mostrar "acabou o tempo" às 3 da manhã mandaria o pai mexer no
      // limite diário quando o que barrou foi a faixa de horário.
      final s = avaliar(
        minutosPorDia: 60,
        horaInicio: 9,
        horaFim: 20,
        segundosHoje: 99999,
        hora: 3,
      );
      expect(s.motivo, MotivoDoBloqueio.foraDaJanela);
    });
  });

  // `avaliar` posiciona o relógio em `hora`:30.
  group('próximo corte — o que alimenta "faltam 2 minutinhos"', () {
    test('sem limite e sem faixa, nada vai cortar', () {
      expect(avaliar().proximoCorte, isNull);
    });

    test('só faixa: quanto falta para o fim dela', () {
      final s = avaliar(horaInicio: 9, horaFim: 20, hora: 19);
      expect(s.restante, isNull);
      expect(s.proximoCorte, const Duration(minutes: 30));
    });

    test('faixa que atravessa a meia-noite, antes da meia-noite', () {
      // 20h às 7h, às 22h30: fecha às 7h de AMANHÃ.
      final s = avaliar(horaInicio: 20, horaFim: 7, hora: 22);
      expect(s.proximoCorte, const Duration(hours: 8, minutes: 30));
    });

    test('faixa que atravessa a meia-noite, de madrugada', () {
      // 20h às 7h, às 6h30: fecha às 7h de hoje.
      final s = avaliar(horaInicio: 20, horaFim: 7, hora: 6);
      expect(s.proximoCorte, const Duration(minutes: 30));
    });

    test('limite e faixa: vale o que cortar primeiro', () {
      // 19h30, faixa até as 20h (30 min) e 10 min de limite sobrando.
      final pelaCota = avaliar(
        minutosPorDia: 60,
        segundosHoje: 50 * 60,
        horaInicio: 9,
        horaFim: 20,
        hora: 19,
      );
      expect(pelaCota.proximoCorte, const Duration(minutes: 10));

      // Mesma hora, mas 50 min de limite sobrando: quem corta é a faixa.
      final pelaFaixa = avaliar(
        minutosPorDia: 60,
        segundosHoje: 10 * 60,
        horaInicio: 9,
        horaFim: 20,
        hora: 19,
      );
      expect(pelaFaixa.proximoCorte, const Duration(minutes: 30));
    });

    test('bloqueado não promete corte nenhum', () {
      final s = avaliar(horaInicio: 9, horaFim: 20, hora: 21);
      expect(s.bloqueado, isTrue);
      expect(s.proximoCorte, Duration.zero);
    });
  });
}
