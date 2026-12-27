import 'dart:async';

import 'package:drift/drift.dart' show TableUpdate, TableUpdateQuery;
import 'package:flutter/material.dart';

import '../apps/apps_da_crianca.dart';
import '../auth/tela_inicial.dart';
import '../dados/banco.dart';
import '../dados/unir_repetidos.dart';
import '../kid/cores.dart';
import '../kid/grade.dart';
import '../kid/grade_de_apps.dart';
import '../kid/prateleira.dart';
import '../kid/secoes.dart';
import '../kid/temas.dart';
import '../l10n/idioma.dart';
import '../tempo/fora_do_burrow.dart';
import '../ui/escala.dart';
import '../ui/item_focavel.dart';
import '../ui/fofo.dart';
import '../ui/marca.dart';
import '../ui/modo_tv.dart';
import '../ui/shell_paisagem.dart';
import 'reproducao.dart';
import 'temas_da_crianca.dart';
import '../ui/icones.dart';

/// Home do modo criança — §11.2, em prateleiras estilo YouTube TV.
///
/// Uma leitura só da regra de visibilidade (§8): `_carregar()` busca tudo
/// de uma vez, e toda prateleira filtra contra esse conjunto — nenhuma
/// seção monta consulta própria. É o que evita os dois vazamentos que a
/// spec documenta (vídeo bloqueado reaparecendo em "continuar assistindo"
/// ou numa coleção).
///
/// Com apps liberados pelo pai, a home ganha seções, como uma tela inicial
/// de TV: Vídeos, Jogos e Fotos, escolhidas na barra do topo. Seção sem app
/// não aparece — sem app nenhum, a home é só a dos vídeos, como sempre foi.
class HomeCrianca extends StatefulWidget {
  const HomeCrianca({
    super.key,
    required this.banco,
    required this.perfil,
    this.apps = const SemApps(),
    this.fotos = const SemFotos(),
    this.fundo,
  });

  /// O nome da rota desta tela. É por ele que o botão de início acha a home
  /// do perfil aberto quando o Burrow é a tela inicial (`TelaInicial`).
  static const nomeDaRota = 'home-da-crianca';

  final Banco banco;
  final PerfilDeCrianca perfil;

  /// De onde vêm os jogos, a câmera e a galeria liberados para o perfil.
  final FonteDeApps apps;

  /// A galeria, para a foto de fundo que a criança escolhe nos temas.
  final FotosDeFundo fotos;

  /// O fundo do perfil, já lido por quem abriu a home. Nulo, a home lê
  /// sozinha — e até lá mostra o cenário de sempre.
  ///
  /// Vem de fora porque a leitura leva alguns quadros: lida aqui dentro, o
  /// tema da criança apareceria só depois do cenário de sempre, num piscar a
  /// cada vez que ela abrisse o perfil.
  final Fundo? fundo;

  @override
  State<HomeCrianca> createState() => _HomeCriancaState();
}

class _HomeCriancaState extends State<HomeCrianca> with WidgetsBindingObserver {
  /// O perfil aberto. Começa no que a criança escolheu, mas pode virar
  /// outro: uma sincronia que junta perfis repetidos (`UniaoDeRepetidos`)
  /// tira este e deixa o do mesmo nome, e a home segue nele sem a criança
  /// perceber.
  late PerfilDeCrianca _perfil = widget.perfil;

  /// A sincronia (o Drive, ou o celular do pai pedindo "atualize") muda o
  /// banco com a home aberta: vídeos novos, apps liberados, o fundo. A home
  /// ouve as tabelas que mostra e se relê, sem a criança sair e entrar.
  StreamSubscription<Set<TableUpdate>>? _mudancas;
  Timer? _releitura;
  final _tabelasMudadas = <String>{};

  bool _carregando = true;
  List<Video> _todos = [];
  List<Video> _continuar = [];

  /// Segundos onde cada vídeo de [_continuar] parou — a barra dos cards.
  Map<String, int> _ondeParou = const {};
  List<ColecaoComVideos> _colecoes = [];
  List<AppDaCrianca> _apps = const [];
  SecaoDaHome _secao = SecaoDaHome.videos;
  late Fundo _fundo = widget.fundo ?? const FundoPadrao();

