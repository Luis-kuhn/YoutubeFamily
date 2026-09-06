import 'package:youtube_player_iframe/youtube_player_iframe.dart';

/// Parâmetros travados do embed — §7.1.
///
/// Um único lugar decide como o player é configurado. Nenhuma tela monta
/// `YoutubePlayerParams` por conta própria, senão a trava vaza pela borda.
///
/// Tradução dos parâmetros da IFrame API para o pacote:
///
///   showControls: false          → controls=0         mata a barra, o título
///                                                     e o "Assistir no YouTube"
///   showVideoAnnotations: false  → iv_load_policy=3   remove cards e anotações
///   enableKeyboard: false        → disablekb=1
///   showFullscreenButton: false  → fs=0               a tela cheia é nossa (§11.4)
///   strictRelatedVideos: true    → rel=0
///   privacyEnhancedMode: true    → youtube-nocookie.com
///
/// `modestbranding` não aparece porque foi descontinuado em 2023, e `rel=0`
/// não elimina relacionados desde 2018 — só restringe ao mesmo canal. Quem
/// garante que a grade nunca aparece é o corte do [EndGuard], não estes flags.
///
/// `origin` fica nulo de propósito: num app Flutter não existe domínio de
/// origem. O parâmetro é herança de pensamento web e o pacote resolve o
/// endereço-base internamente.
const YoutubePlayerParams kParametrosSeguros = YoutubePlayerParams(
  showControls: false,
  showVideoAnnotations: false,
  enableKeyboard: false,
  showFullscreenButton: false,
  strictRelatedVideos: true,
  privacyEnhancedMode: true,
  playsInline: true,
  enableCaption: false,

  /// Camada 2 da §7.2 na sua forma mais forte: em vez de cobrir a superfície
  /// clicável com um overlay, o iframe deixa de receber ponteiro. O overlay
  /// continua existindo por cima para rotear o toque aos nossos controles.
  pointerEvents: PointerEvents.none,

  /// Cadência com que o pacote emite `YoutubeVideoState`. É a fonte do corte,
  /// e substitui o timer manual de 250 ms da §7.4.
  videoStateUpdateInterval: 250,
);

/// Parâmetros do player oculto de pré-voo — §7.3, tempo 1.
///
/// Igual ao player da criança, mas mudo. O pacote fixa `autoplay: 1` nos
/// playerVars do iframe (`player_params.dart:151`) e não expõe como desligar.
/// No navegador o autoplay com som é bloqueado sozinho, mas na WebView do
/// Android não há essa garantia — e um player de verificação que começa a
/// tocar som enquanto o pai revisa a fila de pendentes é comportamento
/// indefensável. Mudo resolve sem depender da política do navegador.
const YoutubePlayerParams kParametrosPreVoo = YoutubePlayerParams(
  showControls: false,
  showVideoAnnotations: false,
  enableKeyboard: false,
  showFullscreenButton: false,
  strictRelatedVideos: true,
  privacyEnhancedMode: true,
  playsInline: true,
  enableCaption: false,
  pointerEvents: PointerEvents.none,
  videoStateUpdateInterval: 250,
  mute: true,
);
