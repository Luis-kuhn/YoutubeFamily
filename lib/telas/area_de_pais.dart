import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../apps/apps_da_crianca.dart';
import '../apps/apps_do_aparelho.dart';
import '../auth/protecoes_do_aparelho.dart';
import '../auth/tela_inicial.dart';
import '../controle/controle_por_perto.dart';
import '../dados/banco.dart';
import '../dados/enums.dart';
import '../ingestao/aprovador.dart';
import '../ingestao/cliente_youtube.dart';
import '../ingestao/importador.dart';
import '../ingestao/link.dart';
import '../ingestao/recebidos.dart';
import '../ingestao/sincronizador_de_fontes.dart';
import '../kid/cores.dart';
import '../l10n/idioma.dart';
import '../ui/barra_de_abas.dart';
import '../ui/botao_focavel.dart';
import '../ui/cabecalho_dos_pais.dart';
import '../ui/campo_de_texto_tv.dart';
import '../ui/escala.dart';
import '../ui/icones.dart';
import '../ui/marca.dart';
import '../ui/modo_tv.dart';
import '../ui/shell_paisagem.dart';
import 'abas_da_area_de_pais.dart';
import 'colecoes.dart';
import 'controle_por_perto.dart';
import 'este_aparelho.dart';
import 'todos_os_apps.dart';

/// As abas da área dos pais, na ordem em que aparecem.
///
/// Cada uma com um assunto só, e o nome dizendo qual. A [descricao] vai no
/// cabeçalho, embaixo de "Área dos pais", para o pai saber onde está sem
/// precisar adivinhar pelo conteúdo.
///
/// Controle vem primeiro desde 19/12, a pedido do usuário: é a aba que abre,
/// com os aparelhos da família à vista. "Este aparelho" era a tela "À prova
/// de criança", escondida dentro de Controle.
enum AbaDosPais {
  controle(Icone.controle),
  videos(Icone.videos),
  criancas(Icone.perfis),
  esteAparelho(Icone.protecao),
  sincronizar(Icone.nuvem),
  ajustes(Icone.ajustes);

  const AbaDosPais(this.icone);

  final Icone icone;

  String get rotulo {
    final t = Idioma.textos;
    return switch (this) {
      AbaDosPais.controle => t.paisAbaControle,
      AbaDosPais.videos => t.paisAbaVideos,
      AbaDosPais.criancas => t.paisAbaCriancas,
      AbaDosPais.esteAparelho => t.paisAbaEsteAparelho,
      AbaDosPais.sincronizar => t.paisAbaSincronizar,
      AbaDosPais.ajustes => t.paisAbaAjustes,
    };
  }

  String get descricao {
    final t = Idioma.textos;
    return switch (this) {
      AbaDosPais.controle => t.paisAbaControleDescricao,
      AbaDosPais.videos => t.paisAbaVideosDescricao,
      AbaDosPais.criancas => t.paisAbaCriancasDescricao,
      AbaDosPais.esteAparelho => t.paisAbaEsteAparelhoDescricao,
      AbaDosPais.sincronizar => t.paisAbaSincronizarDescricao,
      AbaDosPais.ajustes => t.paisAbaAjustesDescricao,
    };
  }
}

/// As listas da aba Vídeos, cada uma numa tela própria: no celular, uma
/// lista comprida com tudo junto não se lia.
enum ListaDeVideos {
  paraAprovar(Icone.brilho),
  liberados(Icone.confirmar),
  canais(Icone.tv),
  playlists(Icone.playlist);

  const ListaDeVideos(this.icone);

  final Icone icone;

  String get rotulo {
    final t = Idioma.textos;
    return switch (this) {
      ListaDeVideos.paraAprovar => t.paisListaParaAprovar,
      ListaDeVideos.liberados => t.paisLiberados,
      ListaDeVideos.canais => t.paisListaCanais,
      ListaDeVideos.playlists => t.paisListaPlaylists,
    };
  }
}

/// Área de pais — §13.
///
/// Cola links → importa → o pré-voo roda sozinho → vira visível para as
/// crianças. **O pai não aprova nada à mão.**
///
/// Dividida em abas ([AbaDosPais]) desde que ficou confusa: eram onze
/// atalhos no topo, a lista de vídeos inteira embaixo, e um "Ajustes" que
/// misturava senha, Google Drive, controle do tablet e galeria. O pai não
/// sabia o que morava em cada lugar, e pausar o tablet levava quatro toques.
///
/// A tela foi reescrita depois de usar o app num Fire Stick de verdade: os
/// botões eram `GestureDetector` cru, que não é focável, então o controle
/// nunca chegava neles e era **impossível liberar um vídeo**. Tudo que se
/// pode ativar aqui passa por [BotaoFocavel], e todo texto por
/// [CampoDeTextoTv] — ver a explicação do bug do teclado lá.
class AreaDePais extends StatefulWidget {
  const AreaDePais({
    super.key,
    required this.banco,
    required this.familiaId,
    this.superficieDoPreVoo,
    this.caixaDeRecebidos = const CaixaDeRecebidosDoAndroid(),
    this.abaInicial = AbaDosPais.controle,
  });

  final Banco banco;
  final String familiaId;

  /// Onde a tela abre: Controle, com os aparelhos da família à vista.
  final AbaDosPais abaInicial;

  /// Os links que chegaram pelo "Compartilhar" do Android — a seção
  /// "📥 Recebidos". Trocável para o teste, que não tem o canal nativo.
  final CaixaDeRecebidos caixaDeRecebidos;

  /// A superfície que o pré-voo precisa ter montada — nula em produção.
  ///
  /// Existe para o teste poder trocá-la por uma caixa vazia: `webview_flutter`
  /// não tem implementação de plataforma num teste de unidade, e montar o
  /// player de verdade rebenta a árvore antes de qualquer asserção sobre
  /// foco. Sem esta costura não haveria como provar, fora do aparelho, que
  /// o controle alcança "Bloquear" — que é justamente o bug que travou o
  /// produto.
  final Widget? superficieDoPreVoo;

  @override
  State<AreaDePais> createState() => _AreaDePaisState();
}

class _AreaDePaisState extends State<AreaDePais> {
  late AbaDosPais _aba = widget.abaInicial;

  /// A lista da aba Vídeos que o pai escolheu. Nula, a tela escolhe: "Para
  /// aprovar" quando algo espera por ele, "Liberados" quando não.
  ListaDeVideos? _listaEscolhida;

  ListaDeVideos get _lista =>
      _listaEscolhida ??
      (_esperandoVoce > 0
          ? ListaDeVideos.paraAprovar
          : ListaDeVideos.liberados);

  /// O que espera um "sim" do pai na aba Vídeos.
  int get _esperandoVoce => _recebidos.length + _paraRevisar.length;

  /// O que o "Sincronizar" do alto respondeu, embaixo das abas. Some
  /// sozinho, e ao trocar de aba.
  String? _resultadoDaSincronia;
  Timer? _apagarSincronia;

  /// As abas que existem aqui. Na TV não há nada a proteger "neste
  /// aparelho": nem tela inicial, nem trava, nem barra, nem volume.
  List<AbaDosPais> get _abas => [
    for (final aba in AbaDosPais.values)
      if (aba != AbaDosPais.esteAparelho || !ModoTv.ativo.value) aba,
  ];

  late final ClienteYoutube _cliente;
  late final Importador _importador;
  late final Aprovador _aprovador;
  late final SincronizadorDeFontes _sincronizador;
  final _entrada = TextEditingController();
  final _focoDoCampo = FocusNode(debugLabel: 'colar-links');

