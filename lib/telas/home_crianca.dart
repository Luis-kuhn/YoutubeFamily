import 'package:flutter/material.dart';

import '../dados/banco.dart';
import '../kid/cores.dart';
import '../kid/grade.dart';
import '../kid/mascote.dart';
import '../kid/prateleira.dart';
import '../ui/escala.dart';
import '../ui/rail_lateral.dart';
import '../ui/shell_paisagem.dart';
import 'reproducao.dart';

/// Home do modo criança — §11.2, em prateleiras estilo YouTube TV.
///
/// Uma leitura só da regra de visibilidade (§8): `_carregar()` busca tudo
/// de uma vez, e toda prateleira filtra contra esse conjunto — nenhuma
/// seção monta consulta própria. É o que evita os dois vazamentos que a
/// spec documenta (vídeo bloqueado reaparecendo em "continuar assistindo"
/// ou numa coleção).
class HomeCrianca extends StatefulWidget {
  const HomeCrianca({super.key, required this.banco, required this.perfil});

  final Banco banco;
  final PerfilDeCrianca perfil;

  @override
  State<HomeCrianca> createState() => _HomeCriancaState();
}

class _HomeCriancaState extends State<HomeCrianca> {
  bool _carregando = true;
  List<Video> _todos = [];
  List<Video> _continuar = [];
  List<ColecaoComVideos> _colecoes = [];
  String _busca = '';
  final _entradaBusca = TextEditingController();
  final _focoDaBusca = FocusNode();

  /// Só true entre ativar "Buscar" no rail e o campo perder o foco.
  ///
  /// Sem isto, o `TextField` da busca é um alvo focável o tempo todo, e a
  /// travessia direcional (setas do controle) o acha por estar geometricamente
  /// perto do rail — descia uma seta a partir de "Início" e caía direto no
  /// teclado de digitar, sem passar por "Buscar" nem chegar em "Perfil".
  /// `FocusTraversalGroup` não evita isso: ele só ordena o Tab, não bloqueia
  /// a seta de sair do grupo. `ExcludeFocus` é o mesmo remédio já usado no
  /// player para a WebView — o campo só entra na travessia quando ativado de
  /// propósito.
  bool _buscaFocavel = false;

  /// O foco do primeiro item do rail, para poder ser pedido de fora.
  ///
  /// O `debugLabel` tem que casar com o que o [RailLateral] daria sozinho —
  /// é por ele que o cão de guarda e os testes identificam o item.
  final _focoDoRail = FocusNode(debugLabel: 'rail-Buscar');

  @override
  void initState() {
    super.initState();
    _carregar();
    _focoDaBusca.addListener(_aoMudarFocoDaBusca);
  }

  @override
  void dispose() {
    _focoDaBusca.removeListener(_aoMudarFocoDaBusca);
    _entradaBusca.dispose();
    _focoDaBusca.dispose();
    _focoDoRail.dispose();
    super.dispose();
  }

  void _aoMudarFocoDaBusca() {
    if (!_focoDaBusca.hasFocus && _buscaFocavel) {
      setState(() => _buscaFocavel = false);
    }
  }

