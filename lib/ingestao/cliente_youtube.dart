import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../dados/enums.dart';

/// Metadados públicos de um vídeo, como o oEmbed devolve.
class DadosDoVideo {
  const DadosDoVideo({
    required this.videoId,
    required this.titulo,
    required this.canalTitulo,
    required this.thumbUrl,
    this.canalUrl,
  });

  final String videoId;
  final String titulo;
  final String canalTitulo;
  final String thumbUrl;
  final String? canalUrl;
}

/// O que o oEmbed conseguiu dizer sobre um vídeo — §6.1.
class ResultadoOEmbed {
  const ResultadoOEmbed({
    required this.aptidao,
    required this.motivo,
    this.dados,
    this.status,
  });

  /// **Nunca [Aptidao.ok].**
  ///
  /// Mesmo com 200 o melhor que o oEmbed produz é [Aptidao.naoVerificado].
  /// Medido contra 33 vídeos reais, o oEmbed devolveu 200 para todos — e
  /// vídeos que só o player recusa (101/150) passam por aqui sem levantar
  /// suspeita. Quem promove para [Aptidao.ok] é o pré-voo, e só ele.
  final Aptidao aptidao;

  final String motivo;
  final DadosDoVideo? dados;
  final int? status;

  bool get encontrado => dados != null;
}

/// Único ponto de rede da ingestão — §6.7.
///
/// User-Agent próprio, timeout, um retry com espera, espaçamento em lote e
/// cache curto. Concentrar tudo aqui é o que permite ser educado com o
/// serviço sem espalhar a política por dez lugares.
class ClienteYoutube {
  ClienteYoutube({
    http.Client? http_,
    this.timeout = const Duration(seconds: 8),
    this.esperaEntreRequisicoes = const Duration(milliseconds: 300),
    this.validadeDoCache = const Duration(minutes: 10),
  }) : _http = http_ ?? http.Client();

  final http.Client _http;
  final Duration timeout;
  final Duration esperaEntreRequisicoes;
  final Duration validadeDoCache;

  static const _userAgent = 'SafeYoutube/0.1 (app familiar; catalogo local)';

  final _cache = <String, (DateTime, ResultadoOEmbed)>{};

  void fechar() => _http.close();

  /// Consulta o oEmbed de um vídeo.
  Future<ResultadoOEmbed> oembed(String videoId) async {
    final emCache = _cache[videoId];
    if (emCache != null &&
        DateTime.now().difference(emCache.$1) < validadeDoCache) {
      return emCache.$2;
    }

    final resultado = await _oembedSemCache(videoId);
    // Falha inconclusiva não entra no cache: guardá-la transformaria um
    // soluço de rede de 8 segundos num veredito de 10 minutos.
    if (resultado.aptidao != Aptidao.naoVerificado || resultado.encontrado) {
      _cache[videoId] = (DateTime.now(), resultado);
    }
    return resultado;
  }

  Future<ResultadoOEmbed> _oembedSemCache(String videoId) async {
    final uri = Uri.https('www.youtube.com', '/oembed', {
      'url': 'https://www.youtube.com/watch?v=$videoId',
      'format': 'json',
    });

    http.Response? resposta;
    for (var tentativa = 0; tentativa < 2; tentativa++) {
      if (tentativa > 0) {
        await Future<void>.delayed(const Duration(milliseconds: 800));
      }
      try {
        resposta = await _http
            .get(uri, headers: const {'User-Agent': _userAgent})
            .timeout(timeout);
        // 5xx e 429 merecem a segunda tentativa; o resto é veredito.
        if (resposta.statusCode < 500 && resposta.statusCode != 429) break;
      } on TimeoutException {
        resposta = null;
      } on http.ClientException {
        resposta = null;
      }
    }

    if (resposta == null) {
      return const ResultadoOEmbed(
        aptidao: Aptidao.naoVerificado,
        motivo: 'Não foi possível falar com o YouTube agora.',
      );
    }

    return _traduzir(videoId, resposta);
  }

  /// A tradução de status em aptidão — §6.1.
  ///
  /// A linha que mais importa é a última: timeout, 429 e 5xx são
  /// **inconclusivos**, não reprovação. Tratar falha de rede como veredito
  /// bloqueia permanentemente vídeo perfeitamente válido só porque o oEmbed
  /// piscou.
  ResultadoOEmbed _traduzir(String videoId, http.Response r) {
    switch (r.statusCode) {
      case 200:
        try {
          final j = jsonDecode(r.body) as Map<String, dynamic>;
          return ResultadoOEmbed(
            aptidao: Aptidao.naoVerificado,
            motivo: 'Existe e é público. Falta o pré-voo confirmar o embed.',
            status: 200,
            dados: DadosDoVideo(
              videoId: videoId,
              titulo: j['title'] as String? ?? 'Sem título',
              canalTitulo: j['author_name'] as String? ?? '',
              canalUrl: j['author_url'] as String?,
              thumbUrl: j['thumbnail_url'] as String? ?? thumb(videoId),
            ),
          );
        } on FormatException {
          return const ResultadoOEmbed(
            aptidao: Aptidao.naoVerificado,
            motivo: 'O YouTube respondeu algo que não deu para ler.',
            status: 200,
          );
        }

      case 401:
      case 403:
        return ResultadoOEmbed(
          aptidao: Aptidao.semEmbed,
          motivo: 'O dono desativou a incorporação deste vídeo.',
          status: r.statusCode,
        );

      case 404:
        return const ResultadoOEmbed(
          aptidao: Aptidao.indisponivel,
          motivo: 'Vídeo privado ou apagado.',
          status: 404,
        );

      default:
        return ResultadoOEmbed(
          aptidao: Aptidao.naoVerificado,
          motivo:
              'O YouTube respondeu ${r.statusCode}. Inconclusivo — vale '
              'tentar de novo mais tarde.',
          status: r.statusCode,
        );
    }
  }

