import 'package:flutter/material.dart';

import '../dados/banco.dart';
import '../dados/enums.dart';
import '../ingestao/aprovador.dart';
import '../kid/cores.dart';
import '../l10n/idioma.dart';
import '../ui/botao_focavel.dart';
import '../ui/cabecalho_dos_pais.dart';
import '../ui/escala.dart';
import '../ui/shell_paisagem.dart';
import '../ui/icones.dart';

/// O que cada criança assistiu nos últimos dias — §13.
///
/// Os eventos de reprodução já eram gravados para o limite do dia e para o
/// "Continuar assistindo"; faltava o pai conseguir LER isso. Um vídeo que
/// ele não gostou de ver aqui se bloqueia daqui mesmo, sem ter de achá-lo de
/// novo na lista de liberados.
///
/// **Só deste aparelho.** O histórico não sincroniza (§3): o que a criança
/// viu na TV da sala aparece na TV da sala, não no celular do pai. A tela
/// diz isso, senão o pai abre no celular, vê a lista vazia e conclui que a
/// criança não assistiu nada.
class TelaHistorico extends StatefulWidget {
  const TelaHistorico({
    super.key,
    required this.banco,
    required this.familiaId,
    this.perfilId,
    this.agora,
  });

  final Banco banco;
  final String familiaId;

  /// Abre já nesta criança, sem a escolha de perfil: é como a aba Crianças
  /// chega aqui, pelo botão embaixo de cada uma. Nulo, começa na primeira e
  /// deixa trocar.
  final String? perfilId;

  /// Relógio fixo para o teste; `null` em produção.
  final DateTime? agora;

  @override
  State<TelaHistorico> createState() => _TelaHistoricoState();
}

class _TelaHistoricoState extends State<TelaHistorico> {
  /// Uma semana: o que um pai olha para responder "o que ela anda vendo?".
  static const _dias = 7;

  List<PerfilDeCrianca> _perfis = [];
  String? _perfilId;
  List<ItemDoHistorico> _itens = [];
  bool _carregando = true;

  DateTime get _agora => widget.agora ?? DateTime.now();

  @override
  void initState() {
    super.initState();
    _carregarPerfis();
  }

  Future<void> _carregarPerfis() async {
    final perfis = await widget.banco.perfisDaFamilia(widget.familiaId);
    if (!mounted) return;
    setState(() {
      _perfis = perfis;
      _perfilId =
          perfis.where((p) => p.id == widget.perfilId).firstOrNull?.id ??
          (perfis.isEmpty ? null : perfis.first.id);
    });
    await _carregarHistorico();
  }

  Future<void> _carregarHistorico() async {
    final perfilId = _perfilId;
    if (perfilId == null) {
      if (mounted) setState(() => _carregando = false);
      return;
    }
    final hoje = Banco.inicioDoDia(_agora);
    final desde = DateTime(hoje.year, hoje.month, hoje.day - (_dias - 1));
    final itens = await widget.banco.historico(perfilId, desde: desde);
    if (!mounted) return;
    setState(() {
      _itens = itens;
      _carregando = false;
    });
  }

  Future<void> _escolher(String perfilId) async {
    if (perfilId == _perfilId) return;
    setState(() {
      _perfilId = perfilId;
      _carregando = true;
    });
    await _carregarHistorico();
  }

  Future<void> _bloquear(VideoDaFamilia permissao) async {
    // `Aprovador` só cria o player do pré-voo quando alguém pede o
    // controller; bloquear não precisa dele, então não há nada a fechar.
    await Aprovador(banco: widget.banco).bloquear(permissao.id);
    await _carregarHistorico();
  }

  @override
  Widget build(BuildContext context) {
    return ShellPaisagem(
      mostrarManchas: false,
      corpo: (context) => _corpo(context),
    );
  }

  Widget _corpo(BuildContext context) {
    final escala = Escala.de(context);
    final t = context.textos;

    return ListView(
      children: [
        CabecalhoDosPais(
          titulo: t.criancasHistoricoDetalhe,
          subtitulo: _soUmaCrianca
              ? _perfis.where((p) => p.id == _perfilId).firstOrNull?.nome
              : null,
          autofocusNoVoltar: true,
        ),
        if (_perfis.isEmpty && !_carregando)
          _aviso(escala, t.historicoNenhumPerfil)
        else ...[
          if (!_soUmaCrianca) ...[
            _seletorDePerfil(escala),
            SizedBox(height: escala.espaco),
          ],
          if (_carregando)
            const Center(child: CircularProgressIndicator())
          else if (_itens.isEmpty)
            _aviso(escala, t.historicoNadaAssistido)
          else
            ..._gruposPorDia(escala),
          SizedBox(height: escala.espaco * 0.6),
          _aviso(escala, t.historicoSoNesteAparelho),
        ],
        SizedBox(height: escala.espaco * 2),
      ],
    );
  }

  /// Veio pela criança: a tela é só dela.
  bool get _soUmaCrianca =>
      widget.perfilId != null && _perfis.any((p) => p.id == widget.perfilId);

  Widget _seletorDePerfil(Escala escala) {
    return Wrap(
      spacing: escala.espaco * 0.5,
      runSpacing: escala.espaco * 0.5,
      children: [
        for (final perfil in _perfis)
          BotaoFocavel(
            compacto: true,
            rotulo: perfil.nome,
            icone: perfil.id == _perfilId ? Icone.confirmar : null,
            cor: perfil.id == _perfilId ? CoresCrianca.pinkDeep : Colors.white,
            debugRotulo: 'historico-${perfil.nome}',
            aoAtivar: () => _escolher(perfil.id),
          ),
      ],
    );
  }