  List<ItemDaFila> _aprovados = [];
  List<ItemDaFila> _pendentes = [];
  List<ItemDaFila> _naoFoiPossivel = [];
  List<ItemDaFila> _paraRevisar = [];
  List<Fonte> _fontes = [];
  List<ItemRecebido> _recebidos = [];

  /// Títulos que o oEmbed devolveu para recebidos que chegaram sem título,
  /// por URL. Só enfeite: a miniatura já basta para o pai reconhecer.
  final _titulosDosRecebidos = <String, String>{};

  /// Liga enquanto um "Liberar" de recebido lê os links, para um segundo
  /// toque não mandar o mesmo link de novo. Não cobre o pré-voo: depois de
  /// lido, o item já saiu da caixa.
  bool _lendoRecebidos = false;

  /// Com o Burrow como tela inicial, a área dos pais é a única porta para
  /// o resto do aparelho: a Play Store, os ajustes do Android, os outros
  /// apps. Fora disso o pai tem a tela inicial dele, e os atalhos sobram.
  bool _ehATelaInicial = false;
  bool _temLoja = false;

  /// Os apps instalados desde a última visita que o pai ainda não decidiu,
  /// e para quem cada um já foi liberado.
  List<AppDaCrianca> _appsNovos = const [];
  List<PerfilDeCrianca> _perfis = const [];
  final _liberadosPorPerfil = <String, Set<String>>{};

  /// Relê a porta ao voltar da Play Store ou dos ajustes do Android: é aí
  /// que costuma ter app novo para perguntar.
  late final AppLifecycleListener _ciclo;

  bool _carregando = true;
  String? _progresso;
  String? _mensagem;

  /// O recado da aba Este aparelho (a Play Store que não abriu), à parte
  /// do [_mensagem] da aba de vídeos.
  String? _avisoDoAparelho;

  /// Separado de [_progresso] porque roda ao mesmo tempo que ele: a busca
  /// de vídeos novos nos canais começa sozinha ao abrir a tela, e o pai
  /// pode colar um link enquanto ela anda.
  String? _progressoDosCanais;

  /// O pré-voo tem UM player só (ver [Aprovador]), e dois `cueVideoById`
  /// ao mesmo tempo nele se atropelam. Tudo que usa o pré-voo entra nesta
  /// fila, um atrás do outro: o "Liberar" de um vídeo de canal pode chegar
  /// com a verificação dos links colados ainda rodando.
  Future<void> _filaDoPreVoo = Future.value();

  Future<T> _naFilaDoPreVoo<T>(Future<T> Function() tarefa) {
    final resultado = _filaDoPreVoo.then((_) => tarefa());
    _filaDoPreVoo = resultado.then((_) {}, onError: (_) {});
    return resultado;
  }

  /// Não pergunta de novo ao YouTube antes disto: o feed vem com
  /// `Cache-Control: max-age=900`, e entrar e sair da área de pais três
  /// vezes seguidas baixaria o mesmo feed três vezes.
  static const _intervaloDeSync = Duration(minutes: 15);

  @override
  void initState() {
    super.initState();
    _cliente = ClienteYoutube();
    _importador = Importador(banco: widget.banco, cliente: _cliente);
    _aprovador = Aprovador(banco: widget.banco);
    _sincronizador = SincronizadorDeFontes(
      banco: widget.banco,
      cliente: _cliente,
      importador: _importador,
    );
    _carregar().then((_) => _sincronizarCanais());
    // À parte e sem esperar, como os recebidos: vem por canal nativo.
    unawaited(_lerPorta());
    _ciclo = AppLifecycleListener(onResume: () => unawaited(_lerPorta()));
  }

  /// Como estão a tela inicial, a trava e o volume neste aparelho, para o
  /// subtítulo da aba "Este aparelho". `null` até a primeira leitura.
  ProtecoesDoAparelho? _protecoes;

  /// À parte da porta: cada proteção vem de um canal nativo, e num aparelho
  /// (ou teste) em que um deles não responde a porta não pode esperar por ele.
  Future<void> _lerProtecoes() async {
    final protecoes = await ProtecoesDoAparelho.ler();
    if (mounted) setState(() => _protecoes = protecoes);
  }

  Future<void> _lerPorta() async {
    unawaited(_lerProtecoes());
    final ehATelaInicial =
        await TelaInicial.situacao() == SituacaoDaTelaInicial.ligada;
    final temLoja = ehATelaInicial && await AppsDoAparelho.temLoja();
    final novos = ehATelaInicial
        ? await AppsDoAparelho.novos()
        : const <AppDaCrianca>[];
    final perfis = novos.isEmpty
        ? const <PerfilDeCrianca>[]
        : await widget.banco.perfisDaFamilia(widget.familiaId);
    for (final perfil in perfis) {
      _liberadosPorPerfil[perfil.id] = await widget.banco.pacotesLiberados(
        perfil.id,
      );
    }
    if (!mounted) return;
    setState(() {
      _ehATelaInicial = ehATelaInicial;
      _temLoja = temLoja;
      _appsNovos = novos;
      _perfis = perfis;
    });
  }

  Future<void> _abrirPorta(PortaDoAparelho porta) async {
    final abriu = await AppsDoAparelho.abrirComoPai(porta: porta);
    if (!mounted || abriu) return;
    setState(
      () => _avisoDoAparelho = porta == PortaDoAparelho.loja
          ? context.textos.paisAndroidNaoAbriuLoja
          : context.textos.paisAndroidNaoAbriuAjustes,
    );
  }

  Future<void> _alternarAppNovo(
    PerfilDeCrianca perfil,
    AppDaCrianca app,
  ) async {
    final marcados = _liberadosPorPerfil[perfil.id] ?? const <String>{};
    final liberar = !marcados.contains(app.pacote);
    await widget.banco.definirAppLiberado(
      perfilId: perfil.id,
      pacote: app.pacote,
      liberado: liberar,
    );
    if (!mounted) return;
    setState(() {
      _liberadosPorPerfil[perfil.id] = {
        ...marcados.where((p) => p != app.pacote),
        if (liberar) app.pacote,
      };
    });
  }

  /// O pai decidiu: o app sai da seção e não é perguntado de novo. O que
  /// ele liberou continua liberado.
  Future<void> _encerrarAppNovo(AppDaCrianca app) async {
    await AppsDoAparelho.esquecerNovo(app.pacote);
    if (!mounted) return;
    setState(
      () => _appsNovos = [
        for (final a in _appsNovos)
          if (a.pacote != app.pacote) a,
      ],
    );
  }

  @override
  void dispose() {
    _apagarSincronia?.cancel();
    _ciclo.dispose();
    _entrada.dispose();
    _focoDoCampo.dispose();
    _cliente.fechar();
    _aprovador.fechar();
    super.dispose();
  }

  Future<void> _carregar() async {
    final aprovados = await widget.banco.aprovados(widget.familiaId);
    final pendentes = await widget.banco.pendentes(widget.familiaId);
    final naoFoiPossivel = await widget.banco.naoFoiPossivel(widget.familiaId);
    final paraRevisar = await widget.banco.paraRevisar(widget.familiaId);
    final fontes = await widget.banco.fontesDaFamilia(widget.familiaId);
    if (!mounted) return;
    setState(() {
      _aprovados = aprovados;
      _pendentes = pendentes;
      _naoFoiPossivel = naoFoiPossivel;
      _paraRevisar = paraRevisar;
      _fontes = fontes;
      _carregando = false;
    });
    unawaited(_carregarRecebidos());
  }

  /// Fora do [_carregar] de propósito: a caixa vem por canal nativo, e a
  /// tela do catálogo não pode ficar esperando por ela. Num teste de widget
  /// um canal sem handler nunca responde — com a leitura junto, a área de
  /// pais ficaria no carregando para sempre.
  Future<void> _carregarRecebidos() async {
    final recebidos = ItemRecebido.agrupar(await widget.caixaDeRecebidos.ler());
    if (!mounted) return;
    setState(() => _recebidos = recebidos);
    await _buscarTitulosDosRecebidos();
  }

