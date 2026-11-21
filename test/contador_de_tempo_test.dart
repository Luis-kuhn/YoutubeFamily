import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/dados/banco.dart';
import 'package:safeyoutube/dados/enums.dart';
import 'package:safeyoutube/tempo/contador_de_tempo.dart';

/// O contador de tempo de tela fora da tela de reprodução — §9 e §11.2.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Banco banco;
  final agora = DateTime(2026, 11, 20, 18);

  setUp(() async {
    banco = Banco(NativeDatabase.memory());
    await banco
        .into(banco.familias)
        .insert(
          FamiliasCompanion.insert(id: 'f1', nome: 'Casa', criadaEm: agora),
        );
    await banco
        .into(banco.perfisDeCrianca)
        .insert(
          PerfisDeCriancaCompanion.insert(
            id: 'p1',
            familiaId: 'f1',
            nome: 'Manu',
          ),
        );
    await banco
        .into(banco.videos)
        .insert(
          VideosCompanion.insert(
            id: 'v1',
            youtubeId: 'v1xxxxxxxxx',
            titulo: 'Vídeo',
            thumbUrl: 'https://i.ytimg.com/vi/v1xxxxxxxxx/hqdefault.jpg',
            aptidao: const Value(Aptidao.ok),
          ),
        );
    await banco
        .into(banco.videosDaFamilia)
        .insert(
          VideosDaFamiliaCompanion.insert(
            id: 'fv1',
            familiaId: 'f1',
            videoId: 'v1',
            estado: EstadoDoVideo.aprovado,
            criadoEm: agora,
          ),
        );
  });
  tearDown(() => banco.close());

  test(
    'o vídeo em que a sessão pausou não fica em "Continuar assistindo"',
    () async {
      final contador = ContadorDeTempo(
        banco: banco,
        perfilId: 'p1',
        aoBloquear: (_) {},
      );
      addTearDown(contador.encerrar);

      await contador.aoTrocarDeVideo('v1');
      contador.aoProgredir(const Duration(seconds: 130));
      expect((await banco.continuarAssistindo('p1')).map((v) => v.id), [
        'v1',
      ], reason: 'enquanto toca, o vídeo é "continuar assistindo" — certo');

      // A fila chegou ao fim da sessão: nenhum vídeo seguinte vai fechar
      // este evento como concluído.
      await contador.concluirVideoAtual();

      expect(await banco.continuarAssistindo('p1'), isEmpty);
      final evento = await banco.select(banco.eventosDeReproducao).getSingle();
      expect(evento.concluido, isTrue);
      expect(evento.posicaoSeg, 130);
    },
  );
}