  /// A rolagem dos vídeos sobrevive à ida até "Jogos" e à volta: a lista é
  /// reconstruída, e a [PageStorageKey] dela guarda onde a criança estava.
  final _rolagemDosVideos = ScrollController();
  String _busca = '';
  final _entradaBusca = TextEditingController();
  final _focoDaBusca = FocusNode();

  /// O campo de busca está na barra do topo, no lugar da saudação.
  ///
  /// Fechado, a barra mostra só o botão "Buscar": o campo não existe, e
  /// nenhuma seta do controle tropeça nele.
  bool _buscaAberta = false;

  /// Só true entre ativar "Buscar" e o campo perder o foco — e só importa
  /// na TV.
  ///
  /// Sem isto, o `TextField` da busca é um alvo focável o tempo todo, e a
  /// travessia direcional (setas do controle) o acha por estar geometricamente
  /// perto — uma seta caía direto no teclado de tela cheia da Fire OS.
  /// `FocusTraversalGroup` não evita isso: ele só ordena o Tab, não bloqueia
  /// a seta de sair do grupo. `ExcludeFocus` é o mesmo remédio já usado no
  /// player para a WebView — o campo só entra na travessia quando ativado de
  /// propósito. No toque não há seta, e excluir o campo só impediria o dedo
  /// de voltar a ele.
  bool _buscaFocavel = false;

  /// O foco de "Buscar", para poder ser pedido de fora.
  ///
  /// O `debugLabel` é por onde o cão de guarda e os testes identificam o
  /// item.
  final _focoDoBuscar = FocusNode(debugLabel: 'topo-Buscar');

  @override
  void initState() {
    super.initState();
    _carregar();
    // À parte e sem esperar: a fonte de apps fala com o Android, e um canal
    // nativo sem resposta (num widget test, para sempre) não pode segurar os
    // vídeos no "carregando".
    unawaited(_carregarApps());
    if (widget.fundo == null) unawaited(_carregarFundo());
    _focoDaBusca.addListener(_aoMudarFocoDaBusca);
    TelaInicial.toquesComOBurrowNaFrente.addListener(_voltarAoPrincipal);
    WidgetsBinding.instance.addObserver(this);
    ForaDoBurrow.doApp?.entrouNoPerfil(_perfil.id);
    final banco = widget.banco;
    _mudancas = banco
        .tableUpdates(
          TableUpdateQuery.onAllTables([
            banco.videos,
            banco.videosDaFamilia,
            banco.perfisDeCrianca,
            banco.colecoes,
            banco.itensDaColecao,
            banco.acessosDoPerfil,
            banco.fundosDosPerfis,
            banco.appsLiberados,
          ]),
        )
        .listen((mudou) {
          _tabelasMudadas.addAll(mudou.map((u) => u.table));
          // Uma rodada grava muitas linhas: a home se relê uma vez só.
          _releitura?.cancel();
          _releitura = Timer(
            const Duration(milliseconds: 400),
            () => unawaited(_aoMudarOBanco()),
          );
        });
  }

  /// Relê o que mudou. O perfil primeiro: se ele foi juntado a outro, a
  /// home passa para o que ficou e relê tudo.
  Future<void> _aoMudarOBanco() async {
    final tabelas = {..._tabelasMudadas};
    _tabelasMudadas.clear();
    final banco = widget.banco;
    final atual = await (banco.select(
      banco.perfisDeCrianca,
    )..where((p) => p.id.equals(_perfil.id))).getSingleOrNull();
    if (!mounted) return;

    var tudo = false;
    if (atual == null || !atual.ativo || atual.deletadoEm != null) {
      final outro = await UniaoDeRepetidos(banco).substituto(_perfil.id);
      if (!mounted) return;
      if (outro == null) {
        // Apagado de vez (pelo pai, em outro aparelho): de volta à escolha
        // de perfil — mas só com a home na frente, para não tirar a
        // criança do meio de um vídeo.
        if (ModalRoute.of(context)?.isCurrent ?? false) {
          Navigator.of(context).pop();
        }
        return;
      }
      ForaDoBurrow.doApp?.saiuDoPerfil(_perfil.id);
      setState(() => _perfil = outro);
      ForaDoBurrow.doApp?.entrouNoPerfil(outro.id);
      tudo = true;
    } else if (atual != _perfil) {
      // O nome ou a cor mudaram em outro aparelho.
      setState(() => _perfil = atual);
    }

    unawaited(_carregar());
    if (tudo || tabelas.contains(banco.appsLiberados.actualTableName)) {
      unawaited(_carregarApps());
    }
    if (tudo || tabelas.contains(banco.fundosDosPerfis.actualTableName)) {
      unawaited(_carregarFundo());
    }
  }

