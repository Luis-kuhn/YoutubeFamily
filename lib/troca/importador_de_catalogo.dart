/// Texto → banco, em duas etapas separadas de propósito — §4 e §5 do plano.
///
/// [conferir] lê, valida e resume **sem tocar no banco**. [aplicar] grava o
/// que foi conferido, tudo dentro de uma transação. Entre as duas está o pai,
/// lendo o resumo e dizendo sim: nada entra sem isso, e nada é recusado em
/// silêncio.
///
/// Nome longo de propósito: `lib/ingestao/importador.dart` já é o importador
/// de LINKS colados, e os dois convivem.
library;

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../dados/banco.dart';
import '../dados/enums.dart';
import '../dados/unir_repetidos.dart';
import '../ingestao/cliente_youtube.dart';
import '../ingestao/importador.dart';
import '../l10n/idioma.dart';
import 'formato.dart';
import 'resumo.dart';
import 'validador.dart';

/// O que o arquivo tem, antes de qualquer escrita.
class Conferencia {
  const Conferencia({
    required this.aceitos,
    required this.recusas,
    required this.avisos,
    required this.resumo,
  });

  final List<Registro> aceitos;
  final List<Recusa> recusas;

  /// Coisas que foram consertadas em vez de recusadas — o pai precisa saber
  /// que o arquivo entrou diferente do que veio.
  final List<String> avisos;

  /// Montado dos registros JÁ VALIDADOS, nunca do que o cabeçalho afirma.
  final ResumoDaTroca resumo;

  bool get temAlgoParaGravar => aceitos.isNotEmpty;
}

class ImportadorDeCatalogo {
  ImportadorDeCatalogo({required this.banco, Uuid? geradorDeId})
    : _uuid = geradorDeId ?? const Uuid();

  final Banco banco;
  final Uuid _uuid;

