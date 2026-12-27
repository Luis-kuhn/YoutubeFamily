import 'dart:async';

import 'package:flutter/material.dart';

import '../controle/controle_do_pai.dart';
import '../controle/controle_por_perto.dart';
import '../controle/guarda.dart';
import '../controle/meio.dart';
import '../controle/mensagens.dart';
import '../controle/nearby.dart';
import '../kid/cores.dart';
import '../l10n/idioma.dart';
import '../player/limite_de_volume.dart';
import '../sincronia/controle.dart';
import '../ui/botao_focavel.dart';
import '../ui/cabecalho_dos_pais.dart';
import '../ui/escala.dart';
import '../ui/icones.dart';
import '../ui/marca.dart';
import '../ui/shell_paisagem.dart';
import 'este_aparelho.dart';

/// A frase de cada falha, para o pai.
String fraseDaFalha(FalhaDoControle falha) => switch (falha) {
  FalhaDoControle.naoAchou => Idioma.textos.controleNaoAchou(Marca.nome),
  FalhaDoControle.semResposta => Idioma.textos.controleSemResposta,
  FalhaDoControle.desconhecido => Idioma.textos.controleDesconhecido,
  FalhaDoControle.recusado => Idioma.textos.controleRecusado,
};

/// A frase de como um tablet respondeu ao "atualize agora", para o pai.
String fraseDoAvisoDeSincronia(AvisoDeSincronia a) {
  final t = Idioma.textos;
  final nome = a.tablet.nome;
  if (a.falha == FalhaDoControle.naoAchou) {
    return t.controleAvisoNaoAchou(nome, Marca.nome);
  }
  if (a.falha != null) return t.controleAvisoNaoRespondeu(nome);
  return switch (a.vai) {
    true => t.controleAvisoAtualizando(nome),
    false => t.controleAvisoSemDrive(nome),
    null => t.controleAvisoVersaoVelha(nome, Marca.nome),
  };
}

/// "Controle por perto": deste celular, pausar e mudar o volume máximo do
/// tablet da criança; e, no tablet, deixar o celular do pai controlá-lo.
///
/// Os dois lados ficam no mesmo painel porque todo aparelho pode ser os
/// dois. O pai abre a mesma aba no celular e no tablet e segue o passo a
/// passo.
///
/// Era uma tela à parte, no fundo dos Ajustes: para pausar o tablet o pai
/// entrava em Ajustes, rolava, tocava em "Abrir" e só então via o botão.
/// Agora o painel mora direto na aba "Controle" da área dos pais, e o
/// "Pausar" fica a um toque da porta.
class PainelDoControlePorPerto extends StatefulWidget {
  const PainelDoControlePorPerto({super.key, required this.controle});

  final ControlePorPerto controle;

  @override
  State<PainelDoControlePorPerto> createState() =>
      _PainelDoControlePorPertoState();
}

/// O que a tela sabe de um tablet pareado.
class _Situacao {
  EstadoDoTablet? estado;
  String? aviso;
  bool ocupado = false;

  /// O "Mais" do cartão aberto: atualizar os vídeos e esquecer o tablet.
  bool aberto = false;
}

class _PainelDoControlePorPertoState extends State<PainelDoControlePorPerto> {
  final _situacoes = <String, _Situacao>{};

  ControlePorPerto get _controle => widget.controle;

  @override
  void initState() {
    super.initState();
    _controle.memoria.estado.addListener(_mudou);
    for (final tablet in _controle.pai.tablets) {
      unawaited(_enviar(tablet));
    }
  }

  @override
  void dispose() {
    _controle.memoria.estado.removeListener(_mudou);
    super.dispose();
  }

  void _mudou() {
    if (mounted) setState(() {});
  }

  _Situacao _de(Pareado tablet) =>
      _situacoes.putIfAbsent(tablet.id, _Situacao.new);

  /// Manda [desejado] ao tablet, ou só pergunta como ele está.
  Future<void> _enviar(Pareado tablet, [EstadoDoTablet? desejado]) async {
    final situacao = _de(tablet);
    if (situacao.ocupado) return;
    setState(() {
      situacao.ocupado = true;
      situacao.aviso = null;
    });
    try {
      final ficou = await _controle.pai.enviar(tablet, desejado: desejado);
      situacao.estado = ficou;
    } on ErroDoControle catch (erro) {
      situacao.aviso = fraseDaFalha(erro.falha);
    } finally {
      situacao.ocupado = false;
      if (mounted) setState(() {});
    }
  }