  /// Os itens agrupados por dia, o mais recente em cima.
  List<Widget> _gruposPorDia(Escala escala) {
    final porDia = <DateTime, List<ItemDoHistorico>>{};
    for (final item in _itens) {
      porDia
          .putIfAbsent(Banco.inicioDoDia(item.evento.iniciadoEm), () => [])
          .add(item);
    }

    return [
      for (final MapEntry(key: dia, value: itens) in porDia.entries) ...[
        Padding(
          padding: EdgeInsets.only(bottom: escala.espaco * 0.5),
          child: Text(
            '${_nomeDoDia(dia)} · ${_minutos(_somar(itens))}',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: escala.t(16),
              color: CoresCrianca.ink,
            ),
          ),
        ),
        for (final item in itens)
          _LinhaDoHistorico(
            item: item,
            aoBloquear: item.permissao?.estado == EstadoDoVideo.aprovado
                ? () => _bloquear(item.permissao!)
                : null,
          ),
        SizedBox(height: escala.espaco * 0.6),
      ],
    ];
  }

  static int _somar(List<ItemDoHistorico> itens) =>
      itens.fold(0, (soma, i) => soma + i.evento.segundosAssistidos);

  String _nomeDoDia(DateTime dia) {
    final hoje = Banco.inicioDoDia(_agora);
    final diferenca = DateTime(
      hoje.year,
      hoje.month,
      hoje.day,
    ).difference(dia).inHours;
    // Em horas e arredondado, não `inDays`: no dia em que o horário de
    // verão muda, a diferença entre duas meias-noites é 23 ou 25 horas.
    final dias = (diferenca / 24).round();
    final t = context.textos;
    if (dias == 0) return t.historicoHoje;
    if (dias == 1) return t.historicoOntem;
    final semana = t.nomeDoDia(dia.weekday % 7);
    return t.historicoDiaDaSemana(
      '${semana[0].toUpperCase()}${semana.substring(1)}',
      t.diaEMes(dia),
    );
  }

  Widget _aviso(Escala escala, String texto) => Text(
    texto,
    style: TextStyle(
      fontWeight: FontWeight.w700,
      fontSize: escala.t(12),
      color: CoresCrianca.inkSoft,
    ),
  );
}

/// Minutos em português de pai: "menos de 1 min" em vez de "0 min", que
/// soaria como se a criança não tivesse assistido nada.
String _minutos(int segundos) {
  final t = Idioma.textos;
  if (segundos < 60) return t.historicoMenosDeUmMinuto;
  final minutos = (segundos / 60).round();
  if (minutos < 60) return t.tempoMinutos(minutos);
  final h = minutos ~/ 60;
  final m = minutos % 60;
  return m == 0
      ? t.historicoHoras(h)
      : t.historicoHorasEMinutos(h, m.toString().padLeft(2, '0'));
}

class _LinhaDoHistorico extends StatelessWidget {
  const _LinhaDoHistorico({required this.item, this.aoBloquear});

  final ItemDoHistorico item;

  /// `null` quando o vídeo já não está liberado — não há o que bloquear.
  final VoidCallback? aoBloquear;

  @override
  Widget build(BuildContext context) {
    final escala = Escala.de(context);
    final video = item.video;
    final evento = item.evento;
    final hora =
        '${evento.iniciadoEm.hour.toString().padLeft(2, '0')}:'
        '${evento.iniciadoEm.minute.toString().padLeft(2, '0')}';
    final bloqueado = item.permissao?.estado == EstadoDoVideo.bloqueado;

    return Padding(
      padding: EdgeInsets.only(bottom: escala.espaco * 0.5),
      child: Container(
        padding: EdgeInsets.all(escala.espaco * 0.55),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(escala.raio * 0.8),
          boxShadow: CoresCrianca.sombra(y: 4, opacidade: 0.1),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(escala.raio * 0.4),
              child: Image.network(
                video.thumbUrl,
                width: escala.t(80),
                height: escala.t(45),
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  width: escala.t(80),
                  height: escala.t(45),
                  color: CoresCrianca.pink.withValues(alpha: 0.3),
                ),
              ),
            ),
            SizedBox(width: escala.espaco * 0.6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    video.titulo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: escala.t(13),
                      color: CoresCrianca.ink,
                    ),
                  ),
                  Text(
                    [
                      hora,
                      _minutos(evento.segundosAssistidos),
                      if (evento.concluido) context.textos.historicoAteOFim,
                      if (video.canalTitulo != null) video.canalTitulo!,
                      if (bloqueado) context.textos.historicoBloqueadoDepois,
                    ].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: escala.t(11),
                      color: bloqueado
                          ? CoresCrianca.pinkDeep
                          : CoresCrianca.inkSoft,
                      fontWeight: bloqueado ? FontWeight.w800 : null,
                    ),
                  ),
                ],
              ),
            ),
            if (aoBloquear != null) ...[
              SizedBox(width: escala.espaco * 0.4),
              BotaoFocavel(
                compacto: true,
                rotulo: context.textos.paisBloquear,
                icone: Icone.bloquear,
                debugRotulo: 'bloquear-historico-${evento.id}',
                aoAtivar: aoBloquear!,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
