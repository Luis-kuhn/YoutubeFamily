import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../l10n/idioma.dart';
import 'cliente_youtube.dart';
import 'link.dart';

/// Uma linha da fila do "Compartilhar", como o Android a guardou.
///
/// O lado nativo (`FilaDeRecebidos.kt`) já separa um link por linha; o
/// [texto] ainda passa por [LeitorDeLink.extrairLinks] aqui porque é o Dart
/// que tem o leitor testado — o nativo só corta.
@immutable
class Recebido {
  const Recebido({
    required this.id,
    required this.texto,
    required this.recebidoEm,
    this.assunto,
  });

  final String id;
  final String texto;

  /// O `EXTRA_SUBJECT` do compartilhamento — o título do vídeo, quando o
  /// app de origem manda. O nativo só o guarda quando o texto tinha um link.
  final String? assunto;
  final DateTime recebidoEm;
}

/// Onde a fila mora. Uma interface para o teste trocar o canal nativo por
/// uma lista na memória.
abstract class CaixaDeRecebidos {
  Future<List<Recebido>> ler();

  /// Tira da fila. Chamado depois de liberar (deu certo) ou de descartar.
  Future<void> esquecer(Iterable<String> ids);
}

/// A fila de verdade, no arquivo do lado Android.
class CaixaDeRecebidosDoAndroid implements CaixaDeRecebidos {
  const CaixaDeRecebidosDoAndroid();

  static const _canal = MethodChannel('safeyoutube/dispositivo');

  static bool get _noAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  Future<List<Recebido>> ler() async {
    if (!_noAndroid) return const [];
    try {
      final linhas = await _canal.invokeListMethod<Map>('recebidos') ?? [];
      return [
        for (final l in linhas)
          if (l['id'] is String && l['texto'] is String)
            Recebido(
              id: l['id'] as String,
              texto: l['texto'] as String,
              assunto: l['assunto'] as String?,
              recebidoEm: DateTime.fromMillisecondsSinceEpoch(
                (l['recebidoEm'] as num?)?.toInt() ?? 0,
              ),
            ),
      ];
    } on PlatformException {
      return const [];
    } on MissingPluginException {
      // Teste de widget, ou build sem o canal: caixa vazia, a tela segue.
      return const [];
    }
  }

  @override
  Future<void> esquecer(Iterable<String> ids) async {
    if (!_noAndroid || ids.isEmpty) return;
    try {
      await _canal.invokeMethod<void>('esquecerRecebidos', ids.toList());
    } on PlatformException {
      // Fica na fila e reaparece na próxima abertura — o importador não
      // duplica vídeo que já está no catálogo.
    } on MissingPluginException {
      // Idem.
    }
  }
}

/// O que a seção "📥 Recebidos" mostra: um link, já lido.
///
/// Vários [Recebido] podem virar UM item — o mesmo vídeo compartilhado duas
/// vezes chega com `?si=` diferentes, e o pai não precisa decidir duas vezes.
/// Liberar ou descartar o item esquece todos os [ids].
@immutable
class ItemRecebido {
  const ItemRecebido({
    required this.ids,
    required this.url,
    required this.link,
    this.titulo,
  });

  final List<String> ids;

  /// O link como foi recebido — é ele que vai para o mesmo caminho da
  /// colagem quando o pai libera.
  final String url;
  final Link link;
  final String? titulo;

  /// Vídeo tem miniatura sem precisar de rede; canal e playlist não.
  String? get thumbUrl => switch (link) {
    LinkDeVideo(:final videoId) => ClienteYoutube.thumb(videoId),
    _ => null,
  };

  bool get recusado => link is LinkRecusado;

  /// Canal e playlist viram fonte seguida; o botão diz "Seguir".
  bool get ehFonte =>
      link is LinkDeCanal ||
      link is LinkDeCanalPorNome ||
      link is LinkDePlaylist;

  /// O que o pai lê embaixo do título.
  String get descricao => switch (link) {
    LinkDeVideo(aoVivo: true) => Idioma.textos.recebidoAoVivo,
    LinkDeVideo() => Idioma.textos.recebidoVideo,
    LinkDePlaylist() => Idioma.textos.recebidoPlaylist(
      Idioma.textos.paisNovosDosCanais,
    ),
    LinkDeCanal() || LinkDeCanalPorNome() => Idioma.textos.recebidoCanal(
      Idioma.textos.paisNovosDosCanais,
    ),
    LinkRecusado(:final motivo) => motivo,
  };

  /// Agrupa a fila em itens, na ordem em que chegaram.
  static List<ItemRecebido> agrupar(List<Recebido> recebidos) {
    final ordem = [...recebidos]
      ..sort((a, b) => a.recebidoEm.compareTo(b.recebidoEm));
    final porChave = <String, _Acumulado>{};
    for (final r in ordem) {
      final links = LeitorDeLink.extrairLinks(r.texto);
      // O nativo só guarda texto com link; se mesmo assim nada sair daqui,
      // o item aparece recusado com o texto cru, para o pai poder descartar.
      final candidatos = links.isEmpty ? [r.texto] : links;
      for (final url in candidatos) {
        final link = LeitorDeLink.ler(url);
        final chave = _chave(link, url);
        final acumulado = porChave.putIfAbsent(
          chave,
          () => _Acumulado(url, link),
        );
        acumulado.ids.add(r.id);
        if (links.length == 1) acumulado.titulo ??= r.assunto;
      }
    }
    return [
      for (final a in porChave.values)
        ItemRecebido(
          ids: List.unmodifiable(a.ids.toSet()),
          url: a.url,
          link: a.link,
          titulo: a.titulo,
        ),
    ];
  }

  static String _chave(Link link, String url) => switch (link) {
    LinkDeVideo(:final videoId) => 'video:$videoId',
    LinkDePlaylist(:final playlistId) => 'playlist:$playlistId',
    LinkDeCanal(:final canalId) => 'canal:$canalId',
    LinkDeCanalPorNome(:final nome) => 'nome:${nome.toLowerCase()}',
    LinkRecusado() => 'recusado:$url',
  };
}

class _Acumulado {
  _Acumulado(this.url, this.link);
  final String url;
  final Link link;
  final ids = <String>[];
  String? titulo;
}
