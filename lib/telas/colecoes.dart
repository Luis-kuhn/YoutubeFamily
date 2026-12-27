import 'package:flutter/material.dart';

import '../dados/banco.dart';
import '../kid/cores.dart';
import '../l10n/idioma.dart';
import '../ui/botao_focavel.dart';
import '../ui/cabecalho_dos_pais.dart';
import '../ui/campo_de_texto_tv.dart';
import '../ui/escala.dart';
import '../ui/item_focavel.dart';
import '../ui/shell_paisagem.dart';
import 'adicionar_a_categoria.dart';
import 'rodizio_da_categoria.dart';
import '../ui/icones.dart';

/// Categorias da família — §13.5.
///
/// As tabelas existiam desde o começo e a home da criança já sabia desenhar
/// coleção como prateleira, mas **nada escrevia nelas**: sem esta tela, a
/// prateleira de categoria era um recurso que não podia existir.
///
/// A mesma tela serve para gerenciar e para escolher as categorias de um
/// vídeo ([videoId] não nulo). É a mesma lista com a mesma navegação; o que
/// muda é o que a linha faz. Duas telas quase iguais divergiriam na primeira
/// mudança de layout.
class TelaColecoes extends StatefulWidget {
  const TelaColecoes({
    super.key,
    required this.banco,
    required this.familiaId,
    this.videoId,
  });

  final Banco banco;
  final String familiaId;

  /// Quando presente, a tela vira "em que categorias este vídeo entra?".
  final String? videoId;

  @override
  State<TelaColecoes> createState() => _TelaColecoesState();
}

class _TelaColecoesState extends State<TelaColecoes> {
  /// O que o pai pode escolher — cada um vira uma ficha desenhada
  /// ([IconeDaCategoria]). Grava-se o emoji, que é o formato do banco e do
  /// arquivo de texto da troca de catálogo.
  static final _emojis = IconeDaCategoria.pares.keys.toList();

  final _nome = TextEditingController();
  String _emoji = _emojis.first;
  List<Colecao> _colecoes = [];
  Set<String> _doVideo = {};
  Map<String, int> _quantos = {};
  bool _carregando = true;

  bool get _escolhendo => widget.videoId != null;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  @override
  void dispose() {
    _nome.dispose();
    super.dispose();
  }

  Future<void> _carregar() async {
    final colecoes = await widget.banco.colecoesDaFamilia(widget.familiaId);
    final doVideo = widget.videoId == null
        ? <String>{}
        : await widget.banco.colecoesDoVideo(widget.videoId!);
    final quantos = await widget.banco.quantosPorColecao(widget.familiaId);
    if (!mounted) return;
    setState(() {
      _colecoes = colecoes;
      _doVideo = doVideo;
      _quantos = quantos;
      _carregando = false;
    });
  }

  Future<void> _criar() async {
    final nome = _nome.text.trim();
    if (nome.isEmpty) return;
    await widget.banco.criarColecao(
      familiaId: widget.familiaId,
      nome: nome,
      icone: _emoji,
    );
    _nome.clear();
    await _carregar();
  }

  Future<void> _alternarNoVideo(Colecao colecao) async {
    final dentro = _doVideo.contains(colecao.id);
    if (dentro) {
      await widget.banco.tirarDaColecao(
        colecaoId: colecao.id,
        videoId: widget.videoId!,
      );
    } else {
      await widget.banco.porNaColecao(
        colecaoId: colecao.id,
        videoId: widget.videoId!,
      );
    }
    await _carregar();
  }

  Future<void> _adicionarVideos(Colecao colecao) async {
    await Navigator.of(context).push<int>(
      MaterialPageRoute(
        builder: (_) => TelaAdicionarACategoria(
          banco: widget.banco,
          familiaId: widget.familiaId,
          colecao: colecao,
        ),
      ),
    );
    if (mounted) await _carregar();
  }

