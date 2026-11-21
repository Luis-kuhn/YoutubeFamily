import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/dados/enums.dart';
import 'package:safeyoutube/player/preflight.dart';
import 'package:safeyoutube/player/vigia_de_carregamento.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

/// Vídeo que nem toca nem erra não pode deixar a criança no carregando para
/// sempre.
///
/// Usa `testWidgets` só pelo relógio falso: `tester.pump(duração)` anda os
/// `Timer` sem esperar de verdade. O `SizedBox` montado é só o que o
/// relógio precisa para andar; o player não aparece.
void main() {
  const frio = Duration(seconds: 45);
  const quente = Duration(seconds: 15);

  YoutubePlayerValue estado(PlayerState s) =>
      YoutubePlayerValue(playerState: s);

  late List<ResultadoPreVoo> falhas;
  late VigiaDeCarregamento vigia;

  setUp(() {
    falhas = [];
    vigia = VigiaDeCarregamento(aoEsgotar: falhas.add);
  });
  tearDown(() => vigia.parar());

  testWidgets('vídeo que fica parado em "carregando" esgota e avisa', (
    tester,
  ) async {
    await tester.pumpWidget(const SizedBox());
    vigia.vigiar();
    // O caso real: o player chega a dar sinal de vida, mas nunca toca.
    vigia.aoMudarEstado(estado(PlayerState.unStarted));
    vigia.aoMudarEstado(estado(PlayerState.buffering));

    await tester.pump(frio - const Duration(seconds: 1));
    expect(falhas, isEmpty, reason: 'antes do teto ainda é paciência');

    await tester.pump(const Duration(seconds: 1));
    expect(falhas, hasLength(1));
    expect(falhas.single.esgotouTempo, isTrue);
    expect(
      falhas.single.aptidao,
      Aptidao.naoVerificado,
      reason: 'esgotar o tempo é inconclusivo — pode ser só a rede da casa',
    );
  });

  testWidgets('vídeo que começa a tocar não é interrompido', (tester) async {
    await tester.pumpWidget(const SizedBox());
    vigia.vigiar();
    await tester.pump(const Duration(seconds: 20));
    vigia.aoMudarEstado(estado(PlayerState.playing));

    await tester.pump(const Duration(minutes: 5));
    expect(falhas, isEmpty);
  });

  testWidgets('erro do player encerra a espera — quem avisa é o erro', (
    tester,
  ) async {
    await tester.pumpWidget(const SizedBox());
    vigia.vigiar();
    vigia.aoMudarEstado(YoutubePlayerValue(error: YoutubeError.notEmbeddable));

    await tester.pump(const Duration(minutes: 5));
    expect(falhas, isEmpty, reason: 'senão a criança veria dois avisos');
  });

  testWidgets('depois do primeiro vídeo tocar, o teto fica curto', (
    tester,
  ) async {
    await tester.pumpWidget(const SizedBox());
    vigia.vigiar();
    vigia.aoMudarEstado(estado(PlayerState.playing));

    // Próximo da fila: a WebView já está quente.
    vigia.vigiar();
    await tester.pump(quente);
    expect(falhas, hasLength(1));
  });

  testWidgets('trocar de vídeo reinicia o relógio', (tester) async {
    await tester.pumpWidget(const SizedBox());
    vigia.vigiar();
    await tester.pump(const Duration(seconds: 40));
    vigia.vigiar();

    await tester.pump(const Duration(seconds: 10));
    expect(
      falhas,
      isEmpty,
      reason: 'o vídeo novo não herda o tempo já gasto pelo anterior',
    );
    await tester.pump(const Duration(seconds: 35));
    expect(falhas, hasLength(1));
  });

  testWidgets('parar cancela — tempo de tela acabou ou saiu da tela', (
    tester,
  ) async {
    await tester.pumpWidget(const SizedBox());
    vigia.vigiar();
    vigia.parar();

    await tester.pump(const Duration(minutes: 5));
    expect(falhas, isEmpty);
    expect(vigia.vigiando, isFalse);
  });
}
