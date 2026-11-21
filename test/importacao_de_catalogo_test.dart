import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/dados/banco.dart';
import 'package:safeyoutube/dados/enums.dart';
import 'package:safeyoutube/troca/exportador.dart';
import 'package:safeyoutube/troca/formato.dart';
import 'package:safeyoutube/troca/importador_de_catalogo.dart';
import 'package:safeyoutube/troca/partes.dart';

/// A troca de catálogo de ponta a ponta — §3, §4 e §5 do plano.
///
/// O que estes testes guardam é a promessa do produto: o que a mãe aprovou no
/// tablet aparece igual na TV da avó, e o que ela bloqueou continua
/// bloqueado dos dois lados.
void main() {
  const familia = 'f1';
  final ontem = DateTime.utc(2026, 9, 5, 12);
  final hoje = DateTime.utc(2026, 9, 6, 12);
  final agora = DateTime.utc(2026, 9, 6, 18);

  Future<Banco> bancoVazio() async {
    // Dois bancos vivos ao mesmo tempo é o ponto do teste: um aparelho
    // exporta e o outro importa. Cada um tem o seu executor em memória.
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final banco = Banco(NativeDatabase.memory());
    await banco
        .into(banco.familias)
        .insert(
          FamiliasCompanion.insert(
            id: familia,
            nome: 'Casa',
            criadaEm: DateTime.utc(2026, 9, 1),
          ),
        );
    return banco;
  }

  Future<void> porVideo(
    Banco banco, {
    required String id,
    required String youtubeId,
    required String titulo,
    EstadoDoVideo estado = EstadoDoVideo.aprovado,
    Aptidao aptidao = Aptidao.ok,
    DateTime? atualizadoEm,
  }) async {
    await banco
        .into(banco.videos)
        .insert(
          VideosCompanion.insert(
            id: id,
            youtubeId: youtubeId,
            titulo: titulo,
            thumbUrl: 'https://i.ytimg.com/vi/$youtubeId/hqdefault.jpg',
            aptidao: Value(aptidao),
            duracaoSeg: const Value(212),
            atualizadoEm: Value(atualizadoEm ?? ontem),
          ),
        );
    await banco
        .into(banco.videosDaFamilia)
        .insert(
          VideosDaFamiliaCompanion.insert(
            id: 'perm-$id',
            familiaId: familia,
            videoId: id,
            estado: estado,
            criadoEm: ontem,
            aprovadoEm: Value(estado == EstadoDoVideo.aprovado ? ontem : null),
            atualizadoEm: Value(atualizadoEm ?? ontem),
          ),
        );
  }

  /// A origem: uma casa com catálogo montado.
  Future<Banco> origem() async {
    final banco = await bancoVazio();
    await porVideo(
      banco,
      id: 'v-local-1',
      youtubeId: 'dQw4w9WgXcQ',
      titulo: 'Galinha Pintadinha',
    );
    await porVideo(
      banco,
      id: 'v-local-2',
      youtubeId: 'aaaaaaaaaaa',
      titulo: 'Vídeo bloqueado',
      estado: EstadoDoVideo.bloqueado,
    );

    await banco
        .into(banco.perfisDeCrianca)
        .insert(
          PerfisDeCriancaCompanion.insert(
            id: 'p-helo',
            familiaId: familia,
            nome: 'Heloisa',
            corTema: const Value('#FFB300'),
            atualizadoEm: Value(ontem),
          ),
        );
    await banco
        .into(banco.colecoes)
        .insert(
          ColecoesCompanion.insert(
            id: 'c-musica',
            familiaId: familia,
            nome: 'Musiquinhas',
            atualizadoEm: Value(ontem),
          ),
        );
    await banco
        .into(banco.itensDaColecao)
        .insert(
          ItensDaColecaoCompanion.insert(
            colecaoId: 'c-musica',
            videoId: 'v-local-1',
            atualizadoEm: Value(ontem),
          ),
        );
    await banco.definirRegraDeTempo(
      perfilId: 'p-helo',
      minutosPorDia: 60,
      horaInicio: 7,
      horaFim: 19,
      videosPorSessao: 3,
      agora: ontem,
    );
    return banco;
  }

  /// Cola um texto exportado dentro de um banco de destino.
  Future<(Conferencia, int)> importar(
    Banco destino,
    String texto, {
    DateTime? quando,
  }) async {
    final montador = MontadorDePartes(esquemaLocal: destino.schemaVersion);
    final aceita = montador.aceitar(texto);
    expect(aceita, isA<ParteAceita>(), reason: 'a colagem tinha que colar');

    final corpo = montador.corpo();
    expect(corpo, isA<List<String>>());

    final importador = ImportadorDeCatalogo(banco: destino);
    final conferencia = await importador.conferir(
      corpo as List<String>,
      familiaId: familia,
      agora: quando ?? agora,
    );
    final gravados = await importador.aplicar(
      conferencia,
      familiaId: familia,
      agora: quando ?? agora,
    );
    return (conferencia, gravados);
  }

  test(
    'o catálogo atravessa: o que a criança vê é o mesmo dos dois lados',
    () async {
      final de = await origem();
      final para = await bancoVazio();

      final texto = await Exportador(de).texto(familiaId: familia, agora: hoje);
      final (conferencia, gravados) = await importar(para, texto);

      expect(conferencia.recusas, isEmpty);
      expect(gravados, greaterThan(0));

      final perfil = (await para.perfisDaFamilia(familia)).single;
      expect(perfil.nome, 'Heloisa');
      expect(perfil.corTema, '#FFB300');

      final visiveisLa = await de.idsVisiveis('p-helo');
      final visiveisAqui = await para.idsVisiveis('p-helo');
      // Os ids internos são outros; o que precisa bater é o CONJUNTO de
      // vídeos, então a comparação é pelo youtubeId.
      Future<Set<String>> ytDe(Banco b, Set<String> ids) async =>
          (await (b.select(b.videos)..where((v) => v.id.isIn(ids))).get())
              .map((v) => v.youtubeId)
              .toSet();

      expect(await ytDe(para, visiveisAqui), await ytDe(de, visiveisLa));
      expect(await ytDe(para, visiveisAqui), {'dQw4w9WgXcQ'});

      final regra = await para.regraDeTempo('p-helo');
      expect(regra?.minutosPorDia, 60);
      expect(regra?.horaInicio, 7);
      expect(regra?.diasSemana, '0,1,2,3,4,5,6');
      // A pausa por sessão é parte do acordo da família e viaja junto.
      expect(regra?.videosPorSessao, 3);

      final colecoes = await para.colecoesComVideos(
        perfilId: 'p-helo',
        familiaId: familia,
      );
      expect(colecoes.single.colecao.nome, 'Musiquinhas');
      expect(colecoes.single.videos.single.titulo, 'Galinha Pintadinha');

      await de.close();
      await para.close();
    },
  );

  test(
    'o mesmo vídeo com UUID diferente não duplica — casa pelo youtubeId',
    () async {
      final de = await origem();
      final para = await bancoVazio();
      // O destino já conhece o vídeo, com OUTRO id interno: é o que acontece
      // quando os dois pais colaram o mesmo link em aparelhos separados.
      await porVideo(
        para,
        id: 'v-outro-uuid',
        youtubeId: 'dQw4w9WgXcQ',
        titulo: 'Galinha Pintadinha',
        estado: EstadoDoVideo.pendente,
      );

      final texto = await Exportador(de).texto(familiaId: familia, agora: hoje);
      await importar(para, texto);

      final videos = await (para.select(
        para.videos,
      )..where((v) => v.youtubeId.equals('dQw4w9WgXcQ'))).get();
      expect(videos.length, 1, reason: 'importar não pode duplicar o vídeo');
      expect(
        videos.single.id,
        'v-outro-uuid',
        reason: 'o id local é o que fica',
      );

      final permissoes = await (para.select(
        para.videosDaFamilia,
      )..where((p) => p.videoId.equals('v-outro-uuid'))).get();
      expect(permissoes.length, 1, reason: 'nem a permissão');

      await de.close();
      await para.close();
    },
  );

  test('importar duas vezes não muda nada na segunda', () async {
    final de = await origem();
    final para = await bancoVazio();
    final texto = await Exportador(de).texto(familiaId: familia, agora: hoje);

    final (_, primeira) = await importar(para, texto);
    final (_, segunda) = await importar(para, texto);

    expect(primeira, greaterThan(0));
    expect(segunda, 0, reason: 'idempotente: o arquivo já está todo aqui');

    await de.close();
    await para.close();
  });

  group('mesclagem', () {
    test('empate não desbloqueia: bloqueio vence', () async {
      final para = await bancoVazio();
      await porVideo(
        para,
        id: 'v1',
        youtubeId: 'dQw4w9WgXcQ',
        titulo: 'X',
        estado: EstadoDoVideo.bloqueado,
        atualizadoEm: ontem,
      );

      // Arquivo com o MESMO carimbo dizendo "aprovado".
      final texto = [
        linhaDeCabecalho(
          Cabecalho(
            esquema: para.schemaVersion,
            gerado: hoje,
            registros: 1,
            soma: somaDe([
              linhaDe(
                RegistroDePermissao(
                  youtubeId: 'dQw4w9WgXcQ',
                  estado: EstadoDoVideo.aprovado,
                  atualizadoEm: ontem,
                ),
              ),
            ]),
          ),
        ),
        linhaDe(
          RegistroDePermissao(
            youtubeId: 'dQw4w9WgXcQ',
            estado: EstadoDoVideo.aprovado,
            atualizadoEm: ontem,
          ),
        ),
      ].join('\n');

      await importar(para, texto);

      final permissao = await (para.select(
        para.videosDaFamilia,
      )..where((p) => p.videoId.equals('v1'))).getSingle();
      expect(permissao.estado, EstadoDoVideo.bloqueado);

      await para.close();
    });

    test('carimbo mais novo vence; mais velho não mexe', () async {
      final para = await bancoVazio();
      await para
          .into(para.perfisDeCrianca)
          .insert(
            PerfisDeCriancaCompanion.insert(
              id: 'p-helo',
              familiaId: familia,
              nome: 'Heloisa',
              atualizadoEm: Value(hoje),
            ),
          );

      Future<void> colar(String nome, DateTime quando) async {
        final linha = linhaDe(
          RegistroDePerfil(
            id: 'p-helo',
            nome: nome,
            ativo: true,
            atualizadoEm: quando,
          ),
        );
        await importar(
          para,
          [
            linhaDeCabecalho(
              Cabecalho(
                esquema: para.schemaVersion,
                gerado: hoje,
                registros: 1,
                soma: somaDe([linha]),
              ),
            ),
            linha,
          ].join('\n'),
        );
      }

      await colar('Nome velho', ontem);
      expect(
        (await para.perfisDaFamilia(familia)).single.nome,
        'Heloisa',
        reason: 'linha mais velha não sobrescreve',
      );

      await colar('Helô', DateTime.utc(2026, 9, 6, 17));
      expect((await para.perfisDaFamilia(familia)).single.nome, 'Helô');

      await para.close();
    });

    test('exclusão viaja: o que foi removido lá some daqui', () async {
      final de = await origem();
      final para = await bancoVazio();
      await importar(
        para,
        await Exportador(de).texto(familiaId: familia, agora: hoje),
      );
      expect((await para.perfisDaFamilia(familia)).length, 1);

      // O pai remove o perfil no aparelho de origem e reexporta.
      await de.removerPerfil('p-helo', agora: DateTime.utc(2026, 9, 6, 17));
      await importar(
        para,
        await Exportador(de).texto(familiaId: familia, agora: agora),
      );

      expect(
        (await para.perfisDaFamilia(familia)),
        isEmpty,
        reason: 'sem isto, o perfil apagado voltaria na próxima troca',
      );

      await de.close();
      await para.close();
    });

    test(
      'aptidão medida aqui não é rebaixada por quem nunca tocou o vídeo',
      () async {
        final para = await bancoVazio();
        await porVideo(
          para,
          id: 'v1',
          youtubeId: 'dQw4w9WgXcQ',
          titulo: 'X',
          aptidao: Aptidao.ok,
          atualizadoEm: ontem,
        );

        final linha = linhaDe(
          RegistroDeVideo(
            youtubeId: 'dQw4w9WgXcQ',
            titulo: 'X',
            aptidao: Aptidao.naoVerificado,
            atualizadoEm: DateTime.utc(2026, 9, 6, 17),
          ),
        );
        await importar(
          para,
          [
            linhaDeCabecalho(
              Cabecalho(
                esquema: para.schemaVersion,
                gerado: hoje,
                registros: 1,
                soma: somaDe([linha]),
              ),
            ),
            linha,
          ].join('\n'),
        );

        final video = await (para.select(
          para.videos,
        )..where((v) => v.id.equals('v1'))).getSingle();
        expect(video.aptidao, Aptidao.ok);

        await para.close();
      },
    );
  });

  group('o que não pode sair', () {
    test('o PIN do aparelho não vai no arquivo', () async {
      final de = await origem();
      await de.definirPin(hash: 'HASH-SECRETO-DO-PIN', salt: 'SAL-SECRETO');

      final texto = await Exportador(de).texto(familiaId: familia, agora: hoje);

      expect(texto, isNot(contains('HASH-SECRETO-DO-PIN')));
      expect(texto, isNot(contains('SAL-SECRETO')));
      expect(texto, isNot(contains('pinHash')));

      await de.close();
    });

    test('linha de configuração local é recusada, não ignorada', () async {
      final para = await bancoVazio();
      final linha = '{"t":"configuracaoLocal","pinHash":"x","pinSalt":"y"}';
      final montador = MontadorDePartes(esquemaLocal: para.schemaVersion);
      montador.aceitar(
        [
          linhaDeCabecalho(
            Cabecalho(
              esquema: para.schemaVersion,
              gerado: hoje,
              registros: 1,
              soma: somaDe([linha]),
            ),
          ),
          linha,
        ].join('\n'),
      );

      final conferencia = await ImportadorDeCatalogo(banco: para).conferir(
        montador.corpo() as List<String>,
        familiaId: familia,
        agora: agora,
      );

      expect(conferencia.aceitos, isEmpty);
      expect(conferencia.recusas.single.motivo, contains('configuracaoLocal'));

      await para.close();
    });

    test('linha órfã é recusada, não entra pendurada no nada', () async {
      final para = await bancoVazio();
      final linha = linhaDe(
        RegistroDeRegraDeTempo(
          id: 'r1',
          perfilId: 'perfil-que-nao-existe',
          minutosPorDia: 30,
          diasSemana: const [0, 1],
          atualizadoEm: ontem,
        ),
      );
      final montador = MontadorDePartes(esquemaLocal: para.schemaVersion);
      montador.aceitar(
        [
          linhaDeCabecalho(
            Cabecalho(
              esquema: para.schemaVersion,
              gerado: hoje,
              registros: 1,
              soma: somaDe([linha]),
            ),
          ),
          linha,
        ].join('\n'),
      );

      final conferencia = await ImportadorDeCatalogo(banco: para).conferir(
        montador.corpo() as List<String>,
        familiaId: familia,
        agora: agora,
      );

      expect(conferencia.aceitos, isEmpty);
      expect(conferencia.recusas.single.motivo, contains('perfil'));

      await para.close();
    });
  });

  test('o resumo descreve o que vai entrar, em português', () async {
    final de = await origem();
    final para = await bancoVazio();
    final texto = await Exportador(de).texto(familiaId: familia, agora: hoje);
    final (conferencia, _) = await importar(para, texto);

    final frases = conferencia.resumo.frases.join(' | ');
    expect(frases, contains('Heloisa'));
    expect(frases, contains('60 min/dia'));
    expect(frases, contains('das 7h às 19h'));
    expect(frases, contains('Musiquinhas (1)'));
    expect(conferencia.resumo.aprovados, 1);
    expect(conferencia.resumo.bloqueados, 1);

    await de.close();
    await para.close();
  });
}