  /// Recebido sem título (o app de origem não mandou assunto) ganha o do
  /// oEmbed. Um por vez, pelo mesmo cliente — o cache dele ainda poupa a
  /// requisição quando o pai liberar.
  Future<void> _buscarTitulosDosRecebidos() async {
    for (final item in _recebidos) {
      final link = item.link;
      if (item.titulo != null || link is! LinkDeVideo) continue;
      if (_titulosDosRecebidos.containsKey(item.url)) continue;
      final r = await _cliente.oembed(link.videoId);
      final titulo = r.dados?.titulo;
      if (!mounted) return;
      if (titulo != null) {
        setState(() => _titulosDosRecebidos[item.url] = titulo);
      }
    }
  }

  /// Cola em massa: um link ou cinquenta, separados por quebra de linha ou
  /// `;` — §6.2.
  ///
  /// Sempre usa `importarColagem`, mesmo para um link só (é o caso N=1):
  /// dois caminhos separados divergiriam, e este já é o testado.
  Future<void> _adicionar() async {
    final texto = _entrada.text.trim();
    if (texto.isEmpty) return;
    await _importarTexto(texto, depoisDeLer: (_) async => _entrada.clear());
  }

  /// O caminho único de entrada no catálogo — a colagem e os recebidos do
  /// "Compartilhar" passam os dois por aqui.
  ///
  /// [depoisDeLer] roda quando os links já viraram catálogo e antes do
  /// pré-voo, que pode levar meio minuto. Recebe as entradas que deram
  /// certo (vídeo importado ou canal seguido): é com elas que os recebidos
  /// saem da caixa, e um link que falhou por rede continua lá para outra
  /// tentativa.
  Future<void> _importarTexto(
    String texto, {
    Future<void> Function(Set<String> certos)? depoisDeLer,
  }) async {
    setState(() {
      _mensagem = null;
      _progresso = context.textos.paisLendoLinks;
    });

    var lidos = 0;
    var recusados = 0;
    final fontes = <String>[];
    final certos = <String>{};

    await for (final r in _importador.importarColagem(
      texto,
      familiaId: widget.familiaId,
    )) {
      // "Deu certo" para a caixa de recebidos é o link ter virado linha no
      // catálogo, em qualquer estado — inclusive reprovado, que já aparece
      // em "Não foi possível" com o motivo. Usar `importado` deixaria o
      // vídeo sem embed preso na caixa para sempre.
      if (r.videoId != null) certos.add(r.entrada);
      if (r.importado) {
        lidos++;
      } else if (r.ehFonte) {
        fontes.add(r.entrada);
      } else {
        recusados++;
      }
      if (!mounted) return;
      setState(() => _progresso = context.textos.paisLendoLinksContagem(lidos));
    }

    var seguidos = 0;
    var naoAchados = 0;
    var novosDosCanais = 0;
    var liberadosSozinhos = 0;
    for (final entrada in fontes) {
      if (!mounted) return;
      setState(() => _progresso = context.textos.paisSeguindoFonte);
      final r = await _sincronizador.cadastrar(
        link: LeitorDeLink.ler(entrada),
        familiaId: widget.familiaId,
        urlOriginal: entrada,
      );
      if (r == null) {
        naoAchados++;
      } else {
        seguidos++;
        certos.add(entrada);
        // Recolar o link de um canal de confiança só o sincroniza, e o que
        // chega dele não espera o pai — dizer "esperando você" mentiria.
        if (r.$1.autoAprovar) {
          liberadosSozinhos += r.$2.novos;
        } else {
          novosDosCanais += r.$2.novos;
        }
      }
    }

    if (!mounted) return;
    if (depoisDeLer != null) await depoisDeLer(certos);
    if (fontes.isNotEmpty || depoisDeLer != null) await _carregar();
    await _verificarPendentes();
    if (!mounted) return;

    final t = context.textos;
    setState(() {
      _mensagem = [
        if (lidos > 0) t.paisLinksAdicionados(lidos),
        if (recusados > 0) t.paisLinksRecusados(recusados),
        if (seguidos > 0) t.paisFontesSeguidas(seguidos, novosDosCanais),
        if (liberadosSozinhos > 0)
          t.paisLiberadosSozinhosContagem(liberadosSozinhos),
        if (naoAchados > 0) t.paisCanaisNaoEncontrados(naoAchados),
      ].join(' ');
    });
  }

  /// Procura vídeos novos nos canais seguidos — §14: "o app de pai
  /// sincroniza ao abrir".
  ///
  /// Não bloqueia a tela: roda por trás, com a própria faixa, e recarrega
  /// as listas no fim. O que chega vai para [Banco.paraRevisar], nunca
  /// direto para as crianças.
  Future<void> _sincronizarCanais() async {
    final agora = DateTime.now();
    final vencidas = [
      for (final f in _fontes)
        if (f.ultimoSyncEm == null ||
            agora.difference(f.ultimoSyncEm!) >= _intervaloDeSync)
          f,
    ];
    if (vencidas.isEmpty) return;

    var novos = 0;
    var deConfianca = 0;
    var falhas = 0;
    for (var i = 0; i < vencidas.length; i++) {
      if (!mounted) return;
      setState(
        () => _progressoDosCanais = vencidas.length == 1
            ? context.textos.paisProcurandoNoCanal
            : context.textos.paisProcurandoNosCanais(i + 1, vencidas.length),
      );
      final r = await _sincronizador.sincronizar(vencidas[i]);
      if (r.ok) {
        novos += r.novos;
        if (vencidas[i].autoAprovar) deConfianca += r.novos;
      } else {
        falhas++;
      }
    }
    if (!mounted) return;
    setState(() => _progressoDosCanais = null);
    await _carregar();
    // O que chegou de canal de confiança está em `pendentes`, e só o
    // pré-voo o leva até as crianças. Só chama quando há o que verificar:
    // a fila vazia zera [_progresso], e isso apagaria a faixa de uma
    // colagem que esteja rodando ao mesmo tempo.
    if (deConfianca > 0) await _verificarPendentes();
    if (!mounted) return;
    if (falhas > 0) {
      setState(() => _mensagem = context.textos.paisYoutubeFalhouCanais);
    } else if (novos > 0 && _mensagem == null) {
      setState(() => _mensagem = context.textos.paisChegaramVideosNovos);
    }
  }

  /// Roda o pré-voo em toda a fila pendente, um atrás do outro.
  ///
  /// É o mesmo caminho do "Verificar de novo": o que precisa de pré-voo é,
  /// por definição, o que está em `pendentes`. Reusa o controller único do
  /// [Aprovador] de propósito — o primeiro pré-voo custa 13-30s (a ponte JS
  /// subindo) e os seguintes ~350ms, então uma colagem de doze vídeos leva
  /// ~34s no total em vez de ~6 minutos.
  ///
  /// Não existe "aprovar à mão": quem colou o link foi o próprio pai. O
  /// pré-voo continua obrigatório porque ele responde outra pergunta — se o
  /// vídeo *consegue* tocar fora do YouTube — e um vídeo com incorporação
  /// desativada apareceria na prateleira e falharia na frente da criança.
  Future<void> _verificarPendentes() =>
      _naFilaDoPreVoo(_verificarPendentesAgora);