  /// Manda o que mudou aqui para o Drive e pede ao tablet que busque já.
  Future<void> _atualizar(Pareado tablet) async {
    final situacao = _de(tablet);
    if (situacao.ocupado) return;
    setState(() {
      situacao.ocupado = true;
      situacao.aviso = null;
    });
    try {
      final drive = ControleDoDrive.doApp;
      if (drive != null && drive.estado.conectado) await drive.sincronizar();
      final avisos = await _controle.pai.pedirSincronia(so: [tablet]);
      situacao.aviso = avisos.isEmpty
          ? null
          : fraseDoAvisoDeSincronia(avisos.first);
    } finally {
      situacao.ocupado = false;
      if (mounted) setState(() {});
    }
  }

  Future<void> _parearTablet() async {
    await Nearby.permitir();
    if (!mounted) return;
    final pareado = await Navigator.of(context).push<Pareado>(
      MaterialPageRoute(
        builder: (_) => _TelaDeParearTablet(controle: _controle),
      ),
    );
    if (pareado != null && mounted) unawaited(_enviar(pareado));
  }

  Future<void> _deixarControlar() async {
    await Nearby.permitir();
    if (!mounted) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => _TelaDeEsperarCelular(controle: _controle),
      ),
    );
    await _controle.acompanhar();
  }

  @override
  Widget build(BuildContext context) {
    final escala = Escala.de(context);
    final estado = _controle.memoria.atual;
    final tablets = estado.controladosPorEste.toList();
    final celulares = estado.quemControlaEste.toList();
    final t = context.textos;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.only(bottom: escala.espaco * 0.8),
          child: _texto(escala, t.controlePorPertoCurto),
        ),
        // Os aparelhos lado a lado, todos do mesmo tamanho, e o "parear"
        // como mais um cartão no fim — é a primeira coisa que o pai vê ao
        // abrir a área dos pais.
        FocusTraversalGroup(
          child: LayoutBuilder(
            builder: (context, r) {
              final colunas = r.maxWidth >= 980
                  ? 3
                  : r.maxWidth >= 560
                  ? 2
                  : 1;
              final vao = escala.espaco * 0.8;
              final largura = (r.maxWidth - vao * (colunas - 1)) / colunas;
              return Wrap(
                spacing: vao,
                runSpacing: vao,
                children: [
                  for (final tablet in tablets)
                    SizedBox(
                      width: largura,
                      child: _cartaoDoTablet(escala, tablet),
                    ),
                  SizedBox(
                    width: largura,
                    child: _CartaoDeParear(
                      primeiro: tablets.isEmpty,
                      aoParear: () => unawaited(_parearTablet()),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        SizedBox(height: escala.espaco * 1.4),
        // O outro lado: neste aparelho (o tablet da criança), quem pode
        // pausá-lo de longe.
        CartaoDeAjuste(
          icone: Icone.aparelho,
          titulo: t.controleQuemControla,
          texto: celulares.isEmpty ? t.controleNinguem : t.controleCelularPode,
          botoes: [
            BotaoFocavel(
              rotulo: t.controleDeixarCelularControlar,
              icone: Icone.aparelho,
              cor: Colors.white,
              debugRotulo: 'deixar-controlar',
              aoAtivar: () => unawaited(_deixarControlar()),
            ),
          ],
          extra: celulares.isEmpty
              ? null
              : Wrap(
                  spacing: escala.espaco * 0.5,
                  runSpacing: escala.espaco * 0.4,
                  children: [
                    for (final celular in celulares)
                      BotaoFocavel(
                        rotulo: '${celular.nome} · ${t.controleEsquecer}',
                        icone: Icone.lixeira,
                        cor: Colors.white,
                        compacto: true,
                        debugRotulo: 'esquecer-celular-${celular.id}',
                        aoAtivar: () => unawaited(() async {
                          await _controle.receptor.esquecer(celular.id);
                          await _controle.acompanhar();
                        }()),
                      ),
                  ],
                ),
        ),
      ],
    );
  }

  /// Um tablet: o nome e como ele está, o botão grande de pausar e o
  /// volume em barras. O que se usa pouco (atualizar os vídeos, esquecer o
  /// tablet) fica atrás do "Mais", para o cartão não virar uma fileira de
  /// botões.
  Widget _cartaoDoTablet(Escala escala, Pareado tablet) {
    final situacao = _de(tablet);
    final estado = situacao.estado;
    final volume = estado?.volumeMaximo;
    final t = context.textos;
    final pronto = estado != null && !situacao.ocupado;

    final String selo;
    final Color corDoSelo;
    if (situacao.aviso != null) {
      selo = t.controleForaDeAlcance;
      corDoSelo = CoresCrianca.pink;
    } else if (estado == null) {
      selo = situacao.ocupado
          ? t.controleProcurandoTablet
          : t.controleSemNoticias;
      corDoSelo = CoresCrianca.contorno;
    } else if (estado.pausado) {
      selo = t.controlePausado;
      corDoSelo = CoresCrianca.sun;
    } else {
      selo = t.controleLiberado;
      corDoSelo = CoresCrianca.mint;
    }

    void mudarVolume(int? novo) {
      if (!pronto) return;
      unawaited(_enviar(tablet, estado.copiar(volumeMaximo: () => novo)));
    }

    final pausado = estado?.pausado ?? false;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(escala.raio * 0.8),
        border: Border.all(
          color: estado == null
              ? CoresCrianca.bordaSuave
              : pausado
              ? CoresCrianca.sunDeep
              : CoresCrianca.mintDeep,
          width: 3,
        ),
        boxShadow: CoresCrianca.sombra(y: 5, opacidade: 0.12),
      ),
      padding: EdgeInsets.all(escala.espaco * 0.8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _DesenhoDoTablet(pausado: pausado, conhecido: estado != null),
              SizedBox(width: escala.espaco * 0.7),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tablet.nome,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: escala.t(17),
                        color: CoresCrianca.ink,
                      ),
                    ),
                    SizedBox(height: escala.espaco * 0.2),
                    SeloDeSituacao(selo, cor: corDoSelo),
                  ],
                ),
              ),
              if (situacao.ocupado)
                SizedBox(
                  width: escala.t(18),
                  height: escala.t(18),
                  child: const CircularProgressIndicator(strokeWidth: 2),
                ),
            ],
          ),
          if (situacao.aviso != null) ...[
            SizedBox(height: escala.espaco * 0.5),
            _texto(escala, situacao.aviso!, destaque: true),
          ],
          SizedBox(height: escala.espaco * 0.7),
          if (estado == null || situacao.aviso != null)
            BotaoFocavel(
              rotulo: t.controleProcurar,
              icone: Icone.atualizar,
              cor: Colors.white,
              debugRotulo: 'procurar-${tablet.id}',
              aoAtivar: () => unawaited(_enviar(tablet)),
            )
          else ...[
            BotaoFocavel(
              rotulo: pausado ? t.controleLiberarTablet : t.controlePausar,
              icone: pausado ? Icone.play : Icone.pausa,
              cor: pausado ? CoresCrianca.mint : CoresCrianca.sun,
              debugRotulo: 'pausa-${tablet.id}',
              aoAtivar: () {
                if (!pronto) return;
                unawaited(
                  _enviar(tablet, estado.copiar(pausado: !estado.pausado)),
                );
              },
            ),
            SizedBox(height: escala.espaco * 0.7),
            Row(
              children: [
                IconeBurrow(
                  Icone.volume,
                  tamanho: escala.t(20),
                  cor: CoresCrianca.violeta,
                ),
                SizedBox(width: escala.espaco * 0.4),
                Text(
                  volume == null
                      ? t.controleVolumeSemLimite
                      : t.controleVolumeAte(volume),
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: escala.t(13),
                    color: CoresCrianca.ink,
                  ),
                ),
              ],
            ),
            SizedBox(height: escala.espaco * 0.3),
            if (volume != null)
              MedidorDeVolume(
                limite: volume,
                sufixo: 'volume-${tablet.id}',
                ativo: pronto,
                mostrarRotulo: false,
                aoEscolher: mudarVolume,
                aoMudar: (delta) => mudarVolume(
                  (volume + delta).clamp(
                    LimiteDeVolume.minimo,
                    LimiteDeVolume.maximo,
                  ),
                ),
              ),
          ],
          SizedBox(height: escala.espaco * 0.6),
          Wrap(
            spacing: escala.espaco * 0.5,
            runSpacing: escala.espaco * 0.4,
            children: [
              if (estado != null && situacao.aviso == null)
                BotaoFocavel(
                  rotulo: volume == null
                      ? t.controleLimitar
                      : t.controleTirarLimite,
                  icone: volume == null ? Icone.volume : Icone.fechar,
                  compacto: true,
                  cor: Colors.white,
                  debugRotulo: 'limite-${tablet.id}',
                  aoAtivar: () => mudarVolume(
                    volume == null ? LimiteDeVolume.inicial : null,
                  ),
                ),
              BotaoFocavel(
                rotulo: situacao.aberto ? t.controleMenos : t.controleMais,
                icone: situacao.aberto ? Icone.fechar : Icone.ajustes,
                compacto: true,
                cor: Colors.white,
                debugRotulo: 'mais-${tablet.id}',
                aoAtivar: () =>
                    setState(() => situacao.aberto = !situacao.aberto),
              ),
              if (situacao.aberto) ...[
                BotaoFocavel(
                  rotulo: t.controleAtualizarVideos,
                  icone: Icone.atualizar,
                  compacto: true,
                  cor: Colors.white,
                  debugRotulo: 'atualizar-${tablet.id}',
                  aoAtivar: () {
                    if (!pronto) return;
                    unawaited(_atualizar(tablet));
                  },
                ),
                BotaoFocavel(
                  rotulo: t.controleEsquecer,
                  icone: Icone.lixeira,
                  compacto: true,
                  cor: Colors.white,
                  debugRotulo: 'esquecer-tablet-${tablet.id}',
                  aoAtivar: () => unawaited(_controle.pai.esquecer(tablet.id)),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// O tablet desenhado: tela violeta com o "play" quando está liberado, tela
/// amarela com a pausa quando está pausado, cinza enquanto não responde.
class _DesenhoDoTablet extends StatelessWidget {
  const _DesenhoDoTablet({required this.pausado, required this.conhecido});

  final bool pausado;
  final bool conhecido;

  @override
  Widget build(BuildContext context) {
    final escala = Escala.de(context);
    final largura = escala.t(66);
    final altura = escala.t(48);
    final tela = !conhecido
        ? CoresCrianca.contorno
        : pausado
        ? CoresCrianca.sun
        : CoresCrianca.grape;
    return Container(
      width: largura,
      height: altura,
      padding: EdgeInsets.all(escala.t(5)),
      decoration: BoxDecoration(
        color: CoresCrianca.ink,
        borderRadius: BorderRadius.circular(escala.t(10)),
        boxShadow: CoresCrianca.sombra(y: 3, opacidade: 0.18),
      ),
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: tela,
          borderRadius: BorderRadius.circular(escala.t(6)),
        ),
        child: IconeBurrow(
          !conhecido
              ? Icone.controle
              : pausado
              ? Icone.pausa
              : Icone.play,
          tamanho: escala.t(22),
          cor: CoresCrianca.ink,
        ),
      ),
    );
  }
}

/// O "parear" como mais um cartão da grade, tracejado: o lugar onde o
/// próximo tablet vai entrar. Sem tablet nenhum, explica o que é.
class _CartaoDeParear extends StatelessWidget {
  const _CartaoDeParear({required this.primeiro, required this.aoParear});

  final bool primeiro;
  final VoidCallback aoParear;

  @override
  Widget build(BuildContext context) {
    final escala = Escala.de(context);
    final t = context.textos;
    return CustomPaint(
      painter: _Tracejado(raio: escala.raio * 0.8),
      child: Padding(
        padding: EdgeInsets.all(escala.espaco * 1.1),
        child: Column(
          children: [
            FichaDeIcone(Icone.mais, tamanho: escala.t(46), sombra: false),
            SizedBox(height: escala.espaco * 0.5),
            Text(
              primeiro ? t.controleNenhumTablet : t.controleOutroTablet,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: escala.t(12.5),
                height: 1.3,
                color: CoresCrianca.inkSoft,
              ),
            ),
            SizedBox(height: escala.espaco * 0.7),
            BotaoFocavel(
              rotulo: t.controleParearTablet,
              icone: Icone.mais,
              debugRotulo: 'parear-tablet',
              aoAtivar: aoParear,
            ),
          ],
        ),
      ),
    );
  }
}

class _Tracejado extends CustomPainter {
  _Tracejado({required this.raio});

  final double raio;

  @override
  void paint(Canvas canvas, Size size) {
    final caminho = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          Radius.circular(raio),
        ).deflate(1.5),
      );
    final pincel = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = CoresCrianca.lavanda;
    for (final metrica in caminho.computeMetrics()) {
      for (var d = 0.0; d < metrica.length; d += 16) {
        canvas.drawPath(metrica.extractPath(d, d + 9), pincel);
      }
    }
  }

  @override
  bool shouldRepaint(_Tracejado antigo) => antigo.raio != raio;
}

