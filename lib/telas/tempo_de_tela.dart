import 'package:flutter/material.dart';

import '../dados/banco.dart';
import '../kid/cores.dart';
import '../l10n/idioma.dart';
import '../ui/botao_focavel.dart';
import '../ui/cabecalho_dos_pais.dart';
import '../ui/escala.dart';
import '../ui/shell_paisagem.dart';

/// Tempo de tela por perfil — §9 e §13.6.
///
/// A lacuna que `TelaPerfis` registrava por escrito ("minutos por dia e faixa
/// de horário seguem de fora"). Mora numa tela própria, e não dentro da linha
/// do perfil, porque cada regra tem seis controles: apertados numa linha,
/// numa TV a três metros, nenhum deles seria alcançável com conforto.
///
/// **Tudo por stepper, nenhum campo de texto.** [CampoDeTextoTv] existe
/// porque `TextField` na Fire OS abre um teclado de tela cheia por cima de
/// tudo e sequestra a travessia direcional — o problema que a `TelaPerfis`
/// documenta. Para um número, `− / valor / +` evita o problema inteiro.
///
/// Não há botão "Salvar": cada toque grava, igual às outras telas de pais.
class TelaTempoDeTela extends StatefulWidget {
  const TelaTempoDeTela({
    super.key,
    required this.banco,
    required this.familiaId,
    this.perfilId,
  });

  final Banco banco;
  final String familiaId;

  /// Só esta criança (a aba Crianças chega por ela). Nulo, todas.
  final String? perfilId;

  @override
  State<TelaTempoDeTela> createState() => _TelaTempoDeTelaState();
}

class _TelaTempoDeTelaState extends State<TelaTempoDeTela> {
  /// Passo dos minutos diários. 15 é o menor ajuste que um pai realmente
  /// pensa em fazer — de 5 em 5 seriam doze toques para ir de 30 a 90.
  static const _passo = 15;
  static const _maximo = 240;

  /// Teto da pausa por sessão. Passa de 10 vídeos seguidos e a pausa já
  /// não é pausa — quem quer mais que isso desliga.
  static const _maximoDeVideos = 10;

  List<PerfilDeCrianca> _perfis = [];
  final _regras = <String, RegraDeTempo?>{};
  final _consumo = <String, int>{};

