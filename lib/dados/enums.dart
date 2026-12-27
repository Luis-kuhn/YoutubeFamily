import '../l10n/idioma.dart';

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

  /// O que o pai lê, na língua do app — [rotulo] é o código da
  /// especificação.
  String get descricao => switch (this) {
    Aptidao.ok => Idioma.textos.aptidaoOk,
    Aptidao.semEmbed => Idioma.textos.aptidaoSemEmbed,
    Aptidao.indisponivel => Idioma.textos.aptidaoIndisponivel,
    Aptidao.naoVerificado => Idioma.textos.aptidaoNaoVerificado,
  };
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

/// Qual pergunta da porta dos pais está sendo respondida — §5.
///
/// Cada uma tem o seu próprio contador de erros. Juntar as duas penalizaria
/// o pai de verdade: quem esqueceu o PIN chega ao "Esqueci o PIN" justamente
/// depois de errá-lo várias vezes, e encontraria o desafio de soma já
/// bloqueado.
enum PortaDoPin {
  /// O PIN de 4 dígitos — na porta da área de pais e no "mais tempo".
  pin,

  /// A conta de somar do "Esqueci o PIN".
  desafio,
}