Widget _texto(Escala escala, String texto, {bool destaque = false}) => Text(
  texto,
  style: TextStyle(
    fontWeight: destaque ? FontWeight.w800 : FontWeight.w600,
    fontSize: escala.t(13),
    height: 1.3,
    color: destaque ? CoresCrianca.ink : CoresCrianca.inkSoft,
  ),
);

Widget _codigoGrande(Escala escala, String codigo) => Padding(
  padding: EdgeInsets.symmetric(vertical: escala.espaco),
  child: Text(
    codigo,
    textAlign: TextAlign.center,
    style: TextStyle(
      fontWeight: FontWeight.w900,
      fontSize: escala.t(44),
      letterSpacing: 4,
      color: CoresCrianca.violeta,
    ),
  ),
);

/// No celular: acha os tablets esperando pareamento, pareia e mostra o
/// código para conferir. Devolve o tablet pareado.
class _TelaDeParearTablet extends StatefulWidget {
  const _TelaDeParearTablet({required this.controle});

  final ControlePorPerto controle;

  @override
  State<_TelaDeParearTablet> createState() => _TelaDeParearTabletState();
}

class _TelaDeParearTabletState extends State<_TelaDeParearTablet> {
  final _achados = <Encontrado>[];
  bool _buscando = false;
  PareamentoNoCelular? _pareamento;
  String? _aviso;

