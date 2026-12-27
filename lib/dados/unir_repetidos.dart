/// Perfis e categorias repetidos viram um só.
///
/// **De onde vêm.** Perfil e categoria nascem com um UUID no aparelho
/// (`Banco.criarPerfil`, `Banco.criarColecao`), e a troca de catálogo e o
/// Google Drive casam os dois lados pelo id. O pai que criou a "Heloísa" no
/// celular e de novo no tablet, antes de ligar a sincronização, ficava com
/// duas Heloísas nos dois aparelhos depois da primeira rodada: mesmo nome,
/// ids diferentes. Os apps liberados para uma não apareciam para a outra.
///
/// **A regra.** Dois perfis ativos da família com o mesmo nome (sem
/// diferença de maiúscula, acento ou espaço) são a mesma criança; duas
/// categorias com o mesmo nome, a mesma prateleira. Fica o de **menor id** —
/// a única escolha que todo aparelho faz igual sem conversar — e o outro sai
/// com marca de exclusão, depois de passar o que tinha para o que ficou.
/// Cada aparelho chega sozinho ao mesmo resultado, e a mescla de sempre
/// (vence o carimbo mais novo) resolve o que os dois gravaram.
///
/// **O que passa para o perfil que fica.**
///  * As categorias liberadas: a união. Quem tinha restrição continua com
///    ela — num app de criança, juntar dois perfis não pode soltar o que um
///    deles prendia.
///  * A regra de tempo e o fundo: o mais novo, se os dois têm.
///  * O que é só deste aparelho e não viaja (apps liberados, histórico,
///    tempo extra do dia): passa para o perfil que ficou. Isso vale também
///    para um perfil que chegou JÁ apagado de outro aparelho, que fez a
///    junção antes — por isso a segunda volta, sobre os apagados.
library;

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'banco.dart';

/// O nome como os dois aparelhos o comparam: minúsculas, sem acento e com
/// os espaços resumidos. "Heloísa " e "heloisa" são o mesmo nome.
String chaveDoNome(String nome) {
  final minusculo = nome.trim().toLowerCase();
  final saida = StringBuffer();
  var espaco = false;
  for (final letra in minusculo.split('')) {
    if (letra.trim().isEmpty) {
      espaco = true;
      continue;
    }
    if (espaco && saida.isNotEmpty) saida.write(' ');
    espaco = false;
    saida.write(_semAcento[letra] ?? letra);
  }
  return saida.toString();
}

const _semAcento = {
  'á': 'a', 'à': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a', 'å': 'a', //
  'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e', //
  'í': 'i', 'ì': 'i', 'î': 'i', 'ï': 'i', //
  'ó': 'o', 'ò': 'o', 'ô': 'o', 'õ': 'o', 'ö': 'o', //
  'ú': 'u', 'ù': 'u', 'û': 'u', 'ü': 'u', //
  'ç': 'c', 'ñ': 'n', 'ý': 'y', 'ÿ': 'y',
};

class UniaoDeRepetidos {
  const UniaoDeRepetidos(this.banco);

  final Banco banco;

  /// Junta os repetidos da família. Devolve quantos registros mudaram (zero
  /// quando não havia nada para juntar, que é quase sempre).
  ///
  /// Roda numa transação: tudo ou nada. Chamada de dentro de outra (a do
  /// importador), vira uma transação aninhada, gravada junto com a de fora.
  Future<int> unir(String familiaId, {DateTime? agora}) {
    final momento = agora ?? DateTime.now();
    return banco.transaction(() async {
      var mudou = await _unirPerfis(familiaId, momento);
      mudou += await _unirColecoes(familiaId, momento);
      return mudou;
    });
  }

  /// O perfil que ficou no lugar de [perfilId], se ele foi juntado a outro
  /// (ou apagado, com outro ativo do mesmo nome). Nulo: [perfilId] continua
  /// valendo, ou sumiu sem substituto.
  Future<PerfilDeCrianca?> substituto(String perfilId) async {
    final perfil = await (banco.select(
      banco.perfisDeCrianca,
    )..where((p) => p.id.equals(perfilId))).getSingleOrNull();
    if (perfil == null || _ativo(perfil)) return null;
    final chave = chaveDoNome(perfil.nome);
    final candidatos = await banco.perfisDaFamilia(perfil.familiaId);
    final mesmos =
        candidatos.where((p) => chaveDoNome(p.nome) == chave).toList()
          ..sort((a, b) => a.id.compareTo(b.id));
    return mesmos.firstOrNull;
  }