  /// Etapa 1: ler, validar, conferir referências. **Não escreve nada.**
  ///
  /// [linhasDeDados] é o corpo já remontado — sem o cabeçalho, que o
  /// [MontadorDePartes] já conferiu.
  Future<Conferencia> conferir(
    List<String> linhasDeDados, {
    required String familiaId,
    DateTime? agora,
  }) async {
    final aceitos = <Registro>[];
    final recusas = <Recusa>[];
    final avisos = <String>[];

    for (var i = 0; i < linhasDeDados.length; i++) {
      // +2: a linha 1 do arquivo é o cabeçalho.
      final numero = i + 2;
      final lida = lerLinhaDeDados(numero, linhasDeDados[i]);
      if (lida is Recusa) {
        recusas.add(lida);
        continue;
      }
      final registro = validarLinha(lida as LinhaLida, agora: agora);
      if (registro is Recusa) {
        recusas.add(registro);
        continue;
      }
      aceitos.add(registro as Registro);
    }

    // Referências: tudo que uma linha aponta precisa existir no ARQUIVO ou
    // já no banco. Órfão calado é bug que só aparece semanas depois.
    final videosLocais = (await banco.select(banco.videos).get())
        .map((v) => v.youtubeId)
        .toSet();
    final perfisLocais = (await banco.select(banco.perfisDeCrianca).get())
        .map((p) => p.id)
        .toSet();
    final colecoesLocais = (await banco.select(banco.colecoes).get())
        .map((c) => c.id)
        .toSet();
    final fontesLocais = (await banco.select(banco.fontes).get())
        .map((f) => f.id)
        .toSet();

    final videosConhecidos = {
      ...videosLocais,
      for (final r in aceitos)
        if (r is RegistroDeVideo) r.youtubeId,
    };
    final perfisConhecidos = {
      ...perfisLocais,
      for (final r in aceitos)
        if (r is RegistroDePerfil) r.id,
    };
    final colecoesConhecidas = {
      ...colecoesLocais,
      for (final r in aceitos)
        if (r is RegistroDeColecao) r.id,
    };
    final fontesConhecidas = {
      ...fontesLocais,
      for (final r in aceitos)
        if (r is RegistroDeFonte) r.id,
    };

    final sobreviventes = <Registro>[];
    for (final r in aceitos) {
      final falta = switch (r) {
        RegistroDePermissao() =>
          videosConhecidos.contains(r.youtubeId) ? null : 'video',
        RegistroDeItemDaColecao() =>
          !videosConhecidos.contains(r.youtubeId)
              ? 'video'
              : (!colecoesConhecidas.contains(r.colecaoId)
                    ? 'categoria'
                    : null),
        RegistroDeVideoDaFonte() =>
          !videosConhecidos.contains(r.youtubeId)
              ? 'video'
              : (!fontesConhecidas.contains(r.fonteId) ? 'fonte' : null),
        RegistroDeAcessoDoPerfil() =>
          !perfisConhecidos.contains(r.perfilId)
              ? 'perfil'
              : (!colecoesConhecidas.contains(r.colecaoId)
                    ? 'categoria'
                    : null),
        RegistroDeRegraDeTempo() =>
          perfisConhecidos.contains(r.perfilId) ? null : 'perfil',
        RegistroDeFundo() =>
          perfisConhecidos.contains(r.perfilId) ? null : 'perfil',
        _ => null,
      };

      if (falta != null) {
        recusas.add(Recusa(0, Idioma.textos.trocaLinhaApontaPara(falta)));
        continue;
      }

      // `origemFonteId` é decoração (de onde o vídeo veio). Apontar para
      // fonte que não existe não vale recusar uma permissão — mas vale
      // dizer, senão o pai não entende por que a origem sumiu.
      if (r is RegistroDePermissao &&
          r.origemFonteId != null &&
          !fontesConhecidas.contains(r.origemFonteId)) {
        avisos.add(Idioma.textos.trocaOrigemNaoExiste);
        sobreviventes.add(
          RegistroDePermissao(
            youtubeId: r.youtubeId,
            estado: r.estado,
            aprovadoEm: r.aprovadoEm,
            atualizadoEm: r.atualizadoEm,
            deletadoEm: r.deletadoEm,
          ),
        );
        continue;
      }

      sobreviventes.add(r);
    }

    return Conferencia(
      aceitos: sobreviventes,
      recusas: recusas,
      avisos: avisos,
      resumo: resumir(sobreviventes),
    );
  }

  /// Etapa 2: gravar, numa transação só.
  ///
  /// Devolve quantas linhas mudaram alguma coisa. Tudo é mesclagem: nada é
  /// apagado de verdade, e nada que o arquivo não cite é tocado.
  Future<int> aplicar(
    Conferencia conferencia, {
    required String familiaId,
    DateTime? agora,
  }) async {
    final momento = agora ?? DateTime.now();
    var gravados = 0;

    await banco.transaction(() async {
      // O mapa youtubeId → id local. É o coração da §3 do plano: o mesmo
      // vídeo tem UUIDs diferentes em cada aparelho, e importar pelo UUID
      // estouraria o `unique` de `youtubeId` ou duplicaria a linha.
      final idPorYoutubeId = {
        for (final v in await banco.select(banco.videos).get())
          v.youtubeId: v.id,
      };

      for (final r in conferencia.aceitos.whereType<RegistroDeVideo>()) {
        if (await _video(r, idPorYoutubeId, momento)) gravados++;
      }
      for (final r in conferencia.aceitos.whereType<RegistroDeFonte>()) {
        if (await _fonte(r, familiaId, momento)) gravados++;
      }
      for (final r in conferencia.aceitos.whereType<RegistroDePermissao>()) {
        if (await _permissao(r, familiaId, idPorYoutubeId, momento)) {
          gravados++;
        }
      }
      for (final r in conferencia.aceitos.whereType<RegistroDeVideoDaFonte>()) {
        if (await _videoDaFonte(r, idPorYoutubeId)) gravados++;
      }
      for (final r in conferencia.aceitos.whereType<RegistroDePerfil>()) {
        if (await _perfil(r, familiaId)) gravados++;
      }
      for (final r in conferencia.aceitos.whereType<RegistroDeColecao>()) {
        if (await _colecao(r, familiaId)) gravados++;
      }
      for (final r
          in conferencia.aceitos.whereType<RegistroDeItemDaColecao>()) {
        if (await _itemDaColecao(r, idPorYoutubeId)) gravados++;
      }
      for (final r
          in conferencia.aceitos.whereType<RegistroDeAcessoDoPerfil>()) {
        if (await _acessoDoPerfil(r)) gravados++;
      }
      for (final r in conferencia.aceitos.whereType<RegistroDeRegraDeTempo>()) {
        if (await _regraDeTempo(r)) gravados++;
      }
      for (final r in conferencia.aceitos.whereType<RegistroDeFundo>()) {
        if (await _fundo(r, momento)) gravados++;
      }

      // Dois aparelhos que criaram, cada um, a "Heloísa" (ou a categoria
      // "Músicas") antes de se conhecerem: com ids diferentes, a mescla
      // acima deixou as duas lado a lado. Aqui elas viram uma só, do mesmo
      // jeito em todo aparelho (`UniaoDeRepetidos`).
      gravados += await UniaoDeRepetidos(banco).unir(familiaId, agora: momento);
    });

    return gravados;
  }