  /// Do [_consumo], o que foi fora do Burrow: jogos, câmera, galeria.
  final _emApps = <String, int>{};
  final _extras = <String, int>{};
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final todos = await widget.banco.perfisDaFamilia(widget.familiaId);
    final so = widget.perfilId;
    final perfis = so == null || !todos.any((p) => p.id == so)
        ? todos
        : [
            for (final p in todos)
              if (p.id == so) p,
          ];
    for (final perfil in perfis) {
      _regras[perfil.id] = await widget.banco.regraDeTempo(perfil.id);
      final emApps = await widget.banco.segundosEmAppsHoje(perfil.id);
      _emApps[perfil.id] = emApps;
      _consumo[perfil.id] =
          await widget.banco.segundosAssistidosHoje(perfil.id) + emApps;
      _extras[perfil.id] = await widget.banco.minutosExtrasHoje(perfil.id);
    }
    if (!mounted) return;
    setState(() {
      _perfis = perfis;
      _carregando = false;
    });
  }

  /// Grava a regra inteira de uma vez.
  ///
  /// Os campos vão todos juntos porque `definirRegraDeTempo` escreve a
  /// linha completa: mandar só o que mudou apagaria os outros.
  Future<void> _gravar(
    PerfilDeCrianca perfil, {
    required int? minutosPorDia,
    required int? horaInicio,
    required int? horaFim,
    required int? videosPorSessao,
  }) async {
    await widget.banco.definirRegraDeTempo(
      perfilId: perfil.id,
      minutosPorDia: minutosPorDia,
      horaInicio: horaInicio,
      horaFim: horaFim,
      videosPorSessao: videosPorSessao,
    );
    final atualizada = await widget.banco.regraDeTempo(perfil.id);
    if (!mounted) return;
    setState(() => _regras[perfil.id] = atualizada);
  }

  Future<void> _mudarMinutos(PerfilDeCrianca perfil, int delta) {
    final regra = _regras[perfil.id];
    final atual = regra?.minutosPorDia ?? 0;
    final novo = (atual + delta).clamp(0, _maximo);
    return _gravar(
      perfil,
      // Zero é "sem limite", não "não pode nada": um limite de zero minuto
      // trancaria a criança para sempre, e não é o que um pai quer dizer
      // apertando `−` até o fim.
      minutosPorDia: novo == 0 ? null : novo,
      horaInicio: regra?.horaInicio,
      horaFim: regra?.horaFim,
      videosPorSessao: regra?.videosPorSessao,
    );
  }

  Future<void> _mudarHora(
    PerfilDeCrianca perfil, {
    required bool inicio,
    required int delta,
  }) {
    final regra = _regras[perfil.id];
    final atualInicio = regra?.horaInicio ?? 9;
    final atualFim = regra?.horaFim ?? 20;
    final base = inicio ? atualInicio : atualFim;
    final novo = (base + delta) % 24;
    return _gravar(
      perfil,
      minutosPorDia: regra?.minutosPorDia,
      horaInicio: inicio ? novo : atualInicio,
      horaFim: inicio ? atualFim : novo,
      videosPorSessao: regra?.videosPorSessao,
    );
  }

  Future<void> _alternarJanela(PerfilDeCrianca perfil) {
    final regra = _regras[perfil.id];
    final tinha = regra?.horaInicio != null && regra?.horaFim != null;
    return _gravar(
      perfil,
      minutosPorDia: regra?.minutosPorDia,
      horaInicio: tinha ? null : 9,
      horaFim: tinha ? null : 20,
      videosPorSessao: regra?.videosPorSessao,
    );
  }

  Future<void> _mudarSessao(PerfilDeCrianca perfil, int delta) {
    final regra = _regras[perfil.id];
    final atual = regra?.videosPorSessao ?? 0;
    final novo = (atual + delta).clamp(0, _maximoDeVideos);
    return _gravar(
      perfil,
      minutosPorDia: regra?.minutosPorDia,
      horaInicio: regra?.horaInicio,
      horaFim: regra?.horaFim,
      // Zero é "desligado", pelo mesmo motivo do zero dos minutos.
      videosPorSessao: novo == 0 ? null : novo,
    );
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
          titulo: t.criancasTempoDeTela,
          subtitulo: widget.perfilId != null && _perfis.length == 1
              ? _perfis.single.nome
              : null,
          autofocusNoVoltar: true,
        ),

        if (_perfis.isEmpty)
          Text(
            t.tempoNenhumPerfil,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: escala.t(14),
              color: CoresCrianca.inkSoft,
            ),
          )
        else ...[
          for (final perfil in _perfis) _cartao(perfil, escala),
          SizedBox(height: escala.espaco * 0.4),
          Text(
            t.tempoExplicacao,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: escala.t(12),
              color: CoresCrianca.inkSoft,
            ),
          ),
        ],
      ],
    );
  }

  Widget _cartao(PerfilDeCrianca perfil, Escala escala) {
    final t = context.textos;
    final regra = _regras[perfil.id];
    final minutos = regra?.minutosPorDia;
    final inicio = regra?.horaInicio;
    final fim = regra?.horaFim;
    final temJanela = inicio != null && fim != null;
    final videos = regra?.videosPorSessao;

    return Padding(
      padding: EdgeInsets.only(bottom: escala.espaco * 0.7),
      child: Container(
        padding: EdgeInsets.all(escala.espaco * 0.85),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(escala.raio),
          boxShadow: CoresCrianca.sombra(y: 4, opacidade: 0.1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              perfil.nome,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: escala.t(17),
                color: CoresCrianca.ink,
              ),
            ),
            SizedBox(height: escala.espaco * 0.2),
            Text(
              _resumoDeHoje(perfil, minutos),
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: escala.t(12),
                color: CoresCrianca.inkSoft,
              ),
            ),
            SizedBox(height: escala.espaco * 0.7),

            _stepper(
              escala: escala,
              titulo: t.tempoPorDia,
              valor: minutos == null
                  ? t.controleSemLimite
                  : t.tempoMinutos(minutos),
              debugBase: 'minutos-${perfil.nome}',
              aoMenos: () => _mudarMinutos(perfil, -_passo),
              aoMais: () => _mudarMinutos(perfil, _passo),
            ),
            SizedBox(height: escala.espaco * 0.55),

            // O botão fica na MESMA coluna dos steppers, e não empurrado
            // para a extrema direita por um `Expanded`.
            //
            // A travessia direcional escolhe o alvo por sobreposição
            // horizontal, então controles alinhados numa coluna sobem e
            // descem uns para os outros de forma previsível. Empurrado para
            // a ponta, o botão continua alcançável, mas subir e descer a
            // partir dele passa a depender de quem por acaso se sobrepõe a
            // ele — e no cartão inteiro não há mais nada naquela faixa.
            Row(
              children: [
                SizedBox(
                  width: escala.t(78),
                  child: Text(
                    t.tempoHorario,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: escala.t(13),
                      color: CoresCrianca.ink,
                    ),
                  ),
                ),
                BotaoFocavel(
                  compacto: true,
                  rotulo: temJanela ? t.tempoTirarHorario : t.tempoPorHorario,
                  cor: Colors.white,
                  debugRotulo: 'janela-${perfil.nome}',
                  aoAtivar: () => _alternarJanela(perfil),
                ),
              ],
            ),
            if (temJanela) ...[
              SizedBox(height: escala.espaco * 0.45),
              _stepper(
                escala: escala,
                titulo: t.tempoComeca,
                valor: t.tempoHora(inicio),
                debugBase: 'inicio-${perfil.nome}',
                aoMenos: () => _mudarHora(perfil, inicio: true, delta: -1),
                aoMais: () => _mudarHora(perfil, inicio: true, delta: 1),
              ),
              SizedBox(height: escala.espaco * 0.35),
              _stepper(
                escala: escala,
                titulo: t.tempoTermina,
                valor: t.tempoHora(fim),
                debugBase: 'fim-${perfil.nome}',
                aoMenos: () => _mudarHora(perfil, inicio: false, delta: -1),
                aoMais: () => _mudarHora(perfil, inicio: false, delta: 1),
              ),
              if (inicio > fim) ...[
                SizedBox(height: escala.espaco * 0.35),
                Text(
                  t.tempoAtravessaMeiaNoite(inicio, fim),
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: escala.t(11),
                    color: CoresCrianca.inkSoft,
                  ),
                ),
              ],
            ],
            SizedBox(height: escala.espaco * 0.55),
            _stepper(
              escala: escala,
              // "após 10 vídeos" não cabe na caixa de 96 do valor numa TV;
              // o "após" sobe para o título, que tem folga.
              titulo: t.tempoPausaApos,
              valor: videos == null
                  ? t.protecaoDesligada
                  : t.tempoVideos(videos),
              debugBase: 'sessao-${perfil.nome}',
              aoMenos: () => _mudarSessao(perfil, -1),
              aoMais: () => _mudarSessao(perfil, 1),
            ),
          ],
        ),
      ),
    );
  }

  /// O que já foi gasto hoje, em português de pai.
  ///
  /// O tempo nos jogos entra no mesmo limite dos vídeos. Quando houve jogo,
  /// o verbo vira "usou" e o pedaço dos jogos aparece à parte: "assistiu"
  /// esconderia de onde veio metade do tempo.
  String _resumoDeHoje(PerfilDeCrianca perfil, int? minutosPorDia) {
    final usados = ((_consumo[perfil.id] ?? 0) / 60).floor();
    final emApps = ((_emApps[perfil.id] ?? 0) / 60).floor();
    final extras = _extras[perfil.id] ?? 0;
    final t = context.textos;
    var base = switch ((minutosPorDia == null, emApps == 0)) {
      (true, true) => t.tempoAssistiuHoje(usados),
      (true, false) => t.tempoUsouHoje(usados),
      (false, true) => t.tempoAssistiuDeHoje(usados, minutosPorDia! + extras),
      (false, false) => t.tempoUsouDeHoje(usados, minutosPorDia! + extras),
    };
    if (emApps > 0) base = '$base ${t.tempoEmJogos(emApps)}';
    if (extras == 0) return base;
    return '$base · ${t.tempoExtrasLiberados(extras)}';
  }

  Widget _stepper({
    required Escala escala,
    required String titulo,
    required String valor,
    required String debugBase,
    required VoidCallback aoMenos,
    required VoidCallback aoMais,
  }) {
    return Row(
      // Chave obrigatória: os steppers de horário entram e saem do meio do
      // cartão, e sem ela o Flutter casa cada `Row` pela posição. O stepper
      // de pausa, logo abaixo, cedia o próprio estado — e os `FocusNode`
      // internos dos botões — ao "Começa" que acabava de aparecer, e o foco
      // do controle pulava de linha sem ninguém apertar nada.
      key: ValueKey(debugBase),
      children: [
        SizedBox(
          width: escala.t(78),
          child: Text(
            titulo,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: escala.t(13),
              color: CoresCrianca.ink,
            ),
          ),
        ),
        BotaoFocavel(
          compacto: true,
          rotulo: '−',
          cor: Colors.white,
          debugRotulo: '$debugBase-menos',
          aoAtivar: aoMenos,
        ),
        SizedBox(width: escala.espaco * 0.5),
        SizedBox(
          width: escala.t(96),
          child: Text(
            valor,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: escala.t(14),
              color: CoresCrianca.ink,
            ),
          ),
        ),
        SizedBox(width: escala.espaco * 0.5),
        BotaoFocavel(
          compacto: true,
          rotulo: '+',
          cor: Colors.white,
          debugRotulo: '$debugBase-mais',
          aoAtivar: aoMais,
        ),
      ],
    );
  }
}
