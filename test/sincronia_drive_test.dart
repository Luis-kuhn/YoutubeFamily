import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/dados/banco.dart';
import 'package:safeyoutube/dados/enums.dart';
import 'package:safeyoutube/dados/familia_local.dart';
import 'package:safeyoutube/ingestao/aprovador.dart';
import 'package:safeyoutube/sincronia/conta_google.dart';
import 'package:safeyoutube/sincronia/controle.dart';
import 'package:safeyoutube/sincronia/estado_do_drive.dart';
import 'package:safeyoutube/sincronia/provedor.dart';
import 'package:safeyoutube/sincronia/rodada.dart';
import 'package:safeyoutube/troca/exportador.dart';
import 'package:safeyoutube/troca/formato.dart';

import 'drive_falso.dart';

/// A sincronização pelo Google Drive, com dois aparelhos de mentira (o
/// celular do pai e o tablet da criança) e um Drive em memória.
///
/// A promessa guardada aqui é a do produto: o que o pai aprova num aparelho
/// aparece no outro, o que ele bloqueia fica bloqueado nos dois, e os dois
/// param de mandar coisa para o Drive quando já concordam.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  const familia = FamiliaLocal.id;
  const conta = 'pai@gmail.com';
  final ontem = DateTime.utc(2026, 12, 16, 12);
  final hoje = DateTime.utc(2026, 12, 17, 9);
  final agora = DateTime.utc(2026, 12, 17, 12);

  late DriveFalso drive;
  late Banco celular;
  late Banco tablet;
  late GuardaNaMemoria estadoDoCelular;
  late GuardaNaMemoria estadoDoTablet;

  Future<Banco> aparelho() async {
    final banco = Banco(NativeDatabase.memory());
    await FamiliaLocal.garantir(banco);
    return banco;
  }

  Future<void> porVideo(
    Banco banco,
    String youtubeId, {
    EstadoDoVideo estado = EstadoDoVideo.aprovado,
    Aptidao aptidao = Aptidao.ok,
    DateTime? atualizadoEm,
  }) async {
    final quando = atualizadoEm ?? ontem;
    await banco
        .into(banco.videos)
        .insert(
          VideosCompanion.insert(
            // O id interno é outro em cada aparelho, de propósito: só o
            // youtubeId pode casar os dois lados.
            id: 'v-${banco.hashCode}-$youtubeId',
            youtubeId: youtubeId,
            titulo: 'Vídeo $youtubeId',
            thumbUrl: 'https://i.ytimg.com/vi/$youtubeId/hqdefault.jpg',
            aptidao: Value(aptidao),
            atualizadoEm: Value(quando),
          ),
        );
    await banco
        .into(banco.videosDaFamilia)
        .insert(
          VideosDaFamiliaCompanion.insert(
            id: 'p-${banco.hashCode}-$youtubeId',
            familiaId: familia,
            videoId: 'v-${banco.hashCode}-$youtubeId',
            estado: estado,
            criadoEm: quando,
            atualizadoEm: Value(quando),
          ),
        );
  }

  /// youtubeId → estado, só do que não foi apagado.
  Future<Map<String, EstadoDoVideo>> estados(Banco banco) async {
    final linhas = await banco.select(banco.videosDaFamilia).join([
      innerJoin(
        banco.videos,
        banco.videos.id.equalsExp(banco.videosDaFamilia.videoId),
      ),
    ]).get();
    return {
      for (final l in linhas)
        if (l.readTable(banco.videosDaFamilia).deletadoEm == null)
          l.readTable(banco.videos).youtubeId: l
              .readTable(banco.videosDaFamilia)
              .estado,
    };
  }

  Future<String> idDaPermissao(Banco banco, String youtubeId) async {
    final video = await (banco.select(
      banco.videos,
    )..where((v) => v.youtubeId.equals(youtubeId))).getSingle();
    final permissao = await (banco.select(
      banco.videosDaFamilia,
    )..where((p) => p.videoId.equals(video.id))).getSingle();
    return permissao.id;
  }

  Future<ResultadoDaRodada> rodar(
    Banco banco,
    GuardaNaMemoria guarda, {
    DateTime? quando,
  }) async {
    final r = await RodadaDoDrive(
      banco: banco,
      familiaId: familia,
      provedor: drive,
    ).rodar(guarda.estado, agora: quando ?? agora);
    if (r.situacao == Situacao.emDia) guarda.estado = r.estado;
    return r;
  }

  Future<Uint8List> textoDe(Banco banco) async => Uint8List.fromList(
    utf8.encode(await Exportador(banco).texto(familiaId: familia, agora: hoje)),
  );

  String noDrive() =>
      utf8.decode(drive.comNome(nomeDoArquivoNoDrive).single.dados);

  setUp(() async {
    drive = DriveFalso();
    celular = await aparelho();
    tablet = await aparelho();
    estadoDoCelular = GuardaNaMemoria(EstadoDoDrive.conectado(conta));
    estadoDoTablet = GuardaNaMemoria(EstadoDoDrive.conectado(conta));
  });

  tearDown(() async {
    await celular.close();
    await tablet.close();
  });

  group('rodada', () {
    test('o que o pai aprova no celular chega ao tablet', () async {
      await porVideo(celular, 'aaaaaaaaaaa');

      final doCelular = await rodar(celular, estadoDoCelular);
      expect(doCelular.situacao, Situacao.emDia);
      expect(doCelular.enviou, isTrue);
      expect(drive.comNome(nomeDoArquivoNoDrive), hasLength(1));

      final doTablet = await rodar(tablet, estadoDoTablet);
      expect(doTablet.situacao, Situacao.emDia);
      expect(doTablet.recebidos, greaterThan(0));
      expect(doTablet.enviou, isFalse);
      expect(await estados(tablet), {'aaaaaaaaaaa': EstadoDoVideo.aprovado});
    });

    test('o bloqueio feito no tablet volta para o celular', () async {
      await porVideo(celular, 'aaaaaaaaaaa');
      await rodar(celular, estadoDoCelular);
      await rodar(tablet, estadoDoTablet);

      // O caminho de verdade do botão "Bloquear": antes ele não carimbava
      // `atualizadoEm`, e o bloqueio perdia a mescla para o "aprovado".
      await Aprovador(banco: tablet)
          .bloquear(await idDaPermissao(tablet, 'aaaaaaaaaaa'), agora: hoje);

      final doTablet = await rodar(tablet, estadoDoTablet);
      expect(doTablet.enviou, isTrue);
      await rodar(celular, estadoDoCelular);

      expect(await estados(celular), {'aaaaaaaaaaa': EstadoDoVideo.bloqueado});
    });

    test('rodada sem mudança nenhuma não baixa nem grava', () async {
      await porVideo(celular, 'aaaaaaaaaaa');
      await rodar(celular, estadoDoCelular);
      await rodar(tablet, estadoDoTablet);

      final baixados = drive.baixados;
      final gravados = drive.gravados;
      final chamadas = drive.chamadas;
      final r = await rodar(celular, estadoDoCelular);

      expect(r.situacao, Situacao.emDia);
      expect(drive.baixados, baixados);
      expect(drive.gravados, gravados);
      // O e-mail e a busca do arquivo: nada mais.
      expect(drive.chamadas - chamadas, 2);
    });

    test('dois aparelhos convergem e param de reenviar', () async {
      await porVideo(celular, 'aaaaaaaaaaa');
      await porVideo(tablet, 'bbbbbbbbbbb');
      // O mesmo vídeo, com o mesmo carimbo, medido diferente em cada
      // aparelho. O importador guarda o `ok` daqui de propósito, e os dois
      // lados ficam diferentes para sempre: comparar o texto do arquivo
      // faria cada um reenviar o seu a cada rodada.
      await porVideo(celular, 'ddddddddddd', aptidao: Aptidao.ok);
      await porVideo(tablet, 'ddddddddddd', aptidao: Aptidao.naoVerificado);

      for (var i = 0; i < 3; i++) {
        await rodar(celular, estadoDoCelular);
        await rodar(tablet, estadoDoTablet);
      }
      final gravados = drive.gravados;
      for (var i = 0; i < 3; i++) {
        await rodar(celular, estadoDoCelular);
        await rodar(tablet, estadoDoTablet);
      }

      expect(drive.gravados, gravados, reason: 'ninguém reenvia à toa');
      expect(gravados, lessThanOrEqualTo(2));
      final esperado = {
        'aaaaaaaaaaa': EstadoDoVideo.aprovado,
        'bbbbbbbbbbb': EstadoDoVideo.aprovado,
        'ddddddddddd': EstadoDoVideo.aprovado,
      };
      expect(await estados(celular), esperado);
      expect(await estados(tablet), esperado);
    });

    test(
      'outro aparelho grava no meio: a rodada recomeça e nada se perde',
      () async {
        await porVideo(celular, 'aaaaaaaaaaa');
        await rodar(celular, estadoDoCelular);
        await rodar(tablet, estadoDoTablet);

        await porVideo(tablet, 'bbbbbbbbbbb', atualizadoEm: hoje);
        await porVideo(celular, 'ccccccccccc', atualizadoEm: hoje);

        // Entre o tablet baixar e gravar, o celular grava o dele.
        final arquivo = drive.comNome(nomeDoArquivoNoDrive).single;
        drive.antesDaVersao = () async {
          arquivo
            ..dados = await textoDe(celular)
            ..versao += 2;
        };

        final r = await rodar(tablet, estadoDoTablet);
        expect(r.situacao, Situacao.emDia);
        expect(r.enviou, isTrue);
        expect(await estados(tablet), contains('ccccccccccc'));

        await rodar(celular, estadoDoCelular);
        final todos = {'aaaaaaaaaaa', 'bbbbbbbbbbb', 'ccccccccccc'};
        expect((await estados(celular)).keys.toSet(), todos);
        expect((await estados(tablet)).keys.toSet(), todos);
      },
    );

    test('dois aparelhos criando o arquivo ao mesmo tempo: vale o mais '
        'antigo, e o repetido some', () async {
      await porVideo(celular, 'aaaaaaaaaaa');
      await porVideo(tablet, 'bbbbbbbbbbb');

      // O tablet cria o dele, mas o celular tinha criado um segundo antes.
      final doCelular = await textoDe(celular);
      drive.depoisDeCriar = () async {
        drive.por(
          nomeDoArquivoNoDrive,
          doCelular,
          criadoEm: DateTime.utc(2026, 11, 30),
        );
      };

      final r = await rodar(tablet, estadoDoTablet);
      expect(r.situacao, Situacao.emDia);
      final arquivos = drive.comNome(nomeDoArquivoNoDrive);
      expect(arquivos, hasLength(1));
      expect(arquivos.single.criadoEm, DateTime.utc(2026, 11, 30));
      expect(
        noDrive(),
        allOf(contains('aaaaaaaaaaa'), contains('bbbbbbbbbbb')),
      );
      expect((await estados(tablet)).keys.toSet(), {
        'aaaaaaaaaaa',
        'bbbbbbbbbbb',
      });
    });

    test(
      'arquivo repetido no Drive: a rodada usa sempre o mais antigo',
      () async {
        await porVideo(celular, 'aaaaaaaaaaa');
        drive.por(
          nomeDoArquivoNoDrive,
          await textoDe(celular),
          criadoEm: DateTime.utc(2026, 11, 1),
        );
        drive.por(
          nomeDoArquivoNoDrive,
          Uint8List.fromList(utf8.encode('lixo')),
          criadoEm: DateTime.utc(2026, 11, 2),
        );

        final r = await rodar(tablet, estadoDoTablet);
        expect(r.situacao, Situacao.emDia);
        expect(await estados(tablet), {'aaaaaaaaaaa': EstadoDoVideo.aprovado});
      },
    );

    test('conta diferente da escolhida: não lê nem grava nada', () async {
      await porVideo(celular, 'aaaaaaaaaaa');
      drive.conta = 'outra@gmail.com';

      final r = await rodar(celular, estadoDoCelular);
      expect(r.situacao, Situacao.contaDiferente);
      expect(drive.gravados, 0);
      expect(drive.baixados, 0);
    });

    test('catálogo de uma versão mais nova do app: pede para atualizar e '
        'não mescla', () async {
      await porVideo(celular, 'aaaaaaaaaaa');
      final linhas = utf8.decode(await textoDe(celular)).split('\n');
      final cabecalho = jsonDecode(linhas.first) as Map<String, Object?>;
      cabecalho['esquema'] = tablet.schemaVersion + 1;
      drive.por(
        nomeDoArquivoNoDrive,
        Uint8List.fromList(
          utf8.encode([jsonEncode(cabecalho), ...linhas.skip(1)].join('\n')),
        ),
      );
      await porVideo(tablet, 'bbbbbbbbbbb');

      final r = await rodar(tablet, estadoDoTablet);
      expect(r.situacao, Situacao.atualizarApp);
      expect(await estados(tablet), {'bbbbbbbbbbb': EstadoDoVideo.aprovado});
      expect(drive.gravados, 0);
    });

    test('arquivo estragado no Drive é trocado pelo catálogo daqui', () async {
      final bom = utf8.decode(await textoDe(celular));
      await porVideo(tablet, 'bbbbbbbbbbb');
      // Corta a soma: um envio interrompido no meio.
      drive.por(
        nomeDoArquivoNoDrive,
        Uint8List.fromList(utf8.encode('$bom\n{"t":"video"}')),
      );

      final r = await rodar(tablet, estadoDoTablet);
      expect(r.situacao, Situacao.emDia);
      expect(r.enviou, isTrue);
      expect(noDrive(), contains('bbbbbbbbbbb'));
    });

    test('linha que este aparelho recusa não some do Drive', () async {
      // O relógio do celular está três dias adiantado: o tablet recusa a
      // linha, mas não pode apagá-la do Drive por isso.
      await porVideo(
        celular,
        'eeeeeeeeeee',
        atualizadoEm: agora.add(const Duration(days: 3)),
      );
      drive.por(nomeDoArquivoNoDrive, await textoDe(celular));
      await porVideo(tablet, 'bbbbbbbbbbb');

      final r = await rodar(tablet, estadoDoTablet);
      expect(r.enviou, isTrue);
      expect(await estados(tablet), isNot(contains('eeeeeeeeeee')));
      expect(
        noDrive(),
        allOf(contains('eeeeeeeeeee'), contains('bbbbbbbbbbb')),
      );
    });

    test(
      'sem internet e Drive cheio viram situações, e o estado fica',
      () async {
        await porVideo(celular, 'aaaaaaaaaaa');
        final antes = estadoDoCelular.estado;

        drive.semInternet = true;
        expect(
          (await rodar(celular, estadoDoCelular)).situacao,
          Situacao.semInternet,
        );

        drive
          ..semInternet = false
          ..falhas.addAll([const ErroDoDrive(TipoDeErro.reconectar)]);
        expect(
          (await rodar(celular, estadoDoCelular)).situacao,
          Situacao.reconectar,
        );

        drive.falhas.add(const ErroDoDrive(TipoDeErro.driveCheio));
        expect(
          (await rodar(celular, estadoDoCelular)).situacao,
          Situacao.driveCheio,
        );

        expect(estadoDoCelular.estado, antes);
        expect(drive.gravados, 0);
      },
    );

    test('espiar resume o que há no Drive sem gravar nada aqui', () async {
      await porVideo(celular, 'aaaaaaaaaaa');
      await porVideo(celular, 'bbbbbbbbbbb', estado: EstadoDoVideo.bloqueado);
      await rodar(celular, estadoDoCelular);

      final espiada = await RodadaDoDrive(
        banco: tablet,
        familiaId: familia,
        provedor: drive,
      ).espiar();

      expect(espiada, isNotNull);
      expect(espiada!.resumo!.videos, 2);
      expect(espiada.resumo!.bloqueados, 1);
      expect(await estados(tablet), isEmpty);
    });

    test('a mesma linha tem a mesma chave em qualquer aparelho', () {
      expect(
        chaveDaLinha({'t': 'video', 'youtubeId': 'aaaaaaaaaaa'}),
        'video:aaaaaaaaaaa',
      );
      expect(
        chaveDaLinha({
          't': 'itemDaColecao',
          'colecaoId': 'c1',
          'youtubeId': 'aaaaaaaaaaa',
        }),
        'itemDaColecao:c1:aaaaaaaaaaa',
      );
      // Uma regra por perfil, seja qual for o id dela.
      expect(
        chaveDaLinha({'t': 'regraDeTempo', 'id': 'r9', 'perfilId': 'p1'}),
        'regraDeTempo:p1',
      );
      expect(chaveDaLinha({'t': 'inventado', 'id': 'x'}), isNull);
      expect(chaveDaLinha({'t': 'video'}), isNull);
    });
  });

  group('fundo e repetidos', () {
    late FotosNaMemoria fotosDoCelular;
    late FotosNaMemoria fotosDoTablet;
    late Set<String> fotosNoDriveDoCelular;
    late Set<String> fotosNoDriveDoTablet;

    setUp(() {
      fotosDoCelular = FotosNaMemoria();
      fotosDoTablet = FotosNaMemoria();
      fotosNoDriveDoCelular = {};
      fotosNoDriveDoTablet = {};
    });

    Future<ResultadoDaRodada> rodarComFotos(
      Banco banco, {
      DateTime? quando,
    }) async {
      final doCelular = identical(banco, celular);
      final guarda = doCelular ? estadoDoCelular : estadoDoTablet;
      final r = await RodadaDoDrive(
        banco: banco,
        familiaId: familia,
        provedor: drive,
        fundos: doCelular ? fotosDoCelular : fotosDoTablet,
        fotosNoDrive: doCelular ? fotosNoDriveDoCelular : fotosNoDriveDoTablet,
      ).rodar(guarda.estado, agora: quando ?? agora);
      if (r.situacao == Situacao.emDia) guarda.estado = r.estado;
      return r;
    }

    Future<String> heloisa(Banco banco, String id) async {
      await banco
          .into(banco.perfisDeCrianca)
          .insert(
            PerfisDeCriancaCompanion.insert(
              id: id,
              familiaId: familia,
              nome: 'Heloísa',
              atualizadoEm: Value(ontem),
            ),
          );
      return id;
    }

    test('o tema escolhido no celular vira o fundo do tablet', () async {
      final id = await heloisa(celular, 'p1');
      await rodarComFotos(celular);
      await rodarComFotos(tablet);

      await celular.escolherTemaDoPerfil(id, 'espaco', agora: hoje);
      await rodarComFotos(celular);
      await rodarComFotos(tablet);

      final noTablet = await tablet.fundoDoPerfil(id);
      expect(noTablet?.tema, 'espaco');
      expect(noTablet?.usaFoto, isFalse);
    });

    test('vale o fundo escolhido por último, em qualquer aparelho', () async {
      final id = await heloisa(celular, 'p1');
      await celular.escolherTemaDoPerfil(id, 'espaco', agora: ontem);
      await rodarComFotos(celular);
      await rodarComFotos(tablet);

      await tablet.escolherTemaDoPerfil(id, 'fundo-do-mar', agora: hoje);
      await rodarComFotos(tablet);
      await rodarComFotos(celular);

      expect((await celular.fundoDoPerfil(id))?.tema, 'fundo-do-mar');
      expect((await tablet.fundoDoPerfil(id))?.tema, 'fundo-do-mar');
    });

    test(
      'a foto da galeria sobe pelo Drive e vira o fundo do tablet',
      () async {
        final id = await heloisa(celular, 'p1');
        final foto = Uint8List.fromList(List.generate(64, (i) => i));
        fotosDoCelular.arquivos['abc123.jpg'] = foto;
        await celular.guardarFotoDoPerfil(id, 'abc123.jpg', agora: hoje);

        await rodarComFotos(celular);
        expect(
          drive.comNome(nomeDaFotoNoDrive('abc123.jpg')),
          hasLength(1),
          reason: 'a foto sobe junto com o catálogo',
        );

        await rodarComFotos(tablet);
        expect(fotosDoTablet.arquivos['abc123.jpg'], foto);
        final noTablet = await tablet.fundoDoPerfil(id);
        expect(noTablet?.foto, 'abc123.jpg');
        expect(noTablet?.usaFoto, isTrue);

        // A foto não sobe nem desce de novo a cada rodada.
        final chamadas = drive.chamadas;
        await rodarComFotos(celular);
        await rodarComFotos(tablet);
        expect(drive.chamadas - chamadas, 4, reason: 'e-mail e busca, só');
      },
    );

    test('nome de foto estranho não vira caminho de arquivo', () async {
      final id = await heloisa(celular, 'p1');
      await celular.guardarFotoDoPerfil(id, '../../segredo.jpg', agora: hoje);

      await rodarComFotos(celular);

      expect(fotosDoCelular.lidos, isEmpty);
    });

    test(
      'duas Heloísas, uma em cada aparelho, viram uma só nos dois',
      () async {
        // Ids escolhidos: a do tablet tem o menor, e é a que fica.
        await heloisa(celular, 'p-celular');
        await heloisa(tablet, 'p-aaaa-tablet');
        await porVideo(celular, 'aaaaaaaaaaa');
        final musicas = await celular.criarColecao(
          familiaId: familia,
          nome: 'Músicas',
        );
        await celular.porNaColecao(
          colecaoId: musicas,
          videoId: 'v-${celular.hashCode}-aaaaaaaaaaa',
          agora: ontem,
        );
        await celular
            .into(celular.acessosDoPerfil)
            .insert(
              AcessosDoPerfilCompanion.insert(
                perfilId: 'p-celular',
                colecaoId: musicas,
                atualizadoEm: Value(ontem),
              ),
            );
        // O app foi liberado no tablet, para a Heloísa que morre.
        await heloisa(tablet, 'p-zzzz-tablet');
        await tablet.definirAppLiberado(
          perfilId: 'p-zzzz-tablet',
          pacote: 'com.mojang.minecraftpe',
          liberado: true,
        );

        for (var i = 0; i < 2; i++) {
          await rodarComFotos(celular);
          await rodarComFotos(tablet);
        }

        Future<List<String>> ativos(Banco b) async => [
          for (final p in await b.perfisDaFamilia(familia)) p.id,
        ];
        expect(await ativos(celular), ['p-aaaa-tablet']);
        expect(await ativos(tablet), ['p-aaaa-tablet']);
        // Os vídeos que a Heloísa do celular via, a que ficou vê.
        expect(
          await tablet.idsVisiveis('p-aaaa-tablet', agora: agora),
          isNotEmpty,
        );
        expect(await tablet.pacotesLiberados('p-aaaa-tablet'), {
          'com.mojang.minecraftpe',
        });

        // E param de reenviar.
        final gravados = drive.gravados;
        await rodarComFotos(celular);
        await rodarComFotos(tablet);
        expect(drive.gravados, gravados);
      },
    );
  });

  group('controle', () {
    late ContaFalsa contaGoogle;
    late List<ControleDoDrive> abertos;

    ControleDoDrive controle(Banco banco, GuardaNaMemoria guarda) {
      final c = ControleDoDrive(
        banco: banco,
        familiaId: familia,
        conta: contaGoogle,
        guarda: guarda,
        fabrica: (_) => drive,
        // Nada dispara sozinho no teste: só o que o teste pede.
        espera: const Duration(hours: 1),
        periodo: const Duration(hours: 1),
      );
      abertos.add(c);
      return c;
    }

    setUp(() {
      contaGoogle = ContaFalsa();
      abertos = [];
    });

    tearDown(() {
      for (final c in abertos) {
        c.fechar();
      }
    });

    test('conectar com o Drive vazio liga e envia o catálogo daqui', () async {
      await porVideo(celular, 'aaaaaaaaaaa');
      final guarda = GuardaNaMemoria();
      final c = controle(celular, guarda);
      await c.iniciar();

      expect(await c.conectar(), isA<Conectado>());
      expect(await c.sincronizar(), Situacao.emDia);

      expect(guarda.estado.email, conta);
      expect(noDrive(), contains('aaaaaaaaaaa'));
      expect(c.vista.value.situacao, Situacao.emDia);
    });

    test(
      'conectar numa conta que já tem catálogo pergunta antes de juntar',
      () async {
        await porVideo(celular, 'aaaaaaaaaaa');
        await rodar(celular, estadoDoCelular);
        await porVideo(tablet, 'bbbbbbbbbbb');
        final guarda = GuardaNaMemoria();
        final c = controle(tablet, guarda);
        await c.iniciar();

        final pedido = await c.conectar();
        expect(pedido, isA<CatalogoNoDrive>());
        pedido as CatalogoNoDrive;
        expect(pedido.espiada.resumo!.videos, 1);
        // Nada entrou nem saiu antes do "Juntar".
        expect(guarda.estado.conectado, isFalse);
        expect(await estados(tablet), {'bbbbbbbbbbb': EstadoDoVideo.aprovado});

        await c.juntar(pedido);
        expect(await c.sincronizar(), Situacao.emDia);
        expect((await estados(tablet)).keys.toSet(), {
          'aaaaaaaaaaa',
          'bbbbbbbbbbb',
        });
        expect(noDrive(), contains('bbbbbbbbbbb'));
      },
    );

    test('"Agora não" esquece a conta e não grava nada', () async {
      await porVideo(celular, 'aaaaaaaaaaa');
      await rodar(celular, estadoDoCelular);
      final guarda = GuardaNaMemoria();
      final c = controle(tablet, guarda);
      await c.iniciar();

      final pedido = await c.conectar() as CatalogoNoDrive;
      await c.desistirDaJuncao(pedido);

      expect(guarda.estado.conectado, isFalse);
      expect(contaGoogle.desconexoes, 1);
      expect(await estados(tablet), isEmpty);
      expect(await c.sincronizar(), isNull);
    });

    test('conectar de novo com a mesma conta não pergunta de novo', () async {
      await porVideo(celular, 'aaaaaaaaaaa');
      final guarda = GuardaNaMemoria(EstadoDoDrive.conectado(conta));
      final c = controle(celular, guarda);
      await c.iniciar();
      await c.sincronizar();

      expect(await c.conectar(), isA<Conectado>());
    });

    test(
      'a escolha de conta recusada pelo Google volta com o motivo',
      () async {
        contaGoogle.resposta = const Conexao.falhou(
          FalhaAoConectar.configuracao,
        );
        final c = controle(celular, GuardaNaMemoria());
        await c.iniciar();

        final pedido = await c.conectar();
        expect(pedido, isA<NaoConectou>());
        expect((pedido as NaoConectou).falha, FalhaAoConectar.configuracao);
        expect(drive.chamadas, 0);
      },
    );

    test(
      'pedidos durante uma rodada viram uma rodada a mais, não duas',
      () async {
        await porVideo(celular, 'aaaaaaaaaaa');
        final c = controle(
          celular,
          GuardaNaMemoria(EstadoDoDrive.conectado(conta)),
        );
        await c.iniciar();

        final buscasAntes = drive.chamadas;
        final primeira = c.sincronizar();
        final segunda = c.sincronizar();
        final terceira = c.sincronizar();
        expect(await primeira, Situacao.emDia);
        expect(await segunda, Situacao.emDia);
        expect(await terceira, Situacao.emDia);

        // Duas rodadas. A primeira cria o arquivo (e-mail, busca, criar,
        // busca de novo); a segunda só confere (e-mail, busca).
        expect(drive.chamadas - buscasAntes, 6);
      },
    );

    test('desconectar desliga e esquece a conta', () async {
      final guarda = GuardaNaMemoria(EstadoDoDrive.conectado(conta));
      final c = controle(celular, guarda);
      await c.iniciar();

      await c.desconectar();
      expect(guarda.estado.conectado, isFalse);
      expect(c.vista.value.estado.conectado, isFalse);
      expect(contaGoogle.desconexoes, 1);
      expect(await c.sincronizar(), isNull);
    });
  });

  test('o estado sobrevive a ida e volta pelo JSON', () {
    final estado = EstadoDoDrive(
      email: conta,
      arquivoId: 'arq1',
      versao: 7,
      somaLocal: 'sha256:abc',
      emDiaEm: agora,
    );
    expect(
      EstadoDoDrive.deJson(jsonDecode(jsonEncode(estado.paraJson()))),
      estado,
    );
    expect(EstadoDoDrive.deJson('lixo'), EstadoDoDrive.desligado);
    // Garante que o formato de troca não mudou de nome sem avisar a
    // sincronização: o arquivo no Drive é um arquivo de troca.
    expect(nomeDoFormato, 'safeyoutube/1');
  });
}

/// A pasta dos fundos, em memória.
class FotosNaMemoria implements ArquivosDeFundo {
  final arquivos = <String, Uint8List>{};
  final lidos = <String>[];

  @override
  Future<Uint8List?> ler(String nome) async {
    lidos.add(nome);
    return arquivos[nome];
  }

  @override
  Future<void> gravar(String nome, Uint8List dados) async {
    arquivos[nome] = dados;
  }
}
