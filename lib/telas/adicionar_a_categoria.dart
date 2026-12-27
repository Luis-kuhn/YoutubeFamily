import 'package:flutter/material.dart';

import '../dados/banco.dart';
import '../kid/cores.dart';
import '../l10n/idioma.dart';
import '../ui/botao_focavel.dart';
import '../ui/escala.dart';
import '../ui/item_focavel.dart';
import '../ui/shell_paisagem.dart';
import '../ui/icones.dart';

/// Encher uma categoria em lote.
///
/// Antes, o único caminho era vídeo por vídeo: abrir o vídeo na área de
/// pais, entrar em Categorias, marcar, voltar — repetido para cada um. Com
/// trinta vídeos importados de um canal, montar uma prateleira era uma
/// tarde de controle remoto.
///
/// Aqui a lista é só dos aprovados **sem categoria nenhuma**: é o que falta
/// organizar. Vídeo que já está em outra categoria continua podendo entrar
/// nesta pela tela do próprio vídeo.
///
/// Devolve, ao sair, quantos vídeos foram adicionados (0 se nenhum).
class TelaAdicionarACategoria extends StatefulWidget {
  const TelaAdicionarACategoria({
    super.key,
    required this.banco,
    required this.familiaId,
    required this.colecao,
  });

  final Banco banco;
  final String familiaId;
  final Colecao colecao;

  @override
  State<TelaAdicionarACategoria> createState() =>
      _TelaAdicionarACategoriaState();
}

class _TelaAdicionarACategoriaState extends State<TelaAdicionarACategoria> {
  List<Video> _videos = [];
  final Set<String> _marcados = {};
  bool _carregando = true;
  bool _salvando = false;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final videos = await widget.banco.videosSemCategoria(widget.familiaId);
    if (!mounted) return;
    setState(() {
      _videos = videos;
      _carregando = false;
    });
  }

  bool get _todosMarcados =>
      _videos.isNotEmpty && _marcados.length == _videos.length;

  void _alternar(Video video) {
    setState(() {
      if (!_marcados.remove(video.id)) _marcados.add(video.id);
    });
  }

  void _alternarTodos() {
    setState(() {
      if (_todosMarcados) {
        _marcados.clear();
      } else {
        _marcados.addAll(_videos.map((v) => v.id));
      }
    });
  }

  Future<void> _adicionar() async {
    if (_marcados.isEmpty || _salvando) return;
    setState(() => _salvando = true);
    // Na ordem da lista, não na ordem em que o pai marcou: o conjunto não
    // guarda ordem e a categoria sairia embaralhada a cada vez.
    final ids = _videos.map((v) => v.id).where(_marcados.contains).toList();
    await widget.banco.porVariosNaColecao(
      colecaoId: widget.colecao.id,
      videoIds: ids,
    );
    if (!mounted) return;
    Navigator.of(context).pop(ids.length);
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
    final colecao = widget.colecao;
    final n = _marcados.length;
    final t = context.textos;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Cabeçalho fixo, fora da rolagem: com a lista longa, o botão de
        // confirmar não pode sumir lá em cima enquanto o pai marca no fim.
        Row(
          children: [
            BotaoFocavel(
              rotulo: t.comumVoltar,
              icone: Icone.voltar,
              cor: Colors.white,
              debugRotulo: 'voltar',
              autofocus: true,
              aoAtivar: () => Navigator.of(context).pop(0),
            ),
            SizedBox(width: escala.espaco),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t.adicionarA(colecao.nome),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: escala.t(22),
                      color: CoresCrianca.ink,
                    ),
                  ),
                  Text(
                    t.adicionarSemCategoria,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: escala.t(12),
                      color: CoresCrianca.inkSoft,
                    ),
                  ),
                ],
              ),
            ),
            if (_videos.isNotEmpty) ...[
              BotaoFocavel(
                rotulo: _todosMarcados
                    ? t.adicionarDesmarcarTodos
                    : t.adicionarMarcarTodos,
                icone: _todosMarcados ? Icone.caixa : Icone.caixaMarcada,
                cor: Colors.white,
                debugRotulo: 'marcar-todos',
                aoAtivar: _alternarTodos,
              ),
              SizedBox(width: escala.espaco * 0.6),
              BotaoFocavel(
                rotulo: n == 0 ? t.paisAdicionar : t.adicionarContagem(n),
                icone: Icone.mais,
                // Apagado enquanto nada está marcado: no controle remoto não
                // há cursor que mostre "desabilitado", só a cor.
                cor: n == 0 ? CoresCrianca.cream : CoresCrianca.mintDeep,
                debugRotulo: 'adicionar-marcados',
                aoAtivar: _adicionar,
              ),
            ],
          ],
        ),
        SizedBox(height: escala.espaco),
        Expanded(
          child: _videos.isEmpty
              ? Center(
                  child: Text(
                    t.adicionarTodosJaEstao,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: escala.t(14),
                      color: CoresCrianca.inkSoft,
                    ),
                  ),
                )
              : ListView(
                  children: [
                    for (final video in _videos) _linha(video, escala),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _linha(Video video, Escala escala) {
    final marcado = _marcados.contains(video.id);

    return Padding(
      padding: EdgeInsets.only(bottom: escala.espaco * 0.6),
      // A linha inteira é o alvo, não uma caixinha no canto: na TV o OK cai
      // onde está o foco, e no celular o dedo acerta a linha toda.
      child: ItemFocavel(
        debugRotulo: 'marcar-${video.id}',
        aoAtivar: () => _alternar(video),
        construir: (context, focado, pressionado) => AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding: EdgeInsets.all(escala.espaco * 0.6),
          decoration: BoxDecoration(
            color: marcado
                ? CoresCrianca.mint.withValues(alpha: 0.7)
                : Colors.white,
            borderRadius: BorderRadius.circular(escala.raio * 0.8),
            border: Border.all(
              color: focado ? CoresCrianca.ink : Colors.transparent,
              width: 3,
            ),
            boxShadow: CoresCrianca.sombra(
              y: pressionado ? 2 : 4,
              opacidade: focado ? 0.22 : 0.1,
            ),
          ),
          child: Row(
            children: [
              IconeBurrow(
                marcado ? Icone.caixaMarcada : Icone.caixa,
                tamanho: escala.t(30),
                cor: marcado ? CoresCrianca.mintDeep : CoresCrianca.inkSoft,
              ),
              SizedBox(width: escala.espaco * 0.6),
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
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