  void _ativarBusca() {
    setState(() => _buscaFocavel = true);
    // O `ExcludeFocus` só desliga no rebuild deste setState — pedir foco no
    // mesmo quadro ainda acha o campo excluído.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _focoDaBusca.requestFocus(),
    );
  }

  Future<void> _carregar() async {
    final todos = await widget.banco.videosVisiveis(widget.perfil.id);
    // A regra de visibilidade roda uma vez só, e as duas prateleiras filtram
    // contra o mesmo resultado — é também o que garante que elas concordam.
    final continuar = await widget.banco.continuarAssistindo(
      widget.perfil.id,
      visiveis: todos,
    );
    final colecoes = await widget.banco.colecoesComVideos(
      perfilId: widget.perfil.id,
      familiaId: widget.perfil.familiaId,
      visiveis: todos,
    );
    if (!mounted) return;
    setState(() {
      _todos = todos;
      _continuar = continuar;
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
  /// Não pode ser `autofocus` no rail: essa decisão precisa do resultado da
  /// consulta ao banco, que só chega alguns quadros depois do primeiro.
  void _garantirFocoInicial() {
    if (_temPrateleira) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _focoDoRail.context != null) {
        _focoDoRail.requestFocus();
      }
    });
  }

  bool get _temPrateleira =>
      _continuar.isNotEmpty || _colecoes.isNotEmpty || _todos.isNotEmpty;

  /// Vídeos que já aparecem em alguma coleção não se repetem em
  /// "Recomendados" — senão cada card apareceria duas vezes na tela.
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
          perfilId: widget.perfil.id,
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
    final situacao = await widget.banco.situacaoDeTempo(widget.perfil.id);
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
    return ShellPaisagem(
      // Saiu o item "🏠 Início": era `aoTocar: () {}` — um botão que não fazia
      // nada, ocupando o primeiro lugar da travessia e servindo de armadilha
      // de foco justamente onde o controle chega primeiro.
      rail: [
        ItemDoRail(
          emoji: '🔍',
          rotulo: 'Buscar',
          foco: _focoDoRail,
          aoTocar: _ativarBusca,
        ),
        ItemDoRail(
          emoji: '🙂',
          rotulo: 'Perfil',
          aoTocar: () => Navigator.of(context).pop(),
        ),
      ],
      corpo: (context) => _carregando
          ? const Center(child: CircularProgressIndicator())
          : _conteudo(context),
    );
  }

  Widget _conteudo(BuildContext context) {
    final escala = Escala.de(context);
    final buscando = _busca.trim().isNotEmpty;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: _cabecalho(escala)),
        SliverToBoxAdapter(child: SizedBox(height: escala.espaco)),
        if (buscando)
          SliverToBoxAdapter(child: _resultadosDeBusca(escala))
        else
          ..._prateleiras(escala),
        SliverToBoxAdapter(child: SizedBox(height: escala.espaco)),
      ],
    );
  }

  Widget _cabecalho(Escala escala) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Oi, ${widget.perfil.nome}! 🌈',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: escala.t(24),
                        color: CoresCrianca.ink,
                      ),
                    ),
                  ),
                  // Enfeite, e só. A porta dos pais saiu daqui de dentro:
                  // ficava a três toques de distância da criança que está
                  // usando o app, e ao mesmo tempo era invisível para o pai.
                  // Agora ela mora no seletor de perfis, explícita.
                  MascoteAnimado(tamanho: escala.t(64)),
                ],
              ),
              Text(
                'O que vamos assistir hoje?',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: escala.t(13),
                  color: CoresCrianca.inkSoft,
                ),
              ),
              SizedBox(height: escala.espaco * 0.75),
              ExcludeFocus(
                excluding: !_buscaFocavel,
                child: _barraDeBusca(escala),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _barraDeBusca(Escala escala) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: escala.espaco * 1.1),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        boxShadow: CoresCrianca.sombra(y: 6, opacidade: 0.15),
      ),
      child: Row(
        children: [
          Text('🔍', style: TextStyle(fontSize: escala.t(18))),
          SizedBox(width: escala.espaco * 0.6),
          Expanded(
            child: TextField(
              controller: _entradaBusca,
              focusNode: _focoDaBusca,
              onChanged: (v) => setState(() => _busca = v),
              decoration: InputDecoration(
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(
                  vertical: escala.espaco * 0.7,
                ),
                hintText: 'Procurar desenhos, músicas...',
                hintStyle: const TextStyle(
                  color: Color(0xFFC9C2D6),
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: escala.t(14),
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
        padding: EdgeInsets.only(top: escala.espaco),
        child: Text(
          'Nada encontrado — tenta procurar outra coisa!',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: escala.t(14),
            color: CoresCrianca.inkSoft,
          ),
        ),
      );
    }

    return Prateleira(
      titulo: '🔍 Resultados',
      videos: achados,
      onAbrir: _abrirVideo,
    );
  }

  List<Widget> _prateleiras(Escala escala) {
    final secoes = <Widget>[];
    var indiceDeCor = 0;
    var primeira = true;

    void adicionar(String titulo, List<Video> videos) {
      if (videos.isEmpty) return;
      secoes.add(
        Prateleira(
          titulo: titulo,
          videos: videos,
          indiceDeCor: indiceDeCor,
          autofocusNoPrimeiro: primeira,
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
    void adicionarGrade(String titulo, List<Video> videos) {
      if (videos.isEmpty) return;
      secoes.add(
        GradeDeVideos(
          titulo: titulo,
          videos: videos,
          indiceDeCor: indiceDeCor,
          autofocusNoPrimeiro: primeira,
          onAbrir: _abrirVideo,
        ),
      );
      indiceDeCor += videos.length;
      primeira = false;
    }

    adicionar('▶️ Continuar assistindo', _continuar);
    for (final colecao in _colecoes) {
      adicionar(
        '${colecao.colecao.icone ?? emojiColecaoPadrao} ${colecao.colecao.nome}',
        colecao.videos,
      );
    }
    adicionarGrade('✨ Recomendados pra você', _semColecao);

    if (secoes.isEmpty) {
      return [
        SliverToBoxAdapter(
          child: Text(
            'Ainda não tem vídeo aqui. Peça pra um responsável adicionar!',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: escala.t(14),
              color: CoresCrianca.inkSoft,
            ),
          ),
        ),
      ];
    }

    return secoes.map((s) => SliverToBoxAdapter(child: s)).toList();
  }
}
