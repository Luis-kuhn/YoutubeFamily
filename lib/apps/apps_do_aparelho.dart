import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../auth/trava_no_app.dart';
import '../dados/banco.dart';
import 'apps_da_crianca.dart';

/// O que o pai abre pela porta dos pais, além de qualquer app.
enum PortaDoAparelho {
  /// A Play Store, para baixar apps novos.
  loja,

  /// Os ajustes do Android.
  ajustes,

  /// A chave do Burrow em "Acesso ao uso", nos ajustes do Android: é ela que
  /// deixa o Burrow ver qual app está na tela e barrar os não liberados
  /// (`ForaDoBurrow`).
  acessoAoUso,
}

/// Os apps instalados no aparelho: a lista para o pai escolher, os liberados
/// para a home da criança, e quem os abre (`AppsDoAparelho.kt`). Também a
/// porta dos pais para o resto do aparelho, e os apps instalados desde a
/// última visita à área dos pais.
///
/// Fora do Android e na TV não há app nenhum — a home fica só com os vídeos.
class AppsDoAparelho extends FonteDeApps {
  const AppsDoAparelho(this.banco);

  final Banco banco;

  static const _canal = MethodChannel('safeyoutube/apps');

  /// Se este aparelho tem apps para liberar. Num widget test sem canal, o
  /// `Future` nunca termina: quem pergunta não espera por isto ao carregar.
  static Future<bool> disponivel() async =>
      await _chamar<bool>('disponivel') ?? false;

  /// Todos os apps da gaveta do Android, em ordem alfabética, menos o
  /// próprio Burrow, a Play Store e os ajustes do Android.
  static Future<List<AppDaCrianca>> instalados() =>
      _listar(null, lado: _ladoNaLista);

  /// O ícone em pixels, do tamanho em que aparece. Na home o cartão é
  /// grande, e um ícone de 144 px saía borrado num tablet (medido no
  /// emulador: ~210 px na tela). Na lista do pai ele é pequeno, e a lista
  /// tem a gaveta inteira — ícone grande ali só atrasaria a tela.
  static const _ladoNaHome = 256;
  static const _ladoNaLista = 160;

  @override
  Future<List<AppDaCrianca>> liberados(String perfilId) async {
    // A trava prende a criança no Burrow, e com ela o Android não deixa
    // nenhum outro app abrir por cima. Mostrar o jogo seria prometer o que
    // o toque não cumpre.
    if (TravaNoApp.ligada) return const [];
    final pacotes = await banco.pacotesLiberados(perfilId);
    if (pacotes.isEmpty) return const [];
    // Só os que ainda estão instalados voltam: o desinstalado some sozinho.
    return _listar(pacotes, lado: _ladoNaHome);
  }

  @override
  Future<void> abrir(AppDaCrianca app) =>
      _chamar<bool>('abrir', {'pacote': app.pacote});

  /// Se o aparelho tem a Play Store. Sem ela, o atalho nem aparece.
  static Future<bool> temLoja() async =>
      await _chamar<bool>('temLoja') ?? false;

  /// Abre para o pai uma [porta] ou o app de [pacote], fora dos apps
  /// recentes: depois, a criança não acha o caminho de volta para ele.
  /// `false` = o Android não abriu (app desinstalado, sem Play Store).
  static Future<bool> abrirComoPai({
    PortaDoAparelho? porta,
    String? pacote,
  }) async {
    assert((porta == null) != (pacote == null), 'uma porta ou um pacote');
    return await _chamar<bool>('abrirComoPai', {
          'porta': ?porta?.name,
          'pacote': ?pacote,
        }) ??
        false;
  }

  /// Os apps instalados desde a última visita à área dos pais que o pai
  /// ainda não decidiu. Ficam aqui até [esquecerNovo].
  ///
  /// Na primeira chamada só marca o momento: o que já estava instalado não
  /// vira pergunta.
  static Future<List<AppDaCrianca>> novos() async =>
      _ler(await _chamar<List<Object?>>('novos', {'lado': _ladoNaLista}));

  /// O pai já decidiu sobre este app: sai dos [novos].
  static Future<void> esquecerNovo(String pacote) =>
      _chamar<void>('esquecerNovo', {'pacote': pacote});

  static Future<List<AppDaCrianca>> _listar(
    Set<String>? pacotes, {
    required int lado,
  }) async {
    final lista = await _chamar<List<Object?>>('listar', {
      'lado': lado,
      if (pacotes != null) 'pacotes': pacotes.toList(),
    });
    return _ler(lista);
  }

  static List<AppDaCrianca> _ler(List<Object?>? lista) {
    if (lista == null) return const [];
    return [
      for (final item in lista)
        if (item is Map) ?_app(item),
    ];
  }

  static AppDaCrianca? _app(Map<Object?, Object?> mapa) {
    final pacote = mapa['pacote'];
    final nome = mapa['nome'];
    if (pacote is! String || nome is! String) return null;
    final icone = mapa['icone'];
    return AppDaCrianca(
      pacote: pacote,
      nome: nome,
      tipo: switch (mapa['tipo']) {
        'camera' => TipoDeApp.camera,
        'galeria' => TipoDeApp.galeria,
        _ => TipoDeApp.jogo,
      },
      icone: icone is Uint8List ? icone : null,
    );
  }

  static bool get _noAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static Future<T?> _chamar<T>(String metodo, [Object? argumentos]) async {
    if (!_noAndroid) return null;
    try {
      return await _canal.invokeMethod<T>(metodo, argumentos);
    } on PlatformException {
      // O Android recusou: sem apps, a home continua sendo a dos vídeos.
      return null;
    } on MissingPluginException {
      return null;
    }
  }
}
