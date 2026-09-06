/// O que um link do YouTube virou depois de lido — §6.5.
///
/// Lógica pura: nenhuma rede, nenhuma dependência de plataforma. É o primeiro
/// portão da ingestão, e o único que dá para testar exaustivamente.
sealed class Link {
  const Link();
}

/// Um vídeo específico.
class LinkDeVideo extends Link {
  const LinkDeVideo(this.videoId, {this.playlistId, this.aoVivo = false});

  final String videoId;

  /// Preenchido quando a URL trazia `&list=`.
  ///
  /// A especificação manda **perguntar** ao pai: vídeo avulso ou playlist
  /// inteira? O parser não decide sozinho — devolve os dois e quem pergunta
  /// é a tela.
  final String? playlistId;

  /// Veio de `/live/`.
  ///
  /// Aceito porque a especificação aceita, mas sinalizado porque transmissão
  /// ao vivo não se comporta como vídeo: `getDuration()` não devolve um
  /// número fixo, então o corte antes da tela final não tem em que se apoiar,
  /// e o conteúdo não é moderável antes de ir ao ar — que é justamente o que
  /// o produto promete. Quem consome decide se aceita.
  final bool aoVivo;

  bool get ambiguo => playlistId != null;
}

/// Uma playlist inteira, para desmontar em vídeos individuais.
class LinkDePlaylist extends Link {
  const LinkDePlaylist(this.playlistId);
  final String playlistId;
}

/// Canal já no formato canônico `UC…`, pronto para o RSS.
class LinkDeCanal extends Link {
  const LinkDeCanal(this.canalId);
  final String canalId;
}

/// Canal identificado só por nome — precisa de uma ida à rede para virar `UC…`.
///
/// Cobre `/@handle`, `/c/nome` e `/user/nome`. O RSS não aceita nenhum dos
/// três: só o id canônico.
class LinkDeCanalPorNome extends Link {
  const LinkDeCanalPorNome(this.nome);
  final String nome;
}

/// Não dá para catalogar. O motivo é para mostrar ao pai, não para log.
class LinkRecusado extends Link {
  const LinkRecusado(this.motivo);
  final String motivo;
}

/// Lê um link do YouTube sem tocar na rede — §6.5.
class LeitorDeLink {
  const LeitorDeLink._();

  static final _idDeVideo = RegExp(r'^[A-Za-z0-9_-]{11}$');

  static const _hosts = {
    'youtube.com',
    'www.youtube.com',
    'm.youtube.com',
    'music.youtube.com',
    'youtube-nocookie.com',
    'www.youtube-nocookie.com',
    'youtu.be',
    'www.youtu.be',
  };

  /// Playlists que não são catálogo fixo, e por isso não podem virar fonte.
  ///
  /// `WL` (assistir mais tarde) e `LL` (curtidos) são listas pessoais do dono
  /// da conta; `RD` é mix gerado pelo algoritmo — exatamente o que o produto
  /// existe para não deixar entrar; `FL` é lista antiga de favoritos.
  static const _prefixosRecusados = {
    'WL': 'lista "assistir mais tarde", que muda sozinha',
    'LL': 'lista de vídeos curtidos, que muda sozinha',
    'FL': 'lista de favoritos, que muda sozinha',
    'RD': 'mix gerado automaticamente pelo YouTube',
  };

  static Link ler(String entrada) {
    final texto = entrada.trim();
    if (texto.isEmpty) return const LinkRecusado('Link vazio.');

    // Id solto de 11 caracteres, sem nada em volta.
    if (_idDeVideo.hasMatch(texto)) return LinkDeVideo(texto);

    final uri = Uri.tryParse(
      texto.startsWith('http://') || texto.startsWith('https://')
          ? texto
          : 'https://$texto',
    );
    if (uri == null || uri.host.isEmpty) {
      return const LinkRecusado('Não parece um link.');
    }
    if (!_hosts.contains(uri.host.toLowerCase())) {
      return LinkRecusado('${uri.host} não é um endereço do YouTube.');
    }

    final partes = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    final lista = uri.queryParameters['list'];

    // youtu.be/ID
    if (uri.host.toLowerCase().endsWith('youtu.be')) {
      if (partes.isEmpty) return const LinkRecusado('Link sem vídeo.');
      return _video(partes.first, lista);
    }

    if (partes.isEmpty) {
      // youtube.com/watch?v=… sem caminho só acontece com /watch, tratado
      // abaixo; aqui é a home.
      return const LinkRecusado('Link sem vídeo, playlist ou canal.');
    }

    switch (partes.first.toLowerCase()) {
      case 'watch':
        final v = uri.queryParameters['v'];
        if (v == null) return const LinkRecusado('Link de vídeo sem o id.');
        return _video(v, lista);

      case 'shorts':
      case 'embed':
      case 'v':
        if (partes.length < 2) return const LinkRecusado('Link sem o id.');
        return _video(partes[1], lista);

      case 'live':
        if (partes.length < 2) return const LinkRecusado('Link sem o id.');
        return _video(partes[1], lista, aoVivo: true);

      case 'playlist':
        if (lista == null) {
          return const LinkRecusado('Link de playlist sem o id.');
        }
        return _playlist(lista);

      case 'channel':
        if (partes.length < 2) return const LinkRecusado('Link sem o canal.');
        final id = partes[1];
        if (!id.startsWith('UC')) {
          return LinkRecusado('"$id" não é um id de canal.');
        }
        return LinkDeCanal(id);

      case 'c':
      case 'user':
        if (partes.length < 2) return const LinkRecusado('Link sem o canal.');
        return LinkDeCanalPorNome(partes[1]);

      default:
        // /@handle
        if (partes.first.startsWith('@') && partes.first.length > 1) {
          return LinkDeCanalPorNome(partes.first.substring(1));
        }
        return const LinkRecusado(
          'Não reconheci esse endereço do YouTube.',
        );
    }
  }

  static Link _video(String id, String? lista, {bool aoVivo = false}) {
    if (!_idDeVideo.hasMatch(id)) {
      return LinkRecusado('"$id" não é um id de vídeo.');
    }
    // Uma lista recusada não invalida o vídeo: quem cola
    // `watch?v=BOM&list=WL` quer o vídeo, e a lista é só ruído da barra de
    // endereço. Recusar o link inteiro aqui perderia um vídeo válido.
    final listaUtil = lista != null && _motivoDaRecusa(lista) == null
        ? lista
        : null;
    return LinkDeVideo(id, playlistId: listaUtil, aoVivo: aoVivo);
  }

  static Link _playlist(String id) {
    final motivo = _motivoDaRecusa(id);
    if (motivo != null) return LinkRecusado('Não dá para usar $motivo.');
    return LinkDePlaylist(id);
  }

  static String? _motivoDaRecusa(String listaId) {
    for (final entrada in _prefixosRecusados.entries) {
      if (listaId.toUpperCase().startsWith(entrada.key)) return entrada.value;
    }
    return null;
  }
}