  Future<bool> _fundo(RegistroDeFundo r, DateTime momento) async {
    final local = await (banco.select(
      banco.fundosDosPerfis,
    )..where((f) => f.perfilId.equals(r.perfilId))).getSingleOrNull();
    if (local != null && !_arquivoVence(r.atualizadoEm, local.atualizadoEm)) {
      return false;
    }

    await banco
        .into(banco.fundosDosPerfis)
        .insertOnConflictUpdate(
          FundosDosPerfisCompanion.insert(
            perfilId: r.perfilId,
            tema: Value(r.tema),
            foto: Value(r.foto),
            usaFoto: Value(r.usaFoto),
            escolhidoEm: r.atualizadoEm ?? momento,
            atualizadoEm: Value(r.atualizadoEm ?? momento),
            deletadoEm: Value(r.deletadoEm),
          ),
        );
    return true;
  }

  Future<bool> _video(
    RegistroDeVideo r,
    Map<String, String> idPorYoutubeId,
    DateTime momento,
  ) async {
    final local = await (banco.select(
      banco.videos,
    )..where((v) => v.youtubeId.equals(r.youtubeId))).getSingleOrNull();

    if (local == null) {
      final id = _uuid.v4();
      await banco
          .into(banco.videos)
          .insert(
            VideosCompanion.insert(
              id: id,
              youtubeId: r.youtubeId,
              titulo: r.titulo,
              thumbUrl: r.thumbUrl ?? ClienteYoutube.thumb(r.youtubeId),
              duracaoSeg: Value(r.duracaoSeg),
              canalId: Value(r.canalId),
              canalTitulo: Value(r.canalTitulo),
              publicadoEm: Value(r.publicadoEm),
              aptidao: Value(r.aptidao),
              motivoInapto: Value(r.motivoInapto),
              atualizadoEm: Value(r.atualizadoEm ?? momento),
              deletadoEm: Value(r.deletadoEm),
            ),
          );
      idPorYoutubeId[r.youtubeId] = id;
      return true;
    }

    idPorYoutubeId[r.youtubeId] = local.id;
    if (!_arquivoVence(r.atualizadoEm, local.atualizadoEm)) return false;

    await (banco.update(
      banco.videos,
    )..where((v) => v.id.equals(local.id))).write(
      VideosCompanion(
        titulo: Value(r.titulo),
        thumbUrl: Value(r.thumbUrl ?? ClienteYoutube.thumb(r.youtubeId)),
        duracaoSeg: Value(r.duracaoSeg),
        canalId: Value(r.canalId),
        canalTitulo: Value(r.canalTitulo),
        publicadoEm: Value(r.publicadoEm),
        // Não sobrescreve cego: um `ok` medido pelo pré-voo DESTE aparelho
        // não pode virar `naoVerificado` porque o outro aparelho nunca
        // tocou o vídeo. Falha definitiva, ao contrário, sempre vence.
        aptidao: Value(Importador.aptidaoResultante(local.aptidao, r.aptidao)),
        motivoInapto: Value(r.motivoInapto),
        atualizadoEm: Value(r.atualizadoEm),
        deletadoEm: Value(r.deletadoEm),
      ),
    );
    return true;
  }