  /// Consulta em lote, espaçada — a colagem em massa da §6.2.
  Stream<(String, ResultadoOEmbed)> oembedEmLote(List<String> videoIds) async* {
    for (var i = 0; i < videoIds.length; i++) {
      if (i > 0) await Future<void>.delayed(esperaEntreRequisicoes);
      yield (videoIds[i], await oembed(videoIds[i]));
    }
  }

  /// Baixa o feed RSS de um canal ou playlist — §6.2.
  ///
  /// `param` é `'channel_id'` ou `'playlist_id'`. Devolve `null` só em falha
  /// de rede/timeout; um 404 (canal inexistente) devolve o CORPO — que é uma
  /// página HTML de erro, não XML — e cabe ao [LeitorDeFeed] reconhecer isso
  /// sem estourar.
  ///
  /// Não manda `If-None-Match`: medido contra o feed real, o YouTube não
  /// devolve ETag algum, só `Cache-Control: max-age=900`. Mandar o cabeçalho
  /// não faz mal, mas esperar um 304 por causa dele não teria fundamento.
  Future<String?> buscarFeed(String param, String valor) async {
    final uri = Uri.https('www.youtube.com', '/feeds/videos.xml', {
      param: valor,
    });
    try {
      final r = await _http
          .get(uri, headers: const {'User-Agent': _userAgent})
          .timeout(timeout);
      return r.body;
    } on TimeoutException {
      return null;
    } on http.ClientException {
      return null;
    }
  }

  /// Resolve `/@handle`, `/c/nome` ou `/user/nome` em `UC…` — §6.4.
  ///
  /// **Só `rel="canonical"` serve.** A alternativa que lê `"channelId":"UC…"`
  /// do HTML devolve um canal IRMÃO, e o erro é silencioso: medido,
  /// @GalinhaPintadinha resolvia para "Galinha Pintadinha Mini" e @MundoBita
  /// para "Mundo Bita en Español". Como o id fica gravado para sempre, o pai
  /// receberia os uploads de outro canal sem nunca desconfiar.
  ///
  /// Este é o ÚNICO lugar que lê HTML, roda uma vez por fonte, e o resultado
  /// é gravado. Falhando, peça ao pai a URL no formato `/channel/UC…`.
  Future<String?> resolverCanal(String nome) async {
    for (final caminho in ['/@$nome', '/c/$nome', '/user/$nome']) {
      final uri = Uri.https('www.youtube.com', caminho);
      try {
        final r = await _http
            .get(uri, headers: const {'User-Agent': _userAgent})
            .timeout(timeout);
        if (r.statusCode != 200) continue;
        final id = canalCanonico(r.body);
        if (id != null) return id;
      } on TimeoutException {
        continue;
      } on http.ClientException {
        continue;
      }
    }
    return null;
  }

  static final _canonico = RegExp(
    r'rel="canonical"\s+href="https://www\.youtube\.com/channel/(UC[\w-]{10,})"',
  );

  /// Extrai o `UC…` do HTML de um canal. Separado para poder ser testado
  /// sem rede.
  static String? canalCanonico(String html) =>
      _canonico.firstMatch(html)?.group(1);

  /// Thumbnail de um vídeo — §6.3.
  ///
  /// `hqdefault` sempre existe; `maxresdefault` nem sempre, e some com 404.
  /// Qualquer allowlist de host precisa aceitar `*.ytimg.com`: num feed
  /// medido, as imagens vieram de `i1`, `i2`, `i3` e `i4.ytimg.com`, e
  /// nenhuma de `i.ytimg.com`.
  static String thumb(String videoId, {bool alta = false}) =>
      'https://i.ytimg.com/vi/$videoId/'
      '${alta ? "maxresdefault" : "hqdefault"}.jpg';

  static final _hostDeThumb = RegExp(r'^([a-z0-9]+\.)?ytimg\.com$');

  /// A allowlist da §6.3.
  static bool hostDeThumbPermitido(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null || uri.scheme != 'https') return false;
    return _hostDeThumb.hasMatch(uri.host.toLowerCase());
  }
}
