/// Banco → texto. O lado fácil da troca.
///
/// Fácil porque tudo que é difícil já foi decidido em outro lugar: os nomes
/// das chaves são do `formato.dart`, e o que pode ou não sair está na §1 do
/// plano. **Não existe registro de PIN nem de senha** — o exportador
/// literalmente não sabe serializar essas colunas, e é por construção, não
/// por um `if` que alguém pode remover sem perceber.
library;

import '../dados/banco.dart';
import '../ingestao/cliente_youtube.dart';
import '../tempo/politica_de_tempo.dart';
import 'formato.dart';
import 'partes.dart';

class Exportador {
  const Exportador(this.banco);

  final Banco banco;

  /// Tudo que viaja, na ordem em que o importador prefere receber:
  /// dependências antes de quem depende delas.
  Future<List<Registro>> registros(String familiaId) async {
    final permissoes = await (banco.select(
      banco.videosDaFamilia,
    )..where((f) => f.familiaId.equals(familiaId))).get();

    // O catálogo de vídeos é global (não tem `familiaId`), então sai só o
    // que ESTA família referencia. Exportar a tabela inteira vazaria o
    // catálogo de outra família no dia em que existir mais de uma.
    final idsDeVideo = permissoes.map((p) => p.videoId).toSet();
    final videos = idsDeVideo.isEmpty
        ? <Video>[]
        : await (banco.select(
            banco.videos,
          )..where((v) => v.id.isIn(idsDeVideo))).get();
    final youtubeIdPorId = {for (final v in videos) v.id: v.youtubeId};

    final fontes = await (banco.select(
      banco.fontes,
    )..where((f) => f.familiaId.equals(familiaId))).get();
    final idsDeFonte = fontes.map((f) => f.id).toSet();
    final videosDaFonte = idsDeFonte.isEmpty
        ? <VideoDaFonte>[]
        : await (banco.select(
            banco.videosDaFonte,
          )..where((v) => v.fonteId.isIn(idsDeFonte))).get();

    final perfis = await (banco.select(
      banco.perfisDeCrianca,
    )..where((p) => p.familiaId.equals(familiaId))).get();
    final idsDePerfil = perfis.map((p) => p.id).toSet();

    final colecoes = await (banco.select(
      banco.colecoes,
    )..where((c) => c.familiaId.equals(familiaId))).get();
    final idsDeColecao = colecoes.map((c) => c.id).toSet();

    final itens = idsDeColecao.isEmpty
        ? <ItemDaColecao>[]
        : await (banco.select(
            banco.itensDaColecao,
          )..where((i) => i.colecaoId.isIn(idsDeColecao))).get();

    final acessos = idsDePerfil.isEmpty
        ? <AcessoDoPerfil>[]
        : await (banco.select(
            banco.acessosDoPerfil,
          )..where((a) => a.perfilId.isIn(idsDePerfil))).get();

    final regras = idsDePerfil.isEmpty
        ? <RegraDeTempo>[]
        : await (banco.select(
            banco.regrasDeTempo,
          )..where((r) => r.perfilId.isIn(idsDePerfil))).get();

    final fundos = idsDePerfil.isEmpty
        ? <FundoDoPerfil>[]
        : await (banco.select(
            banco.fundosDosPerfis,
          )..where((f) => f.perfilId.isIn(idsDePerfil))).get();

    return [
      for (final v in videos)
        RegistroDeVideo(
          youtubeId: v.youtubeId,
          titulo: v.titulo,
          // A canônica não vai: dá para derivá-la do id, e é o campo mais
          // longo do arquivo.
          thumbUrl: v.thumbUrl == ClienteYoutube.thumb(v.youtubeId)
              ? null
              : v.thumbUrl,
          duracaoSeg: v.duracaoSeg,
          canalId: v.canalId,
          canalTitulo: v.canalTitulo,
          publicadoEm: v.publicadoEm,
          aptidao: v.aptidao,
          motivoInapto: v.motivoInapto,
          atualizadoEm: v.atualizadoEm,
          deletadoEm: v.deletadoEm,
        ),
      for (final f in fontes)
        RegistroDeFonte(
          id: f.id,
          tipoDeFonte: f.tipo,
          youtubeId: f.youtubeId,
          urlOriginal: f.urlOriginal,
          titulo: f.titulo,
          thumbUrl: f.thumbUrl,
          autoAprovar: f.autoAprovar,
          ativo: f.ativo,
          atualizadoEm: f.atualizadoEm,
          deletadoEm: f.deletadoEm,
        ),
      for (final v in videosDaFonte)
        if (youtubeIdPorId[v.videoId] case final yt?)
          RegistroDeVideoDaFonte(
            fonteId: v.fonteId,
            youtubeId: yt,
            posicao: v.posicao,
            atualizadoEm: v.atualizadoEm,
            deletadoEm: v.deletadoEm,
          ),
      for (final p in permissoes)
        if (youtubeIdPorId[p.videoId] case final yt?)
          RegistroDePermissao(
            youtubeId: yt,
            estado: p.estado,
            origemFonteId: p.origemFonteId,
            aprovadoEm: p.aprovadoEm,
            atualizadoEm: p.atualizadoEm,
            deletadoEm: p.deletadoEm,
          ),
      for (final p in perfis)
        RegistroDePerfil(
          id: p.id,
          nome: p.nome,
          avatar: p.avatar,
          corTema: p.corTema,
          ativo: p.ativo,
          atualizadoEm: p.atualizadoEm,
          deletadoEm: p.deletadoEm,
        ),
      for (final c in colecoes)
        RegistroDeColecao(
          id: c.id,
          nome: c.nome,
          icone: c.icone,
          ordem: c.ordem,
          rodizioPorVez: c.rodizioPorVez,
          rodizioDia: c.rodizioDia,
          rodizioDesde: c.rodizioDesde,
          atualizadoEm: c.atualizadoEm,
          deletadoEm: c.deletadoEm,
        ),
      for (final i in itens)
        if (youtubeIdPorId[i.videoId] case final yt?)
          RegistroDeItemDaColecao(
            colecaoId: i.colecaoId,
            youtubeId: yt,
            ordem: i.ordem,
            atualizadoEm: i.atualizadoEm,
            deletadoEm: i.deletadoEm,
          ),
      for (final a in acessos)
        RegistroDeAcessoDoPerfil(
          perfilId: a.perfilId,
          colecaoId: a.colecaoId,
          atualizadoEm: a.atualizadoEm,
          deletadoEm: a.deletadoEm,
        ),
      for (final r in regras)
        RegistroDeRegraDeTempo(
          id: r.id,
          perfilId: r.perfilId,
          minutosPorDia: r.minutosPorDia,
          horaInicio: r.horaInicio,
          horaFim: r.horaFim,
          diasSemana: PoliticaDeTempo.diasDeCsv(r.diasSemana),
          videosPorSessao: r.videosPorSessao,
          atualizadoEm: r.atualizadoEm,
          deletadoEm: r.deletadoEm,
        ),
      for (final f in fundos)
        RegistroDeFundo(
          perfilId: f.perfilId,
          tema: f.tema,
          foto: f.foto,
          usaFoto: f.usaFoto,
          atualizadoEm: f.atualizadoEm,
          deletadoEm: f.deletadoEm,
        ),
    ];
  }

  /// O arquivo inteiro, em uma parte só — o caminho do `adb push` e do
  /// "salvar arquivo".
  Future<String> texto({
    required String familiaId,
    String? origem,
    DateTime? agora,
  }) async {
    final linhas = (await registros(familiaId)).map(linhaDe).toList();
    return [
      linhaDeCabecalho(
        Cabecalho(
          esquema: banco.schemaVersion,
          gerado: agora ?? DateTime.now(),
          registros: linhas.length,
          soma: somaDe(linhas),
          origem: origem,
        ),
      ),
      ...linhas,
    ].join('\n');
  }

  /// O mesmo catálogo cortado para colar pelo QR da TV — §2.3.
  Future<List<String>> partes({
    required String familiaId,
    required String lote,
    String? origem,
    DateTime? agora,
    int maxPorParte = caracteresPorParteNaTv,
  }) async {
    final linhas = (await registros(familiaId)).map(linhaDe).toList();
    return cortarEmPartes(
      linhas,
      esquema: banco.schemaVersion,
      gerado: agora ?? DateTime.now(),
      lote: lote,
      origem: origem,
      maxPorParte: maxPorParte,
    );
  }
}
