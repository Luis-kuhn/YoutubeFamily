import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/dados/banco.dart';
import 'package:safeyoutube/dados/enums.dart';
import 'package:safeyoutube/tempo/politica_de_tempo.dart';

/// Tempo de tela no banco — §9.
///
/// As tabelas `RegrasDeTempo` e `EventosDeReproducao` estavam no schema
/// desde o começo e **nada no app escrevia nelas**: o único `insert` em
/// `eventos_de_reproducao` vivia num teste. Na prática, limite de tempo era
/// um recurso que não podia existir — e "continuar assistindo", que lê a
/// mesma tabela, nunca devolveu nada no aparelho.
void main() {
  late Banco banco;
  final agora = DateTime(2026, 9, 6, 15);
  final ontem = DateTime(2026, 9, 5, 15);

  Future<void> semear() async {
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
    await banco
        .into(banco.perfisDeCrianca)
        .insert(
          PerfisDeCriancaCompanion.insert(
            id: 'p2',
            familiaId: 'f1',
            nome: 'Bia',
          ),
        );
    await banco
        .into(banco.videos)
        .insert(
          VideosCompanion.insert(
            id: 'v1',
            youtubeId: 'aaaaaaaaaaa',
            titulo: 'Vídeo 1',
            thumbUrl: 'https://i2.ytimg.com/vi/v1/hqdefault.jpg',
            aptidao: const Value(Aptidao.ok),
          ),
        );
    await banco
        .into(banco.videosDaFamilia)
        .insert(
          VideosDaFamiliaCompanion.insert(
            id: 'fv-v1',
            familiaId: 'f1',
            videoId: 'v1',
            estado: EstadoDoVideo.aprovado,
            criadoEm: agora,
          ),
        );
  }

  setUp(() async {
    banco = Banco(NativeDatabase.memory());
    await semear();
  });

  tearDown(() => banco.close());

  group('regra do perfil', () {
    test('sem regra gravada, é null — ausência de restrição', () async {
      expect(await banco.regraDeTempo('p1'), isNull);
    });

    test('grava e lê de volta', () async {
      await banco.definirRegraDeTempo(
        perfilId: 'p1',
        minutosPorDia: 60,
        horaInicio: 9,
        horaFim: 20,
      );
      final regra = await banco.regraDeTempo('p1');
      expect(regra!.minutosPorDia, 60);
      expect(regra.horaInicio, 9);
      expect(regra.horaFim, 20);
    });

    test('gravar duas vezes ATUALIZA em vez de estourar o unique', () async {
      // `perfilId` é `unique` mas NÃO é a chave primária (que é `id`, um
      // UUID novo a cada chamada). Um `insert` cru na segunda gravação —
      // ou um `insertOnConflictUpdate`, que resolve pela PK — passaria pelo
      // conflito errado e explodiria aqui.
      await banco.definirRegraDeTempo(perfilId: 'p1', minutosPorDia: 60);
      await banco.definirRegraDeTempo(perfilId: 'p1', minutosPorDia: 30);

      final regra = await banco.regraDeTempo('p1');
      expect(regra!.minutosPorDia, 30);
      final todas = await banco.select(banco.regrasDeTempo).get();
      expect(todas, hasLength(1), reason: 'uma linha por perfil, não duas');
    });

    test('limpar o limite volta para sem restrição', () async {
      await banco.definirRegraDeTempo(perfilId: 'p1', minutosPorDia: 60);
      await banco.definirRegraDeTempo(perfilId: 'p1', minutosPorDia: null);
      expect((await banco.regraDeTempo('p1'))!.minutosPorDia, isNull);
    });
  });

  group('eventos de reprodução', () {
    test('acumular SOMA em vez de sobrescrever', () async {
      // Dois flushes que se cruzassem, se isto fosse ler-somar-escrever em
      // Dart, leriam o mesmo valor antigo e um apagaria o outro.
      final id = await banco.iniciarEvento(
        perfilId: 'p1',
        videoId: 'v1',
        agora: agora,
      );
      await banco.acumularNoEvento(eventoId: id, segundos: 10, posicaoSeg: 10);
      await banco.acumularNoEvento(eventoId: id, segundos: 10, posicaoSeg: 20);

      expect(await banco.segundosAssistidosHoje('p1', agora: agora), 20);
    });

    test('a posição SOBRESCREVE — voltar o vídeo não zera o tempo', () async {
      // São grandezas diferentes: quando a criança volta o vídeo, o tempo
      // gasto cresce e a posição diminui.
      final id = await banco.iniciarEvento(
        perfilId: 'p1',
        videoId: 'v1',
        agora: agora,
      );
      await banco.acumularNoEvento(eventoId: id, segundos: 30, posicaoSeg: 30);
      await banco.acumularNoEvento(eventoId: id, segundos: 10, posicaoSeg: 5);

      final evento = await (banco.select(
        banco.eventosDeReproducao,
      )..where((e) => e.id.equals(id))).getSingle();
      expect(evento.segundosAssistidos, 40);
      expect(evento.posicaoSeg, 5);
    });

    test('a soma do dia ignora o que foi assistido ontem', () async {
      final velho = await banco.iniciarEvento(
        perfilId: 'p1',
        videoId: 'v1',
        agora: ontem,
      );
      await banco.acumularNoEvento(
        eventoId: velho,
        segundos: 3600,
        posicaoSeg: 3600,
      );
      final novo = await banco.iniciarEvento(
        perfilId: 'p1',
        videoId: 'v1',
        agora: agora,
      );
      await banco.acumularNoEvento(
        eventoId: novo,
        segundos: 60,
        posicaoSeg: 60,
      );

      expect(await banco.segundosAssistidosHoje('p1', agora: agora), 60);
    });

    test('a soma é por perfil', () async {
      final id = await banco.iniciarEvento(
        perfilId: 'p2',
        videoId: 'v1',
        agora: agora,
      );
      await banco.acumularNoEvento(eventoId: id, segundos: 99, posicaoSeg: 99);
      expect(await banco.segundosAssistidosHoje('p1', agora: agora), 0);
    });

    test('"continuar assistindo" volta a funcionar', () async {
      // A regressão silenciosa que este trabalho conserta: a prateleira
      // existia e lia esta tabela, mas ninguém a preenchia.
      expect(await banco.continuarAssistindo('p1'), isEmpty);

      final id = await banco.iniciarEvento(
        perfilId: 'p1',
        videoId: 'v1',
        agora: agora,
      );
      await banco.acumularNoEvento(eventoId: id, segundos: 30, posicaoSeg: 30);

      final lista = await banco.continuarAssistindo('p1');
      expect(lista.map((v) => v.id), ['v1']);

      // Concluído sai da prateleira — já foi assistido até o fim.
      await banco.concluirEvento(eventoId: id, posicaoSeg: 120);
      expect(await banco.continuarAssistindo('p1'), isEmpty);
    });

    test(
      'assistir até o fim depois tira da prateleira a parada antiga',
      () async {
        // Ontem parou no meio; hoje viu o mesmo vídeo inteiro. Quem decide é o
        // evento mais recente — o de ontem não pode prender o vídeo aqui.
        final parado = await banco.iniciarEvento(
          perfilId: 'p1',
          videoId: 'v1',
          agora: ontem,
        );
        await banco.acumularNoEvento(
          eventoId: parado,
          segundos: 30,
          posicaoSeg: 30,
        );
        final inteiro = await banco.iniciarEvento(
          perfilId: 'p1',
          videoId: 'v1',
          agora: agora,
        );
        await banco.concluirEvento(eventoId: inteiro, posicaoSeg: 120);

        expect(await banco.continuarAssistindo('p1'), isEmpty);
      },
    );
  });

  group('tempo extra', () {
    test('só conta o dia corrente', () async {
      await banco.concederTempoExtra(perfilId: 'p1', minutos: 15, agora: ontem);
      await banco.concederTempoExtra(perfilId: 'p1', minutos: 15, agora: agora);
      expect(await banco.minutosExtrasHoje('p1', agora: agora), 15);
    });

    test('concessões do mesmo dia somam', () async {
      await banco.concederTempoExtra(perfilId: 'p1', minutos: 15, agora: agora);
      await banco.concederTempoExtra(
        perfilId: 'p1',
        minutos: 15,
        agora: DateTime(2026, 9, 6, 18),
      );
      expect(await banco.minutosExtrasHoje('p1', agora: agora), 30);
    });
  });

  group('situacaoDeTempo junta tudo', () {
    test('sem regra, liberado', () async {
      final s = await banco.situacaoDeTempo('p1', agora: agora);
      expect(s.liberado, isTrue);
    });

    test('limite estourado barra', () async {
      await banco.definirRegraDeTempo(perfilId: 'p1', minutosPorDia: 1);
      final id = await banco.iniciarEvento(
        perfilId: 'p1',
        videoId: 'v1',
        agora: agora,
      );
      await banco.acumularNoEvento(eventoId: id, segundos: 90, posicaoSeg: 90);

      final s = await banco.situacaoDeTempo('p1', agora: agora);
      expect(s.bloqueado, isTrue);
      expect(s.motivo, MotivoDoBloqueio.limiteDoDia);
    });

    test('o tempo nos jogos soma ao dos vídeos no mesmo limite', () async {
      await banco.definirRegraDeTempo(perfilId: 'p1', minutosPorDia: 2);
      final evento = await banco.iniciarEvento(
        perfilId: 'p1',
        videoId: 'v1',
        agora: agora,
      );
      await banco.acumularNoEvento(
        eventoId: evento,
        segundos: 60,
        posicaoSeg: 60,
      );
      final uso = await banco.iniciarUsoDeApp(
        perfilId: 'p1',
        pacote: 'com.exemplo.blocos',
        agora: agora,
      );
      await banco.acumularNoUsoDeApp(usoId: uso, segundos: 45);

      final antes = await banco.situacaoDeTempo('p1', agora: agora);
      expect(antes.restante, const Duration(seconds: 15));

      await banco.acumularNoUsoDeApp(usoId: uso, segundos: 15);
      final depois = await banco.situacaoDeTempo('p1', agora: agora);
      expect(depois.motivo, MotivoDoBloqueio.limiteDoDia);

      // O jogo de ontem e o da irmã não contam.
      final antigo = await banco.iniciarUsoDeApp(perfilId: 'p1', agora: ontem);
      await banco.acumularNoUsoDeApp(usoId: antigo, segundos: 600);
      final daBia = await banco.iniciarUsoDeApp(perfilId: 'p2', agora: agora);
      await banco.acumularNoUsoDeApp(usoId: daBia, segundos: 600);
      expect(await banco.segundosEmAppsHoje('p1', agora: agora), 60);
    });

    test('o extra devolve a criança ao vídeo', () async {
      await banco.definirRegraDeTempo(perfilId: 'p1', minutosPorDia: 1);
      final id = await banco.iniciarEvento(
        perfilId: 'p1',
        videoId: 'v1',
        agora: agora,
      );
      await banco.acumularNoEvento(eventoId: id, segundos: 90, posicaoSeg: 90);
      await banco.concederTempoExtra(perfilId: 'p1', minutos: 15, agora: agora);

      expect(
        (await banco.situacaoDeTempo('p1', agora: agora)).liberado,
        isTrue,
      );
    });

    test('fora da janela barra pelo horário', () async {
      await banco.definirRegraDeTempo(
        perfilId: 'p1',
        horaInicio: 9,
        horaFim: 12,
      );
      final s = await banco.situacaoDeTempo('p1', agora: agora);
      expect(s.motivo, MotivoDoBloqueio.foraDaJanela);
    });

    // A coluna `diasSemana` era gravada pelo importador de catálogo, saía no
    // exportador e aparecia no resumo mostrado ao pai — e `situacaoDeTempo`
    // simplesmente não a lia. Uma regra de "só nos dias de semana" importada
    // do aparelho da avó liberava o domingo inteiro.
    test('dia que a regra não cobre barra pelo DIA', () async {
      await banco.definirRegraDeTempo(perfilId: 'p1', minutosPorDia: 60);
      await (banco.update(banco.regrasDeTempo)
            ..where((r) => r.perfilId.equals('p1')))
          .write(const RegrasDeTempoCompanion(diasSemana: Value('1,2,3,4,5')));

      // 6/9/2026 é domingo.
      final domingo = await banco.situacaoDeTempo('p1', agora: agora);
      expect(domingo.bloqueado, isTrue);
      expect(domingo.motivo, MotivoDoBloqueio.foraDoDia);

      // 7/9/2026 é segunda: a mesma regra libera.
      final segunda = await banco.situacaoDeTempo(
        'p1',
        agora: DateTime(2026, 9, 7, 15),
      );
      expect(segunda.liberado, isTrue);
    });

    test('a semana inteira (o padrão da coluna) não barra ninguém', () async {
      await banco.definirRegraDeTempo(perfilId: 'p1', minutosPorDia: 60);
      expect(
        (await banco.situacaoDeTempo('p1', agora: agora)).liberado,
        isTrue,
      );
    });
  });
}