  Future<void> _verificarPendentesAgora() async {
    final fila = await widget.banco.pendentes(widget.familiaId);
    if (fila.isEmpty) {
      if (mounted) setState(() => _progresso = null);
      return;
    }

    for (var i = 0; i < fila.length; i++) {
      if (!mounted) return;
      setState(
        () => _progresso = context.textos.paisVerificandoContagem(
          i + 1,
          fila.length,
        ),
      );
      await _aprovador.aprovar(
        video: fila[i].video,
        videoDaFamiliaId: fila[i].permissao.id,
      );
    }

    if (!mounted) return;
    setState(() => _progresso = null);
    await _carregar();
  }

  /// O "sim" do pai a um vídeo que veio de canal.
  ///
  /// Liberar não pula o pré-voo, pelo mesmo motivo de [_verificarPendentes]:
  /// o pai responde se a criança PODE ver; o pré-voo, se o vídeo CONSEGUE
  /// tocar fora do YouTube.
  Future<void> _liberar(ItemDaFila item) async {
    setState(() {
      _mensagem = null;
      _progresso = context.textos.paisVerificandoVideo(item.video.titulo);
    });
    final r = await _naFilaDoPreVoo(
      () => _aprovador.aprovar(
        video: item.video,
        videoDaFamiliaId: item.permissao.id,
      ),
    );
    if (!mounted) return;
    setState(() {
      _progresso = null;
      _mensagem = switch (r.aptidao) {
        Aptidao.ok => null,
        Aptidao.semEmbed ||
        Aptidao.indisponivel => context.textos.paisVideoSemEmbed,
        Aptidao.naoVerificado => context.textos.paisNaoConfirmouTente,
      };
    });
    await _carregar();
  }

  /// O "sim" do pai a links que chegaram pelo "Compartilhar".
  ///
  /// Segue exatamente o caminho da colagem — pré-voo, fila do pré-voo,
  /// "Novos dos canais" para canal e playlist. A diferença é só de onde o
  /// texto veio: quem está aqui dentro passou pelo PIN, e é este toque que
  /// faz do link um pedido de adulto (docs/compartilhar-do-youtube.md, §1).
  Future<void> _liberarRecebidos(List<ItemRecebido> itens) async {
    final validos = [
      for (final i in itens)
        if (!i.recusado) i,
    ];
    if (validos.isEmpty || _lendoRecebidos) return;
    setState(() => _lendoRecebidos = true);
    try {
      await _importarTexto(
        validos.map((i) => i.url).join('\n'),
        depoisDeLer: (certos) async {
          await widget.caixaDeRecebidos.esquecer([
            for (final i in validos)
              if (certos.contains(i.url)) ...i.ids,
          ]);
          if (mounted) setState(() => _lendoRecebidos = false);
        },
      );
    } finally {
      if (mounted && _lendoRecebidos) setState(() => _lendoRecebidos = false);
    }
  }

  /// "Aprovar todos": os links que chegaram pelo "Compartilhar" e os
  /// novos dos canais, de uma vez. Cada um passa pelo mesmo pré-voo do
  /// "Liberar" de um só — o pai responde se a criança PODE ver; o pré-voo,
  /// se o vídeo CONSEGUE tocar fora do YouTube.
  Future<void> _aprovarTodos() async {
    final recebidos = [
      for (final i in _recebidos)
        if (!i.recusado) i,
    ];
    // O que está na tela agora: um canal seguido pelos recebidos pode
    // trazer vídeos novos, e esses esperam o pai olhar.
    final dosCanais = List.of(_paraRevisar);
    if (recebidos.isNotEmpty) await _liberarRecebidos(recebidos);
    if (!mounted || dosCanais.isEmpty) return;
    await _liberarVarios(dosCanais);
  }

  Future<void> _liberarVarios(List<ItemDaFila> itens) async {
    setState(() => _mensagem = null);
    var liberados = 0;
    var naoTocam = 0;
    var naoConfirmados = 0;
    await _naFilaDoPreVoo(() async {
      for (var i = 0; i < itens.length; i++) {
        if (!mounted) return;
        setState(
          () => _progresso = context.textos.paisVerificandoContagem(
            i + 1,
            itens.length,
          ),
        );
        final r = await _aprovador.aprovar(
          video: itens[i].video,
          videoDaFamiliaId: itens[i].permissao.id,
        );
        switch (r.aptidao) {
          case Aptidao.ok:
            liberados++;
          case Aptidao.semEmbed || Aptidao.indisponivel:
            naoTocam++;
          case Aptidao.naoVerificado:
            naoConfirmados++;
        }
      }
    });
    if (!mounted) return;
    final t = context.textos;
    setState(() {
      _progresso = null;
      _mensagem = [
        if (liberados > 0) t.paisAprovadosContagem(liberados),
        if (naoTocam > 0) t.paisNaoTocamContagem(naoTocam),
        if (naoConfirmados > 0) t.paisNaoConfirmouTente,
      ].join(' ');
    });
    await _carregar();
  }

  Future<void> _descartarRecebido(ItemRecebido item) async {
    await widget.caixaDeRecebidos.esquecer(item.ids);
    await _carregar();
  }

  /// "Liberar sozinho o que chegar deste canal" — o canal de confiança.
  Future<void> _alternarConfianca(Fonte fonte) async {
    final confiar = !fonte.autoAprovar;
    await widget.banco.definirAutoAprovar(fonte.id, confiar);
    if (!mounted) return;
    final t = context.textos;
    final nome = fonte.titulo ?? t.paisEsteCanal;
    setState(
      () => _mensagem = confiar
          ? t.paisConfiancaLigada(nome)
          : t.paisConfiancaDesligada(nome),
    );
    await _carregar();
  }

  Future<void> _pararDeSeguir(Fonte fonte) async {
    await widget.banco.pararDeSeguir(fonte.id);
    await _carregar();
  }

  Future<void> _bloquear(ItemDaFila item) async {
    await _aprovador.bloquear(item.permissao.id);
    await _carregar();
  }

  /// "📋 Colar" — o caminho do celular: copiou o link no YouTube, abriu o
  /// Burrow, um toque. Junta ao que já estava na caixa, uma URL por linha.
  Future<void> _colar() async {
    final dados = await Clipboard.getData(Clipboard.kTextPlain);
    final texto = dados?.text?.trim() ?? '';
    if (!mounted) return;
    if (texto.isEmpty) {
      setState(() => _mensagem = context.textos.paisNadaCopiado);
      return;
    }
    final atual = _entrada.text.trim();
    setState(() {
      _mensagem = null;
      _entrada.text = atual.isEmpty ? texto : '$atual\n$texto';
    });
  }

