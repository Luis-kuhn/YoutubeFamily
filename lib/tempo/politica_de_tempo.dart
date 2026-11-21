/// A regra de tempo de tela — §9.
///
/// Fonte única de verdade sobre "pode assistir agora?", do mesmo jeito que
/// `Banco.idsVisiveis` é a fonte única sobre "pode ver este vídeo?". Nenhuma
/// tela monta a conta por conta própria: seletor de perfil, tela de
/// reprodução e o contador que roda durante o vídeo chamam todos por aqui.
///
/// **Este arquivo não importa nada** — nem Flutter, nem drift, nem relógio.
/// `agora` entra por parâmetro justamente para o teste poder posicionar a
/// meia-noite à mão; ler `DateTime.now()` aqui dentro tornaria a virada do
/// dia e a janela noturna impossíveis de testar sem esperar o relógio.
library;

enum MotivoDoBloqueio {
  /// Hoje não é um dos dias da semana que a regra cobre.
  foraDoDia,

  /// Fora da faixa de horário liberada para o perfil.
  foraDaJanela,

  /// Os minutos do dia acabaram (já somados os extras liberados com PIN).
  limiteDoDia,
}

class SituacaoDeTempo {
  const SituacaoDeTempo.liberada({this.restante, this.ateFecharJanela})
    : liberado = true,
      motivo = null;

  const SituacaoDeTempo.bloqueada(MotivoDoBloqueio this.motivo)
    : liberado = false,
      restante = Duration.zero,
      ateFecharJanela = null;

  final bool liberado;
  final MotivoDoBloqueio? motivo;

  /// Quanto ainda sobra do limite diário. `null` significa SEM limite
  /// configurado — não "zero", que é o caso oposto.
  final Duration? restante;

  /// Quanto falta para a faixa de horário fechar. `null` = sem faixa.
  ///
  /// Separado de [restante] porque os dois respondem perguntas diferentes:
  /// "mais 15 minutos" soma ao [restante] e não mexe aqui.
  final Duration? ateFecharJanela;

  /// Daqui a quanto o vídeo vai ser cortado, pelo que vier primeiro — o
  /// limite do dia ou o fim da faixa. `null` = nada vai cortar.
  ///
  /// É o que alimenta o "faltam 2 minutinhos": para a criança, acabar o
  /// tempo e acabar o horário são o mesmo corte.
  Duration? get proximoCorte {
    final a = restante;
    final b = ateFecharJanela;
    if (a == null) return b;
    if (b == null) return a;
    return a < b ? a : b;
  }

  bool get bloqueado => !liberado;

  /// Liberar minutos extras resolve ESTE bloqueio?
  ///
  /// Só o limite do dia é feito de minutos. Fora da janela de horário, ou num
  /// dia que a regra não cobre, somar 15 minutos não abre nada — o extra vai
  /// para o limite diário, que não é o que está barrando. Quem oferece o
  /// botão "Mais tempo" pergunta por aqui, senão o adulto digita o PIN e não
  /// vê nada mudar.
  bool get extraResolve => motivo == MotivoDoBloqueio.limiteDoDia;
}

abstract final class PoliticaDeTempo {
  /// Recebe os campos soltos de `RegraDeTempo`, não a linha do drift.
  ///
  /// É o que mantém este arquivo sem dependência do banco: a mesma decisão
  /// que deixa `EndGuard` testável recebendo duas `Duration` em vez do
  /// controlador do player.
  ///
  /// `regraExiste: false` = perfil sem nenhuma regra gravada, e isso é
  /// ausência de restrição, não ausência de acesso — a mesma leitura que
  /// `AcessosDoPerfil` já tem para as coleções.
  static SituacaoDeTempo avaliar({
    required bool regraExiste,
    int? minutosPorDia,
    int? horaInicio,
    int? horaFim,
    List<int>? diasSemana,
    required int segundosHoje,
    required int minutosExtras,
    required DateTime agora,
  }) {
    if (!regraExiste) return const SituacaoDeTempo.liberada();

    // O dia vem antes da janela pelo mesmo motivo que a janela vem antes do
    // limite: num domingo que a regra não cobre, dizer "não é hora" mandaria
    // o pai mexer no horário quando o que barrou foi o dia.
    if (diasSemana != null && !diasSemana.contains(diaDaSemana(agora))) {
      return const SituacaoDeTempo.bloqueada(MotivoDoBloqueio.foraDoDia);
    }

    // A janela vem antes do limite de propósito: se são 3 da manhã, o motivo
    // certo para mostrar à criança é "não é hora de assistir", mesmo que por
    // acaso os minutos do dia também tenham acabado.
    if (!_dentroDaJanela(horaInicio, horaFim, agora)) {
      return const SituacaoDeTempo.bloqueada(MotivoDoBloqueio.foraDaJanela);
    }

    final janela = _ateFecharJanela(horaInicio, horaFim, agora);
    if (minutosPorDia == null) {
      return SituacaoDeTempo.liberada(ateFecharJanela: janela);
    }

    final permitido = (minutosPorDia + minutosExtras) * 60;
    final sobra = permitido - segundosHoje;
    if (sobra <= 0) {
      return const SituacaoDeTempo.bloqueada(MotivoDoBloqueio.limiteDoDia);
    }
    return SituacaoDeTempo.liberada(
      restante: Duration(seconds: sobra),
      ateFecharJanela: janela,
    );
  }

