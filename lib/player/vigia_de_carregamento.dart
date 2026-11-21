import 'dart:async';

import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../dados/enums.dart';
import 'preflight.dart';

/// Teto de espera para o vídeo COMEÇAR a tocar, na tela da criança.
///
/// O sintoma: alguns vídeos ficavam "carregando" para sempre. O player só
/// sai do carregamento por dois caminhos — tocar ou dar erro — e há vídeo
/// que não faz nenhum dos dois. O caso documentado no [PreVoo] é a
/// restrição de idade: o YouTube não dispara 101/150, só fica parado
/// pedindo login. O pré-voo já tinha teto para isso no aparelho do pai; a
/// tela da criança não tinha nenhum, e o avanço automático da fila nunca
/// chegava, porque ele também só reage a erro ou a fim de vídeo.
///
/// Esgotado o teto, [aoEsgotar] recebe uma falha no mesmo formato das do
/// player, e quem chama segue pelo caminho que já existe para erro: aviso
/// na tela e pulo para o próximo da fila. Nada é gravado no catálogo — um
/// vídeo lento por causa da rede da casa não pode virar vídeo reprovado.
///
/// Separado do `SafePlayer` para ser testável sem WebView, como o
/// `EndGuard`.
class VigiaDeCarregamento {
  VigiaDeCarregamento({
    required this.aoEsgotar,
    this.limite = const Duration(seconds: 15),
    this.limiteFrio = const Duration(seconds: 45),
  });

  final void Function(ResultadoPreVoo falha) aoEsgotar;

  /// Teto depois que a WebView já tocou alguma coisa.
  final Duration limite;

  /// Teto do primeiro vídeo de cada player.
  ///
  /// Mesmo motivo do [PreVoo.limiteFrio]: a primeira chamada paga a subida
  /// da ponte JS da WebView, medida em 30 s no spike. Cada abertura da tela
  /// de reprodução cria um controller novo, então o primeiro vídeo SEMPRE
  /// paga isso — com o teto curto ele seria pulado por impaciência.
  final Duration limiteFrio;

  Timer? _relogio;
  bool _aquecido = false;

  /// Começa a contar. Chamar a cada `loadVideoById`; reinicia o relógio.
  void vigiar() {
    _relogio?.cancel();
    final teto = _aquecido ? limite : limiteFrio;
    _relogio = Timer(teto, () {
      _relogio = null;
      aoEsgotar(
        ResultadoPreVoo(
          aptidao: Aptidao.naoVerificado,
          motivo:
              'Não começou a tocar em ${teto.inSeconds}s. Costuma ser '
              'restrição de idade ou rede lenta.',
          esgotouTempo: true,
        ),
      );
    });
  }

  /// Repassa cada estado do player. Tocar ou errar encerra a espera.
  void aoMudarEstado(YoutubePlayerValue valor) {
    if (_relogio == null) return;
    if (valor.hasError) {
      parar();
    } else if (valor.playerState == PlayerState.playing) {
      _aquecido = true;
      parar();
    }
  }

  /// Desiste da espera — o tempo de tela acabou, ou o player saiu da tela.
  void parar() {
    _relogio?.cancel();
    _relogio = null;
  }

  bool get vigiando => _relogio != null;
}