  Future<void> _abrir(Widget tela) async {
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => tela));
    if (!mounted) return;
    // Tela inicial, trava e volume mudam na tela de proteções: o resumo do
    // atalho e a porta do aparelho se releem na volta.
    unawaited(_lerPorta());
    await _carregar();
  }

  Future<void> _abrirCategorias({String? videoId}) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TelaColecoes(
          banco: widget.banco,
          familiaId: widget.familiaId,
          videoId: videoId,
        ),
      ),
    );
    if (mounted) await _carregar();
  }

  @override
  Widget build(BuildContext context) {
    // O cabeçalho e as abas ficam parados no alto; só o conteúdo da aba
    // rola. Assim a troca de aba está sempre a um toque, mesmo lá no fim da
    // lista de vídeos liberados.
    return ShellPaisagem(
      mostrarManchas: false,
      corpo: (context) {
        final escala = Escala.de(context);
        return Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Na TV a tela abre com o foco em "Sair", como as outras
                // telas de pais — sem isso ela abria sem nada focado, e a
                // primeira seta decidia sozinha onde cair.
                CabecalhoDosPais(
                  titulo: context.textos.paisTitulo,
                  subtitulo: _subtitulo,
                  rotuloDeVoltar: context.textos.comumSair,
                  autofocusNoVoltar: true,
                  acao: BotaoDeSincronizar(
                    aoSemDestino: () => _escolherAba(AbaDosPais.sincronizar),
                    aoTerminar: _mostrarSincronia,
                  ),
                ),
                BarraDeAbas(
                  abas: [
                    for (final aba in _abas)
                      Aba(
                        icone: aba.icone,
                        rotulo: aba.rotulo,
                        pendentes: _pendentesDa(aba),
                      ),
                  ],
                  atual: _abas.indexOf(_aba),
                  aoEscolher: (i) => _escolherAba(_abas[i]),
                ),
                SizedBox(height: escala.espaco * 0.3),
                Expanded(child: _conteudoDaAba(escala)),
              ],
            ),
            _playerDePreVoo(),
          ],
        );
      },
    );
  }

  /// O número na bolinha da aba: o que espera uma decisão do pai lá dentro.
  int _pendentesDa(AbaDosPais aba) => switch (aba) {
    AbaDosPais.videos => _esperandoVoce,
    AbaDosPais.esteAparelho => _appsNovos.length,
    _ => 0,
  };

  /// Embaixo de "Área dos pais": o que a aba é. Em "Este aparelho", o que
  /// já está ligado nele, que é a pergunta que o pai traz para lá.
  String get _subtitulo {
    final protecoes = _protecoes;
    if (_aba == AbaDosPais.esteAparelho &&
        protecoes != null &&
        protecoes.algumaDisponivel) {
      return protecoes.subtitulo;
    }
    return _aba.descricao;
  }

  void _escolherAba(AbaDosPais aba) {
    if (aba == _aba) return;
    setState(() {
      _aba = aba;
      _resultadoDaSincronia = null;
    });
  }

  void _mostrarSincronia(String frase) {
    if (frase.isEmpty) return;
    setState(() => _resultadoDaSincronia = frase);
    _apagarSincronia?.cancel();
    _apagarSincronia = Timer(const Duration(seconds: 8), () {
      if (mounted) setState(() => _resultadoDaSincronia = null);
    });
  }

  Widget _conteudoDaAba(Escala escala) {
    if (_aba == AbaDosPais.videos && _carregando) {
      return const Center(child: CircularProgressIndicator());
    }
    final filhos = switch (_aba) {
      AbaDosPais.controle => _abaDoControle(escala),
      AbaDosPais.videos => _abaDeVideos(escala),
      AbaDosPais.criancas => [
        AbaDasCriancas(
          banco: widget.banco,
          familiaId: widget.familiaId,
          abrir: _abrir,
        ),
      ],
      AbaDosPais.esteAparelho => [_abaDoAparelho(escala)],
      AbaDosPais.sincronizar => [
        AbaDeSincronizar(
          banco: widget.banco,
          familiaId: widget.familiaId,
          abrir: _abrir,
        ),
      ],
      AbaDosPais.ajustes => [AbaDeAjustes(banco: widget.banco)],
    };
    // Uma lista por aba (e por lista, em Vídeos), cada uma com a sua chave:
    // a rolagem de uma não vaza para a outra, e voltar para Vídeos volta
    // onde o pai estava.
    return ListView(
      key: PageStorageKey<String>(
        _aba == AbaDosPais.videos ? 'videos-${_lista.name}' : _aba.name,
      ),
      padding: EdgeInsets.only(
        top: escala.espaco * 0.6,
        bottom: escala.espaco * 2,
      ),
      children: [
        if (_resultadoDaSincronia != null) ...[
          _faixa(escala, _resultadoDaSincronia!),
          SizedBox(height: escala.espaco * 0.6),
        ],
        ...filhos,
      ],
    );
  }

  /// A aba "Vídeos": no alto, adicionar vídeos e as categorias; embaixo,
  /// uma lista de cada vez — o que espera o pai, o que está liberado, os
  /// canais e as playlists.
  List<Widget> _abaDeVideos(Escala escala) {
    final lista = _lista;
    return [
      _caixaDeLinks(escala),
      if (_progresso != null) _faixa(escala, _progresso!, ocupado: true),
      if (_progressoDosCanais != null)
        _faixa(escala, _progressoDosCanais!, ocupado: true),
      if (_mensagem != null) _faixa(escala, _mensagem!),
      SizedBox(height: escala.espaco * 0.8),
      BarraDeAbas(
        compacta: true,
        abas: [
          for (final l in ListaDeVideos.values)
            Aba(
              icone: l.icone,
              rotulo: l.rotulo,
              pendentes: l == ListaDeVideos.paraAprovar ? _esperandoVoce : 0,
            ),
        ],
        atual: lista.index,
        aoEscolher: (i) =>
            setState(() => _listaEscolhida = ListaDeVideos.values[i]),
      ),
      SizedBox(height: escala.espaco * 0.4),
      ...switch (lista) {
        ListaDeVideos.paraAprovar => _listaParaAprovar(escala),
        ListaDeVideos.liberados => _listaDeLiberados(escala),
        ListaDeVideos.canais => _listaDeFontes(escala, playlists: false),
        ListaDeVideos.playlists => _listaDeFontes(escala, playlists: true),
      },
    ];
  }

  /// O que espera um "sim" do pai: os links que ele mesmo mandou pelo
  /// "Compartilhar" e o que chegou dos canais. Depois, só informando, o
  /// que ainda está sendo verificado e o que não deu para liberar.
  List<Widget> _listaParaAprovar(Escala escala) {
    final t = context.textos;
    final aprovaveis =
        _recebidos.where((i) => !i.recusado).length + _paraRevisar.length;
    final nada =
        _recebidos.isEmpty &&
        _paraRevisar.isEmpty &&
        _pendentes.isEmpty &&
        _naoFoiPossivel.isEmpty;
    return [
      if (nada) _vazio(escala, t.paisNadaParaAprovar),
      if (aprovaveis > 0)
        Padding(
          padding: EdgeInsets.only(
            top: escala.espaco * 0.4,
            bottom: escala.espaco * 0.2,
          ),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: BotaoFocavel(
              rotulo: t.paisAprovarTodos(aprovaveis),
              icone: Icone.confirmar,
              cor: CoresCrianca.mint,
              debugRotulo: 'aprovar-todos',
              aoAtivar: () => unawaited(_aprovarTodos()),
            ),
          ),
        ),

      // Antes de tudo: é o que o próprio pai mandou de fora, e nada daqui
      // chega às crianças sem um toque dele.
      if (_recebidos.isNotEmpty) ..._secaoDeRecebidos(escala),

      if (_paraRevisar.isNotEmpty) ...[
        _secao(
          escala,
          Icone.brilho,
          t.paisNovosDosCanais,
          _paraRevisar.length,
          explicacao: t.paisNovosDosCanaisExplicacao,
        ),
        for (final item in _paraRevisar)
          _LinhaDeVideo(
            item: item,
            destaque: CoresCrianca.sunDeep,
            acoes: [
              BotaoFocavel(
                compacto: true,
                rotulo: t.paisLiberar,
                icone: Icone.confirmar,
                cor: CoresCrianca.mint,
                debugRotulo: 'liberar-${item.video.id}',
                aoAtivar: () => _liberar(item),
              ),
              BotaoFocavel(
                compacto: true,
                rotulo: t.paisBloquear,
                icone: Icone.bloquear,
                cor: Colors.white,
                debugRotulo: 'bloquear-${item.video.id}',
                aoAtivar: () => _bloquear(item),
              ),
            ],
          ),
      ],

      if (_pendentes.isNotEmpty) ...[
        _secao(
          escala,
          Icone.ampulheta,
          t.paisAindaVerificando,
          _pendentes.length,
          explicacao: t.paisAindaVerificandoExplicacao,
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: BotaoFocavel(
            rotulo: t.paisVerificarDeNovo,
            icone: Icone.atualizar,
            debugRotulo: 'verificar-de-novo',
            aoAtivar: _verificarPendentes,
          ),
        ),
        SizedBox(height: escala.espaco * 0.6),
        for (final item in _pendentes)
          _LinhaDeVideo(
            item: item,
            acoes: [
              BotaoFocavel(
                compacto: true,
                rotulo: t.paisBloquear,
                icone: Icone.bloquear,
                cor: Colors.white,
                debugRotulo: 'bloquear-${item.video.id}',
                aoAtivar: () => _bloquear(item),
              ),
            ],
          ),
      ],

      if (_naoFoiPossivel.isNotEmpty) ...[
        _secao(
          escala,
          Icone.bloquear,
          t.paisNaoFoiPossivel,
          _naoFoiPossivel.length,
          explicacao: t.paisNaoFoiPossivelExplicacao,
        ),
        for (final item in _naoFoiPossivel)
          _LinhaDeVideo(
            item: item,
            selo: item.video.aptidao.descricao,
            legenda: item.video.motivoInapto,
            acoes: const [],
          ),
      ],
    ];
  }

  List<Widget> _listaDeLiberados(Escala escala) {
    final t = context.textos;
    return [
      _secao(
        escala,
        Icone.confirmar,
        t.paisLiberados,
        _aprovados.length,
        explicacao: _aprovados.isEmpty
            ? t.paisLiberadosVazio
            : t.paisLiberadosExplicacao,
      ),
      for (final item in _aprovados)
        _LinhaDeVideo(
          item: item,
          // Para o pai poder rever o que chegou sem ele olhar.
          selo: item.permissao.liberadoSozinho
              ? t.paisSeloLiberadoSozinho
              : null,
          corDoSelo: CoresCrianca.mint,
          acoes: [
            BotaoFocavel(
              compacto: true,
              rotulo: t.paisCategorias,
              icone: Icone.prateleira,
              cor: CoresCrianca.sky,
              debugRotulo: 'categorias-${item.video.id}',
              aoAtivar: () => _abrirCategorias(videoId: item.video.id),
            ),
            BotaoFocavel(
              compacto: true,
              rotulo: t.paisBloquear,
              icone: Icone.bloquear,
              cor: Colors.white,
              debugRotulo: 'bloquear-${item.video.id}',
              aoAtivar: () => _bloquear(item),
            ),
          ],
        ),
    ];
  }

  /// Os canais, ou as playlists, que a família segue.
  List<Widget> _listaDeFontes(Escala escala, {required bool playlists}) {
    final t = context.textos;
    final fontes = [
      for (final f in _fontes)
        if ((f.tipo == TipoDeFonte.playlist) == playlists) f,
    ];
    return [
      _secao(
        escala,
        playlists ? Icone.playlist : Icone.tv,
        playlists ? t.paisListaPlaylists : t.paisListaCanais,
        fontes.length,
        explicacao: fontes.isEmpty
            ? (playlists ? t.paisPlaylistsVazio : t.paisCanaisVazio)
            : t.paisCanaisExplicacao,
      ),
      for (final fonte in fontes)
        _LinhaDeFonte(
          fonte: fonte,
          aoAlternarConfianca: () => _alternarConfianca(fonte),
          aoPararDeSeguir: () => _pararDeSeguir(fonte),
        ),
    ];
  }

  Widget _vazio(Escala escala, String texto) => Padding(
    padding: EdgeInsets.symmetric(vertical: escala.espaco * 0.8),
    child: Text(
      texto,
      style: TextStyle(
        fontWeight: FontWeight.w700,
        fontSize: escala.t(13),
        color: CoresCrianca.inkSoft,
      ),
    ),
  );

  /// A aba "Controle": os tablets da família, cada um com o botão de
  /// pausar e o volume, daqui do celular.
  List<Widget> _abaDoControle(Escala escala) {
    final perto = ControlePorPerto.doApp;
    if (perto != null) return [PainelDoControlePorPerto(controle: perto)];
    return [_vazio(escala, context.textos.paisNadaParaControlar)];
  }

  /// A aba "Este aparelho": as proteções deste aparelho, com os apps novos
  /// em cima (esperam o pai) e, com o Burrow como tela inicial, a porta para
  /// o resto do aparelho dentro do cartão dela.
  Widget _abaDoAparelho(Escala escala) {
    final t = context.textos;
    return AbaEsteAparelho(
      banco: widget.banco,
      aoMudar: () => unawaited(_lerPorta()),
      antes: [
        if (_avisoDoAparelho != null) ...[
          _faixa(escala, _avisoDoAparelho!),
          SizedBox(height: escala.espaco * 0.6),
        ],
        // Também espera o pai: o app que ele acabou de instalar não aparece
        // para ninguém até ele dizer para quem.
        if (_appsNovos.isNotEmpty) ...[
          ..._secaoDeAppsNovos(escala),
          SizedBox(height: escala.espaco * 0.6),
        ],
      ],
      // A porta para o resto do aparelho, só com o Burrow como tela
      // inicial: fora disso o pai tem a tela inicial dele.
      porta: !_ehATelaInicial
          ? null
          // Duas por fileira: dentro do destaque, três cortariam os nomes.
          : GradeDeAtalhos(
              colunas: 2,
              atalhos: [
                if (_temLoja)
                  AtalhoDosPais(
                    icone: Icone.loja,
                    rotulo: t.paisPlayStore,
                    detalhe: t.paisPlayStoreDetalhe,
                    cor: CoresCrianca.mint,
                    aoTocar: () => unawaited(_abrirPorta(PortaDoAparelho.loja)),
                  ),
                AtalhoDosPais(
                  icone: Icone.ajustesDoAndroid,
                  rotulo: t.paisAjustesDoAndroid,
                  detalhe: t.paisAjustesDoAndroidDetalhe,
                  cor: CoresCrianca.contorno,
                  aoTocar: () =>
                      unawaited(_abrirPorta(PortaDoAparelho.ajustes)),
                ),
                AtalhoDosPais(
                  icone: Icone.todosOsApps,
                  rotulo: t.paisTodosOsApps,
                  detalhe: t.paisTodosOsAppsDetalhe,
                  cor: CoresCrianca.sky,
                  aoTocar: () => _abrir(const TelaDeTodosOsApps()),
                ),
              ],
            ),
    );
  }

  List<Widget> _secaoDeAppsNovos(Escala escala) {
    final t = context.textos;
    return [
      _secao(
        escala,
        Icone.jogos,
        t.paisAppsNovos,
        _appsNovos.length,
        explicacao: t.paisAppsNovosExplicacao,
      ),
      for (final app in _appsNovos)
        _LinhaDeAppNovo(
          app: app,
          acoes: [
            for (final perfil in _perfis) _botaoDoPerfil(perfil, app),
            BotaoFocavel(
              compacto: true,
              rotulo:
                  _perfis.any(
                    (p) =>
                        _liberadosPorPerfil[p.id]?.contains(app.pacote) ??
                        false,
                  )
                  ? t.comumPronto
                  : t.paisDeixarEscondido,
              icone: Icone.fechar,
              cor: Colors.white,
              debugRotulo: 'encerrar-novo-${app.pacote}',
              aoAtivar: () => unawaited(_encerrarAppNovo(app)),
            ),
          ],
        ),
    ];
  }

  Widget _botaoDoPerfil(PerfilDeCrianca perfil, AppDaCrianca app) {
    final liberado =
        _liberadosPorPerfil[perfil.id]?.contains(app.pacote) ?? false;
    return BotaoFocavel(
      compacto: true,
      rotulo: liberado
          ? context.textos.paisLiberadoPara(perfil.nome)
          : context.textos.paisLiberarPara(perfil.nome),
      icone: liberado ? Icone.confirmar : Icone.mais,
      cor: liberado ? CoresCrianca.mint : Colors.white,
      debugRotulo: 'novo-${app.pacote}-${perfil.nome}',
      aoAtivar: () => unawaited(_alternarAppNovo(perfil, app)),
    );
  }

  List<Widget> _secaoDeRecebidos(Escala escala) {
    final t = context.textos;
    return [
      _secao(
        escala,
        Icone.receber,
        t.paisRecebidos,
        _recebidos.length,
        explicacao: t.paisRecebidosExplicacao,
      ),
      for (final item in _recebidos)
        _LinhaDeRecebido(
          item: item,
          titulo: item.titulo ?? _titulosDosRecebidos[item.url],
          acoes: [
            if (!item.recusado)
              BotaoFocavel(
                compacto: true,
                rotulo: item.ehFonte ? t.paisSeguir : t.paisLiberar,
                icone: item.ehFonte ? Icone.tv : Icone.confirmar,
                cor: CoresCrianca.mint,
                debugRotulo: 'liberar-recebido-${item.ids.first}',
                aoAtivar: () => _liberarRecebidos([item]),
              ),
            BotaoFocavel(
              compacto: true,
              rotulo: t.paisDescartar,
              icone: Icone.lixeira,
              cor: Colors.white,
              debugRotulo: 'descartar-recebido-${item.ids.first}',
              aoAtivar: () => _descartarRecebido(item),
            ),
          ],
        ),
    ];
  }

  Widget _caixaDeLinks(Escala escala) {
    final t = context.textos;
    final ehTv = ModoTv.ativo.value;

    return CartaoDosPais(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              FichaDeIcone(Icone.mais, tamanho: escala.t(30), sombra: false),
              SizedBox(width: escala.espaco * 0.5),
              Text(
                t.paisAdicionarVideos,
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: escala.t(17),
                  color: CoresCrianca.ink,
                ),
              ),
            ],
          ),
          SizedBox(height: escala.espaco * 0.15),
          Text(
            ehTv ? t.paisColeLinksTv : t.paisColeLinks(Marca.nome),
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: escala.t(12.5),
              height: 1.3,
              color: CoresCrianca.inkSoft,
            ),
          ),
          SizedBox(height: escala.espaco * 0.6),
          CampoDeTextoTv(
            controlador: _entrada,
            focusNode: _focoDoCampo,
            linhas: 3,
            dica: 'https://youtu.be/… ; https://youtu.be/…',
            direcao: TextDirection.ltr,
            debugRotulo: 'colar-links',
            aoConcluir: () => setState(() {}),
          ),
          SizedBox(height: escala.espaco * 0.7),
          Wrap(
            spacing: escala.espaco * 0.6,
            runSpacing: escala.espaco * 0.5,
            children: [
              BotaoFocavel(
                rotulo: t.paisAdicionar,
                icone: Icone.mais,
                debugRotulo: 'adicionar',
                aoAtivar: _adicionar,
              ),
              // A TV não tem área de transferência que valha: lá o link
              // chega digitado ou pelo arquivo de texto (aba Sincronizar).
              if (!ehTv)
                BotaoFocavel(
                  rotulo: t.paisColar,
                  icone: Icone.colar,
                  cor: CoresCrianca.sky,
                  debugRotulo: 'colar',
                  aoAtivar: _colar,
                ),
              // As prateleiras da tela das crianças: cadastrar uma nova e
              // escolher o que vai em cada uma.
              BotaoFocavel(
                rotulo: t.paisCategorias,
                icone: Icone.prateleira,
                cor: Colors.white,
                debugRotulo: 'abrir-categorias',
                aoAtivar: _abrirCategorias,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _faixa(Escala escala, String texto, {bool ocupado = false}) {
    return Container(
      margin: EdgeInsets.only(top: escala.espaco * 0.6),
      padding: EdgeInsets.all(escala.espaco * 0.7),
      decoration: BoxDecoration(
        color: CoresCrianca.grape.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(escala.raio * 0.6),
        border: Border.all(color: CoresCrianca.grapeDeep, width: 1.5),
      ),
      child: Row(
        children: [
          if (ocupado) ...[
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: escala.espaco * 0.6),
          ],
          Expanded(
            child: Text(
              texto,
              style: TextStyle(
                fontSize: escala.t(13),
                fontWeight: FontWeight.w700,
                color: CoresCrianca.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _secao(
    Escala escala,
    Icone icone,
    String titulo,
    int contagem, {
    String? explicacao,
  }) => Padding(
    padding: EdgeInsets.only(top: escala.espaco * 0.6),
    child: TituloDeSecao(
      '$titulo ($contagem)',
      icone: icone,
      explicacao: explicacao,
    ),
  );

  /// O player oculto do pré-voo — sem ISTO, `Aprovador.aprovar` gira até o
  /// teto de espera e nunca confirma nada.
  ///
  /// Achado real, medido no aparelho: `cueVideoById` não faz nada até o
  /// controller estar anexado a um `YoutubePlayer` montado na árvore — é
  /// esse widget que cria a WebView por baixo. 1×1 px e fora da tela, mas
  /// presente.
  ///
  /// `ExcludeFocus` porque é uma platform view: o Flutter envolve a
  /// superfície nativa num `Focus` focável, e se ela ganhasse o foco as
  /// teclas do controle iriam para dentro dela — a tela pararia de responder
  /// sem nada explicando por quê.
  Widget _playerDePreVoo() {
    return Positioned(
      left: -1000,
      top: -1000,
      child: ExcludeFocus(
        child: SizedBox(
          width: 1,
          height: 1,
          child:
              widget.superficieDoPreVoo ??
              YoutubePlayer(
                controller: _aprovador.controller,
                enableFullScreenOnVerticalDrag: false,
                autoFullScreen: false,
                gestureRecognizers: const {},
              ),
        ),
      ),
    );
  }
}

/// Uma linha de vídeo com as ações do pai.
class _LinhaDeVideo extends StatelessWidget {
  const _LinhaDeVideo({
    required this.item,
    required this.acoes,
    this.selo,
    this.corDoSelo,
    this.legenda,
    this.destaque,
  });

  final ItemDaFila item;
  final List<Widget> acoes;
  final String? selo;

  /// Faixa colorida na borda — para o que espera uma decisão do pai.
  final Color? destaque;

  /// Nula, a cor vem da aptidão — o selo de "Não foi possível".
  final Color? corDoSelo;
  final String? legenda;

  @override
  Widget build(BuildContext context) {
    final escala = Escala.de(context);
    final video = item.video;

    return Padding(
      padding: EdgeInsets.only(bottom: escala.espaco * 0.6),
      child: CartaoDosPais(
        destaque: destaque,
        padding: EdgeInsets.all(escala.espaco * 0.55),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(escala.raio * 0.4),
              child: Image.network(
                video.thumbUrl,
                width: escala.t(96),
                height: escala.t(54),
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  width: escala.t(96),
                  height: escala.t(54),
                  color: CoresCrianca.pink.withValues(alpha: 0.3),
                ),
              ),
            ),
            SizedBox(width: escala.espaco * 0.7),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    video.titulo,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: escala.t(14),
                      color: CoresCrianca.ink,
                    ),
                  ),
                  if (video.canalTitulo != null)
                    Text(
                      video.canalTitulo!,
                      style: TextStyle(
                        fontSize: escala.t(11),
                        color: CoresCrianca.inkSoft,
                      ),
                    ),
                  if (selo != null)
                    Container(
                      margin: EdgeInsets.only(top: escala.espaco * 0.25),
                      padding: EdgeInsets.symmetric(
                        horizontal: escala.espaco * 0.5,
                        vertical: escala.espaco * 0.1,
                      ),
                      decoration: BoxDecoration(
                        color:
                            corDoSelo ??
                            (video.aptidao == Aptidao.semEmbed
                                ? CoresCrianca.sunDeep
                                : CoresCrianca.pinkDeep),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        selo!,
                        style: TextStyle(
                          fontSize: escala.t(10),
                          fontWeight: FontWeight.w800,
                          color: CoresCrianca.ink,
                        ),
                      ),
                    ),
                  if (legenda != null)
                    Text(
                      legenda!,
                      style: TextStyle(
                        fontSize: escala.t(11),
                        color: CoresCrianca.inkSoft,
                      ),
                    ),
                ],
              ),
            ),
            for (final acao in acoes) ...[
              SizedBox(width: escala.espaco * 0.4),
              acao,
            ],
          ],
        ),
      ),
    );
  }
}

