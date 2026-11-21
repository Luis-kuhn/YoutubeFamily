import 'package:xml/xml.dart';

/// Um item do feed RSS de canal ou playlist — §6.2.
class ItemDoFeed {
  const ItemDoFeed({
    required this.videoId,
    required this.titulo,
    required this.canalId,
    required this.canalTitulo,
    required this.thumbUrl,
    required this.publicadoEm,
    required this.posicao,
    this.ehShort = false,
  });

  final String videoId;
  final String titulo;
  final String canalId;
  final String canalTitulo;
  final String thumbUrl;
  final DateTime publicadoEm;

  /// Ordem no documento do feed — 0-based, na ordem de aparição.
  ///
  /// O YouTube NÃO manda um campo `<yt:position>` explícito, apesar de a
  /// especificação supor isso — medido contra um feed de playlist real, o
  /// campo simplesmente não existe. A única ordem disponível é a ordem em
  /// que as entradas aparecem no XML, e ela é a mesma tanto para canal
  /// (mais recente primeiro) quanto para playlist (ordem da playlist).
  final int posicao;

  /// O feed aponta este item para `/shorts/…` em vez de `/watch?v=…`.
  ///
  /// É o único sinal que o RSS dá — medido em 2026-11-21: no feed de canal
  /// do MrBeast, 9 de 15 entradas vinham assim, e o feed de playlist marca
  /// do mesmo jeito. Não há campo de duração nem de formato.
  final bool ehShort;
}

/// O que o feed devolveu — nunca uma exceção que estoura na tela do pai.
class ResultadoDoFeed {
  const ResultadoDoFeed({required this.itens, required this.titulo, this.erro});

  final List<ItemDoFeed> itens;
  final String? titulo;
  final String? erro;

  bool get ok => erro == null;

  /// **Sempre no máximo 15** — nunca use este número como "acervo completo".
  ///
  /// Medido: canal e playlist têm o mesmo teto, e ele não pagina. É por isso
  /// que existe a colagem em massa (§6.2) para acervo antigo.
  int get bateuNoTeto => itens.length >= 15 ? itens.length : 0;
}

/// Lê o RSS de canal ou playlist — §6.2.
///
/// Fica de fora do [ClienteYoutube] de propósito: parsing de XML é lógica
/// pura, testável sem simular rede.
class LeitorDeFeed {
  const LeitorDeFeed._();

  /// `null` quando o corpo não é XML válido — o caso mais comum é canal
  /// inexistente, que devolve uma página HTML de erro 404, não um feed vazio.
  static ResultadoDoFeed ler(String corpo) {
    final XmlDocument doc;
    try {
      doc = XmlDocument.parse(corpo);
    } on XmlException {
      return const ResultadoDoFeed(
        itens: [],
        titulo: null,
        erro:
            'A resposta não era um feed. O canal ou a playlist pode não '
            'existir mais.',
      );
    }

    final feed = doc.rootElement;
    if (feed.name.local != 'feed') {
      return const ResultadoDoFeed(
        itens: [],
        titulo: null,
        erro: 'A resposta não era um feed do YouTube.',
      );
    }

    final tituloFeed = feed.getElement('title')?.innerText;
    final itens = <ItemDoFeed>[];

    for (final entry in feed.findElements('entry')) {
      final item = _lerEntrada(entry, posicaoNoDocumento: itens.length);
      if (item != null) itens.add(item);
    }

    if (itens.isEmpty) {
      return ResultadoDoFeed(
        itens: itens,
        titulo: tituloFeed,
        erro:
            'O feed veio vazio — canal sem vídeos públicos, ou playlist '
            'sem itens.',
      );
    }

    return ResultadoDoFeed(itens: itens, titulo: tituloFeed);
  }

  static ItemDoFeed? _lerEntrada(
    XmlElement entry, {
    required int posicaoNoDocumento,
  }) {
    // yt:videoId, media:thumbnail etc. vivem em namespaces próprios.
    // `namespaceUri: '*'` é o que faz o pacote casar pelo nome LOCAL,
    // ignorando o prefixo (yt:, media:, ou nenhum) — sem isso,
    // findElements('videoId') não bate com <yt:videoId> porque o pacote
    // compara o nome QUALIFICADO por padrão.
    String? campo(String local) =>
        entry.findElements(local, namespaceUri: '*').firstOrNull?.innerText;

    final videoId = campo('videoId');
    final titulo = campo('title');
    final publicado = campo('published');
    if (videoId == null || titulo == null || publicado == null) return null;

    final data = DateTime.tryParse(publicado);
    if (data == null) return null;

    final autor = entry.findElements('author', namespaceUri: '*').firstOrNull;
    final canalId = campo('channelId') ?? '';
    final canalTitulo =
        autor?.findElements('name', namespaceUri: '*').firstOrNull?.innerText ??
        '';

    final grupo = entry.findElements('group', namespaceUri: '*').firstOrNull;
    final thumb = grupo
        ?.findElements('thumbnail', namespaceUri: '*')
        .firstOrNull
        ?.getAttribute('url');

    final ehShort = entry
        .findElements('link', namespaceUri: '*')
        .where((l) => l.getAttribute('rel') == 'alternate')
        .any((l) => (l.getAttribute('href') ?? '').contains('/shorts/'));

    return ItemDoFeed(
      videoId: videoId,
      titulo: titulo,
      canalId: canalId,
      canalTitulo: canalTitulo,
      thumbUrl: thumb ?? 'https://i.ytimg.com/vi/$videoId/hqdefault.jpg',
      publicadoEm: data,
      posicao: posicaoNoDocumento,
      ehShort: ehShort,
    );
  }
}