  Future<void> _abrirRodizio(Colecao colecao) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => TelaRodizioDaCategoria(
          banco: widget.banco,
          familiaId: widget.familiaId,
          colecaoId: colecao.id,
        ),
      ),
    );
    if (mounted) await _carregar();
  }

  Future<void> _remover(Colecao colecao) async {
    await widget.banco.removerColecao(colecao.id);
    await _carregar();
  }

  @override
  Widget build(BuildContext context) {
    return ShellPaisagem(
      mostrarManchas: false,
      corpo: (context) => _carregando
          ? const Center(child: CircularProgressIndicator())
          : _corpo(context),
    );
  }

  Widget _corpo(BuildContext context) {
    final escala = Escala.de(context);
    final t = context.textos;

    return ListView(
      children: [
        CabecalhoDosPais(
          titulo: _escolhendo ? t.categoriasDesteVideo : t.paisCategorias,
          autofocusNoVoltar: true,
        ),

        // Criar categoria também aqui no modo de escolha: o vídeo que está
        // na mão costuma ser justamente o que revela que falta a categoria.
        _criarCategoria(escala),
        SizedBox(height: escala.espaco * 1.2),

        if (_colecoes.isEmpty)
          Text(
            t.categoriasNenhuma,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: escala.t(14),
              color: CoresCrianca.inkSoft,
            ),
          )
        else
          for (var i = 0; i < _colecoes.length; i++)
            _linha(_colecoes[i], i, escala),
      ],
    );
  }

  Widget _criarCategoria(Escala escala) {
    final t = context.textos;
    return Container(
      padding: EdgeInsets.all(escala.espaco * 0.9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(escala.raio),
        boxShadow: CoresCrianca.sombra(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t.categoriasNova,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: escala.t(15),
              color: CoresCrianca.ink,
            ),
          ),
          SizedBox(height: escala.espaco * 0.6),
          CampoDeTextoTv(
            controlador: _nome,
            dica: t.categoriasNomeDica,
            debugRotulo: 'nome-da-categoria',
            aoConcluir: () => setState(() {}),
          ),
          SizedBox(height: escala.espaco * 0.6),
          Wrap(
            spacing: escala.espaco * 0.4,
            runSpacing: escala.espaco * 0.4,
            children: [for (final e in _emojis) _seletorDeEmoji(e, escala)],
          ),
          SizedBox(height: escala.espaco * 0.7),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: BotaoFocavel(
              rotulo: t.categoriasCriar,
              icone: Icone.mais,
              debugRotulo: 'criar-categoria',
              aoAtivar: _criar,
            ),
          ),
        ],
      ),
    );
  }

  Widget _seletorDeEmoji(String emoji, Escala escala) {
    final escolhido = emoji == _emoji;
    return ItemFocavel(
      debugRotulo: 'emoji-$emoji',
      aoAtivar: () => setState(() => _emoji = emoji),
      construir: (context, focado, pressionado) => AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(escala.t(18)),
          // A escolhida ganha o anel de tinta; o foco, um anel rosa — dá
          // para ver as duas coisas ao mesmo tempo na TV.
          border: Border.all(
            color: escolhido
                ? CoresCrianca.ink
                : focado
                ? CoresCrianca.pinkDeep
                : Colors.transparent,
            width: 3,
          ),
        ),
        child: Opacity(
          opacity: escolhido || focado ? 1 : 0.75,
          child: IconeDaCategoria(emoji, tamanho: escala.t(42)),
        ),
      ),
    );
  }

  Widget _linha(Colecao colecao, int indice, Escala escala) {
    final dentro = _doVideo.contains(colecao.id);
    final t = context.textos;

    return Padding(
      padding: EdgeInsets.only(bottom: escala.espaco * 0.6),
      child: Container(
        padding: EdgeInsets.all(escala.espaco * 0.7),
        decoration: BoxDecoration(
          color: CoresCrianca.pastel(indice).withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(escala.raio),
          boxShadow: CoresCrianca.sombra(y: 4, opacidade: 0.1),
        ),
        child: Row(
          children: [
            IconeDaCategoria(colecao.icone, tamanho: escala.t(40)),
            SizedBox(width: escala.espaco * 0.6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    colecao.nome,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: escala.t(16),
                      color: CoresCrianca.ink,
                    ),
                  ),
                  // Sem a contagem, o pai adiciona um lote, volta e a linha
                  // está igualzinha — parece que não funcionou.
                  Text(
                    [
                      switch (_quantos[colecao.id] ?? 0) {
                        0 => t.categoriasVazia,
                        final n => t.tempoVideos(n),
                      },
                      if (colecao.rodizioPorVez != null)
                        t.categoriasRodizioPorVez(colecao.rodizioPorVez!),
                    ].join(' · '),
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: escala.t(11),
                      color: CoresCrianca.inkSoft,
                    ),
                  ),
                ],
              ),
            ),
            if (_escolhendo)
              BotaoFocavel(
                compacto: true,
                rotulo: dentro ? t.categoriasTirar : t.categoriasPorAqui,
                icone: dentro ? Icone.confirmar : Icone.mais,
                cor: dentro ? CoresCrianca.mintDeep : Colors.white,
                debugRotulo: 'alternar-${colecao.nome}',
                aoAtivar: () => _alternarNoVideo(colecao),
              )
            else ...[
              BotaoFocavel(
                compacto: true,
                rotulo: t.paisAdicionarVideos,
                icone: Icone.mais,
                cor: CoresCrianca.mintDeep,
                debugRotulo: 'adicionar-videos-${colecao.nome}',
                aoAtivar: () => _adicionarVideos(colecao),
              ),
              SizedBox(width: escala.espaco * 0.5),
              BotaoFocavel(
                compacto: true,
                rotulo: t.categoriasRodizio,
                icone: Icone.atualizar,
                cor: colecao.rodizioPorVez != null
                    ? CoresCrianca.sun
                    : Colors.white,
                debugRotulo: 'rodizio-${colecao.nome}',
                aoAtivar: () => _abrirRodizio(colecao),
              ),
              SizedBox(width: escala.espaco * 0.5),
              BotaoFocavel(
                compacto: true,
                rotulo: t.categoriasRemover,
                icone: Icone.lixeira,
                cor: Colors.white,
                debugRotulo: 'remover-${colecao.nome}',
                aoAtivar: () => _remover(colecao),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