  @override
  void initState() {
    super.initState();
    unawaited(_buscar());
  }

  @override
  void dispose() {
    unawaited(_pareamento?.cancelar());
    super.dispose();
  }

  Future<void> _buscar() async {
    setState(() {
      _buscando = true;
      _achados.clear();
      _aviso = null;
    });
    await for (final achado in widget.controle.pai.buscar()) {
      if (!mounted) return;
      if (achado.apresentacao.pareando) setState(() => _achados.add(achado));
    }
    if (mounted) setState(() => _buscando = false);
  }

  Future<void> _parear(Encontrado tablet) async {
    try {
      final pareamento = await widget.controle.pai.parear(tablet);
      if (!mounted) {
        await pareamento.cancelar();
        return;
      }
      setState(() => _pareamento = pareamento);
      final pareado = await pareamento.concluido;
      if (mounted) Navigator.of(context).pop(pareado);
    } on ErroDoControle catch (erro) {
      if (!mounted) return;
      setState(() {
        _pareamento = null;
        _aviso = erro.falha == FalhaDoControle.recusado
            ? context.textos.controlePareamentoNaoConfirmado
            : fraseDaFalha(erro.falha);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _pareamento = null;
        _aviso = fraseDaFalha(FalhaDoControle.semResposta);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ShellPaisagem(
      mostrarManchas: false,
      corpo: (context) {
        final escala = Escala.de(context);
        final t = context.textos;
        final pareamento = _pareamento;
        return ListView(
          padding: EdgeInsets.only(bottom: escala.espaco * 2),
          children: [
            CabecalhoDosPais(
              titulo: t.controleParearTablet,
              autofocusNoVoltar: true,
            ),
            if (pareamento != null) ...[
              _texto(escala, t.controleConfiraNumero),
              _codigoGrande(escala, pareamento.codigo),
              _texto(escala, t.controleNumeroOutro),
            ] else ...[
              if (_aviso != null) ...[
                _texto(escala, _aviso!, destaque: true),
                SizedBox(height: escala.espaco * 0.6),
              ],
              _texto(escala, t.controleNoTabletAbra),
              SizedBox(height: escala.espaco),
              for (final achado in _achados)
                Padding(
                  padding: EdgeInsets.only(bottom: escala.espaco * 0.5),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: BotaoFocavel(
                      rotulo: achado.apresentacao.nome,
                      icone: Icone.aparelho,
                      debugRotulo: 'parear-com-${achado.id}',
                      aoAtivar: () => unawaited(_parear(achado)),
                    ),
                  ),
                ),
              if (_buscando)
                _texto(escala, t.controleProcurando)
              else ...[
                if (_achados.isEmpty) _texto(escala, t.controleNenhumEsperando),
                SizedBox(height: escala.espaco * 0.5),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: BotaoFocavel(
                    rotulo: t.controleProcurarDeNovo,
                    icone: Icone.atualizar,
                    cor: Colors.white,
                    debugRotulo: 'procurar-de-novo',
                    aoAtivar: () => unawaited(_buscar()),
                  ),
                ),
              ],
            ],
          ],
        );
      },
    );
  }
}

/// No tablet: espera o celular do pai e mostra o código para o adulto
/// conferir e confirmar.
class _TelaDeEsperarCelular extends StatefulWidget {
  const _TelaDeEsperarCelular({required this.controle});

