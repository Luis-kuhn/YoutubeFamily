/// Aptidão técnica de um vídeo — §4 e §6.1.
///
/// Mede se o vídeo *pode* tocar, não se ele é *permitido*. Permissão é
/// [EstadoDoVideo], numa tabela por família. Não colapse os dois.
enum Aptidao {
  ok('OK'),

  /// Dono desativou a incorporação. Códigos 101, 150 e 152 do player.
  semEmbed('SEM_EMBED'),

  /// Inexistente, privado ou apagado.
  indisponivel('INDISPONIVEL'),

  /// Nada foi provado ainda.
  ///
  /// É o estado inicial de todo vídeo, e também para onde vai qualquer falha
  /// inconclusiva — timeout, 429, 5xx, erro 5 do player. Tratar inconclusivo
  /// como reprovação bloqueia permanentemente vídeo bom (§16.1).
  ///
  /// Só o pré-voo escreve [ok]. O oEmbed, mesmo devolvendo 200, não promove
  /// nada além de [naoVerificado]: medido contra 33 vídeos reais, o oEmbed
  /// devolveu 200 para todos, inclusive os que só o player consegue julgar.
  naoVerificado('NAO_VERIFICADO');

  const Aptidao(this.rotulo);
  final String rotulo;
}

/// Permissão de um vídeo dentro de uma família — §4, tabela `FamilyVideo`.
enum EstadoDoVideo {
  pendente('PENDENTE'),
  aprovado('APROVADO'),
  bloqueado('BLOQUEADO');

  const EstadoDoVideo(this.rotulo);
  final String rotulo;
}

/// O que originou uma fonte — §4, tabela `Source`.
enum TipoDeFonte {
  canal('CHANNEL'),
  playlist('PLAYLIST'),
  video('VIDEO'),

  /// Colagem em massa: o pai colou N URLs de uma vez.
  ///
  /// Existe porque o RSS tem teto de 15 itens e não pagina, então acervo
  /// antigo de canal não tem outro caminho (§6.2).
  colagem('COLAGEM');

  const TipoDeFonte(this.rotulo);
  final String rotulo;
}