  /// Daqui a quanto bate [fim] em ponto, estando dentro da faixa.
  ///
  /// Só chamado depois de [_dentroDaJanela] dizer que sim. Na faixa que
  /// atravessa a meia-noite (20h às 7h), às 22h o fim é às 7h de AMANHÃ, e
  /// às 3h é às 7h de hoje.
  static Duration? _ateFecharJanela(int? inicio, int? fim, DateTime agora) {
    if (inicio == null || fim == null || inicio == fim) return null;
    final amanha = inicio > fim && agora.hour >= inicio;
    // `DateTime(..., dia + 1, ...)` e não `add(Duration(days: 1))`: na
    // noite em que o horário de verão muda, um dia tem 23 ou 25 horas.
    final corte = DateTime(
      agora.year,
      agora.month,
      agora.day + (amanha ? 1 : 0),
      fim,
    );
    return corte.difference(agora);
  }

  /// O dia da semana na convenção do formato de troca: **0 = domingo**.
  ///
  /// `DateTime.weekday` conta 1 = segunda … 7 = domingo, e o arquivo conta
  /// 0 = domingo … 6 = sábado. O `% 7` faz a ponte, e existe um teste só para
  /// ele: trocar as duas convenções não estoura nada — só bloqueia a criança
  /// no dia errado, calado, uma vez por semana.
  static int diaDaSemana(DateTime momento) => momento.weekday % 7;

  /// Lê a coluna `diasSemana`, que é CSV porque SQLite não tem array.
  ///
  /// Um CSV vazio ou ilegível vira a semana inteira, nunca nenhum dia: na
  /// dúvida a regra não restringe, do mesmo jeito que perfil sem regra
  /// assiste à vontade. O contrário trancaria a criança para sempre por
  /// causa de uma vírgula.
  static List<int> diasDeCsv(String csv) {
    final dias = <int>{};
    for (final pedaco in csv.split(',')) {
      final n = int.tryParse(pedaco.trim());
      if (n != null && n >= 0 && n <= 6) dias.add(n);
    }
    return dias.isEmpty ? const [0, 1, 2, 3, 4, 5, 6] : (dias.toList()..sort());
  }

  /// Janela só vale com as duas pontas definidas — meia regra não é regra.
  ///
  /// **A janela pode atravessar a meia-noite** e é aí que a comparação óbvia
  /// erra: `20h às 7h` é uma faixa legítima (a TV da sala à noite), e
  /// `hora >= 20 && hora < 7` é falso para TODA hora do dia — o perfil
  /// ficaria trancado para sempre, sem o pai entender por quê. Quando o fim
  /// é menor que o começo, a faixa é a UNIÃO das duas pontas do dia.
  ///
  /// `horaFim` é exclusivo: `9h–20h` libera às 19h59 e barra às 20h em ponto,
  /// que é como um pai lê "até as oito".
  static bool _dentroDaJanela(int? inicio, int? fim, DateTime agora) {
    if (inicio == null || fim == null) return true;
    if (inicio == fim) return true; // faixa degenerada: trata como dia inteiro
    final hora = agora.hour;
    if (inicio < fim) return hora >= inicio && hora < fim;
    return hora >= inicio || hora < fim;
  }
}
