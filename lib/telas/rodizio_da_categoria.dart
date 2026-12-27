import 'package:flutter/material.dart';

import '../dados/banco.dart';
import '../dados/rodizio.dart';
import '../kid/cores.dart';
import '../l10n/idioma.dart';
import '../ui/botao_focavel.dart';
import '../ui/cabecalho_dos_pais.dart';
import '../ui/escala.dart';
import '../ui/shell_paisagem.dart';
import '../ui/icones.dart';

/// O rodízio de uma categoria — docs/rodizio-automatico.md, §5.1.
///
/// Uma tela própria, e não um bloco dentro da linha da categoria: são
/// quatro grupos de botões, e no controle remoto uma linha que cresce para
/// baixo de repente embaralha a travessia das linhas seguintes.
///
/// Toda escolha é botão, nenhuma é campo numérico: o controle não digita
/// bem, e "8" numa fileira de quatro opções é um toque.
class TelaRodizioDaCategoria extends StatefulWidget {
  const TelaRodizioDaCategoria({
    super.key,
    required this.banco,
    required this.familiaId,
    required this.colecaoId,
    this.relogio = DateTime.now,
  });

  final Banco banco;
  final String familiaId;
  final String colecaoId;

  /// Para o teste fixar o dia — a tela mostra "próxima troca segunda,
  /// 30/11" e precisa concordar com o que a home calcula.
  final DateTime Function() relogio;

  @override
  State<TelaRodizioDaCategoria> createState() => _TelaRodizioDaCategoriaState();
}

class _TelaRodizioDaCategoriaState extends State<TelaRodizioDaCategoria> {
  Colecao? _colecao;
  List<ItemDoRodizio> _itens = [];
  PrateleiraDaSemana? _prateleira;
  bool _carregando = true;

