import 'dart:async';

import 'package:drift/drift.dart' show TableUpdate, TableUpdateQuery;
import 'package:flutter/gestures.dart' show kTouchSlop;
import 'package:flutter/material.dart';

import '../apps/apps_do_aparelho.dart';
import '../auth/atalho_da_trava.dart';
import '../auth/porta_com_pin.dart';
import '../auth/trava_no_app.dart';
import '../dados/banco.dart';
import '../kid/cores.dart';
import '../kid/temas.dart';
import '../l10n/idioma.dart';
import '../main.dart';
import '../sincronia/controle.dart';
import '../tempo/politica_de_tempo.dart';
import '../ui/botao_focavel.dart';
import '../ui/escala.dart';
import '../ui/bolha_de_perfil.dart';
import '../ui/fofo.dart';
import '../ui/marca.dart';
import '../ui/shell_paisagem.dart';
import 'home_crianca.dart';
import '../ui/icones.dart';

/// Seleção de perfil — §11.1. É a tela em que o app abre.
///
/// Também é onde mora o coelho: os três toques nele são o único caminho
/// para a área de pais.
class SeletorDePerfil extends StatefulWidget {
  const SeletorDePerfil({super.key});

  @override
  State<SeletorDePerfil> createState() => _SeletorDePerfilState();
}

class _SeletorDePerfilState extends State<SeletorDePerfil> {
  List<PerfilDeCrianca> _perfis = [];
  bool _carregando = true;

  /// Só para a dica de primeira vez: sem PIN definido, ninguém nunca entrou
  /// na área de pais, então vale apontar onde ela fica.
  bool _temPin = true;

  /// O perfil que acabou de ser barrado pela regra de tempo, e por quê.
  ///
  /// Quando presente, ocupa a tela no lugar da roda de avatares: é aqui que
  /// a criança descobre que acabou, tanto ao tentar entrar quanto ao voltar
  /// de um vídeo que foi cortado no meio (§9).
  PerfilDeCrianca? _barrado;
  SituacaoDeTempo? _situacao;

