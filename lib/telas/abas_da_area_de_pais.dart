import 'dart:async';

import 'package:flutter/material.dart';

import '../apps/apps_do_aparelho.dart';

import '../controle/controle_por_perto.dart';
import '../dados/banco.dart';
import '../kid/cores.dart';
import '../kid/temas.dart';
import '../l10n/idioma.dart';
import '../l10n/lingua_do_android.dart';
import '../sincronia/controle.dart';
import '../sincronia/rodada.dart';
import '../ui/botao_focavel.dart';
import '../ui/cabecalho_dos_pais.dart';
import '../ui/escala.dart';
import '../ui/escolha_de_lingua.dart';
import '../ui/icones.dart';
import '../ui/item_focavel.dart';
import '../ui/marca.dart';
import '../ui/modo_tv.dart';
import 'cartao_do_drive.dart';
import 'controle_por_perto.dart';
import 'definir_pin.dart';
import 'historico.dart';
import 'perfis.dart';
import 'apps_da_crianca.dart';
import 'tempo_de_tela.dart';
import 'troca_de_catalogo.dart';
import 'tutorial_dos_pais.dart';

/// Abre uma tela por cima da área dos pais e, na volta, relê o que ela
/// mostra. Vem da [AreaDePais], que é quem sabe o que reler.
typedef AbrirTela = Future<void> Function(Widget tela);

/// A aba "Crianças": um cartão por criança, e embaixo de cada uma o que é
/// só dela — o histórico, o tempo de tela e os apps.
///
/// Até 19/12 eram quatro atalhos para a família inteira (perfis, tempo,
/// categorias, histórico), e cada tela pedia de novo para escolher a
/// criança. O usuário pediu o contrário: primeiro a criança, depois o que
/// é dela. As categorias foram para a aba Vídeos, que é onde elas se usam.
///
/// A galeria nos temas mora aqui, e não num "Ajustes" genérico, porque a
/// pergunta que ela responde é sobre a criança: ela pode pôr uma foto de
/// fundo sozinha?
class AbaDasCriancas extends StatefulWidget {
  const AbaDasCriancas({
    super.key,
    required this.banco,
    required this.familiaId,
    required this.abrir,
  });

  final Banco banco;
  final String familiaId;
  final AbrirTela abrir;

  @override
  State<AbaDasCriancas> createState() => _AbaDasCriancasState();
}

/// O dia de uma criança até agora, para o resumo no botão do tempo.
typedef _Hoje = ({int minutos, int? limite});

class _AbaDasCriancasState extends State<AbaDasCriancas> {
  /// `null` até o banco responder.
  List<PerfilDeCrianca>? _perfis;
  final _hoje = <String, _Hoje>{};
  final _apps = <String, int>{};

  /// Se há apps do aparelho para liberar. Só o lado nativo liga: na TV e no
  /// iOS o botão "Apps" nem aparece.
  bool _appsDisponiveis = false;

  /// Se a criança pega foto da galeria nos temas sem o PIN. `null` até o
  /// banco responder.
  bool? _galeriaLiberada;

  @override
  void initState() {
    super.initState();
    unawaited(_carregar());
    unawaited(_lerGaleria());
    // À parte: é canal nativo, e num widget test ele nunca responde.
    unawaited(_verificarApps());
  }

  Future<void> _carregar() async {
    final banco = widget.banco;
    final perfis = await banco.perfisDaFamilia(widget.familiaId);
    for (final perfil in perfis) {
      final regra = await banco.regraDeTempo(perfil.id);
      final segundos =
          await banco.segundosAssistidosHoje(perfil.id) +
          await banco.segundosEmAppsHoje(perfil.id);
      final extras = await banco.minutosExtrasHoje(perfil.id);
      final limite = regra?.minutosPorDia;
      _hoje[perfil.id] = (
        minutos: segundos ~/ 60,
        limite: limite == null ? null : limite + extras,
      );
      _apps[perfil.id] = (await banco.pacotesLiberados(perfil.id)).length;
    }
    if (mounted) setState(() => _perfis = perfis);
  }

  Future<void> _verificarApps() async {
    final ha = await AppsDoAparelho.disponivel();
    if (mounted && ha) setState(() => _appsDisponiveis = true);
  }

  Future<void> _lerGaleria() async {
    final liberada = await widget.banco.galeriaLiberada();
    if (mounted) setState(() => _galeriaLiberada = liberada);
  }