  bool get _ligado => _colecao?.rodizioPorVez != null;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final agora = widget.relogio();
    final colecoes = await widget.banco.colecoesDaFamilia(widget.familiaId);
    final colecao = colecoes.where((c) => c.id == widget.colecaoId).firstOrNull;
    final itens = await widget.banco.itensDoRodizio(
      familiaId: widget.familiaId,
      colecaoId: widget.colecaoId,
    );
    final prateleiras = await widget.banco.prateleirasDoRodizio(
      widget.familiaId,
      agora: agora,
    );
    if (!mounted) return;
    setState(() {
      _colecao = colecao;
      _itens = itens;
      _prateleira = prateleiras[widget.colecaoId];
      _carregando = false;
    });
  }

  Future<void> _definir({int? porVez, int? dia, bool desligar = false}) async {
    await widget.banco.definirRodizio(
      colecaoId: widget.colecaoId,
      porVez: desligar ? null : porVez ?? _colecao?.rodizioPorVez ?? 8,
      dia: dia,
      agora: widget.relogio(),
    );
    await _carregar();
  }

  Future<void> _trocarAgora() async {
    await widget.banco.trocarRodizioAgora(
      widget.colecaoId,
      agora: widget.relogio(),
    );
    await _carregar();
    if (!mounted) return;
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(content: Text(context.textos.rodizioPrateleiraTrocada)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ShellPaisagem(
      mostrarManchas: false,
      corpo: (context) => _carregando
          ? const Center(child: CircularProgressIndicator())
          : _corpo(Escala.de(context)),
    );
  }

  Widget _corpo(Escala escala) {
    final colecao = _colecao;
    final t = context.textos;
    if (colecao == null) {
      return Center(
        child: BotaoFocavel(
          rotulo: t.comumVoltar,
          icone: Icone.voltar,
          autofocus: true,
          aoAtivar: () => Navigator.of(context).pop(),
        ),
      );
    }

    return ListView(
      children: [
        CabecalhoDosPais(
          titulo: t.rodizioTitulo(colecao.nome),
          autofocusNoVoltar: true,
        ),
        Text(
          t.rodizioExplicacao(t.homeSeloVoltou),
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: escala.t(13),
            color: CoresCrianca.inkSoft,
          ),
        ),
        SizedBox(height: escala.espaco),
        _cartao(
          escala,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    t.rodizioMostrarPoucos,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: escala.t(15),
                      color: CoresCrianca.ink,
                    ),
                  ),
                ),
                BotaoFocavel(
                  compacto: true,
                  rotulo: _ligado ? t.driveLigado : t.comumDesligado,
                  icone: _ligado ? Icone.confirmar : Icone.caixa,
                  cor: _ligado ? CoresCrianca.mintDeep : Colors.white,
                  debugRotulo: 'rodizio-ligar',
                  aoAtivar: () => _definir(desligar: _ligado),
                ),
              ],
            ),
            if (_ligado) ...[
              SizedBox(height: escala.espaco * 0.8),
              _rotulo(escala, t.rodizioQuantosAVista),
              Wrap(
                spacing: escala.espaco * 0.4,
                runSpacing: escala.espaco * 0.4,
                children: [
                  for (final n in opcoesDePorVez)
                    BotaoFocavel(
                      compacto: true,
                      rotulo: '$n',
                      cor: colecao.rodizioPorVez == n
                          ? CoresCrianca.mintDeep
                          : Colors.white,
                      debugRotulo: 'rodizio-porvez-$n',
                      aoAtivar: () => _definir(porVez: n),
                    ),
                ],
              ),
              SizedBox(height: escala.espaco * 0.8),
              _rotulo(escala, t.rodizioTrocarToda),
              Wrap(
                spacing: escala.espaco * 0.4,
                runSpacing: escala.espaco * 0.4,
                children: [
                  for (var d = 0; d < 7; d++)
                    BotaoFocavel(
                      compacto: true,
                      rotulo: t.siglaDoDia(d),
                      cor: colecao.rodizioDia == d
                          ? CoresCrianca.mintDeep
                          : Colors.white,
                      debugRotulo: 'rodizio-dia-$d',
                      aoAtivar: () => _definir(dia: d),
                    ),
                ],
              ),
            ],
          ],
        ),
        if (_ligado && _prateleira != null) ...[
          SizedBox(height: escala.espaco),
          _resumo(escala, colecao, _prateleira!),
        ],
        SizedBox(height: escala.espaco),
        _lista(escala),
      ],
    );
  }

  Widget _resumo(Escala escala, Colecao colecao, PrateleiraDaSemana p) {
    final troca = p.proximaTroca;
    final t = context.textos;
    final texto = p.girando
        ? t.rodizioResumoGirando(
            p.aVista.length,
            p.guardados.length,
            t.nomeDoDia(troca.weekday % 7),
            t.diaEMes(troca),
          )
        : t.rodizioResumoParado(
            _itens.where((i) => i.elegivel).length,
            colecao.rodizioPorVez ?? 0,
          );
    return _cartao(
      escala,
      children: [
        Text(
          texto,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: escala.t(14),
            color: CoresCrianca.ink,
          ),
        ),
        if (p.girando) ...[
          SizedBox(height: escala.espaco * 0.6),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: BotaoFocavel(
              compacto: true,
              rotulo: t.rodizioTrocarAgora,
              icone: Icone.dado,
              cor: CoresCrianca.sun,
              debugRotulo: 'rodizio-trocar-agora',
              aoAtivar: _trocarAgora,
            ),
          ),
        ],
      ],
    );
  }

  Widget _lista(Escala escala) {
    if (_itens.isEmpty) {
      return Text(
        context.textos.rodizioCategoriaVazia,
        style: TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: escala.t(14),
          color: CoresCrianca.inkSoft,
        ),
      );
    }
    final p = _ligado ? _prateleira : null;
    final ordenados = [..._itens]
      ..sort((a, b) => _peso(a, p).compareTo(_peso(b, p)));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final item in ordenados)
          Padding(
            padding: EdgeInsets.only(bottom: escala.espaco * 0.4),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    width: escala.t(72),
                    height: escala.t(40),
                    color: CoresCrianca.sky,
                    child: Image.network(
                      item.video.thumbUrl,
                      fit: BoxFit.cover,
                      cacheWidth: 160,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  ),
                ),
                SizedBox(width: escala.espaco * 0.6),
                Expanded(
                  child: Text(
                    item.video.titulo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: escala.t(13),
                      color: CoresCrianca.ink,
                    ),
                  ),
                ),
                SizedBox(width: escala.espaco * 0.6),
                Text(
                  _situacao(item, p),
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: escala.t(11),
                    color: CoresCrianca.inkSoft,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  /// À vista primeiro, depois os guardados pela ordem de volta, e por fim
  /// os que nem entram na conta.
  int _peso(ItemDoRodizio item, PrateleiraDaSemana? p) {
    if (!item.elegivel) return 1000;
    if (p == null || p.aVista.contains(item.video.id)) return 0;
    return p.semanasAteVoltar[item.video.id] ?? 999;
  }

  String _situacao(ItemDoRodizio item, PrateleiraDaSemana? p) {
    final id = item.video.id;
    final t = context.textos;
    if (!item.elegivel) return t.rodizioNaoLiberado;
    if (p == null || !p.girando) return t.rodizioAVista;
    if (p.voltaram.contains(id)) return t.rodizioVoltouEstaSemana;
    if (p.recemChegados.contains(id)) return t.rodizioNovo;
    if (p.aVista.contains(id)) return t.rodizioAVista;
    return switch (p.semanasAteVoltar[id]) {
      1 => t.rodizioGuardadoProximaTroca,
      final int s => t.rodizioGuardadoSemanas(s),
      null => t.rodizioGuardado,
    };
  }

  Widget _rotulo(Escala escala, String texto) => Padding(
    padding: EdgeInsets.only(bottom: escala.espaco * 0.4),
    child: Text(
      texto,
      style: TextStyle(
        fontWeight: FontWeight.w800,
        fontSize: escala.t(13),
        color: CoresCrianca.inkSoft,
      ),
    ),
  );

  Widget _cartao(Escala escala, {required List<Widget> children}) => Container(
    padding: EdgeInsets.all(escala.espaco * 0.9),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(escala.raio),
      boxShadow: CoresCrianca.sombra(),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    ),
  );
}
