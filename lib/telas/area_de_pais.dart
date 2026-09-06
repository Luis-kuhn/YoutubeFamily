import 'package:flutter/material.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../dados/banco.dart';
import '../dados/enums.dart';
import '../ingestao/aprovador.dart';
import '../ingestao/cliente_youtube.dart';
import '../ingestao/importador.dart';
import '../kid/cores.dart';
import '../ui/botao_focavel.dart';
import '../ui/campo_de_texto_tv.dart';
import '../ui/escala.dart';
import '../ui/rail_lateral.dart';
import '../ui/shell_paisagem.dart';
import 'colecoes.dart';
import 'perfis.dart';

/// Área de pais — §13.
///
/// Cola links → importa → o pré-voo roda sozinho → vira visível para as
/// crianças. **O pai não aprova nada à mão.**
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
  });

  final Banco banco;
  final String familiaId;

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
  late final ClienteYoutube _cliente;
  late final Importador _importador;
  late final Aprovador _aprovador;
  final _entrada = TextEditingController();
  final _focoDoCampo = FocusNode(debugLabel: 'colar-links');

  List<ItemDaFila> _aprovados = [];
  List<ItemDaFila> _pendentes = [];
  List<ItemDaFila> _naoFoiPossivel = [];

  bool _carregando = true;
  String? _progresso;
  String? _mensagem;

  @override
  void initState() {
    super.initState();
    _cliente = ClienteYoutube();
    _importador = Importador(banco: widget.banco, cliente: _cliente);
    _aprovador = Aprovador(banco: widget.banco);
    _carregar();
  }

  @override
  void dispose() {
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
    if (!mounted) return;
    setState(() {
      _aprovados = aprovados;
      _pendentes = pendentes;
      _naoFoiPossivel = naoFoiPossivel;
      _carregando = false;
    });
  }

  /// Cola em massa: um link ou cinquenta, separados por quebra de linha ou
  /// `;` — §6.2.
  ///
  /// Sempre usa `importarColagem`, mesmo para um link só (é o caso N=1):
  /// dois caminhos separados divergiriam, e este já é o testado.
  Future<void> _adicionar() async {
    final texto = _entrada.text.trim();
    if (texto.isEmpty) return;

    setState(() {
      _mensagem = null;
      _progresso = 'Lendo os links…';
    });

    var lidos = 0;
    var recusados = 0;
    var fonte = false;

    await for (final r in _importador.importarColagem(
      texto,
      familiaId: widget.familiaId,
    )) {
      if (r.importado) {
        lidos++;
      } else {
        recusados++;
        fonte = fonte || r.ehFonte;
      }
      if (!mounted) return;
      setState(() => _progresso = 'Lendo os links… ($lidos)');
    }

    _entrada.clear();
    await _verificarPendentes();
    if (!mounted) return;

    setState(() {
      _mensagem = [
        if (lidos > 0) '$lidos link(s) adicionados.',
        if (recusados > 0) '$recusados não deram certo.',
        if (fonte) 'Canal e playlist ainda não têm tela — cadastre vídeos.',
      ].join(' ');
    });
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
  Future<void> _verificarPendentes() async {
    final fila = await widget.banco.pendentes(widget.familiaId);
    if (fila.isEmpty) {
      if (mounted) setState(() => _progresso = null);
      return;
    }

    for (var i = 0; i < fila.length; i++) {
      if (!mounted) return;
      setState(() => _progresso = 'Verificando ${i + 1} de ${fila.length}…');
      await _aprovador.aprovar(
        video: fila[i].video,
        videoDaFamiliaId: fila[i].permissao.id,
      );
    }

    if (!mounted) return;
    setState(() => _progresso = null);
    await _carregar();
  }

  Future<void> _bloquear(ItemDaFila item) async {
    await _aprovador.bloquear(item.permissao.id);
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
    return ShellPaisagem(
      mostrarNuvens: false,
      rail: [
        ItemDoRail(
          emoji: '🔗',
          rotulo: 'Adicionar',
          ativo: true,
          aoTocar: () => _focoDoCampo.requestFocus(),
        ),
        ItemDoRail(
          emoji: '🗂️',
          rotulo: 'Categorias',
          aoTocar: _abrirCategorias,
        ),
        ItemDoRail(
          emoji: '🙂',
          rotulo: 'Perfis',
          aoTocar: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => TelaPerfis(
                banco: widget.banco,
                familiaId: widget.familiaId,
              ),
            ),
          ),
        ),
        ItemDoRail(
          emoji: '⬅️',
          rotulo: 'Sair',
          aoTocar: () => Navigator.of(context).pop(),
        ),
      ],
      corpo: (context) => Stack(
        children: [
          if (_carregando)
            const Center(child: CircularProgressIndicator())
          else
            _conteudo(context),
          _playerDePreVoo(),
        ],
      ),
    );
  }

  Widget _conteudo(BuildContext context) {
    final escala = Escala.de(context);

    return ListView(
      children: [
        Text(
          'Área de pais',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: escala.t(22),
            color: CoresCrianca.ink,
          ),
        ),
        SizedBox(height: escala.espaco * 0.8),
        _caixaDeLinks(escala),
        if (_progresso != null) _faixa(escala, _progresso!, ocupado: true),
        if (_mensagem != null) _faixa(escala, _mensagem!),
        SizedBox(height: escala.espaco * 1.2),

        _secao(escala, '✅ Liberados', _aprovados.length),
        if (_aprovados.isEmpty)
          _vazio(escala, 'Nada liberado ainda — cole um link aí em cima.'),
        for (final item in _aprovados)
          _LinhaDeVideo(
            item: item,
            acoes: [
              BotaoFocavel(
                compacto: true,
                rotulo: 'Categorias',
                icone: '🗂️',
                cor: Colors.white,
                debugRotulo: 'categorias-${item.video.id}',
                aoAtivar: () => _abrirCategorias(videoId: item.video.id),
              ),
              BotaoFocavel(
                compacto: true,
                rotulo: 'Bloquear',
                icone: '🚫',
                debugRotulo: 'bloquear-${item.video.id}',
                aoAtivar: () => _bloquear(item),
              ),
            ],
          ),

        SizedBox(height: escala.espaco),
        _secao(escala, '⏳ Ainda verificando', _pendentes.length),
        if (_pendentes.isEmpty)
          _vazio(escala, 'Nada parado aqui.')
        else ...[
          _vazio(
            escala,
            'Não deu para confirmar agora (rede ou limite do YouTube). '
            'Não é reprovação — dá para tentar de novo.',
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: BotaoFocavel(
              rotulo: 'Verificar de novo',
              icone: '🔄',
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
                  rotulo: 'Bloquear',
                  icone: '🚫',
                  debugRotulo: 'bloquear-${item.video.id}',
                  aoAtivar: () => _bloquear(item),
                ),
              ],
            ),
        ],

        SizedBox(height: escala.espaco),
        _secao(escala, '🚫 Não foi possível', _naoFoiPossivel.length),
        if (_naoFoiPossivel.isEmpty)
          _vazio(escala, 'Nada caiu aqui até agora.'),
        for (final item in _naoFoiPossivel)
          _LinhaDeVideo(
            item: item,
            selo: item.video.aptidao.rotulo,
            legenda: item.video.motivoInapto,
            acoes: const [],
          ),

        SizedBox(height: escala.espaco * 2),
      ],
    );
  }

  Widget _caixaDeLinks(Escala escala) {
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
            'Cole links do YouTube — pode ser vários de uma vez',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: escala.t(15),
              color: CoresCrianca.ink,
            ),
          ),
          Text(
            'Separe por ponto-e-vírgula ( ; ) ou uma URL por linha.',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: escala.t(12),
              color: CoresCrianca.inkSoft,
            ),
          ),
          SizedBox(height: escala.espaco * 0.6),
          CampoDeTextoTv(
            controlador: _entrada,
            focusNode: _focoDoCampo,
            linhas: 3,
            dica: 'https://youtu.be/… ; https://youtu.be/…',
            debugRotulo: 'colar-links',
            aoConcluir: () => setState(() {}),
          ),
          SizedBox(height: escala.espaco * 0.7),
          Align(
            alignment: Alignment.centerLeft,
            child: BotaoFocavel(
              rotulo: 'Adicionar',
              icone: '➕',
              debugRotulo: 'adicionar',
              aoAtivar: _adicionar,
            ),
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

  Widget _secao(Escala escala, String titulo, int contagem) {
    return Padding(
      padding: EdgeInsets.only(bottom: escala.espaco * 0.5),
      child: Text(
        '$titulo ($contagem)',
        style: TextStyle(
          fontWeight: FontWeight.w800,
          fontSize: escala.t(17),
          color: CoresCrianca.ink,
        ),
      ),
    );
  }

  Widget _vazio(Escala escala, String texto) => Padding(
    padding: EdgeInsets.only(bottom: escala.espaco * 0.6),
    child: Text(
      texto,
      style: TextStyle(
        fontSize: escala.t(13),
        fontWeight: FontWeight.w700,
        color: CoresCrianca.inkSoft,
      ),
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
    this.legenda,
  });

  final ItemDaFila item;
  final List<Widget> acoes;
  final String? selo;
  final String? legenda;

  @override
  Widget build(BuildContext context) {
    final escala = Escala.de(context);
    final video = item.video;

    return Padding(
      padding: EdgeInsets.only(bottom: escala.espaco * 0.6),
      child: Container(
        padding: EdgeInsets.all(escala.espaco * 0.6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(escala.raio * 0.8),
          boxShadow: CoresCrianca.sombra(y: 4, opacidade: 0.1),
        ),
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
                        color: video.aptidao == Aptidao.semEmbed
                            ? CoresCrianca.sunDeep
                            : CoresCrianca.pinkDeep,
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