  @override
  void dispose() {
    unawaited(_mudancas?.cancel());
    _releitura?.cancel();
    TelaInicial.toquesComOBurrowNaFrente.removeListener(_voltarAoPrincipal);
    WidgetsBinding.instance.removeObserver(this);
    ForaDoBurrow.doApp?.saiuDoPerfil(_perfil.id);
    _focoDaBusca.removeListener(_aoMudarFocoDaBusca);
    _entradaBusca.dispose();
    _focoDaBusca.dispose();
    _focoDoBuscar.dispose();
    _rolagemDosVideos.dispose();
    super.dispose();
  }

  Future<void> _carregarApps() async {
    final apps = await widget.apps.liberados(_perfil.id);
    if (!mounted) return;
    setState(() {
      _apps = apps;
      // O pai tirou o último jogo enquanto a criança estava em "Jogos".
      if (!_secoes.contains(_secao)) _secao = SecaoDaHome.videos;
    });
  }

  Future<void> _carregarFundo() async {
    final fundo = await Fundo.doPerfil(widget.banco, _perfil.id, widget.fotos);
    if (!mounted || fundo == _fundo) return;
    setState(() => _fundo = fundo);
  }

  /// Os temas: a criança escolhe o fundo da home dela. Na volta, a home
  /// relê o que ficou gravado.
  Future<void> _abrirTemas() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => TelaDeTemas(
          banco: widget.banco,
          perfil: _perfil,
          fotos: widget.fotos,
        ),
      ),
    );
    if (!mounted) return;
    await _carregarFundo();
  }

  /// As seções com conteúdo. Vídeos sempre: é a home de sempre, e é onde
  /// mora o recado de "ainda não tem vídeo aqui".
  List<SecaoDaHome> get _secoes => [
    SecaoDaHome.videos,
    if (_apps.any((a) => !a.ehDeFotos)) SecaoDaHome.jogos,
    if (_apps.any((a) => a.ehDeFotos)) SecaoDaHome.fotos,
  ];

  void _escolherSecao(SecaoDaHome secao) {
    if (secao == _secao) return;
    setState(() => _secao = secao);
  }

  /// O botão de início com a criança já no Burrow: de volta à página
  /// principal — os vídeos, do começo, sem busca aberta.
  void _voltarAoPrincipal() {
    if (!mounted) return;
    if (_buscaAberta) _fecharBusca();
    if (_secao != SecaoDaHome.videos) {
      setState(() => _secao = SecaoDaHome.videos);
    } else if (_rolagemDosVideos.hasClients) {
      unawaited(
        _rolagemDosVideos.animateTo(
          0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        ),
      );
    }
  }

  /// Abre um jogo, a câmera ou a galeria por cima do Burrow.
  ///
  /// Confere o tempo antes, como o vídeo: a tela pode ter ficado aberta até
  /// a janela de horário fechar, e o tempo de tela vale para o Burrow todo.
  Future<void> _abrirApp(AppDaCrianca app) async {
    final navigator = Navigator.of(context);
    final situacao = await widget.banco.situacaoDeTempo(_perfil.id);
    if (!mounted) return;
    if (situacao.bloqueado) {
      navigator.pop(true);
      return;
    }
    ForaDoBurrow.doApp?.abrindoApp(_perfil.id, app.pacote);
    await widget.apps.abrir(app);
  }

  /// O Burrow saiu da tela: um jogo, os apps recentes, a tela apagando.
  bool _saiuDaTela = false;

  @override
  void didChangeAppLifecycleState(AppLifecycleState estado) {
    switch (estado) {
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        _saiuDaTela = true;
      case AppLifecycleState.resumed:
        if (_saiuDaTela) {
          _saiuDaTela = false;
          unawaited(_conferirTempoNaVolta());
        }
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
        break;
    }
  }

  /// A volta de um jogo: o tempo pode ter acabado lá fora, e é por isso que
  /// `ForaDoBurrow` trouxe o Burrow de volta. Como na volta do vídeo, quem
  /// mostra o recado é o seletor — só com a home na frente; com o vídeo
  /// aberto, o próprio vídeo confere.
  Future<void> _conferirTempoNaVolta() async {
    final situacao = await widget.banco.situacaoDeTempo(_perfil.id);
    if (!mounted || !situacao.bloqueado) return;
    if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;
    Navigator.of(context).pop(true);
  }

  void _aoMudarFocoDaBusca() {
    if (!_focoDaBusca.hasFocus && _buscaFocavel) {
      setState(() => _buscaFocavel = false);
    }
  }

  void _ativarBusca() {
    setState(() {
      _buscaAberta = true;
      _buscaFocavel = true;
    });
    // O campo só passa a existir (e o `ExcludeFocus` só desliga) no rebuild
    // deste setState — pedir foco no mesmo quadro ainda não acha o campo.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _focoDaBusca.requestFocus(),
    );
  }

  void _fecharBusca() {
    _entradaBusca.clear();
    setState(() {
      _busca = '';
      _buscaAberta = false;
      _buscaFocavel = false;
    });
    // Devolve o foco a "Buscar": o "✕" que tinha o foco acabou de sumir, e
    // foco em nó morto é tela que não responde ao controle.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _focoDoBuscar.context != null) {
        _focoDoBuscar.requestFocus();
      }
    });
  }

  Future<void> _carregar() async {
    // Um instante só para as três leituras: na virada do rodízio, à
    // meia-noite do dia de troca, duas leituras com relógios diferentes
    // discordariam sobre quem está na prateleira.
    final agora = DateTime.now();
    final todos = await widget.banco.videosVisiveis(_perfil.id, agora: agora);
    // A regra de visibilidade roda uma vez só, e as duas prateleiras filtram
    // contra o mesmo resultado — é também o que garante que elas concordam.
    final continuar = await widget.banco.continuarAssistindo(
      _perfil.id,
      visiveis: todos,
    );
    final ondeParou = await widget.banco.ondeParou(_perfil.id);
    final colecoes = await widget.banco.colecoesComVideos(
      perfilId: _perfil.id,
      familiaId: _perfil.familiaId,
      visiveis: todos,
      agora: agora,
    );
    if (!mounted) return;
    setState(() {
      _todos = todos;
      _continuar = continuar;
      _ondeParou = ondeParou;
      _colecoes = colecoes;
      _carregando = false;
    });
    _garantirFocoInicial();
  }

  /// Sem isto a tela pode abrir sem NADA focado — e num controle remoto isso
  /// é uma tela morta.
  ///
  /// O `autofocus` mora no primeiro card da primeira prateleira, o que é o
  /// certo quando há conteúdo (é o comportamento de TV: o conteúdo em
  /// primeiro lugar). Só que num aparelho recém-instalado o catálogo está
  /// vazio, não existe prateleira nenhuma, e nenhum `autofocus` dispara:
  /// medido num Fire Stick, a home abria com o foco no escopo da rota e a
  /// primeira seta caía no coelho — a porta dos pais — em vez de no menu.
  ///
  /// Não pode ser `autofocus` em "Buscar": essa decisão precisa do resultado
  /// da consulta ao banco, que só chega alguns quadros depois do primeiro.
  void _garantirFocoInicial() {
    if (_temPrateleira) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _focoDoBuscar.context != null) {
        _focoDoBuscar.requestFocus();
      }
    });
  }

  bool get _temPrateleira =>
      _continuar.isNotEmpty || _colecoes.isNotEmpty || _todos.isNotEmpty;

  /// Vídeos que já aparecem em alguma coleção não se repetem em
  /// "Escolhidos pra você" — senão cada card apareceria duas vezes na tela.
  List<Video> get _semColecao {
    final idsEmColecao = {
      for (final c in _colecoes)
        for (final v in c.videos) v.id,
    };
    return _todos.where((v) => !idsEmColecao.contains(v.id)).toList();
  }

  Future<void> _abrirVideo(List<Video> fila, int indice) async {
    final navigator = Navigator.of(context);
    await navigator.push(
      MaterialPageRoute(
        builder: (_) => TelaDeReproducao(
          banco: widget.banco,
          perfilId: _perfil.id,
          fila: fila,
          indiceInicial: indice,
        ),
      ),
    );
    if (!mounted) return;

    // O tempo pode ter acabado DENTRO do vídeo — §9. Sem reconferir aqui, a
    // criança sai do vídeo bloqueado e continua navegando a home como se
    // nada tivesse acontecido, tocando o card seguinte para descobrir de
    // novo que acabou. Quem mostra o recado é o seletor, que devolve
    // `true` para cá saber que não é uma volta normal.
    final situacao = await widget.banco.situacaoDeTempo(_perfil.id);
    if (!mounted) return;
    if (situacao.bloqueado) {
      navigator.pop(true);
      return;
    }

    // Ao voltar, recarrega: o vídeo pode ter ganhado duração (capturada no
    // pré-voo de outro fluxo) ou entrado em "continuar assistindo".
    _carregar();
  }

  @override
  Widget build(BuildContext context) {
    // Sem rail lateral: num celular deitado ele comia um oitavo da largura
    // para dois botões. "Buscar" e o perfil moram numa barra fina no topo,
    // fora da rolagem — sempre construída, então a seta ↑ a partir da
    // primeira prateleira sempre acha onde cair, como na TV.
    // O "voltar" do Android com a busca aberta fecha a busca, em vez de
    // tirar a criança do perfil no meio de uma procura.
    return PopScope(
      canPop: !_buscaAberta,
      onPopInvokedWithResult: (saiu, _) {
        if (!saiu) _fecharBusca();
      },
      child: _tela(),
    );
  }

  Widget _tela() {
    return ShellPaisagem(
      fundo: FundoDaCrianca(_fundo),
      corpo: (context) {
        final escala = Escala.de(context);
        return FundoEscolhido(
          ativo: _fundo is! FundoPadrao,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _barraDoTopo(escala),
              Expanded(
                child: _carregando
                    ? const Center(child: CircularProgressIndicator())
                    : _conteudo(context),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _conteudo(BuildContext context) {
    final escala = Escala.de(context);
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 180),
      // O padrão centraliza na vertical, e a grade de jogos — mais baixa que
      // a tela — descia para o meio. Esticada, cada seção começa no topo,
      // como os vídeos.
      layoutBuilder: (atual, anteriores) =>
          Stack(fit: StackFit.expand, children: [...anteriores, ?atual]),
      child: KeyedSubtree(
        key: ValueKey(_secao),
        child: switch (_secao) {
          SecaoDaHome.videos => _videos(escala),
          SecaoDaHome.jogos => _secaoDeApps(
            escala,
            titulo: context.textos.homeJogos,
            icone: Icone.jogos,
            apps: [
              for (final a in _apps)
                if (!a.ehDeFotos) a,
            ],
          ),
          SecaoDaHome.fotos => _secaoDeApps(
            escala,
            titulo: context.textos.homeCameraEFotos,
            icone: Icone.fotos,
            apps: [
              for (final a in _apps)
                if (a.ehDeFotos) a,
            ],
          ),
        },
      ),
    );
  }

  Widget _secaoDeApps(
    Escala escala, {
    required String titulo,
    required Icone icone,
    required List<AppDaCrianca> apps,
  }) {
    return SingleChildScrollView(
      padding: EdgeInsets.only(top: escala.espaco * 0.4, bottom: escala.espaco),
      child: GradeDeApps(
        titulo: titulo,
        icone: icone,
        apps: apps,
        recuo: _recuo(escala),
        aoAbrir: (app) => unawaited(_abrirApp(app)),
      ),
    );
  }

  Widget _videos(Escala escala) {
    final buscando = _busca.trim().isNotEmpty;

    return CustomScrollView(
      key: const PageStorageKey('videos'),
      controller: _rolagemDosVideos,
      slivers: [
        SliverToBoxAdapter(child: SizedBox(height: escala.espaco * 0.4)),
        if (buscando)
          SliverToBoxAdapter(child: _resultadosDeBusca(escala))
        else
          ..._prateleiras(escala),
        SliverToBoxAdapter(child: SizedBox(height: escala.espaco)),
      ],
    );
  }

  Widget _barraDoTopo(Escala escala) {
    // A barra tem a altura do alvo da criança: Buscar e o perfil são
    // tocados por ela.
    final altura = escala.alvoDaCrianca;
    final secoes = _secoes;

    return FocusTraversalGroup(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          _recuo(escala),
          escala.espaco * 0.6,
          _recuo(escala),
          escala.espaco * 0.3,
        ),
        child: SizedBox(
          height: altura,
          child: Row(
            children: [
              // O logo abre a barra, como na arte de referência; com a
              // busca aberta, o campo fica com o espaço todo.
              Expanded(
                child: _buscaAberta
                    ? _campoDeBusca(escala, altura)
                    : _logoESecoes(escala, altura, secoes),
              ),
              SizedBox(width: escala.espaco * 0.75),
              // A busca é dos vídeos: em "Jogos" e "Fotos" o botão sai.
              if (!_buscaAberta && _secao == SecaoDaHome.videos) ...[
                PilulaDaCrianca(
                  debugRotulo: 'Buscar',
                  estilo: EstiloDePilula.buscar,
                  icone: Icone.buscar,
                  rotulo: context.textos.homeBuscar,
                  focusNode: _focoDoBuscar,
                  aoAtivar: _ativarBusca,
                ),
                SizedBox(width: escala.espaco * 0.6),
              ],
              // Os temas: só o ícone, como as seções no celular — quem
              // escolhe é a criança, que se guia pelo desenho.
              if (!_buscaAberta) ...[
                Semantics(
                  button: true,
                  label: context.textos.homeTemas,
                  child: PilulaDaCrianca(
                    debugRotulo: 'topo-Temas',
                    estilo: EstiloDePilula.temas,
                    icone: Icone.temas,
                    aoAtivar: () => unawaited(_abrirTemas()),
                  ),
                ),
                SizedBox(width: escala.espaco * 0.6),
              ],
              _ChipDoPerfil(
                perfil: _perfil,
                aoTocar: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// A margem lateral da home. Na TV o shell já põe a do overscan.
  double _recuo(Escala escala) => escala.ehTv ? 0 : escala.espaco;

  /// O logo e, ao lado, as seções. As seções valem mais que o logo: no
  /// celular pequeno, se nem os ícones delas couberem com a cabaninha do
  /// lado, o logo sai.
  Widget _logoESecoes(Escala escala, double altura, List<SecaoDaHome> secoes) {
    final vao = escala.espaco * 0.7;
    if (secoes.length < 2) {
      return Row(
        children: [
          _logo(escala, altura, comNome: true),
          SizedBox(width: vao),
        ],
      );
    }
    return LayoutBuilder(
      builder: (context, restricoes) {
        final comNome = _larga(context);
        final logo =
            altura *
            0.78 *
            (comNome
                ? Marca.proporcaoDoLogoAdesivo
                : Marca.proporcaoDaCabaninhaAdesivo);
        // Uma seção só com o ícone é uma pílula redonda da altura da barra;
        // a folga cobre o vão entre elas.
        final soOsIcones =
            secoes.length * altura * 1.1 +
            (secoes.length - 1) * escala.espaco * 0.5;
        final cabeLogo = restricoes.maxWidth >= logo + vao + soOsIcones;
        return Row(
          children: [
            if (cabeLogo) ...[
              _logo(escala, altura, comNome: comNome),
              SizedBox(width: vao),
            ],
            Expanded(
              child: SeletorDeSecoes(
                secoes: secoes,
                atual: _secao,
                aoEscolher: _escolherSecao,
              ),
            ),
          ],
        );
      },
    );
  }

  /// O logo do Burrow no começo da barra, no lugar do antigo "Oi, nome!":
  /// o nome da criança já está no chip do perfil, do outro lado, e o "Oi"
  /// solto no canto lia como um título sem tela. É o adesivo (contorno
  /// branco e sombra), que aparece sobre qualquer fundo, do cenário de
  /// sempre ao tema escuro.
  ///
  /// Sem [comNome], só a cabaninha: no celular, com as seções, o nome não
  /// cabe ao lado delas.
  Widget _logo(Escala escala, double altura, {required bool comNome}) {
    return ExcludeFocus(
      child: LogoAdesivo(altura: altura * 0.78, mostrarNome: comNome),
    );
  }

  /// Tela larga o bastante para o logo inteiro ao lado das três seções.
  bool _larga(BuildContext context) => MediaQuery.sizeOf(context).width >= 1000;

  Widget _campoDeBusca(Escala escala, double altura) {
    return Container(
      height: altura,
      padding: EdgeInsetsDirectional.only(start: escala.espaco * 0.9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFA797F5), width: 3),
        boxShadow: CoresCrianca.labio(const Color(0xFF8E7EF0), y: 4),
      ),
      child: Row(
        children: [
          IconeBurrow(
            Icone.buscar,
            tamanho: escala.t(24),
            cor: CoresCrianca.violeta,
          ),
          SizedBox(width: escala.espaco * 0.5),
          Expanded(
            child: ExcludeFocus(
              excluding: ModoTv.ativo.value && !_buscaFocavel,
              child: TextField(
                controller: _entradaBusca,
                focusNode: _focoDaBusca,
                onChanged: (v) => setState(() => _busca = v),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  isDense: true,
                  hintText: context.textos.homeProcurarDica,
                  hintStyle: const TextStyle(
                    color: Color(0xFFA9A1CC),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: escala.t(15),
                  color: CoresCrianca.ink,
                ),
              ),
            ),
          ),
          ItemFocavel(
            debugRotulo: 'fechar-busca',
            aoAtivar: _fecharBusca,
            construir: (context, focado, pressionado) => Container(
              width: altura,
              height: altura,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: focado ? CoresCrianca.tintaPessego : Colors.transparent,
                border: Border.all(
                  color: focado ? CoresCrianca.coral : Colors.transparent,
                  width: 3,
                ),
              ),
              child: IconeBurrow(
                Icone.fechar,
                tamanho: escala.t(28),
                cor: CoresCrianca.violeta,
                rotulo: context.textos.homeFecharBusca,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _resultadosDeBusca(Escala escala) {
    final termo = _busca.trim().toLowerCase();
    final achados = _todos
        .where((v) => v.titulo.toLowerCase().contains(termo))
        .toList();

    if (achados.isEmpty) {
      return Padding(
        padding: EdgeInsets.fromLTRB(
          _recuo(escala),
          escala.espaco,
          _recuo(escala),
          0,
        ),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: PlaquinhaDoTitulo(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Text(
              context.textos.homeNadaEncontrado,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: escala.t(14),
                color: CoresCrianca.inkSoft,
              ),
            ),
          ),
        ),
      );
    }

    return Prateleira(
      titulo: context.textos.homeResultados,
      icone: FichaDeIcone(
        Icone.buscar,
        tamanho: escala.t(30),
        cor: CoresCrianca.tintaLavanda,
        corDoGlifo: CoresCrianca.violeta,
      ),
      videos: achados,
      recuo: _recuo(escala),
      onAbrir: _abrirVideo,
    );
  }

  List<Widget> _prateleiras(Escala escala) {
    final secoes = <Widget>[];
    var indiceDeCor = 0;
    var primeira = true;

    void adicionar(
      String titulo,
      List<Video> videos, {
      Set<String> voltaram = const {},
      Map<String, int> ondeParou = const {},
      Widget? icone,
    }) {
      if (videos.isEmpty) return;
      secoes.add(
        Prateleira(
          titulo: titulo,
          icone: icone,
          videos: videos,
          voltaram: voltaram,
          ondeParou: ondeParou,
          indiceDeCor: indiceDeCor,
          autofocusNoPrimeiro: primeira,
          recuo: _recuo(escala),
          onAbrir: _abrirVideo,
        ),
      );
      indiceDeCor += videos.length;
      primeira = false;
    }

    /// O resto do catálogo não é uma prateleira: é tudo que sobrou, e cresce
    /// sem teto. Em fileira horizontal o fim da lista fica a dezenas de
    /// toques de `→` — vira grade, com o número de colunas saindo da largura
    /// da tela.
    void adicionarGrade(String titulo, List<Video> videos, {Widget? icone}) {
      if (videos.isEmpty) return;
      secoes.add(
        GradeDeVideos(
          titulo: titulo,
          icone: icone,
          videos: videos,
          indiceDeCor: indiceDeCor,
          autofocusNoPrimeiro: primeira,
          recuo: _recuo(escala),
          onAbrir: _abrirVideo,
        ),
      );
      indiceDeCor += videos.length;
      primeira = false;
    }

    adicionar(
      context.textos.homeContinuarAssistindo,
      _continuar,
      ondeParou: _ondeParou,
      icone: FichaDeIcone(
        Icone.play,
        tamanho: escala.t(30),
        cor: CoresCrianca.amarelo,
        corDoGlifo: CoresCrianca.violeta,
      ),
    );
    for (final colecao in _colecoes) {
      adicionar(
        colecao.colecao.nome,
        colecao.videos,
        icone: IconeDaCategoria(colecao.colecao.icone, tamanho: escala.t(30)),
        voltaram: colecao.voltaram,
      );
    }
    adicionarGrade(
      context.textos.homeEscolhidosPraVoce,
      _semColecao,
      icone: FichaDeIcone(
        Icone.confirmar,
        tamanho: escala.t(30),
        cor: const Color(0xFF6FCCAA),
        corDoGlifo: Colors.white,
      ),
    );

    if (secoes.isEmpty) {
      return [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.only(top: escala.espaco * 2),
            child: Column(
              children: [
                Cabaninha(altura: escala.t(64)),
                SizedBox(height: escala.espaco),
                PlaquinhaDoTitulo(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 10,
                  ),
                  child: Column(
                    children: [
                      Text(
                        context.textos.homeSemVideo,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: escala.t(18),
                          color: CoresCrianca.violeta,
                        ),
                      ),
                      SizedBox(height: escala.espaco * 0.3),
                      Text(
                        context.textos.homePecaAdicionar,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: escala.t(14),
                          color: CoresCrianca.inkSoft,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ];
    }

    return secoes.map((s) => SliverToBoxAdapter(child: s)).toList();
  }
}

/// O perfil que está assistindo, no canto da barra — e o caminho de volta
/// para a escolha de perfil.
///
/// Era "🙂 Perfil" no rail: um rosto genérico que não dizia de quem era a
/// tela. Agora é o próprio avatar da criança, na cor dela, como no seletor.
class _ChipDoPerfil extends StatelessWidget {
  const _ChipDoPerfil({required this.perfil, required this.aoTocar});

  final PerfilDeCrianca perfil;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final escala = Escala.de(context);
    // O chip inteiro tem a altura do alvo da criança, como o Buscar.
    final altura = escala.alvoDaCrianca - 12;
    final lado = altura - 14;
    final cor = corDoPerfil(perfil.corTema);

    return ItemFocavel(
      debugRotulo: 'topo-Perfil',
      aoAtivar: aoTocar,
      construir: (context, focado, pressionado) => AnimatedScale(
        duration: const Duration(milliseconds: 120),
        scale: focado ? 1.06 : 1.0,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: focado
                  ? CoresCrianca.coral
                  : CoresCrianca.coral.withValues(alpha: 0),
              width: 3,
            ),
          ),
          child: Fofo(
            height: altura,
            cor: const Color(0xFFF8F6FF),
            corClara: Colors.white,
            borda: const Color(0xFFE6E0FC),
            larguraDaBorda: 3,
            labio: const Color(0xFFD2C9FA),
            alturaDoLabio: pressionado ? 1 : 4,
            brilho: false,
            padding: EdgeInsetsDirectional.fromSTEB(
              escala.espaco * 0.25,
              0,
              escala.espaco * 0.8,
              0,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Fofo(
                      circulo: true,
                      width: lado,
                      height: lado,
                      cor: cor,
                      labio: CoresCrianca.fechado(cor),
                      alturaDoLabio: 2,
                      child: Text(
                        perfil.nome.isEmpty
                            ? '?'
                            : perfil.nome[0].toUpperCase(),
                        style: TextStyle(
                          fontSize: escala.t(17),
                          fontWeight: FontWeight.w900,
                          color: CoresCrianca.letraSobre(cor),
                        ),
                      ),
                    ),
                    PositionedDirectional(
                      end: -lado * 0.18,
                      top: -lado * 0.22,
                      child: EstrelaAdesivo(tamanho: lado * 0.5),
                    ),
                  ],
                ),
                SizedBox(width: escala.espaco * 0.45),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: escala.t(110)),
                  child: Text(
                    perfil.nome,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: escala.t(16),
                      fontWeight: FontWeight.w900,
                      color: CoresCrianca.violeta,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
