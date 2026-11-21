import 'package:flutter/material.dart';

import '../dados/banco.dart';
import '../kid/cores.dart';
import '../ui/botao_focavel.dart';
import '../ui/campo_de_texto_tv.dart';
import '../ui/escala.dart';
import '../ui/item_focavel.dart';
import '../ui/shell_paisagem.dart';
import 'adicionar_a_categoria.dart';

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
  static const _emojis = ['🎵', '🎨', '🦁', '🚀', '⚽', '📚', '🧸', '🍎'];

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

  Future<void> _remover(Colecao colecao) async {
    await widget.banco.removerColecao(colecao.id);
    await _carregar();
  }

  @override
  Widget build(BuildContext context) {
    return ShellPaisagem(
      mostrarNuvens: false,
      corpo: (context) => _carregando
          ? const Center(child: CircularProgressIndicator())
          : _corpo(context),
    );
  }

  Widget _corpo(BuildContext context) {
    final escala = Escala.de(context);

    return ListView(
      children: [
        Row(
          children: [
            BotaoFocavel(
              rotulo: 'Voltar',
              icone: '⬅️',
              cor: Colors.white,
              debugRotulo: 'voltar',
              autofocus: true,
              aoAtivar: () => Navigator.of(context).pop(),
            ),
            SizedBox(width: escala.espaco),
            Expanded(
              child: Text(
                _escolhendo ? 'Categorias deste vídeo' : 'Categorias',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: escala.t(22),
                  color: CoresCrianca.ink,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: escala.espaco),

        // Criar categoria também aqui no modo de escolha: o vídeo que está
        // na mão costuma ser justamente o que revela que falta a categoria.
        _criarCategoria(escala),
        SizedBox(height: escala.espaco * 1.2),

        if (_colecoes.isEmpty)
          Text(
            'Nenhuma categoria ainda. Crie a primeira aí em cima.',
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
            'Nova categoria',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: escala.t(15),
              color: CoresCrianca.ink,
            ),
          ),
          SizedBox(height: escala.espaco * 0.6),
          CampoDeTextoTv(
            controlador: _nome,
            dica: 'Nome (ex.: Música)',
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
            alignment: Alignment.centerLeft,
            child: BotaoFocavel(
              rotulo: 'Criar',
              icone: '➕',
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
        width: escala.t(44),
        height: escala.t(44),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: escolhido ? CoresCrianca.pink : CoresCrianca.cream,
          shape: BoxShape.circle,
          border: Border.all(
            color: focado ? CoresCrianca.ink : Colors.transparent,
            width: 3,
          ),
        ),
        child: Text(emoji, style: TextStyle(fontSize: escala.t(20))),
      ),
    );
  }

  Widget _linha(Colecao colecao, int indice, Escala escala) {
    final dentro = _doVideo.contains(colecao.id);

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
            Text(
              colecao.icone ?? emojiColecaoPadrao,
              style: TextStyle(fontSize: escala.t(22)),
            ),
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
                    switch (_quantos[colecao.id] ?? 0) {
                      0 => 'Vazia',
                      1 => '1 vídeo',
                      final n => '$n vídeos',
                    },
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
                rotulo: dentro ? 'Tirar' : 'Pôr aqui',
                icone: dentro ? '✅' : '➕',
                cor: dentro ? CoresCrianca.mintDeep : Colors.white,
                debugRotulo: 'alternar-${colecao.nome}',
                aoAtivar: () => _alternarNoVideo(colecao),
              )
            else ...[
              BotaoFocavel(
                compacto: true,
                rotulo: 'Adicionar vídeos',
                icone: '➕',
                cor: CoresCrianca.mintDeep,
                debugRotulo: 'adicionar-videos-${colecao.nome}',
                aoAtivar: () => _adicionarVideos(colecao),
              ),
              SizedBox(width: escala.espaco * 0.5),
              BotaoFocavel(
                compacto: true,
                rotulo: 'Remover',
                icone: '🗑️',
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