  // --- Perfis -------------------------------------------------------------

  static bool _ativo(PerfilDeCrianca p) => p.ativo && p.deletadoEm == null;

  Future<int> _unirPerfis(String familiaId, DateTime momento) async {
    final perfis = await (banco.select(
      banco.perfisDeCrianca,
    )..where((p) => p.familiaId.equals(familiaId))).get();

    var mudou = 0;
    final grupos = <String, List<PerfilDeCrianca>>{};
    for (final p in perfis.where(_ativo)) {
      grupos.putIfAbsent(chaveDoNome(p.nome), () => []).add(p);
    }
    final quemFica = <String, PerfilDeCrianca>{};
    for (final MapEntry(key: chave, value: grupo) in grupos.entries) {
      grupo.sort((a, b) => a.id.compareTo(b.id));
      final fica = grupo.first;
      quemFica[chave] = fica;
      for (final sai in grupo.skip(1)) {
        mudou += await _juntarPerfil(sai, fica, momento);
      }
    }

    // O que é só deste aparelho, dos perfis que já não valem — os juntados
    // agora e os que chegaram apagados de um aparelho que juntou antes.
    for (final p in perfis) {
      if (_ativo(p) && quemFica[chaveDoNome(p.nome)]?.id == p.id) continue;
      final fica = quemFica[chaveDoNome(p.nome)];
      if (fica == null || fica.id == p.id) continue;
      await _mudarOQueELocal(p.id, fica.id);
    }
    return mudou;
  }

  Future<int> _juntarPerfil(
    PerfilDeCrianca sai,
    PerfilDeCrianca fica,
    DateTime momento,
  ) async {
    var mudou = 0;

    // Categorias liberadas: a união, sem soltar restrição de ninguém.
    final acessos = await (banco.select(
      banco.acessosDoPerfil,
    )..where((a) => a.perfilId.equals(sai.id) & a.deletadoEm.isNull())).get();
    for (final a in acessos) {
      final jaTem =
          await (banco.select(banco.acessosDoPerfil)..where(
                (x) =>
                    x.perfilId.equals(fica.id) &
                    x.colecaoId.equals(a.colecaoId) &
                    x.deletadoEm.isNull(),
              ))
              .getSingleOrNull();
      if (jaTem == null) {
        await banco
            .into(banco.acessosDoPerfil)
            .insertOnConflictUpdate(
              AcessosDoPerfilCompanion.insert(
                perfilId: fica.id,
                colecaoId: a.colecaoId,
                atualizadoEm: Value(momento),
                deletadoEm: const Value(null),
              ),
            );
        mudou++;
      }
    }
    if (acessos.isNotEmpty) {
      await (banco.update(
        banco.acessosDoPerfil,
      )..where((a) => a.perfilId.equals(sai.id) & a.deletadoEm.isNull())).write(
        AcessosDoPerfilCompanion(
          deletadoEm: Value(momento),
          atualizadoEm: Value(momento),
        ),
      );
      mudou += acessos.length;
    }

    mudou += await _passarRegra(sai.id, fica.id, momento);
    mudou += await _passarFundo(sai.id, fica.id, momento);

    await (banco.update(
      banco.perfisDeCrianca,
    )..where((p) => p.id.equals(sai.id))).write(
      PerfisDeCriancaCompanion(
        ativo: const Value(false),
        deletadoEm: Value(momento),
        atualizadoEm: Value(momento),
      ),
    );
    return mudou + 1;
  }