/// Um link que chegou pelo "Compartilhar" e espera o pai.
class _LinhaDeRecebido extends StatelessWidget {
  const _LinhaDeRecebido({
    required this.item,
    required this.titulo,
    required this.acoes,
  });

  final ItemRecebido item;
  final String? titulo;
  final List<Widget> acoes;

  @override
  Widget build(BuildContext context) {
    final escala = Escala.de(context);
    final largura = escala.t(96);
    final altura = escala.t(54);
    final thumb = item.thumbUrl;

    Widget marcador(Icone icone) => Container(
      width: largura,
      height: altura,
      alignment: Alignment.center,
      color: CoresCrianca.sky.withValues(alpha: 0.4),
      child: IconeBurrow(icone, tamanho: escala.t(26)),
    );

    return Padding(
      padding: EdgeInsets.only(bottom: escala.espaco * 0.6),
      child: CartaoDosPais(
        destaque: CoresCrianca.skyDeep,
        padding: EdgeInsets.all(escala.espaco * 0.55),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(escala.raio * 0.4),
              child: thumb == null
                  ? marcador(item.recusado ? Icone.bloquear : Icone.tv)
                  : Image.network(
                      thumb,
                      width: largura,
                      height: altura,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => marcador(Icone.playlist),
                    ),
            ),
            SizedBox(width: escala.espaco * 0.7),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo ?? item.url,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: escala.t(14),
                      color: CoresCrianca.ink,
                    ),
                  ),
                  Text(
                    item.descricao,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: escala.t(11),
                      color: CoresCrianca.inkSoft,
                    ),
                  ),
                ],
              ),
            ),
            for (final acao in acoes) ...[
              SizedBox(width: escala.espaco * 0.4),
              acao,
            ],
          ],
        ),
      ),
    );
  }
}