  /// Vale na hora: a tela de temas lê o ajuste toda vez que abre.
  Future<void> _alternarGaleria() async {
    final liberar = !(_galeriaLiberada ?? false);
    await widget.banco.definirGaleriaLiberada(liberar);
    if (mounted) setState(() => _galeriaLiberada = liberar);
  }

  /// Abre a tela e, na volta, relê os resumos: o tempo e os apps podem ter
  /// mudado lá dentro.
  Future<void> _abrir(Widget tela) async {
    await widget.abrir(tela);
    if (mounted) await _carregar();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.textos;
    final escala = Escala.de(context);
    final banco = widget.banco;
    final familiaId = widget.familiaId;
    final ehTv = ModoTv.ativo.value;
    final liberada = _galeriaLiberada;
    final perfis = _perfis;
    if (perfis == null) {
      return Padding(
        padding: EdgeInsets.all(escala.espaco * 2),
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    final gerenciar = BotaoFocavel(
      rotulo: perfis.isEmpty ? t.criancasAdicionar : t.criancasGerenciar,
      icone: perfis.isEmpty ? Icone.mais : Icone.perfis,
      cor: perfis.isEmpty ? CoresCrianca.violeta : Colors.white,
      compacto: perfis.isNotEmpty,
      debugRotulo: 'gerenciar-criancas',
      aoAtivar: () => _abrir(TelaPerfis(banco: banco, familiaId: familiaId)),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (perfis.isEmpty)
          CartaoDeAjuste(
            icone: Icone.perfis,
            titulo: t.criancasNenhumaTitulo,
            texto: t.criancasNenhuma,
            botoes: [gerenciar],
          )
        else ...[
          FocusTraversalGroup(
            child: LayoutBuilder(
              builder: (context, r) {
                final colunas = r.maxWidth >= 700 ? 2 : 1;
                final vao = escala.espaco * 0.8;
                final largura = (r.maxWidth - vao * (colunas - 1)) / colunas;
                return Wrap(
                  spacing: vao,
                  runSpacing: vao,
                  children: [
                    for (final perfil in perfis)
                      SizedBox(
                        width: largura,
                        child: _CartaoDaCrianca(
                          perfil: perfil,
                          hoje: _hoje[perfil.id],
                          apps: _appsDisponiveis && !ehTv
                              ? _apps[perfil.id] ?? 0
                              : null,
                          aoAbrir: _abrir,
                          banco: banco,
                          familiaId: familiaId,
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: escala.espaco * 0.8),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: gerenciar,
            ),
          ),
        ],
        // A galeria é do celular e do tablet: a TV não tem.
        if (!ehTv && const FotosDaGaleria().disponivel && liberada != null)
          CartaoDeAjuste(
            icone: Icone.fotos,
            titulo: t.criancasGaleria,
            selo: liberada
                ? t.criancasGaleriaLiberada
                : t.criancasGaleriaBloqueada,
            corDoSelo: liberada ? CoresCrianca.mint : CoresCrianca.contorno,
            texto: liberada
                ? t.criancasGaleriaLiberadaTexto
                : t.criancasGaleriaBloqueadaTexto,
            botoes: [
              BotaoFocavel(
                rotulo: liberada
                    ? t.criancasBloquearGaleria
                    : t.criancasLiberarGaleria,
                icone: liberada ? Icone.cadeado : Icone.fotos,
                cor: Colors.white,
                debugRotulo: 'alternar-galeria',
                aoAtivar: () => unawaited(_alternarGaleria()),
              ),
            ],
          ),
      ],
    );
  }
}

/// Uma criança: a bolinha com a cor e a inicial dela, o nome, e embaixo os
/// três botões que são só dela.
class _CartaoDaCrianca extends StatelessWidget {
  const _CartaoDaCrianca({
    required this.perfil,
    required this.hoje,
    required this.apps,
    required this.aoAbrir,
    required this.banco,
    required this.familiaId,
  });

  final PerfilDeCrianca perfil;
  final _Hoje? hoje;

  /// Quantos apps ela tem liberados; `null` onde não há apps para liberar.
  final int? apps;
  final Future<void> Function(Widget tela) aoAbrir;
  final Banco banco;
  final String familiaId;

  @override
  Widget build(BuildContext context) {
    final escala = Escala.de(context);
    final t = context.textos;
    final cor = corDoPerfil(perfil.corTema);
    final hoje = this.hoje;
    final tempo = hoje == null
        ? t.criancasTempoDeTelaDetalhe
        : hoje.limite == null
        ? t.criancasTempoSemLimite(hoje.minutos)
        : t.criancasTempoHoje(hoje.minutos, hoje.limite!);
    final passou =
        hoje != null && hoje.limite != null && hoje.minutos >= hoje.limite!;

    final botoes = [
      _BotaoDaCrianca(
        icone: Icone.historico,
        rotulo: t.criancasHistorico,
        detalhe: t.criancasHistoricoDaCrianca,
        cor: CoresCrianca.grape,
        debugRotulo: 'historico-de-${perfil.nome}',
        aoTocar: () => aoAbrir(
          TelaHistorico(
            banco: banco,
            familiaId: familiaId,
            perfilId: perfil.id,
          ),
        ),
      ),
      _BotaoDaCrianca(
        icone: Icone.despertador,
        rotulo: t.criancasTempoDeTela,
        detalhe: tempo,
        destaque: passou,
        cor: CoresCrianca.sun,
        debugRotulo: 'tempo-de-${perfil.nome}',
        aoTocar: () => aoAbrir(
          TelaTempoDeTela(
            banco: banco,
            familiaId: familiaId,
            perfilId: perfil.id,
          ),
        ),
      ),
      if (apps != null)
        _BotaoDaCrianca(
          icone: Icone.jogos,
          rotulo: t.criancasApps,
          detalhe: t.criancasAppsLiberados(apps!),
          cor: CoresCrianca.mint,
          debugRotulo: 'apps-de-${perfil.nome}',
          aoTocar: () => aoAbrir(
            TelaDeAppsDaCrianca(
              banco: banco,
              familiaId: familiaId,
              perfilId: perfil.id,
            ),
          ),
        ),
    ];

    return Container(
      padding: EdgeInsets.all(escala.espaco * 0.8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(escala.raio * 0.8),
        border: BorderDirectional(top: BorderSide(color: cor, width: 6)),
        boxShadow: CoresCrianca.sombra(y: 5, opacidade: 0.12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: escala.t(48),
                height: escala.t(48),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: cor,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: CoresCrianca.sombra(y: 3, opacidade: 0.15),
                ),
                child: Text(
                  perfil.nome.isEmpty ? '?' : perfil.nome[0].toUpperCase(),
                  style: TextStyle(
                    fontSize: escala.t(22),
                    fontWeight: FontWeight.w900,
                    color: CoresCrianca.letraSobre(cor),
                  ),
                ),
              ),
              SizedBox(width: escala.espaco * 0.7),
              Expanded(
                child: Text(
                  perfil.nome,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: escala.t(19),
                    color: CoresCrianca.ink,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: escala.espaco * 0.7),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < botoes.length; i++) ...[
                  if (i > 0) SizedBox(width: escala.espaco * 0.5),
                  Expanded(child: botoes[i]),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Um dos botões embaixo da criança: ficha, nome e um resumo curto.
class _BotaoDaCrianca extends StatelessWidget {
  const _BotaoDaCrianca({
    required this.icone,
    required this.rotulo,
    required this.detalhe,
    required this.cor,
    required this.debugRotulo,
    required this.aoTocar,
    this.destaque = false,
  });

  final Icone icone;
  final String rotulo;
  final String detalhe;
  final Color cor;
  final String debugRotulo;
  final VoidCallback aoTocar;

  /// O detalhe pede atenção (o tempo do dia acabou).
  final bool destaque;

  @override
  Widget build(BuildContext context) {
    final escala = Escala.de(context);
    return ItemFocavel(
      debugRotulo: debugRotulo,
      aoAtivar: aoTocar,
      construir: (context, focado, pressionado) => AnimatedScale(
        duration: const Duration(milliseconds: 120),
        scale: focado ? 1.04 : (pressionado ? 0.97 : 1.0),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding: EdgeInsets.all(escala.espaco * 0.55),
          decoration: BoxDecoration(
            color: CoresCrianca.tintaLavanda,
            borderRadius: BorderRadius.circular(escala.raio * 0.6),
            border: Border.all(
              color: focado ? CoresCrianca.ink : Colors.transparent,
              width: 3,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FichaDeIcone(
                icone,
                tamanho: escala.t(34),
                cor: cor,
                sombra: false,
              ),
              SizedBox(height: escala.espaco * 0.35),
              Text(
                rotulo,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: escala.t(13.5),
                  color: CoresCrianca.ink,
                ),
              ),
              Text(
                detalhe,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: destaque ? FontWeight.w900 : FontWeight.w600,
                  fontSize: escala.t(11.5),
                  height: 1.25,
                  color: destaque
                      ? CoresCrianca.coralFundo
                      : CoresCrianca.inkSoft,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Manda o que mudou aqui para o Google Drive e pede aos tablets por perto
/// que busquem agora — o "atualiza lá" depois de liberar uma leva de
/// vídeos. Sem isto o tablet pegava sozinho na rodada de 5 minutos.
///
/// Devolve o que aconteceu, numa frase para o pai.
Future<String> atualizarAparelhos(Textos t) async {
  final drive = ControleDoDrive.doApp;
  final perto = ControlePorPerto.doApp;
  final frases = <String>[];
  if (drive != null && drive.estado.conectado) {
    final situacao = await drive.sincronizar();
    frases.add(
      situacao == Situacao.emDia ? t.sincDriveEmDia : t.sincDriveNaoSincronizou,
    );
  }
  final avisos = await perto?.avisarAparelhos() ?? const [];
  for (final a in avisos) {
    frases.add(fraseDoAvisoDeSincronia(a));
  }
  if (avisos.isEmpty && (perto?.pai.tablets.isEmpty ?? true)) {
    frases.add(t.sincPareieNaAbaControle);
  }
  return frases.join(' ');
}

/// Se há para onde mandar: o Drive ligado, ou algum tablet pareado no
/// controle por perto.
bool temParaOndeMandar() =>
    (ControleDoDrive.doApp?.estado.conectado ?? false) ||
    (ControlePorPerto.doApp?.pai.tablets.isNotEmpty ?? false);

/// O "Sincronizar" do alto da área dos pais, em todas as abas: o pai libera
/// uma leva de vídeos e manda para os aparelhos sem procurar onde.
///
/// Sem Drive e sem tablet pareado não há para onde mandar: o toque leva à
/// aba Sincronizar, onde se liga um dos dois.
class BotaoDeSincronizar extends StatefulWidget {
  const BotaoDeSincronizar({
    super.key,
    required this.aoSemDestino,
    required this.aoTerminar,
  });

  final VoidCallback aoSemDestino;

  /// O que aconteceu, numa frase, para a área dos pais mostrar.
  final ValueChanged<String> aoTerminar;

  @override
  State<BotaoDeSincronizar> createState() => _BotaoDeSincronizarState();
}

class _BotaoDeSincronizarState extends State<BotaoDeSincronizar> {
  bool _sincronizando = false;

  /// Acende por uns segundos depois de terminar: "Em dia".
  bool _pronto = false;
  Timer? _apagar;

  @override
  void dispose() {
    _apagar?.cancel();
    super.dispose();
  }

  Future<void> _sincronizar() async {
    if (_sincronizando) return;
    if (!temParaOndeMandar()) {
      widget.aoSemDestino();
      return;
    }
    final t = context.textos;
    setState(() {
      _sincronizando = true;
      _pronto = false;
    });
    String frase;
    try {
      frase = await atualizarAparelhos(t);
    } finally {
      if (mounted) setState(() => _sincronizando = false);
    }
    if (!mounted) return;
    setState(() => _pronto = true);
    widget.aoTerminar(frase);
    _apagar?.cancel();
    _apagar = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => _pronto = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.textos;
    return BotaoFocavel(
      rotulo: _sincronizando
          ? t.sincAtualizando
          : _pronto
          ? t.sincEmDia
          : t.sincSincronizar,
      icone: _pronto ? Icone.confirmar : Icone.atualizar,
      cor: _pronto ? CoresCrianca.mint : CoresCrianca.violeta,
      compacto: true,
      debugRotulo: 'sincronizar-agora',
      aoAtivar: () => unawaited(_sincronizar()),
    );
  }
}

/// A aba "Sincronizar": tudo que leva o catálogo de um aparelho para outro,
/// num lugar só — o botão de mandar agora, o Google Drive (automático) e o
/// arquivo de texto (à mão, para a TV e para quem não usa Google).
///
/// Antes o Drive ficava nos Ajustes, o arquivo de texto num atalho chamado
/// "Levar junto" e o "Atualizar aparelhos" num terceiro lugar. Eram três
/// jeitos de fazer a mesma coisa, cada um num canto.
class AbaDeSincronizar extends StatefulWidget {
  const AbaDeSincronizar({
    super.key,
    required this.banco,
    required this.familiaId,
    required this.abrir,
  });

  final Banco banco;
  final String familiaId;
  final AbrirTela abrir;

  @override
  State<AbaDeSincronizar> createState() => _AbaDeSincronizarState();
}

class _AbaDeSincronizarState extends State<AbaDeSincronizar> {
  /// Se este aparelho conecta ao Google (Android com os serviços do
  /// Google). `null` até o lado nativo responder: só então o cartão do
  /// Drive aparece, para não piscar "indisponível" e trocar em seguida.
  bool? _driveDisponivel;

  /// "Atualizar agora" em andamento, e como terminou.
  bool _atualizando = false;
  String? _resultado;

  @override
  void initState() {
    super.initState();
    // Sem esperar: num widget test o canal nativo nunca responde, e a aba
    // não pode ficar presa nele.
    unawaited(_verificarDrive());
  }

  Future<void> _verificarDrive() async {
    final pode =
        ControleDoDrive.doApp != null &&
        await ControleDoDrive.disponivelNoAparelho();
    if (mounted) setState(() => _driveDisponivel = pode);
  }

  static bool _temParaOndeMandar({required bool driveConectado}) =>
      driveConectado ||
      (ControlePorPerto.doApp?.pai.tablets.isNotEmpty ?? false);

  /// O mesmo "Sincronizar" do alto da área dos pais.
  Future<void> _atualizarAparelhos() async {
    if (_atualizando) return;
    setState(() {
      _atualizando = true;
      _resultado = null;
    });
    final t = context.textos;
    String? frase;
    try {
      frase = await atualizarAparelhos(t);
    } finally {
      if (mounted) {
        setState(() {
          _atualizando = false;
          _resultado = frase;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final drive = ControleDoDrive.doApp;
    if (drive == null) return _corpo(context, driveConectado: false);
    // O cartão "Atualizar agora" aparece no instante em que o Drive conecta,
    // sem precisar sair e voltar.
    return ValueListenableBuilder<VistaDoDrive>(
      valueListenable: drive.vista,
      builder: (context, vista, _) =>
          _corpo(context, driveConectado: vista.estado.conectado),
    );
  }

  Widget _corpo(BuildContext context, {required bool driveConectado}) {
    final t = context.textos;
    final drive = ControleDoDrive.doApp;
    final disponivel = _driveDisponivel;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_temParaOndeMandar(driveConectado: driveConectado))
          CartaoDeAjuste(
            icone: Icone.atualizar,
            titulo: t.sincAtualizarAparelhos,
            texto: t.sincAtualizarAparelhosTexto,
            botoes: [
              BotaoFocavel(
                rotulo: _atualizando ? t.sincAtualizando : t.sincAtualizarAgora,
                icone: Icone.atualizar,
                debugRotulo: 'atualizar-aparelhos',
                aoAtivar: () => unawaited(_atualizarAparelhos()),
              ),
            ],
            extra: _resultado == null || _resultado!.isEmpty
                ? null
                : _Aviso(_resultado!),
          ),
        if (disponivel == true && drive != null)
          CartaoDoDrive(controle: drive)
        else if (disponivel == false)
          CartaoDeAjuste(
            icone: Icone.nuvem,
            titulo: t.sincGoogleDrive,
            selo: t.sincIndisponivelAqui,
            texto: t.sincSemServicosDoGoogle,
          ),
        CartaoDeAjuste(
          icone: Icone.arquivo,
          titulo: t.sincArquivoDeTexto,
          texto: t.sincArquivoDeTextoTexto,
          botoes: [
            BotaoFocavel(
              rotulo: t.sincEnviar,
              icone: Icone.enviar,
              cor: CoresCrianca.sky,
              debugRotulo: 'enviar-arquivo',
              aoAtivar: () => widget.abrir(
                TelaTrocaDeCatalogo(
                  banco: widget.banco,
                  familiaId: widget.familiaId,
                ),
              ),
            ),
            BotaoFocavel(
              rotulo: t.sincReceber,
              icone: Icone.receber,
              cor: CoresCrianca.mint,
              debugRotulo: 'receber-arquivo',
              aoAtivar: () => widget.abrir(
                TelaTrocaDeCatalogo(
                  banco: widget.banco,
                  familiaId: widget.familiaId,
                  comecarEm: ModoDaTroca.importar,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// A aba "Ajustes": a língua do app, o PIN que tranca a área dos pais, o
/// passo a passo e o que é o Burrow.
///
/// A língua vem primeiro: o app começa na língua do aparelho, ou em inglês
/// se não tiver a dele, e quem não lê a língua da tela precisa achar as
/// bandeirinhas sem ler nada.
class AbaDeAjustes extends StatefulWidget {
  const AbaDeAjustes({super.key, required this.banco});

  final Banco banco;

  @override
  State<AbaDeAjustes> createState() => _AbaDeAjustesState();
}

class _AbaDeAjustesState extends State<AbaDeAjustes> {
  String? _aviso;

  /// Grava e troca na hora: o `MaterialApp` escuta [Idioma.atual] e refaz o
  /// app inteiro, esta tela inclusive, na língua nova.
  Future<void> _escolherLingua(Lingua lingua) async {
    if (lingua == Idioma.atual.value) return;
    await widget.banco.definirLingua(lingua);
    Idioma.definir(lingua);
    LinguaDoAndroid.contar(lingua);
    // O aviso do PIN ficou na língua anterior.
    if (mounted) setState(() => _aviso = null);
  }

  /// Quem chegou aqui já digitou o PIN na porta — trocar não pede o antigo
  /// de novo, é o mesmo fluxo de criar (digitar e confirmar).
  Future<void> _trocarPin() async {
    final trocou = await DefinirPin.conduzir(context, widget.banco);
    if (!mounted) return;
    setState(
      () => _aviso = trocou
          ? context.textos.senhaTrocada
          : context.textos.senhaContinua,
    );
  }

  @override
  Widget build(BuildContext context) {
    final escala = Escala.de(context);
    final t = context.textos;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CartaoDeAjuste(
          icone: Icone.lingua,
          titulo: t.ajustesLingua,
          texto: t.ajustesLinguaTexto,
          extra: ValueListenableBuilder<Lingua>(
            valueListenable: Idioma.atual,
            builder: (context, atual, _) => EscolhaDeLingua(
              atual: atual,
              aoEscolher: (lingua) => unawaited(_escolherLingua(lingua)),
            ),
          ),
        ),
        CartaoDeAjuste(
          icone: Icone.cadeado,
          titulo: t.senhaDosPais,
          texto: t.senhaDosPaisTexto,
          botoes: [
            BotaoFocavel(
              rotulo: t.senhaTrocar,
              icone: Icone.pin,
              debugRotulo: 'trocar-pin',
              aoAtivar: _trocarPin,
            ),
          ],
          extra: _aviso == null ? null : _Aviso(_aviso!),
        ),
        CartaoDeAjuste(
          icone: Icone.lampada,
          titulo: t.senhaComoFunciona,
          texto: t.senhaComoFuncionaTexto,
          botoes: [
            BotaoFocavel(
              rotulo: t.senhaVerPassoAPasso,
              icone: Icone.olho,
              cor: CoresCrianca.sky,
              debugRotulo: 'ver-tutorial',
              aoAtivar: () =>
                  TutorialDosPais.mostrar(context, primeiraVez: false),
            ),
          ],
        ),
        CartaoDosPais(
          child: Row(
            children: [
              Cabaninha(altura: escala.t(44)),
              SizedBox(width: escala.espaco),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    NomeBurrow(tamanho: escala.t(20)),
                    SizedBox(height: escala.espaco * 0.3),
                    Text(
                      t.senhaSobreOApp(Marca.nome),
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: escala.t(12.5),
                        height: 1.3,
                        color: CoresCrianca.inkSoft,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// O resultado de uma ação, dentro do cartão que a fez.
class _Aviso extends StatelessWidget {
  const _Aviso(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) {
    final escala = Escala.de(context);
    return Text(
      texto,
      style: TextStyle(
        fontWeight: FontWeight.w800,
        fontSize: escala.t(12.5),
        height: 1.3,
        color: CoresCrianca.ink,
      ),
    );
  }
}