  /// A regra de tempo de [sai] passa para [fica] se [fica] não tem uma, ou
  /// se a de [sai] é mais nova: é a última decisão do pai sobre a criança.
  Future<int> _passarRegra(String sai, String fica, DateTime momento) async {
    Future<RegraDeTempo?> daquele(String perfilId) =>
        (banco.select(banco.regrasDeTempo)..where(
              (r) => r.perfilId.equals(perfilId) & r.deletadoEm.isNull(),
            ))
            .getSingleOrNull();

    final dela = await daquele(sai);
    if (dela == null) return 0;
    final daOutra = await daquele(fica);

    var mudou = 0;
    if (daOutra == null || _maisNova(dela.atualizadoEm, daOutra.atualizadoEm)) {
      // Procura pelo perfil ignorando `deletadoEm`: uma regra apagada
      // continua ocupando o `unique` de `perfilId` (ver
      // `Banco.definirRegraDeTempo`).
      final existente = await (banco.select(
        banco.regrasDeTempo,
      )..where((r) => r.perfilId.equals(fica))).getSingleOrNull();
      final valores = RegrasDeTempoCompanion(
        minutosPorDia: Value(dela.minutosPorDia),
        horaInicio: Value(dela.horaInicio),
        horaFim: Value(dela.horaFim),
        diasSemana: Value(dela.diasSemana),
        videosPorSessao: Value(dela.videosPorSessao),
        atualizadoEm: Value(momento),
        deletadoEm: const Value(null),
      );
      if (existente == null) {
        await banco
            .into(banco.regrasDeTempo)
            .insert(
              valores.copyWith(
                id: Value(const Uuid().v4()),
                perfilId: Value(fica),
              ),
            );
      } else {
        await (banco.update(
          banco.regrasDeTempo,
        )..where((r) => r.id.equals(existente.id))).write(valores);
      }
      mudou++;
    }

    await (banco.update(
      banco.regrasDeTempo,
    )..where((r) => r.id.equals(dela.id))).write(
      RegrasDeTempoCompanion(
        deletadoEm: Value(momento),
        atualizadoEm: Value(momento),
      ),
    );
    return mudou + 1;
  }

  /// O fundo, pelo mesmo critério da regra.
  Future<int> _passarFundo(String sai, String fica, DateTime momento) async {
    Future<FundoDoPerfil?> daquele(String perfilId) =>
        (banco.select(banco.fundosDosPerfis)..where(
              (f) => f.perfilId.equals(perfilId) & f.deletadoEm.isNull(),
            ))
            .getSingleOrNull();

    final dela = await daquele(sai);
    if (dela == null) return 0;
    final daOutra = await daquele(fica);

    var mudou = 0;
    if (daOutra == null || _maisNova(dela.atualizadoEm, daOutra.atualizadoEm)) {
      await banco
          .into(banco.fundosDosPerfis)
          .insertOnConflictUpdate(
            FundosDosPerfisCompanion.insert(
              perfilId: fica,
              tema: Value(dela.tema),
              foto: Value(dela.foto),
              usaFoto: Value(dela.usaFoto),
              escolhidoEm: dela.escolhidoEm,
              atualizadoEm: Value(momento),
              deletadoEm: const Value(null),
            ),
          );
      mudou++;
    }
    await (banco.update(
      banco.fundosDosPerfis,
    )..where((f) => f.perfilId.equals(sai))).write(
      FundosDosPerfisCompanion(
        deletadoEm: Value(momento),
        atualizadoEm: Value(momento),
      ),
    );
    return mudou + 1;
  }

  /// Apps liberados, histórico, tempo fora do Burrow e tempo extra: só
  /// deste aparelho, nunca viajam, e por isso cada aparelho passa os seus.
  /// Não conta como mudança de catálogo.
  Future<void> _mudarOQueELocal(String de, String para) async {
    final apps = await (banco.select(
      banco.appsLiberados,
    )..where((a) => a.perfilId.equals(de))).get();
    for (final app in apps) {
      await banco
          .into(banco.appsLiberados)
          .insert(
            AppsLiberadosCompanion.insert(
              perfilId: para,
              pacote: app.pacote,
              liberadoEm: app.liberadoEm,
            ),
            mode: InsertMode.insertOrIgnore,
          );
    }
    if (apps.isNotEmpty) {
      await (banco.delete(
        banco.appsLiberados,
      )..where((a) => a.perfilId.equals(de))).go();
    }

    await (banco.update(banco.eventosDeReproducao)
          ..where((e) => e.perfilId.equals(de)))
        .write(EventosDeReproducaoCompanion(perfilId: Value(para)));
    await (banco.update(banco.extrasDeTempo)
          ..where((e) => e.perfilId.equals(de)))
        .write(ExtrasDeTempoCompanion(perfilId: Value(para)));
    await (banco.update(banco.usosDeApps)..where((u) => u.perfilId.equals(de)))
        .write(UsosDeAppsCompanion(perfilId: Value(para)));
  }

  // --- Categorias ---------------------------------------------------------

  Future<int> _unirColecoes(String familiaId, DateTime momento) async {
    final ativas =
        await (banco.select(banco.colecoes)..where(
              (c) => c.familiaId.equals(familiaId) & c.deletadoEm.isNull(),
            ))
            .get();
    final grupos = <String, List<Colecao>>{};
    for (final c in ativas) {
      grupos.putIfAbsent(chaveDoNome(c.nome), () => []).add(c);
    }

    var mudou = 0;
    for (final grupo in grupos.values) {
      if (grupo.length < 2) continue;
      grupo.sort((a, b) => a.id.compareTo(b.id));
      final fica = grupo.first;
      for (final sai in grupo.skip(1)) {
        mudou += await _juntarColecao(sai, fica, momento);
      }
    }
    return mudou;
  }