  /// Perfis que chegam, saem ou se juntam pela sincronia aparecem sem
  /// reabrir o app.
  StreamSubscription<Set<TableUpdate>>? _mudancas;
  Timer? _releitura;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_carregando) _carregar();
    if (_mudancas == null) {
      final banco = SessaoDoApp.de(context).banco;
      _mudancas = banco
          .tableUpdates(TableUpdateQuery.onTable(banco.perfisDeCrianca))
          .listen((_) {
            _releitura?.cancel();
            _releitura = Timer(const Duration(milliseconds: 400), () {
              if (mounted) unawaited(_carregar());
            });
          });
    }
  }

  @override
  void dispose() {
    unawaited(_mudancas?.cancel());
    _releitura?.cancel();
    super.dispose();
  }

  /// Uma rodada do Google Drive, para cima e para baixo, sem esperar por
  /// ela: ao entrar num perfil a criança já vê o que o pai liberou, e ao
  /// sair o que ela mudou (o tema) vai para os outros aparelhos. A home se
  /// relê sozinha quando a rodada traz alguma coisa.
  static void _sincronizar() => unawaited(ControleDoDrive.doApp?.sincronizar());

  Future<void> _carregar() async {
    final sessao = SessaoDoApp.de(context);
    final perfis = await sessao.banco.perfisDaFamilia(sessao.familiaId);
    final pin = await sessao.banco.configuracaoDoPin();
    if (!mounted) return;
    setState(() {
      _perfis = perfis;
      _temPin = pin != null;
      _carregando = false;
    });
  }

  /// Gate de tempo na porta do perfil — §9.
  ///
  /// Primeira das três camadas em que a regra é conferida (as outras duas
  /// são a tela de reprodução e o contador que roda durante o vídeo), pelo
  /// mesmo motivo que a visibilidade é reconferida em vários pontos: um
  /// gate só nunca cobre o tempo que passa entre uma tela e a seguinte.
  Future<void> _entrar(PerfilDeCrianca perfil) async {
    final sessao = SessaoDoApp.de(context);
    final situacao = await sessao.banco.situacaoDeTempo(perfil.id);
    if (!mounted) return;

    if (situacao.bloqueado) {
      setState(() {
        _barrado = perfil;
        _situacao = situacao;
      });
      return;
    }

    _sincronizar();

    // O fundo que a criança escolheu, lido antes de abrir: a home já nasce
    // com ele, sem o cenário de sempre piscar na frente.
    const fotos = FotosDaGaleria();
    final fundo = await Fundo.doPerfil(sessao.banco, perfil.id, fotos);
    if (!mounted) return;

    final voltouBloqueado = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        settings: const RouteSettings(name: HomeCrianca.nomeDaRota),
        builder: (_) => HomeCrianca(
          banco: sessao.banco,
          perfil: perfil,
          apps: AppsDoAparelho(sessao.banco),
          fotos: fotos,
          fundo: fundo,
        ),
      ),
    );
    _sincronizar();
    if (!mounted) return;

    // A home devolve `true` quando o tempo acabou dentro do vídeo. Mostrar
    // o recado aqui, e não lá, evita uma terceira tela de bloqueio.
    if (voltouBloqueado == true) {
      final agora = await sessao.banco.situacaoDeTempo(perfil.id);
      if (!mounted) return;
      setState(() {
        _barrado = perfil;
        _situacao = agora;
      });
    }
  }

  /// "Mais 15 minutos", atrás do PIN — o mesmo caminho do player.
  Future<void> _liberarMaisTempo(PerfilDeCrianca perfil) async {
    final sessao = SessaoDoApp.de(context);
    final liberou = await confirmarComPin(
      context,
      sessao.banco,
      titulo: context.textos.seletorPinMaisTempo,
    );
    if (!liberou || !mounted) return;

    await sessao.banco.concederTempoExtra(
      perfilId: perfil.id,
      minutos: _minutosExtras,
    );
    if (!mounted) return;

    final agora = await sessao.banco.situacaoDeTempo(perfil.id);
    if (!mounted) return;

    // Fora da janela de horário, minuto nenhum resolve — o extra soma ao
    // limite do dia, não abre a faixa. Reavaliar antes de liberar a tela é o
    // que impede o adulto de digitar o PIN e não ver nada mudar.
    if (agora.bloqueado) {
      setState(() => _situacao = agora);
      return;
    }
    setState(() {
      _barrado = null;
      _situacao = null;
    });
  }

  static const _minutosExtras = 15;

  Future<void> _abrirAreaDePais() {
    final sessao = SessaoDoApp.de(context);
    return abrirAreaDePaisComPin(context, sessao.banco, sessao.familiaId);
  }

  @override
  Widget build(BuildContext context) {
    return ShellPaisagem(
      cenario: Cenario.seletor,
      corpo: (context) => _carregando
          ? const Center(child: CircularProgressIndicator())
          : _conteudo(context),
    );
  }

  Widget _conteudo(BuildContext context) {
    final barrado = _barrado;
    if (barrado != null) return _painelDeBloqueio(context, barrado);

    final escala = Escala.de(context);

    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: escala.espaco * 2,
          vertical: escala.espaco,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LogoAdesivo(altura: escala.t(76)),
            SizedBox(height: escala.espaco * 1.1),
            TextoAdesivo(
              _perfis.isEmpty
                  ? context.textos.seletorNenhumPerfil
                  : context.textos.seletorQuemVaiAssistir,
              textAlign: TextAlign.center,
              contorno: escala.t(5),
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: escala.t(30),
                color: CoresCrianca.violeta,
              ),
            ),
            SizedBox(height: escala.espaco * 1.3),
            Wrap(
              spacing: escala.espaco * 1.75,
              runSpacing: escala.espaco,
              alignment: WrapAlignment.center,
              children: [
                for (var i = 0; i < _perfis.length; i++)
                  _Avatar(
                    perfil: _perfis[i],
                    // Um autofocus e só um por rota: dois disputam e o
                    // foco inicial vira loteria.
                    autofocus: i == 0,
                    aoEscolher: () => _entrar(_perfis[i]),
                  ),

                // A porta dos pais, explícita.
                //
                // Antes eram três toques no coelho, sem pista nenhuma. Num
                // controle remoto isso é impossível de descobrir — e ao
                // mesmo tempo o coelho também estava dentro do perfil da
                // criança, a três toques de quem não devia entrar. Quem
                // tranca é o PIN; o gesto nunca foi segurança, era só
                // ofuscação, e cobrava o preço de esconder a porta do
                // próprio pai.
                //
                // Segurar o cadeado por um segundo é a "Trava rápida" (vem
                // ligada): trava o app na tela, ou pede o PIN para
                // destravar. Desligada, segurar e soltar só abre a porta.
                ValueListenableBuilder<bool>(
                  valueListenable: AtalhoDaTrava.ligado,
                  builder: (context, atalho, _) => _AvatarDosPais(
                    autofocus: _perfis.isEmpty,
                    aoEscolher: _abrirAreaDePais,
                    aoSegurar: atalho ? AtalhoDaTrava.acionar : null,
                  ),
                ),
              ],
            ),
            if (!_temPin) ...[
              SizedBox(height: escala.espaco * 1.2),
              TextoAdesivo(
                context.textos.seletorResponsavel(
                  context.textos.seletorBotaoPais,
                ),
                textAlign: TextAlign.center,
                contorno: 3,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: escala.t(13),
                  color: CoresCrianca.inkSoft,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// A tela de "acabou" — §9.
  ///
  /// Aqui, ao contrário da cobertura dentro do player, botão focável
  /// funciona: esta é uma rota normal, sem a WebView e sem o `ExcludeFocus`
  /// que ela obriga.
  Widget _painelDeBloqueio(BuildContext context, PerfilDeCrianca perfil) {
    final escala = Escala.de(context);
    final motivo = _situacao?.motivo;
    final t = context.textos;

    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: escala.espaco * 2,
          vertical: escala.espaco,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // A cabaninha, quieta: acabou por hoje.
            Cabaninha(altura: escala.t(72)),
            SizedBox(height: escala.espaco),
            Text(
              switch (motivo) {
                MotivoDoBloqueio.foraDoDia => t.bloqueioForaDoDia,
                MotivoDoBloqueio.foraDaJanela => t.bloqueioForaDaJanela,
                _ => t.bloqueioAcabouOTempo,
              },
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: escala.t(24),
                color: CoresCrianca.ink,
              ),
            ),
            SizedBox(height: escala.espaco * 0.5),
            Text(
              switch (motivo) {
                MotivoDoBloqueio.foraDoDia => t.bloqueioVoltaNoDia(perfil.nome),
                MotivoDoBloqueio.foraDaJanela => t.bloqueioVoltaNoHorario(
                  perfil.nome,
                ),
                _ => t.bloqueioJaAssistiuTudo(perfil.nome),
              },
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: escala.t(14),
                color: CoresCrianca.inkSoft,
              ),
            ),
            SizedBox(height: escala.espaco * 1.2),
            Wrap(
              spacing: escala.espaco,
              runSpacing: escala.espaco * 0.5,
              alignment: WrapAlignment.center,
              children: [
                BotaoFocavel(
                  rotulo: t.comumVoltar,
                  icone: Icone.voltar,
                  crianca: true,
                  cor: Colors.white,
                  debugRotulo: 'voltar-do-bloqueio',
                  autofocus: true,
                  aoAtivar: () => setState(() {
                    _barrado = null;
                    _situacao = null;
                  }),
                ),
                // Fora da janela de horário — ou num dia que a regra não
                // cobre — minuto extra não resolve, e não adianta oferecer.
                // E sem PIN no aparelho, "mais tempo" seria um botão que a
                // própria criança aperta.
                if (_temPin && (_situacao?.extraResolve ?? false))
                  BotaoFocavel(
                    rotulo: t.bloqueioMaisTempo,
                    icone: Icone.despertador,
                    debugRotulo: 'mais-tempo',
                    aoAtivar: () => _liberarMaisTempo(perfil),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({
    required this.perfil,
    required this.aoEscolher,
    required this.autofocus,
  });

  final PerfilDeCrianca perfil;
  final VoidCallback aoEscolher;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final escala = Escala.de(context);
    final cor = corDoPerfil(perfil.corTema);
    final letra = CoresCrianca.letraSobre(cor);

    return BolhaDePerfil(
      debugRotulo: 'avatar-${perfil.nome}',
      autofocus: autofocus,
      aoAtivar: aoEscolher,
      cor: cor,
      aro: Colors.white,
      larguraDoAro: 6,
      labio: CoresCrianca.fechado(cor),
      rotulo: perfil.nome,
      corDoRotulo: CoresCrianca.violeta,
      corDaPilula: cor,
      enfeite: true,
      centro: Text(
        perfil.nome.isEmpty ? '?' : perfil.nome[0].toUpperCase(),
        style: TextStyle(
          fontSize: escala.t(50),
          fontWeight: FontWeight.w900,
          color: letra,
          shadows: [
            Shadow(
              color: CoresCrianca.fechado(cor).withValues(alpha: 0.6),
              offset: const Offset(0, 3),
            ),
          ],
        ),
      ),
    );
  }
}

/// A entrada da área de pais, ao lado dos perfis das crianças.
///
/// Mesma bala dos perfis, mas creme, com aro violeta grosso e o cadeado: a
/// criança vê que aquilo não é dela, e o adulto acha de primeira, do outro
/// lado da sala, com o controle na mão.
///
/// Ser visível não a torna aberta: quem tranca é o PIN, atrás daqui.
class _AvatarDosPais extends StatefulWidget {
  const _AvatarDosPais({
    required this.aoEscolher,
    required this.autofocus,
    this.aoSegurar,
  });

  final VoidCallback aoEscolher;

  /// A "Trava rápida". Nula, segurar e soltar vale como tocar.
  final VoidCallback? aoSegurar;
  final bool autofocus;

  @override
  State<_AvatarDosPais> createState() => _AvatarDosPaisState();
}

/// Segurar o cadeado enche um anel em volta dele durante
/// [AtalhoDaTrava.tempoDeSegurar]; cheio, a trava acontece. Soltar antes
/// desfaz o anel e não faz nada — nem abre a porta, que é do toque rápido.
///
/// O anel só existe onde a trava existe: no Android com fixação de tela. Na
/// TV e no iOS a pergunta "dá para fixar?" volta que não, e segurar é tocar.
class _AvatarDosPaisState extends State<_AvatarDosPais>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anel = AnimationController(
    vsync: this,
    duration: AtalhoDaTrava.tempoDeSegurar,
  )..addStatusListener(_mudouOAnel);

  /// `null` até o Android responder se a trava existe neste aparelho.
  bool? _travaExiste;
  Offset? _ondeDesceu;

  @override
  void initState() {
    super.initState();
    // Sem esperar: num widget test sem o canal a resposta nunca chega, e aí
    // o cadeado só abre a porta, como sempre.
    unawaited(_perguntarATrava());
  }

  Future<void> _perguntarATrava() async {
    final existe = await TravaNoApp.situacao() != SituacaoDaTrava.indisponivel;
    if (mounted) setState(() => _travaExiste = existe);
  }

  @override
  void dispose() {
    _anel.dispose();
    super.dispose();
  }

  bool get _seguraTrava => widget.aoSegurar != null && _travaExiste == true;

  void _mudouOAnel(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    _ondeDesceu = null;
    widget.aoSegurar?.call();
    // A cena do cadeado entra por cima: o anel some por baixo dela.
    _anel.value = 0;
  }

  void _desceu(PointerDownEvent evento) {
    if (!_seguraTrava) return;
    _ondeDesceu = evento.position;
    _anel.forward(from: 0);
  }

  void _moveu(PointerMoveEvent evento) {
    final inicio = _ondeDesceu;
    if (inicio == null) return;
    // Arrastou: era rolagem, não um segurar.
    if ((evento.position - inicio).distance > kTouchSlop) _soltou();
  }

  void _soltou([PointerEvent? _]) {
    _ondeDesceu = null;
    if (_anel.isAnimating || _anel.value > 0) {
      _anel.animateBack(0, duration: const Duration(milliseconds: 180));
    }
  }

  @override
  Widget build(BuildContext context) {
    final escala = Escala.de(context);

    return Listener(
      onPointerDown: _desceu,
      onPointerMove: _moveu,
      onPointerUp: _soltou,
      onPointerCancel: _soltou,
      child: BolhaDePerfil(
        debugRotulo: 'avatar-pais',
        autofocus: widget.autofocus,
        aoAtivar: widget.aoEscolher,
        // Quem segura está esperando o anel: soltar no meio do caminho não
        // pode virar um toque e abrir a porta. Sem trava, segurar é tocar.
        aoSegurar: _seguraTrava ? () {} : null,
        anelDeSegurar: _seguraTrava ? _anel : null,
        cor: const Color(0xFFFFF1DC),
        aro: CoresCrianca.violeta,
        larguraDoAro: 11,
        labio: CoresCrianca.violetaFundo,
        rotulo: context.textos.seletorBotaoPais,
        corDoRotulo: CoresCrianca.violeta,
        corDaPilula: CoresCrianca.lavanda,
        centro: _Cadeado(tamanho: escala.t(56)),
      ),
    );
  }
}

/// O cadeado violeta com o buraco da chave em amarelo.
class _Cadeado extends StatelessWidget {
  const _Cadeado({required this.tamanho});

  final double tamanho;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: tamanho,
      height: tamanho,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // O buraco do glifo deixa ver este ponto amarelo.
          Positioned(
            top: tamanho * 0.55,
            child: Container(
              width: tamanho * 0.2,
              height: tamanho * 0.2,
              decoration: const BoxDecoration(
                color: CoresCrianca.amarelo,
                shape: BoxShape.circle,
              ),
            ),
          ),
          ShaderMask(
            shaderCallback: (r) => const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF7563E6), CoresCrianca.violeta],
            ).createShader(r),
            child: Icon(Icons.lock_rounded, size: tamanho, color: Colors.white),
          ),
        ],
      ),
    );
  }
}