  Future<bool> _fonte(
    RegistroDeFonte r,
    String familiaId,
    DateTime momento,
  ) async {
    final local = await (banco.select(
      banco.fontes,
    )..where((f) => f.id.equals(r.id))).getSingleOrNull();

    if (local == null) {
      await banco
          .into(banco.fontes)
          .insert(
            FontesCompanion.insert(
              id: r.id,
              familiaId: familiaId,
              tipo: r.tipoDeFonte,
              youtubeId: r.youtubeId,
              urlOriginal: r.urlOriginal,
              titulo: Value(r.titulo),
              thumbUrl: Value(r.thumbUrl),
              autoAprovar: Value(r.autoAprovar),
              ativo: Value(r.ativo),
              criadoEm: r.atualizadoEm ?? momento,
              atualizadoEm: Value(r.atualizadoEm ?? momento),
              deletadoEm: Value(r.deletadoEm),
            ),
          );
      return true;
    }

    if (!_arquivoVence(r.atualizadoEm, local.atualizadoEm)) return false;

    await (banco.update(banco.fontes)..where((f) => f.id.equals(r.id))).write(
      FontesCompanion(
        tipo: Value(r.tipoDeFonte),
        youtubeId: Value(r.youtubeId),
        urlOriginal: Value(r.urlOriginal),
        titulo: Value(r.titulo),
        thumbUrl: Value(r.thumbUrl),
        autoAprovar: Value(r.autoAprovar),
        ativo: Value(r.ativo),
        atualizadoEm: Value(r.atualizadoEm),
        deletadoEm: Value(r.deletadoEm),
      ),
    );
    return true;
  }

  Future<bool> _permissao(
    RegistroDePermissao r,
    String familiaId,
    Map<String, String> idPorYoutubeId,
    DateTime momento,
  ) async {
    final videoId = idPorYoutubeId[r.youtubeId];
    if (videoId == null) return false;

    final local =
        await (banco.select(banco.videosDaFamilia)..where(
              (f) => f.familiaId.equals(familiaId) & f.videoId.equals(videoId),
            ))
            .getSingleOrNull();

    if (local == null) {
      await banco
          .into(banco.videosDaFamilia)
          .insert(
            VideosDaFamiliaCompanion.insert(
              id: _uuid.v4(),
              familiaId: familiaId,
              videoId: videoId,
              estado: r.estado,
              origemFonteId: Value(r.origemFonteId),
              aprovadoEm: Value(r.aprovadoEm),
              criadoEm: r.atualizadoEm ?? momento,
              atualizadoEm: Value(r.atualizadoEm ?? momento),
              deletadoEm: Value(r.deletadoEm),
            ),
          );
      return true;
    }

    // **Bloqueio vence empate.** Das duas decisões possíveis num empate, só
    // uma é a segura: um arquivo que chegasse com o mesmo carimbo não pode
    // desbloquear o que este aparelho bloqueou.
    final vence =
        _arquivoVence(r.atualizadoEm, local.atualizadoEm) ||
        (_empate(r.atualizadoEm, local.atualizadoEm) &&
            r.estado == EstadoDoVideo.bloqueado);
    if (!vence) return false;

    await (banco.update(
      banco.videosDaFamilia,
    )..where((f) => f.id.equals(local.id))).write(
      VideosDaFamiliaCompanion(
        estado: Value(r.estado),
        origemFonteId: Value(r.origemFonteId),
        aprovadoEm: Value(r.aprovadoEm),
        atualizadoEm: Value(r.atualizadoEm),
        deletadoEm: Value(r.deletadoEm),
      ),
    );
    return true;
  }

