/// Corte antes da tela final — camada 3 da §7.2.
///
/// O YouTube só desenha a grade de sugestões quando o vídeo chega ao fim.
/// Pausando antes, a grade nunca chega a existir e quem aparece é o nosso
/// card de fim.
///
/// A especificação diz "duração − 2 s". Isso quebra em dois casos concretos:
///
///  1. `getDuration()` devolve 0 enquanto o metadata não carregou. Com corte
///     fixo, o alvo vira −2 s e o primeiro tick pausa o vídeo no segundo zero.
///     Por isso duração desconhecida nunca corta.
///  2. O parser da §6.5 aceita `/shorts/`. Num Short de 3 s o corte cairia em
///     1 s, e num de 2 s o vídeo nunca tocaria. Por isso a margem é a MAIOR
///     entre "2 s antes do fim" e "90% do vídeo": em vídeo longo manda a
///     margem fixa, em vídeo curto manda a fração.
class EndGuard {
  const EndGuard._();

  /// Margem fixa, para vídeos de duração normal.
  static const Duration margem = Duration(seconds: 2);

  /// Piso proporcional, para que vídeos curtos não sejam decapitados.
  static const double fracaoMinima = 0.90;

  /// Instante em que a reprodução deve ser pausada.
  ///
  /// Devolve `null` enquanto a duração não for confiável — e nesse caso
  /// não se corta nada.
  static Duration? pontoDeCorte(Duration duracao) {
    if (duracao <= Duration.zero) return null;
    final porMargem = duracao - margem;
    final porFracao = duracao * fracaoMinima;
    return porMargem > porFracao ? porMargem : porFracao;
  }

  /// `true` quando a posição atual já alcançou o ponto de corte.
  static bool deveCortar({
    required Duration posicao,
    required Duration duracao,
  }) {
    final corte = pontoDeCorte(duracao);
    if (corte == null) return false;
    return posicao >= corte;
  }
}
