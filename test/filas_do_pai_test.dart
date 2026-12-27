import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/dados/banco.dart';
import 'package:safeyoutube/dados/enums.dart';

/// Nada pode sumir sem deixar rastro — §13.4, §16.1.
///
/// Depois que colar um link deixou de exigir aprovação manual, cada desfecho
/// possível do pré-voo tem que cair em ALGUM lugar que o pai enxerga. Um
/// vídeo que não está em nenhuma das três listas e também não aparece para a
/// criança é um vídeo que o pai adicionou e nunca mais viu — e ele não tem
/// como saber que existe.
void main() {
  late Banco banco;
  final agora = DateTime.utc(2026, 9, 5, 12);

  Future<void> semear({
    required EstadoDoVideo estado,
    required Aptidao aptidao,
  }) async {
    await banco
        .into(banco.videos)
        .insert(
          VideosCompanion.insert(
            id: 'v1',
            youtubeId: 'v1xxxxxxxxx',
            titulo: 'Vídeo',
            thumbUrl: 'https://i2.ytimg.com/vi/v1/hqdefault.jpg',
            aptidao: Value(aptidao),
          ),
        );
    await banco
        .into(banco.videosDaFamilia)
        .insert(
          VideosDaFamiliaCompanion.insert(
            id: 'fv-v1',
            familiaId: 'f1',
            videoId: 'v1',
            estado: estado,
            criadoEm: agora,
          ),
        );
  }

  /// Onde o vídeo aparece, do ponto de vista de quem usa o app.
  Future<Set<String>> onde() async {
    return {
      if ((await banco.aprovados('f1')).isNotEmpty) 'aprovados',
      if ((await banco.pendentes('f1')).isNotEmpty) 'pendentes',
      if ((await banco.naoFoiPossivel('f1')).isNotEmpty) 'naoFoiPossivel',
      if ((await banco.videosVisiveis('p1')).isNotEmpty) 'criança',
    };
  }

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
            nome: 'Ana',
          ),
        );
  });

  tearDown(() => banco.close());

  group('os três desfechos do pré-voo automático', () {
    test('OK → some da fila e aparece para a criança', () async {
      // O pré-voo bem-sucedido é o único que promove para APROVADO.
      await semear(estado: EstadoDoVideo.aprovado, aptidao: Aptidao.ok);
      expect(await onde(), {'aprovados', 'criança'});
    });

    test('SEM_EMBED → cai em "Não foi possível", com o motivo', () async {
      await semear(estado: EstadoDoVideo.pendente, aptidao: Aptidao.semEmbed);
      expect(await onde(), {'naoFoiPossivel'});
    });

    test('NAO_VERIFICADO → fica em Pendentes, para tentar de novo', () async {
      // Timeout, 429 ou 5xx não são reprovação (§16.1): o vídeo espera outra
      // tentativa em vez de ser condenado.
      await semear(
        estado: EstadoDoVideo.pendente,
        aptidao: Aptidao.naoVerificado,
      );
      expect(await onde(), {'pendentes'});
    });
  });

  test(
    'A ARMADILHA: aprovado + NAO_VERIFICADO desapareceria de tudo',
    () async {
      // Este é o buraco que existiria se a importação ligasse `autoAprovar`:
      // o vídeo entraria já APROVADO, e um pré-voo inconclusivo o deixaria
      // fora de `pendentes` (que exige estado pendente), fora de
      // `naoFoiPossivel` (que só olha SEM_EMBED/INDISPONIVEL) e invisível para
      // a criança (§8 exige aptidao OK).
      //
      // É por isso que nem o canal de confiança (`autoAprovar`) entra
      // APROVADO: entra PENDENTE com `liberadoSozinho` e deixa o `Aprovador`
      // promover. A promoção só acontece com o pré-voo OK, então esta
      // combinação nunca é produzida. O teste guarda a razão.
      await semear(
        estado: EstadoDoVideo.aprovado,
        aptidao: Aptidao.naoVerificado,
      );

      expect(
        await onde(),
        isEmpty,
        reason:
            'se algum dia esta combinação passar a aparecer em algum '
            'lugar, ótimo — mas enquanto ela some, ninguém pode criá-la',
      );
    },
  );

  test('bloquear tira da criança na hora', () async {
    await semear(estado: EstadoDoVideo.bloqueado, aptidao: Aptidao.ok);
    final lugares = await onde();
    expect(lugares.contains('criança'), isFalse);
    expect(lugares.contains('aprovados'), isFalse);
  });
}