  Future<int> _juntarColecao(
    Colecao sai,
    Colecao fica,
    DateTime momento,
  ) async {
    var mudou = 0;

    // Os vídeos: a união. Os que vêm de fora entram depois dos que já
    // estavam, na ordem em que estavam lá.
    final daqui = await (banco.select(
      banco.itensDaColecao,
    )..where((i) => i.colecaoId.equals(fica.id) & i.deletadoEm.isNull())).get();
    final jaTem = {for (final i in daqui) i.videoId};
    var ordem = daqui.fold<int>(0, (m, i) => i.ordem > m ? i.ordem : m);
    final deLa =
        await (banco.select(banco.itensDaColecao)..where(
                (i) => i.colecaoId.equals(sai.id) & i.deletadoEm.isNull(),
              ))
              .get()
          ..sort((a, b) => a.ordem.compareTo(b.ordem));
    for (final item in deLa) {
      if (!jaTem.contains(item.videoId)) {
        await banco
            .into(banco.itensDaColecao)
            .insertOnConflictUpdate(
              ItensDaColecaoCompanion.insert(
                colecaoId: fica.id,
                videoId: item.videoId,
                ordem: Value(++ordem),
                atualizadoEm: Value(momento),
                deletadoEm: const Value(null),
              ),
            );
        mudou++;
      }
    }
    if (deLa.isNotEmpty) {
      await (banco.update(banco.itensDaColecao)
            ..where((i) => i.colecaoId.equals(sai.id) & i.deletadoEm.isNull()))
          .write(
            ItensDaColecaoCompanion(
              deletadoEm: Value(momento),
              atualizadoEm: Value(momento),
            ),
          );
      mudou += deLa.length;
    }

    // Quem podia ver a categoria que sai passa a poder ver a que fica.
    final acessos = await (banco.select(
      banco.acessosDoPerfil,
    )..where((a) => a.colecaoId.equals(sai.id) & a.deletadoEm.isNull())).get();
    for (final a in acessos) {
      await banco
          .into(banco.acessosDoPerfil)
          .insertOnConflictUpdate(
            AcessosDoPerfilCompanion.insert(
              perfilId: a.perfilId,
              colecaoId: fica.id,
              atualizadoEm: Value(momento),
              deletadoEm: const Value(null),
            ),
          );
    }
    if (acessos.isNotEmpty) {
      await (banco.update(banco.acessosDoPerfil)
            ..where((a) => a.colecaoId.equals(sai.id) & a.deletadoEm.isNull()))
          .write(
            AcessosDoPerfilCompanion(
              deletadoEm: Value(momento),
              atualizadoEm: Value(momento),
            ),
          );
      mudou += acessos.length * 2;
    }

    // O que a que fica não tinha: o ícone e o rodízio.
    final completar = ColecoesCompanion(
      icone: fica.icone == null && sai.icone != null
          ? Value(sai.icone)
          : const Value.absent(),
      rodizioPorVez: fica.rodizioPorVez == null && sai.rodizioPorVez != null
          ? Value(sai.rodizioPorVez)
          : const Value.absent(),
      rodizioDia: fica.rodizioPorVez == null && sai.rodizioPorVez != null
          ? Value(sai.rodizioDia)
          : const Value.absent(),
      rodizioDesde: fica.rodizioPorVez == null && sai.rodizioPorVez != null
          ? Value(sai.rodizioDesde)
          : const Value.absent(),
    );
    if (completar.icone.present || completar.rodizioPorVez.present) {
      await (banco.update(banco.colecoes)..where((c) => c.id.equals(fica.id)))
          .write(completar.copyWith(atualizadoEm: Value(momento)));
      mudou++;
    }

    await (banco.update(
      banco.colecoes,
    )..where((c) => c.id.equals(sai.id))).write(
      ColecoesCompanion(
        deletadoEm: Value(momento),
        atualizadoEm: Value(momento),
      ),
    );
    return mudou + 1;
  }
}

/// Sem carimbo nunca é mais nova, como na mescla.
bool _maisNova(DateTime? a, DateTime? b) =>
    a != null && (b == null || a.isAfter(b));