/// Um app instalado desde a última visita: o ícone, o nome e a decisão.
class _LinhaDeAppNovo extends StatelessWidget {
  const _LinhaDeAppNovo({required this.app, required this.acoes});

  final AppDaCrianca app;
  final List<Widget> acoes;

  @override
  Widget build(BuildContext context) {
    final escala = Escala.de(context);
    final lado = escala.t(48);
    return Padding(
      padding: EdgeInsets.only(bottom: escala.espaco * 0.6),
      child: CartaoDosPais(
        destaque: CoresCrianca.grape,
        padding: EdgeInsets.all(escala.espaco * 0.55),
        child: Row(
          children: [
            SizedBox(
              width: lado,
              height: lado,
              child: app.icone == null
                  ? FichaDeIcone(Icone.jogos, tamanho: lado, sombra: false)
                  : Image.memory(app.icone!, gaplessPlayback: true),
            ),
            SizedBox(width: escala.espaco * 0.7),
            Expanded(
              child: Text(
                app.nome,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: escala.t(14),
                  color: CoresCrianca.ink,
                ),
              ),
            ),
            // Os botões quebram linha com muitos perfis, em vez de espremer
            // o nome do app até sumir.
            Flexible(
              flex: 3,
              child: Wrap(
                alignment: WrapAlignment.end,
                spacing: escala.espaco * 0.4,
                runSpacing: escala.espaco * 0.4,
                children: acoes,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Um canal ou playlist seguido.
class _LinhaDeFonte extends StatelessWidget {
  const _LinhaDeFonte({
    required this.fonte,
    required this.aoAlternarConfianca,
    required this.aoPararDeSeguir,
  });

  final Fonte fonte;
  final VoidCallback aoAlternarConfianca;
  final VoidCallback aoPararDeSeguir;

  @override
  Widget build(BuildContext context) {
    final escala = Escala.de(context);
    final t = context.textos;
    final tipo = fonte.tipo == TipoDeFonte.playlist
        ? t.paisPlaylist
        : t.paisCanal;

    return Padding(
      padding: EdgeInsets.only(bottom: escala.espaco * 0.6),
      child: CartaoDosPais(
        padding: EdgeInsets.all(escala.espaco * 0.7),
        child: Row(
          children: [
            FichaDeIcone(
              fonte.tipo == TipoDeFonte.playlist ? Icone.playlist : Icone.tv,
              tamanho: escala.t(40),
              sombra: false,
            ),
            SizedBox(width: escala.espaco * 0.7),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    fonte.titulo ?? fonte.youtubeId,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: escala.t(14),
                      color: CoresCrianca.ink,
                    ),
                  ),
                  Text(
                    '$tipo · ${_quando(fonte.ultimoSyncEm)}',
                    style: TextStyle(
                      fontSize: escala.t(11),
                      color: CoresCrianca.inkSoft,
                    ),
                  ),
                  Text(
                    fonte.autoAprovar
                        ? t.paisFonteLiberaSozinho
                        : t.paisFonteVoceRevisa,
                    style: TextStyle(
                      fontSize: escala.t(11),
                      fontWeight: fonte.autoAprovar
                          ? FontWeight.w800
                          : FontWeight.normal,
                      color: CoresCrianca.inkSoft,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: escala.espaco * 0.4),
            // Botão e não `Switch`: tudo aqui precisa ser alcançável pelo
            // controle da TV, e o rótulo diz o que o toque FAZ, como em
            // "Esconder a barra do Android".
            //
            // Empilhados, e não lado a lado: quando nada está logo abaixo,
            // o Flutter desce para o botão mais próximo NA HORIZONTAL, por
            // mais longe que esteja na vertical. Lado a lado, este par
            // começava mais à esquerda que "Liberar"/"Bloquear" das linhas
            // de vídeo, e descer de "Adicionar" pulava "Novos dos canais"
            // inteira até aqui.
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                BotaoFocavel(
                  compacto: true,
                  rotulo: fonte.autoAprovar
                      ? t.paisRevisarAntes
                      : t.paisLiberarSozinho,
                  icone: fonte.autoAprovar ? Icone.olho : Icone.coracao,
                  cor: fonte.autoAprovar ? Colors.white : CoresCrianca.mint,
                  debugRotulo: 'confianca-${fonte.id}',
                  aoAtivar: aoAlternarConfianca,
                ),
                SizedBox(height: escala.espaco * 0.4),
                BotaoFocavel(
                  compacto: true,
                  rotulo: t.paisPararDeSeguir,
                  cor: Colors.white,
                  debugRotulo: 'parar-de-seguir-${fonte.id}',
                  aoAtivar: aoPararDeSeguir,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static String _quando(DateTime? momento) {
    final t = Idioma.textos;
    if (momento == null) return t.paisAindaNaoProcurado;
    final passou = DateTime.now().difference(momento);
    if (passou.inMinutes < 1) return t.paisProcuradoAgora;
    if (passou.inHours < 1) return t.paisProcuradoHaMinutos(passou.inMinutes);
    if (passou.inDays < 1) return t.paisProcuradoHaHoras(passou.inHours);
    return t.paisProcuradoHaDias(passou.inDays);
  }
}
