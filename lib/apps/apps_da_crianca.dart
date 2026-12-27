import 'package:flutter/foundation.dart';

/// Onde o app aparece na home da criança.
enum TipoDeApp {
  /// Jogos e qualquer outro app que o pai liberar — vão para "Jogos".
  jogo,

  /// A câmera do aparelho — vai para "Fotos".
  camera,

  /// A galeria do aparelho — vai para "Fotos".
  galeria,
}

/// Um app do aparelho que o pai liberou para um perfil.
///
/// É o que a home precisa para mostrar e abrir o app, e nada mais: o pacote
/// identifica o app no Android, o nome e o ícone vêm do próprio app.
@immutable
class AppDaCrianca {
  const AppDaCrianca({
    required this.pacote,
    required this.nome,
    required this.tipo,
    this.icone,
  });

  final String pacote;
  final String nome;
  final TipoDeApp tipo;

  /// O ícone do app em PNG. `null` = sem ícone (a home desenha um no lugar).
  final Uint8List? icone;

  bool get ehDeFotos => tipo == TipoDeApp.camera || tipo == TipoDeApp.galeria;
}

/// De onde a home da criança tira os apps liberados, e quem os abre.
///
/// Fica atrás de uma interface para a home não depender do Android: os testes
/// e a prévia das telas entregam apps inventados, e na TV e no iOS não há app
/// nenhum para mostrar.
abstract class FonteDeApps {
  const FonteDeApps();

  /// Os apps liberados para o perfil, na ordem em que devem aparecer.
  Future<List<AppDaCrianca>> liberados(String perfilId);

  /// Abre o app por cima do Burrow. O botão de início traz a criança de
  /// volta quando o Burrow é a tela inicial do aparelho.
  Future<void> abrir(AppDaCrianca app);
}

/// Nenhum app: o que vale enquanto o pai não tem onde liberar apps.
///
/// Sem app, a home mostra só os vídeos, do jeito que sempre foi — as seções
/// "Jogos" e "Fotos" só aparecem quando têm o que mostrar.
class SemApps extends FonteDeApps {
  const SemApps();

  @override
  Future<List<AppDaCrianca>> liberados(String perfilId) async => const [];

  @override
  Future<void> abrir(AppDaCrianca app) async {}
}