  Future<bool> _videoDaFonte(
    RegistroDeVideoDaFonte r,
    Map<String, String> idPorYoutubeId,
  ) async {
    final videoId = idPorYoutubeId[r.youtubeId];
    if (videoId == null) return false;

    final local =
        await (banco.select(banco.videosDaFonte)..where(
              (v) => v.fonteId.equals(r.fonteId) & v.videoId.equals(videoId),
            ))
            .getSingleOrNull();
    if (local != null && !_arquivoVence(r.atualizadoEm, local.atualizadoEm)) {
      return false;
    }

    await banco
        .into(banco.videosDaFonte)
        .insertOnConflictUpdate(
          VideosDaFonteCompanion.insert(
            fonteId: r.fonteId,
            videoId: videoId,
            posicao: r.posicao,
            atualizadoEm: Value(r.atualizadoEm),
            deletadoEm: Value(r.deletadoEm),
          ),
        );
    return true;
  }

  Future<bool> _perfil(RegistroDePerfil r, String familiaId) async {
    final local = await (banco.select(
      banco.perfisDeCrianca,
    )..where((p) => p.id.equals(r.id))).getSingleOrNull();

    if (local == null) {
      await banco
          .into(banco.perfisDeCrianca)
          .insert(
            PerfisDeCriancaCompanion.insert(
              id: r.id,
              familiaId: familiaId,
              nome: r.nome,
              avatar: Value(r.avatar),
              corTema: Value(r.corTema),
              ativo: Value(r.ativo),
              atualizadoEm: Value(r.atualizadoEm),
              deletadoEm: Value(r.deletadoEm),
            ),
          );
      return true;
    }

    if (!_arquivoVence(r.atualizadoEm, local.atualizadoEm)) return false;

    await (banco.update(
      banco.perfisDeCrianca,
    )..where((p) => p.id.equals(r.id))).write(
      PerfisDeCriancaCompanion(
        nome: Value(r.nome),
        avatar: Value(r.avatar),
        corTema: Value(r.corTema),
        ativo: Value(r.ativo),
        atualizadoEm: Value(r.atualizadoEm),
        deletadoEm: Value(r.deletadoEm),
      ),
    );
    return true;
  }

  Future<bool> _colecao(RegistroDeColecao r, String familiaId) async {
    final local = await (banco.select(
      banco.colecoes,
    )..where((c) => c.id.equals(r.id))).getSingleOrNull();

    if (local == null) {
      await banco
          .into(banco.colecoes)
          .insert(
            ColecoesCompanion.insert(
              id: r.id,
              familiaId: familiaId,
              nome: r.nome,
              icone: Value(r.icone),
              ordem: Value(r.ordem),
              rodizioPorVez: Value(r.rodizioPorVez),
              rodizioDia: Value(r.rodizioDia),
              rodizioDesde: Value(r.rodizioDesde),
              atualizadoEm: Value(r.atualizadoEm),
              deletadoEm: Value(r.deletadoEm),
            ),
          );
      return true;
    }

    if (!_arquivoVence(r.atualizadoEm, local.atualizadoEm)) return false;

    await (banco.update(banco.colecoes)..where((c) => c.id.equals(r.id))).write(
      ColecoesCompanion(
        nome: Value(r.nome),
        icone: Value(r.icone),
        ordem: Value(r.ordem),
        rodizioPorVez: Value(r.rodizioPorVez),
        rodizioDia: Value(r.rodizioDia),
        rodizioDesde: Value(r.rodizioDesde),
        atualizadoEm: Value(r.atualizadoEm),
        deletadoEm: Value(r.deletadoEm),
      ),
    );
    return true;
  }

