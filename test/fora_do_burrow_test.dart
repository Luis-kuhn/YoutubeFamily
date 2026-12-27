import 'package:drift/drift.dart' show OrderingTerm;
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/controle/pausa_dos_pais.dart';
import 'package:safeyoutube/dados/banco.dart';
import 'package:safeyoutube/tempo/fora_do_burrow.dart';

/// O tempo fora do Burrow e a volta para ele — `ForaDoBurrow`.
///
/// O Android aqui é de mentira, e o relógio também: as batidas correm em
/// milissegundos de verdade, mas o tempo contado é o do relógio de mentira,
/// que só anda quando o teste manda. Trazer o Burrow por cima de um jogo de
/// verdade foi conferido no emulador.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Banco banco;
  late AparelhoDeMentira aparelho;
  late ForaDoBurrow fora;
  late DateTime agora;

  setUp(() async {
    agora = DateTime(2026, 12, 18, 15);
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
    aparelho = AparelhoDeMentira();
    fora = ForaDoBurrow(
      banco: banco,
      aparelho: aparelho,
      relogio: () => agora,
      intervalo: const Duration(milliseconds: 30),
      insistencia: const Duration(milliseconds: 15),
      respiro: const Duration(milliseconds: 5),
      vigilancia: const Duration(milliseconds: 5),
    )..comecar();
  });

  tearDown(() async {
    fora.fechar();
    PausaDosPais.ativa.value = false;
    await banco.close();
  });

  /// Uma batida, pelo menos, com o relógio [quanto] à frente. Passos de até
  /// 5 s: é o teto de uma batida (ver `_desdeAUltimaBatida`).
  Future<void> passar(Duration quanto) async {
    agora = agora.add(quanto);
    await Future<void>.delayed(const Duration(milliseconds: 60));
  }

  Future<void> sair() async {
    fora.didChangeAppLifecycleState(AppLifecycleState.hidden);
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }

  Future<void> voltar() async {
    fora.didChangeAppLifecycleState(AppLifecycleState.resumed);
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }

  Future<void> limiteDeUmMinuto() =>
      banco.definirRegraDeTempo(perfilId: 'p1', minutosPorDia: 1, agora: agora);

  test('o tempo no jogo conta no mesmo limite dos vídeos', () async {
    await limiteDeUmMinuto();
    fora.entrouNoPerfil('p1');
    fora.abrindoApp('p1', 'com.exemplo.blocos');
    await sair();
    for (var i = 0; i < 4; i++) {
      await passar(const Duration(seconds: 5));
    }
    await voltar();

    expect(await banco.segundosEmAppsHoje('p1', agora: agora), 20);
    final uso = await banco.select(banco.usosDeApps).getSingle();
    expect(uso.pacote, 'com.exemplo.blocos');
    final situacao = await banco.situacaoDeTempo('p1', agora: agora);
    expect(situacao.restante, const Duration(seconds: 40));
    expect(aparelho.trazidas, 0, reason: 'ainda havia tempo');
  });

  test('o tempo acaba lá fora: o Burrow volta para a frente', () async {
    await limiteDeUmMinuto();
    final uso = await banco.iniciarUsoDeApp(perfilId: 'p1', agora: agora);
    await banco.acumularNoUsoDeApp(usoId: uso, segundos: 50);
    fora.entrouNoPerfil('p1');
    await sair();

    await passar(const Duration(seconds: 5));
    expect(aparelho.trazidas, 0);
    await passar(const Duration(seconds: 5));
    await passar(const Duration(seconds: 1));
    expect(aparelho.trazidas, greaterThan(0));
  });

  test(
    'bloqueado, voltar ao jogo pelos recentes traz o Burrow de novo',
    () async {
      await limiteDeUmMinuto();
      final uso = await banco.iniciarUsoDeApp(perfilId: 'p1', agora: agora);
      await banco.acumularNoUsoDeApp(usoId: uso, segundos: 60);
      // A home já fechou (o seletor mostra o recado), mas foi ela a última.
      fora.entrouNoPerfil('p1');
      fora.saiuDoPerfil('p1');

      await sair();
      expect(aparelho.trazidas, 1);

      // O Android não trouxe (uma ligação, a tela apagou): insiste.
      await passar(Duration.zero);
      expect(aparelho.trazidas, greaterThan(1));

      await voltar();
      final depois = aparelho.trazidas;
      await passar(Duration.zero);
      expect(aparelho.trazidas, depois, reason: 'na frente, não insiste');
    },
  );

  test('a pausa do pai traz o Burrow, mesmo sem perfil aberto', () async {
    await sair();
    await passar(const Duration(seconds: 5));
    expect(aparelho.trazidas, 0);

    PausaDosPais.ativa.value = true;
    await passar(Duration.zero);
    expect(aparelho.trazidas, greaterThan(0));
    expect(
      await banco.select(banco.usosDeApps).get(),
      isEmpty,
      reason: 'sem perfil, o tempo não é de ninguém',
    );
  });

  test('com a tela apagada, o tempo não conta', () async {
    fora.entrouNoPerfil('p1');
    await sair();
    aparelho.tela = false;
    for (var i = 0; i < 3; i++) {
      await passar(const Duration(seconds: 5));
    }
    expect(await banco.select(banco.usosDeApps).get(), isEmpty);
  });

  test('o relógio que pula horas não vira tempo de jogo', () async {
    fora.entrouNoPerfil('p1');
    await sair();
    // A tela apagou com o jogo aberto, o processador dormiu, e a batida
    // chegou duas horas depois, com a tela acabando de acender.
    await passar(const Duration(hours: 2));
    await voltar();
    final segundos = await banco.segundosEmAppsHoje('p1', agora: agora);
    expect(segundos, lessThanOrEqualTo(10));
  });

  test('onde o Burrow não é a tela inicial, nada conta', () async {
    aparelho.telaInicial = false;
    await limiteDeUmMinuto();
    fora.entrouNoPerfil('p1');
    await sair();
    for (var i = 0; i < 3; i++) {
      await passar(const Duration(seconds: 5));
    }
    await voltar();
    expect(await banco.select(banco.usosDeApps).get(), isEmpty);
    expect(aparelho.trazidas, 0);
  });

  test('com a área dos pais aberta, nada conta e nada volta', () async {
    await limiteDeUmMinuto();
    final uso = await banco.iniciarUsoDeApp(perfilId: 'p1', agora: agora);
    await banco.acumularNoUsoDeApp(usoId: uso, segundos: 60);
    fora.entrouNoPerfil('p1');
    fora.adultoEntrou();

    // O pai abriu a Play Store pela porta dos pais.
    await sair();
    PausaDosPais.ativa.value = true;
    for (var i = 0; i < 3; i++) {
      await passar(const Duration(seconds: 5));
    }
    await voltar();
    fora.adultoSaiu();

    expect(aparelho.trazidas, 0);
    expect(await banco.segundosEmAppsHoje('p1', agora: agora), 60);
  });

  test('passou da meia-noite lá fora: o tempo novo é do dia novo', () async {
    agora = DateTime(2026, 12, 18, 23, 59, 50);
    fora.entrouNoPerfil('p1');
    await sair();
    await passar(const Duration(seconds: 5));
    await passar(const Duration(seconds: 5));
    await passar(const Duration(seconds: 5));
    await voltar();

    final usos = await (banco.select(
      banco.usosDeApps,
    )..orderBy([(u) => OrderingTerm.asc(u.iniciadoEm)])).get();
    expect(
      [for (final u in usos) (u.iniciadoEm.day, u.segundos)],
      [(18, 5), (19, 10)],
    );
    expect(await banco.segundosEmAppsHoje('p1', agora: agora), 10);
  });

  group('apps que o pai não liberou', () {
    const blocos = 'com.exemplo.blocos';
    const loja = AppNaFrente('com.android.vending');

    setUp(() async {
      await banco.definirAppLiberado(
        perfilId: 'p1',
        pacote: blocos,
        liberado: true,
        agora: agora,
      );
    });

    Future<void> jogando() async {
      fora.entrouNoPerfil('p1');
      fora.abrindoApp('p1', blocos);
      aparelho.frente = const AppNaFrente(blocos);
      await sair();
      await passar(Duration.zero);
    }

    test('no jogo liberado, nada volta', () async {
      await jogando();
      expect(aparelho.trazidas, 0);
    });

    test('a Play Store aberta por um anúncio traz o Burrow', () async {
      await jogando();
      aparelho.frente = loja;
      await passar(Duration.zero);
      expect(aparelho.trazidas, greaterThan(0));
    });

    test('o pedido de permissão do jogo não é barrado', () async {
      await jogando();
      aparelho.frente = const AppNaFrente(
        'com.google.android.permissioncontroller',
        barravel: false,
      );
      await passar(Duration.zero);
      expect(aparelho.trazidas, 0);
    });

    test('sem o Acesso ao uso, nenhum app é barrado', () async {
      aparelho.vigia = false;
      await jogando();
      aparelho.frente = loja;
      await passar(Duration.zero);
      expect(aparelho.trazidas, 0);
    });

    test('o app liberado para o irmão não vale para esta criança', () async {
      await banco
          .into(banco.perfisDeCrianca)
          .insert(
            PerfisDeCriancaCompanion.insert(
              id: 'p2',
              familiaId: 'f1',
              nome: 'Leo',
            ),
          );
      await banco.definirAppLiberado(
        perfilId: 'p2',
        pacote: 'com.exemplo.corrida',
        liberado: true,
        agora: agora,
      );
      await jogando();
      aparelho.frente = const AppNaFrente('com.exemplo.corrida');
      await passar(Duration.zero);
      expect(aparelho.trazidas, greaterThan(0));
    });

    test('sem perfil, vale o que algum perfil pode', () async {
      // O Burrow reabriu e ninguém escolheu perfil: a criança volta ao jogo
      // pelos recentes.
      aparelho.frente = const AppNaFrente(blocos);
      await sair();
      await passar(Duration.zero);
      expect(aparelho.trazidas, 0);

      aparelho.frente = loja;
      await passar(Duration.zero);
      expect(aparelho.trazidas, greaterThan(0));
    });

    test('na frente de novo, a vigia para', () async {
      await jogando();
      await voltar();
      aparelho.frente = loja;
      await passar(Duration.zero);
      expect(aparelho.trazidas, 0);
    });

    test('onde o Burrow não é a tela inicial, nada é barrado', () async {
      aparelho.telaInicial = false;
      await jogando();
      aparelho.frente = loja;
      await passar(Duration.zero);
      expect(aparelho.trazidas, 0);
    });

    test('a Play Store do pai fica aberta até a tela apagar', () async {
      await limiteDeUmMinuto();
      fora.entrouNoPerfil('p1');
      fora.adultoEntrou();
      aparelho.frente = loja;
      await sair();
      for (var i = 0; i < 3; i++) {
        await passar(const Duration(seconds: 5));
      }
      expect(aparelho.trazidas, 0, reason: 'é o pai');
      expect(await banco.select(banco.usosDeApps).get(), isEmpty);

      // O pai largou o tablet com a loja aberta, e a tela apagou.
      aparelho.vezesQueApagou++;
      await passar(Duration.zero);
      expect(aparelho.trazidas, greaterThan(0));
    });

    test('depois que a tela apaga, o tempo do jogo volta a contar', () async {
      fora.entrouNoPerfil('p1');
      fora.adultoEntrou();
      // O pai abriu o jogo pelo "Todos os apps", e a tela apagou com ele.
      aparelho.frente = const AppNaFrente(blocos);
      await sair();
      await passar(const Duration(seconds: 5));
      aparelho.vezesQueApagou++;
      await passar(Duration.zero);
      for (var i = 0; i < 4; i++) {
        await passar(const Duration(seconds: 5));
      }
      await voltar();
      fora.adultoSaiu();

      expect(aparelho.trazidas, 0, reason: 'o jogo é liberado');
      final segundos = await banco.segundosEmAppsHoje('p1', agora: agora);
      expect(segundos, inInclusiveRange(15, 20), reason: 'só depois de apagar');
    });
  });
}

class AparelhoDeMentira extends AparelhoDaVolta {
  bool telaInicial = true;
  bool tela = true;
  int trazidas = 0;

  /// O "Acesso ao uso" ligado, e o app que o Android diria estar na tela.
  bool vigia = true;
  AppNaFrente? frente;
  int vezesQueApagou = 0;

  @override
  Future<bool> podeVigiar() async => vigia;

  @override
  Future<AppNaFrente?> naFrente() async => vigia ? frente : null;

  @override
  Future<int> apagadas() async => vezesQueApagou;

  @override
  Future<bool> ehATelaInicial() async => telaInicial;

  @override
  Future<bool> telaEmUso() async => tela;

  @override
  Future<Volta> trazer() async {
    if (!telaInicial) return Volta.naoEhTelaInicial;
    trazidas++;
    // Como no Android de verdade: o Burrow aparece, mas quem avisa é o
    // ciclo de vida, que o teste controla.
    return Volta.trouxe;
  }
}