  final ControlePorPerto controle;

  @override
  State<_TelaDeEsperarCelular> createState() => _TelaDeEsperarCelularState();
}

class _TelaDeEsperarCelularState extends State<_TelaDeEsperarCelular> {
  /// `null` esperando; `true` pareou; `false` o tempo acabou.
  bool? _resultado;

  @override
  void initState() {
    super.initState();
    unawaited(_esperar());
  }

  @override
  void dispose() {
    widget.controle.receptor.encerrarPareamento();
    // Sem celular pareado, o anúncio do pareamento não fica ligado.
    unawaited(widget.controle.acompanhar());
    super.dispose();
  }

  Future<void> _esperar() async {
    setState(() => _resultado = null);
    final pareou = await widget.controle.receptor.esperarPareamento();
    if (mounted) setState(() => _resultado = pareou);
  }

  @override
  Widget build(BuildContext context) {
    final receptor = widget.controle.receptor;
    return ShellPaisagem(
      mostrarManchas: false,
      corpo: (context) {
        final escala = Escala.de(context);
        final t = context.textos;
        return ValueListenableBuilder(
          valueListenable: receptor.pedido,
          builder: (context, pedido, _) => ListView(
            padding: EdgeInsets.only(bottom: escala.espaco * 2),
            children: [
              CabecalhoDosPais(
                titulo: t.controleDeixarCelular,
                autofocusNoVoltar: true,
              ),
              if (_resultado == true) ...[
                _texto(escala, t.controleObedece, destaque: true),
              ] else if (_resultado == false) ...[
                _texto(escala, t.controleNenhumPareou, destaque: true),
                SizedBox(height: escala.espaco * 0.5),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: BotaoFocavel(
                    rotulo: t.controleEsperarDeNovo,
                    icone: Icone.atualizar,
                    debugRotulo: 'esperar-de-novo',
                    aoAtivar: () => unawaited(_esperar()),
                  ),
                ),
              ] else if (pedido == null) ...[
                _texto(escala, t.controleNoCelularAbra),
                SizedBox(height: escala.espaco),
                _texto(escala, t.controleEsperandoCelular),
              ] else ...[
                _texto(escala, t.controleQuerControlar(pedido.nomeDoCelular)),
                _codigoGrande(escala, pedido.codigo),
                Wrap(
                  spacing: escala.espaco * 0.6,
                  children: [
                    BotaoFocavel(
                      rotulo: t.controleNumerosBatem,
                      icone: Icone.confirmar,
                      cor: CoresCrianca.mint,
                      autofocus: true,
                      debugRotulo: 'numeros-batem',
                      aoAtivar: pedido.confirmar,
                    ),
                    BotaoFocavel(
                      rotulo: t.controleNaoBatem,
                      icone: Icone.fechar,
                      cor: Colors.white,
                      debugRotulo: 'numeros-nao-batem',
                      aoAtivar: pedido.recusar,
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
