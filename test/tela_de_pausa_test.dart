import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/controle/pausa_dos_pais.dart';
import 'package:safeyoutube/ui/camada_da_trava.dart';

void main() {
  tearDown(() => PausaDosPais.ativa.value = false);

  testWidgets('a pausa dos pais cobre o app e pega os toques', (tester) async {
    var tocou = 0;
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => CamadaDaTrava(child: child!),
        home: Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () => tocou++,
              child: const Text('Vídeo'),
            ),
          ),
        ),
      ),
    );
    expect(find.text('Hora de uma pausa!'), findsNothing);
    await tester.tap(find.text('Vídeo'));
    expect(tocou, 1);

    PausaDosPais.ativa.value = true;
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Hora de uma pausa!'), findsWidgets);
    await tester.tap(find.text('Vídeo'), warnIfMissed: false);
    expect(tocou, 1, reason: 'com a pausa, o toque não chega ao app');

    PausaDosPais.ativa.value = false;
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Hora de uma pausa!'), findsNothing);
    await tester.tap(find.text('Vídeo'));
    expect(tocou, 2);
  });
}
