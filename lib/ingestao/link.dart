import '../l10n/idioma.dart';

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
  /// O motivo de cada um, na língua do app, está em `linkListaRecusada`.
  static const _prefixosRecusados = ['WL', 'LL', 'FL', 'RD'];

  static Link ler(String entrada) {
    final texto = entrada.trim();
    final t = Idioma.textos;
    if (texto.isEmpty) return LinkRecusado(t.linkVazio);

    // Id solto de 11 caracteres, sem nada em volta.
    if (_idDeVideo.hasMatch(texto)) return LinkDeVideo(texto);

    final uri = Uri.tryParse(
      texto.startsWith('http://') || texto.startsWith('https://')
          ? texto
          : 'https://$texto',
    );
    if (uri == null || uri.host.isEmpty) {
      return LinkRecusado(t.linkNaoParece);
    }
    if (!_hosts.contains(uri.host.toLowerCase())) {
      return LinkRecusado(t.linkHostDeFora(uri.host));
    }

    final partes = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    final lista = uri.queryParameters['list'];

    // youtu.be/ID
    if (uri.host.toLowerCase().endsWith('youtu.be')) {
      if (partes.isEmpty) return LinkRecusado(t.linkSemVideo);
      return _video(partes.first, lista);
    }

    if (partes.isEmpty) {
      // youtube.com/watch?v=… sem caminho só acontece com /watch, tratado
      // abaixo; aqui é a home.
      return LinkRecusado(t.linkSemNada);
    }

    switch (partes.first.toLowerCase()) {
      case 'watch':
        final v = uri.queryParameters['v'];
        if (v == null) return LinkRecusado(t.linkVideoSemId);
        return _video(v, lista);

      case 'shorts':
      case 'embed':
      case 'v':
        if (partes.length < 2) return LinkRecusado(t.linkSemId);
        return _video(partes[1], lista);

      case 'live':
        if (partes.length < 2) return LinkRecusado(t.linkSemId);
        return _video(partes[1], lista, aoVivo: true);

      case 'playlist':
        if (lista == null) {
          return LinkRecusado(t.linkPlaylistSemId);
        }
        return _playlist(lista);

      case 'channel':
        if (partes.length < 2) return LinkRecusado(t.linkSemCanal);
        final id = partes[1];
        if (!id.startsWith('UC')) {
          return LinkRecusado(t.linkIdDeCanalInvalido(id));
        }
        return LinkDeCanal(id);

      case 'c':
      case 'user':
        if (partes.length < 2) return LinkRecusado(t.linkSemCanal);
        return LinkDeCanalPorNome(partes[1]);

      default:
        // /@handle
        if (partes.first.startsWith('@') && partes.first.length > 1) {
          return LinkDeCanalPorNome(partes.first.substring(1));
        }
        return LinkRecusado(t.linkNaoReconhecido);
    }
  }

  /// Trechos com cara de endereço do YouTube no meio de um texto livre.
  ///
  /// O "Compartilhar" do Android não entrega só a URL: o WhatsApp manda a
  /// mensagem inteira, e versões do app do YouTube mandaram
  /// `Assista "X" no YouTube: https://…`. A colagem da área de pais parte
  /// por linha e por `;` e espera uma URL por pedaço — aqui é o contrário,
  /// a URL está no meio da frase e é ela que precisa ser achada.
  ///
  /// Não decide se o link presta: cada trecho ainda passa por [ler], que dá
  /// o motivo de recusa de sempre. Id solto de 11 caracteres NÃO é extraído —
  /// no meio de uma frase, qualquer palavra comprida de 11 letras viraria
  /// "vídeo".
  static List<String> extrairLinks(String texto) {
    final vistos = <String>{};
    final links = <String>[];
    for (final achado in _urlNoTexto.allMatches(texto)) {
      final limpo = achado.group(0)!.replaceFirst(_pontuacaoNoFim, '');
      if (limpo.isEmpty) continue;
      if (vistos.add(limpo)) links.add(limpo);
    }
    return links;
  }

  /// Um host do YouTube (com ou sem protocolo e subdomínio) seguido de um
  /// caminho, até o primeiro espaço ou aspas.
  ///
  /// O lookbehind impede achar `youtube.com` dentro de `naoyoutube.com`.
  static final _urlNoTexto = RegExp(
    r'(?<![\w.-])(?:https?://)?(?:[a-z0-9-]+\.)*'
    r'(?:youtube\.com|youtu\.be|youtube-nocookie\.com)/[^\s<>"“”‘’]*',
    caseSensitive: false,
  );

  /// Pontuação de frase que gruda no fim da URL: "olha esse: youtu.be/X!".
  /// Nenhum destes caracteres termina uma URL do YouTube de verdade.
  static final _pontuacaoNoFim = RegExp(r'''[.,;:!?)\]}'…»]+$''');

  static Link _video(String id, String? lista, {bool aoVivo = false}) {
    if (!_idDeVideo.hasMatch(id)) {
      return LinkRecusado(Idioma.textos.linkIdDeVideoInvalido(id));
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
    final prefixo = _motivoDaRecusa(id);
    if (prefixo != null) {
      return LinkRecusado(Idioma.textos.linkListaRecusada(prefixo));
    }
    return LinkDePlaylist(id);
  }

  /// O prefixo que faz a lista ser recusada, ou null se ela serve.
  static String? _motivoDaRecusa(String listaId) {
    for (final prefixo in _prefixosRecusados) {
      if (listaId.toUpperCase().startsWith(prefixo)) return prefixo;
    }
    return null;
  }
}