  Future<bool> _itemDaColecao(
    RegistroDeItemDaColecao r,
    Map<String, String> idPorYoutubeId,
  ) async {
    final videoId = idPorYoutubeId[r.youtubeId];
    if (videoId == null) return false;

    final local =
        await (banco.select(banco.itensDaColecao)..where(
              (i) =>
                  i.colecaoId.equals(r.colecaoId) & i.videoId.equals(videoId),
            ))
            .getSingleOrNull();
    if (local != null && !_arquivoVence(r.atualizadoEm, local.atualizadoEm)) {
      return false;
    }

    await banco
        .into(banco.itensDaColecao)
        .insertOnConflictUpdate(
          ItensDaColecaoCompanion.insert(
            colecaoId: r.colecaoId,
            videoId: videoId,
            ordem: Value(r.ordem),
            atualizadoEm: Value(r.atualizadoEm),
            deletadoEm: Value(r.deletadoEm),
          ),
        );
    return true;
  }

  Future<bool> _acessoDoPerfil(RegistroDeAcessoDoPerfil r) async {
    final local =
        await (banco.select(banco.acessosDoPerfil)..where(
              (a) =>
                  a.perfilId.equals(r.perfilId) &
                  a.colecaoId.equals(r.colecaoId),
            ))
            .getSingleOrNull();
    if (local != null && !_arquivoVence(r.atualizadoEm, local.atualizadoEm)) {
      return false;
    }

    await banco
        .into(banco.acessosDoPerfil)
        .insertOnConflictUpdate(
          AcessosDoPerfilCompanion.insert(
            perfilId: r.perfilId,
            colecaoId: r.colecaoId,
            atualizadoEm: Value(r.atualizadoEm),
            deletadoEm: Value(r.deletadoEm),
          ),
        );
    return true;
  }

  Future<bool> _regraDeTempo(RegistroDeRegraDeTempo r) async {
    // Procura pelo PERFIL, não pelo id, e ignorando `deletadoEm`: quem é
    // único aqui é `perfilId`, e uma linha apagada logicamente continua
    // ocupando o `unique`. Mesmo cuidado de `Banco.definirRegraDeTempo`.
    final local = await (banco.select(
      banco.regrasDeTempo,
    )..where((x) => x.perfilId.equals(r.perfilId))).getSingleOrNull();

    final dias = r.diasSemana.join(',');

    if (local == null) {
      await banco
          .into(banco.regrasDeTempo)
          .insert(
            RegrasDeTempoCompanion.insert(
              id: r.id,
              perfilId: r.perfilId,
              minutosPorDia: Value(r.minutosPorDia),
              horaInicio: Value(r.horaInicio),
              horaFim: Value(r.horaFim),
              diasSemana: Value(dias),
              videosPorSessao: Value(r.videosPorSessao),
              atualizadoEm: Value(r.atualizadoEm),
              deletadoEm: Value(r.deletadoEm),
            ),
          );
      return true;
    }

    if (!_arquivoVence(r.atualizadoEm, local.atualizadoEm)) return false;

    await (banco.update(
      banco.regrasDeTempo,
    )..where((x) => x.id.equals(local.id))).write(
      RegrasDeTempoCompanion(
        minutosPorDia: Value(r.minutosPorDia),
        horaInicio: Value(r.horaInicio),
        horaFim: Value(r.horaFim),
        diasSemana: Value(dias),
        videosPorSessao: Value(r.videosPorSessao),
        atualizadoEm: Value(r.atualizadoEm),
        deletadoEm: Value(r.deletadoEm),
      ),
    );
    return true;
  }
}

/// Last-write-wins, com o empate ficando com quem já estava aqui.
///
/// Linha sem carimbo NUNCA vence: sem `atualizadoEm` não há como afirmar que
/// ela é mais nova, e na dúvida o aparelho manda no próprio catálogo (§3).
bool _arquivoVence(DateTime? doArquivo, DateTime? local) {
  if (doArquivo == null) return false;
  if (local == null) return true;
  return doArquivo.isAfter(local);
}

bool _empate(DateTime? a, DateTime? b) => a != null && b != null && a == b;
