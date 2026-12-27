import 'dart:async';

import 'package:flutter/material.dart';

import '../apps/apps_do_aparelho.dart';
import '../auth/atalho_da_trava.dart';
import '../auth/tela_inicial.dart';
import '../auth/trava_no_app.dart';
import '../dados/banco.dart';
import '../kid/cores.dart';
import '../l10n/idioma.dart';
import '../player/limite_de_volume.dart';
import '../tempo/fora_do_burrow.dart';
import '../ui/barras_do_sistema.dart';
import '../ui/botao_focavel.dart';
import '../ui/cabecalho_dos_pais.dart';
import '../ui/escala.dart';
import '../ui/icones.dart';
import '../ui/marca.dart';
import '../ui/modo_tv.dart';

/// A aba "Este aparelho": o que deixa ESTE aparelho seguro para a criança —
/// o Burrow como tela inicial, a barra do Android, a trava, a trava rápida e
/// o limite de volume.
///
/// Era a tela "À prova de criança", escondida atrás de um cartão na aba
/// Controle. Em 19/12 o usuário pediu que ela virasse aba, e que a tela
/// inicial deixasse de parecer "uma opção comum": é um dos carros-chefes do
/// produto. Por isso ela abre a aba num cartão grande, com a arte das
/// referências e o que ela faz pela criança, e os outros ajustes vêm depois.
///
/// Tudo vale só para este aparelho: a escolha mora nele, e não vai na troca
/// de catálogo.
class AbaEsteAparelho extends StatefulWidget {
  const AbaEsteAparelho({
    super.key,
    required this.banco,
    this.antes = const [],
    this.porta,
    this.aoMudar,
  });

  final Banco banco;

  /// O que espera uma decisão do pai, antes de tudo: os apps novos.
  final List<Widget> antes;

  /// Os atalhos para a Play Store, os ajustes do Android e os outros apps.
  /// Só existem com o Burrow como tela inicial, e moram dentro do cartão
  /// dela.
  final Widget? porta;

  /// Algo mudou aqui: a área dos pais relê o resumo do cabeçalho e a porta.
  final VoidCallback? aoMudar;

  @override
  State<AbaEsteAparelho> createState() => _AbaEsteAparelhoState();
}

class _AbaEsteAparelhoState extends State<AbaEsteAparelho> {
  String? _aviso;

  /// Se este aparelho deixa o app segurar o volume. Começa `false` e só o
  /// lado nativo liga: no iOS e em aparelho de volume fixo o cartão nem
  /// aparece, em vez de prometer um limite que não vale.
  bool _volumeLimitavel = false;

  /// A trava no app como o Android a vê agora. `null` até ele responder que
  /// dá para fixar — na TV, no iOS e num widget test sem canal, para sempre,
  /// e aí o cartão nem aparece.
  SituacaoDaTrava? _trava;
  ProtecaoDaTrava? _protecao;

  /// Se o Burrow é a tela inicial deste aparelho. `null` até o Android
  /// responder que dá para ser — na TV, no iOS e num widget test sem canal,
  /// para sempre, e aí o cartão nem aparece.
  SituacaoDaTelaInicial? _telaInicial;

  /// Se o Burrow tem o "Acesso ao uso" do Android, sem o qual não sabe qual
  /// app está na tela e não barra os que o pai não liberou. Só importa com
  /// ele sendo a tela inicial; `null` até o Android responder.
  bool? _podeVigiar;

  /// Relê a trava e a tela inicial quando o app volta a ter a tela: depois da
  /// pergunta "Fixar app?" do Android, de alguém soltar pela senha de tela, e
  /// da volta da lista de telas iniciais dos ajustes do Android.
  late final AppLifecycleListener _ciclo;

  /// Confere a trava a cada segundo depois de pedir para fixar.
  ///
  /// Só voltar o foco não basta: no emulador o app recebe a tela de volta
  /// antes de o Android terminar de fixar, e o cartão ficava dizendo "solto"
  /// com o app já travado.
  Timer? _esperaDaTrava;

  @override
  void initState() {
    super.initState();
    // Sem esperar: num widget test o canal nativo nunca responde, e a aba
    // não pode ficar presa nele.
    unawaited(_verificarVolume());
    unawaited(_lerTrava());
    unawaited(_lerTelaInicial());
    _ciclo = AppLifecycleListener(
      onResume: () {
        unawaited(_lerTrava());
        unawaited(_lerTelaInicial());
      },
    );
  }

  @override
  void dispose() {
    _esperaDaTrava?.cancel();
    _ciclo.dispose();
    super.dispose();
  }

  void _avisarQueMudou() => widget.aoMudar?.call();

  Future<void> _lerTelaInicial() async {
    final situacao = await TelaInicial.situacao();
    if (!mounted) return;
    final nova = situacao == SituacaoDaTelaInicial.indisponivel
        ? null
        : situacao;
    if (nova != _telaInicial) setState(() => _telaInicial = nova);
    // À parte: é outro canal, e o cartão não espera por ele para aparecer.
    if (nova == SituacaoDaTelaInicial.ligada) unawaited(_lerVigia());
  }

  Future<void> _lerVigia() async {
    final pode = await const CanalDaVolta().podeVigiar();
    if (mounted && pode != _podeVigiar) setState(() => _podeVigiar = pode);
  }

  /// A lista "Acesso ao uso" dos ajustes do Android, aberta como pai: fora
  /// dos recentes, e sem o Burrow se abrir por cima (a área dos pais está
  /// aberta). A volta relê o cartão.
  Future<void> _permitirAcessoAoUso() async {
    final abriu = await AppsDoAparelho.abrirComoPai(
      porta: PortaDoAparelho.acessoAoUso,
    );
    if (!mounted || abriu) return;
    setState(() => _aviso = context.textos.paisAndroidNaoAbriuAjustes);
  }

  /// Ligar abre a caixa do Android; se ele disser sim, o app fecha e reabre
  /// como tela inicial, então não há aviso a mostrar. Desligar com o Burrow
  /// aberto como tela inicial leva o pai para a tela inicial de antes.
  Future<void> _alternarTelaInicial() async {
    if (_telaInicial == SituacaoDaTelaInicial.ligada) {
      await TelaInicial.desligar();
      await _lerTelaInicial();
      if (!mounted) return;
      setState(() => _aviso = context.textos.protecaoVoltouTelaInicial);
      _avisarQueMudou();
      return;
    }
    final pedido = await TelaInicial.ligar();
    await _lerTelaInicial();
    if (!mounted) return;
    final t = context.textos;
    final aviso = switch (pedido) {
      PedidoDaTelaInicial.ligada => null,
      PedidoDaTelaInicial.recusada => t.protecaoTelaInicialRecusada(Marca.nome),
      PedidoDaTelaInicial.ajustes => t.protecaoTelaInicialAjustes(Marca.nome),
      PedidoDaTelaInicial.travado => t.protecaoTelaInicialTravado(Marca.nome),
      PedidoDaTelaInicial.indisponivel => t.protecaoTelaInicialIndisponivel,
    };
    if (aviso != null) setState(() => _aviso = aviso);
    _avisarQueMudou();
  }

  Future<void> _lerTrava() async {
    final situacao = await TravaNoApp.situacao();
    final protecao = situacao == SituacaoDaTrava.indisponivel
        ? null
        : await TravaNoApp.protecao();
    if (!mounted) return;
    final trava = situacao == SituacaoDaTrava.indisponivel ? null : situacao;
    // Só redesenha se mudou: a conferida de [_esperarATrava] roda a cada
    // segundo e não pode pedir um quadro novo à toa.
    if (trava == _trava &&
        protecao?.temSenhaDeTela == _protecao?.temSenhaDeTela &&
        protecao?.pedeSenhaParaSoltar == _protecao?.pedeSenhaParaSoltar) {
      return;
    }
    setState(() {
      _trava = trava;
      _protecao = protecao;
    });
  }

  /// O pai tem meio minuto para responder à pergunta do Android; depois
  /// disso, quem relê é a volta do foco.
  void _esperarATrava() {
    _esperaDaTrava?.cancel();
    var conferidas = 0;
    _esperaDaTrava = Timer.periodic(const Duration(seconds: 1), (espera) async {
      conferidas++;
      await _lerTrava();
      if (_trava != SituacaoDaTrava.solta || conferidas >= 30) espera.cancel();
    });
  }

  Future<void> _travarAgora() async {
    await TravaNoApp.travar();
    _esperarATrava();
  }

  /// Grava antes de chamar o Android: ligar abre a pergunta do sistema, e
  /// desligar pode trancar o aparelho pedindo a senha de tela. A escolha já
  /// tem de estar salva quando o app voltar de qualquer um dos dois.
  Future<void> _alternarTrava() async {
    final ligar = !TravaNoApp.ligada;
    await widget.banco.definirTravarNoApp(ligar);
    await TravaNoApp.definir(ligada: ligar);
    await _lerTrava();
    if (!mounted) return;
    // `_lerTrava` não redesenha se a situação não mudou, e o cartão depende
    // também de [TravaNoApp.ligada].
    setState(() {});
    _avisarQueMudou();
    if (ligar) {
      _esperarATrava();
    } else {
      _esperaDaTrava?.cancel();
    }
  }

  /// Grava e vale na hora: o seletor de perfil escuta [AtalhoDaTrava.ligado].
  Future<void> _alternarAtalho() async {
    final ligar = !AtalhoDaTrava.ligado.value;
    await widget.banco.definirAtalhoDaTrava(ligar);
    AtalhoDaTrava.definir(ligado: ligar);
    if (mounted) setState(() {});
  }

  Future<void> _verificarVolume() async {
    final pode = await LimiteDeVolume.disponivel();
    if (mounted && pode) setState(() => _volumeLimitavel = true);
  }

  /// Fica gravado neste aparelho e vale a partir do próximo vídeo.
  Future<void> _definirVolume(int? percentual) async {
    await LimiteDeVolume.definir(percentual);
    await widget.banco.definirVolumeMaximo(percentual);
    if (!mounted) return;
    setState(() {});
    _avisarQueMudou();
  }

  void _mudarVolume(int delta) {
    final atual = LimiteDeVolume.percentual ?? LimiteDeVolume.inicial;
    final novo = (atual + delta).clamp(
      LimiteDeVolume.minimo,
      LimiteDeVolume.maximo,
    );
    if (novo != atual) unawaited(_definirVolume(novo));
  }

  /// Vale na hora e fica gravado para as próximas aberturas do app.
  Future<void> _alternarBarras() async {
    final esconder = !BarrasDoSistema.escondidas;
    await BarrasDoSistema.definir(esconder: esconder);
    await widget.banco.definirEsconderBarrasDoSistema(esconder);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final escala = Escala.de(context);
    final t = context.textos;
    // A TV também fica de fora pelo lado nativo, mas o modo TV pode ter
    // ligado por uma tecla direcional num tablet com teclado.
    final ehTv = ModoTv.ativo.value;
    final mostraTelaInicial = !ehTv && _telaInicial != null;
    // Na TV o controle remoto mexe no volume da própria TV, que o app não
    // alcança: um limite aqui seria só aparência.
    final mostraVolume = !ehTv && _volumeLimitavel;
    final mostraTrava = !ehTv && _trava != null;
    // A TV não tem barra do Android para esconder.
    final mostraBarra = !ehTv;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_aviso != null)
          Padding(
            padding: EdgeInsets.only(bottom: escala.espaco * 0.8),
            child: Text(
              _aviso!,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: escala.t(13),
                color: CoresCrianca.ink,
              ),
            ),
          ),
        ...widget.antes,
        if (mostraTelaInicial) _cartaoDaTelaInicial(escala),
        if (mostraBarra) _cartaoDaBarra(escala),
        if (mostraTrava) ...[
          _cartaoDaTrava(escala),
          _cartaoDoAtalho(escala),
        ],
        if (mostraVolume) _cartaoDoVolume(escala),
        if (!mostraTelaInicial && !mostraBarra && !mostraTrava && !mostraVolume)
          Text(
            t.paisNadaNesteAparelho,
            style: _estiloSecundario(escala),
          ),
      ],
    );
  }

  TextStyle _estiloSecundario(Escala escala) => TextStyle(
    fontWeight: FontWeight.w600,
    fontSize: escala.t(12.5),
    height: 1.3,
    color: CoresCrianca.inkSoft,
  );

  /// O destaque da aba: o Burrow como tela inicial.
  Widget _cartaoDaTelaInicial(Escala escala) {
    final ligada = _telaInicial == SituacaoDaTelaInicial.ligada;
    // Ligada, mas ainda sem como barrar os apps não liberados.
    final falta = ligada && _podeVigiar == false;
    final t = context.textos;
    return CartaoDaTelaInicial(
      ligada: ligada,
      falta: falta,
      porta: ligada ? widget.porta : null,
      aoAlternar: () => unawaited(_alternarTelaInicial()),
      aoPermitir: () => unawaited(_permitirAcessoAoUso()),
      rodape: !ligada
          ? t.protecaoAntesDeLigar
          : _podeVigiar == true
          ? t.protecaoAppsBarrados(Marca.nome)
          : null,
    );
  }

  Widget _cartaoDoVolume(Escala escala) {
    final limite = LimiteDeVolume.percentual;
    final t = context.textos;
    return CartaoDeAjuste(
      icone: Icone.volume,
      titulo: t.protecaoOuvidos,
      selo: limite == null ? t.controleSemLimite : t.protecaoAte(limite),
      corDoSelo: limite == null ? CoresCrianca.contorno : CoresCrianca.mint,
      texto: limite == null
          ? t.protecaoVolumeSemLimiteTexto
          : t.protecaoVolumeComLimiteTexto,
      botoes: [
        BotaoFocavel(
          rotulo: limite == null
              ? t.protecaoLimitarVolume
              : t.controleTirarLimite,
          icone: limite == null ? Icone.volume : Icone.fechar,
          cor: Colors.white,
          debugRotulo: 'alternar-volume',
          aoAtivar: () =>
              _definirVolume(limite == null ? LimiteDeVolume.inicial : null),
        ),
      ],
      extra: limite == null
          ? null
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MedidorDeVolume(
                  limite: limite,
                  sufixo: 'volume',
                  aoEscolher: (v) => unawaited(_definirVolume(v)),
                  aoMudar: _mudarVolume,
                ),
                SizedBox(height: escala.espaco * 0.3),
                Text(
                  t.protecaoFoneDeOuvido,
                  style: _estiloSecundario(escala),
                ),
              ],
            ),
    );
  }

  Widget _cartaoDaTrava(Escala escala) {
    final ligada = TravaNoApp.ligada;
    final travada = _trava == SituacaoDaTrava.travada;
    final t = context.textos;
    return CartaoDeAjuste(
      icone: Icone.fixar,
      titulo: t.protecaoSemSair(Marca.nome),
      selo: !ligada
          ? t.protecaoDesligada
          : travada
          ? t.protecaoTravadoAgora
          : t.protecaoSoltoAgora,
      corDoSelo: !ligada
          ? CoresCrianca.contorno
          : travada
          ? CoresCrianca.mint
          : CoresCrianca.sun,
      texto: !ligada
          ? t.protecaoTravaDesligadaTexto(Marca.nome)
          : travada
          ? t.protecaoTravaTravadaTexto(Marca.nome)
          : t.protecaoTravaSoltaTexto,
      botoes: [
        BotaoFocavel(
          rotulo: ligada ? t.protecaoDesligarTrava : t.protecaoLigarTrava,
          icone: ligada ? Icone.fechar : Icone.cadeado,
          cor: Colors.white,
          debugRotulo: 'alternar-trava',
          aoAtivar: _alternarTrava,
        ),
      ],
      extra: ligada ? _detalhesDaTrava(escala, travada: travada) : null,
    );
  }

  /// O que segura a criança dentro da trava, e o "Travar agora" quando o
  /// pai disse não à pergunta do Android ou soltou pela senha de tela.
  Widget? _detalhesDaTrava(Escala escala, {required bool travada}) {
    final protecao = _textoDaProtecao();
    if (protecao == null && travada) return null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (protecao != null)
          Text(
            protecao.texto,
            style: TextStyle(
              fontWeight: protecao.falta ? FontWeight.w800 : FontWeight.w600,
              fontSize: escala.t(12.5),
              height: 1.3,
              color: protecao.falta ? CoresCrianca.ink : CoresCrianca.inkSoft,
            ),
          ),
        if (!travada) ...[
          if (protecao != null) SizedBox(height: escala.espaco * 0.5),
          BotaoFocavel(
            compacto: true,
            rotulo: context.textos.protecaoTravarAgora,
            icone: Icone.cadeado,
            debugRotulo: 'travar-agora',
            aoAtivar: () => unawaited(_travarAgora()),
          ),
        ],
      ],
    );
  }

  /// A fixação do Android sempre se solta segurando Voltar e Visão geral —
  /// nenhum app desliga esse gesto. O que a criança não passa é a senha de
  /// tela que o Android pode pedir nessa hora. `falta` = a trava ainda
  /// não segura a criança.
  ({String texto, bool falta})? _textoDaProtecao() {
    final protecao = _protecao;
    if (protecao == null) return null;
    final t = context.textos;
    if (!protecao.temSenhaDeTela) {
      return (texto: t.protecaoSemSenhaDeTela, falta: true);
    }
    return switch (protecao.pedeSenhaParaSoltar) {
      true => (texto: t.protecaoPedeSenhaParaSoltar, falta: false),
      false => (texto: t.protecaoFaltaUmPasso, falta: true),
      null => (texto: t.protecaoConfiraFixacao, falta: true),
    };
  }

  /// O atalho da trava: segurar o cadeado dos Pais por um segundo trava na
  /// hora, e o mesmo gesto com o PIN destrava. É a mesma trava do cartão de
  /// cima.
  Widget _cartaoDoAtalho(Escala escala) {
    final ligado = AtalhoDaTrava.ligado.value;
    final t = context.textos;
    return CartaoDeAjuste(
      icone: Icone.cadeado,
      titulo: t.protecaoTravaRapida,
      selo: ligado ? t.protecaoLigada : t.protecaoDesligada,
      corDoSelo: ligado ? CoresCrianca.mint : CoresCrianca.contorno,
      texto: ligado
          ? t.protecaoTravaRapidaLigadaTexto(Marca.nome)
          : t.protecaoTravaRapidaDesligadaTexto(Marca.nome),
      botoes: [
        BotaoFocavel(
          rotulo: ligado ? t.protecaoDesligarAtalho : t.protecaoLigarAtalho,
          icone: ligado ? Icone.fechar : Icone.cadeado,
          cor: Colors.white,
          debugRotulo: 'alternar-atalho-da-trava',
          aoAtivar: () => unawaited(_alternarAtalho()),
        ),
      ],
      extra: Text(
        t.protecaoMesmaTrava(Marca.nome),
        style: _estiloSecundario(escala),
      ),
    );
  }

  Widget _cartaoDaBarra(Escala escala) {
    final t = context.textos;
    final escondida = BarrasDoSistema.escondidas;
    return CartaoDeAjuste(
      icone: Icone.aparelho,
      titulo: t.protecaoBarra,
      selo: escondida ? t.protecaoEscondida : t.protecaoVisivel,
      corDoSelo: escondida ? CoresCrianca.mint : CoresCrianca.contorno,
      texto: escondida
          ? t.protecaoBarraEscondidaTexto
          : t.protecaoBarraVisivelTexto,
      botoes: [
        BotaoFocavel(
          rotulo: escondida ? t.protecaoMostrarBarra : t.protecaoEsconderBarra,
          icone: escondida ? Icone.olho : Icone.olhoFechado,
          cor: Colors.white,
          debugRotulo: 'alternar-barras',
          aoAtivar: _alternarBarras,
        ),
      ],
    );
  }
}

/// O cartão grande do Burrow como tela inicial: a cena das referências ao
/// fundo (o urso e a raposa nos cantos), e no meio o que ele faz pela
/// criança e o botão de ligar.
///
/// Ligado, o mesmo cartão vira "Este aparelho é um Burrow": o selo fica
/// verde, o passo que falta (o "Acesso ao uso") aparece em destaque, e os
/// atalhos que só o pai usa — Play Store, ajustes do Android, os outros
/// apps — moram aqui dentro, porque só existem com ele ligado.
class CartaoDaTelaInicial extends StatelessWidget {
  const CartaoDaTelaInicial({
    super.key,
    required this.ligada,
    required this.falta,
    required this.aoAlternar,
    required this.aoPermitir,
    this.porta,
    this.rodape,
  });

  final bool ligada;

  /// Ligada, mas sem o "Acesso ao uso": ainda não barra os outros apps.
  final bool falta;
  final VoidCallback aoAlternar;
  final VoidCallback aoPermitir;
  final Widget? porta;
  final String? rodape;

  @override
  Widget build(BuildContext context) {
    final escala = Escala.de(context);
    final t = context.textos;
    final raio = BorderRadius.circular(escala.raio * 0.9);
    final beneficios = [
      (Icone.jogos, t.protecaoBeneficioApps),
      (Icone.loja, t.protecaoBeneficioLoja),
      (Icone.inicio, t.protecaoBeneficioInicio(Marca.nome)),
      (Icone.despertador, t.protecaoBeneficioTempo),
    ];

    final selo = SeloDeSituacao(
      falta
          ? t.protecaoFaltaPermitir
          : ligada
          ? t.protecaoLigada
          : t.protecaoDesligada,
      cor: falta
          ? CoresCrianca.sun
          : ligada
          ? CoresCrianca.mint
          : CoresCrianca.contorno,
    );

    final painel = Container(
      padding: EdgeInsets.all(escala.espaco * 0.9),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(escala.raio * 0.7),
        boxShadow: CoresCrianca.sombra(y: 4, opacidade: 0.1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Cabaninha(altura: escala.t(40)),
              SizedBox(width: escala.espaco * 0.6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    selo,
                    SizedBox(height: escala.espaco * 0.15),
                    Text(
                      ligada
                          ? t.protecaoHeroiTituloLigada(Marca.nome)
                          : t.protecaoHeroiTitulo(Marca.nome),
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: escala.t(19),
                        height: 1.15,
                        color: CoresCrianca.ink,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: escala.espaco * 0.4),
          Text(
            ligada
                ? t.protecaoHeroiTextoLigada(Marca.nome)
                : t.protecaoHeroiTexto(Marca.nome),
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: escala.t(12.5),
              height: 1.3,
              color: CoresCrianca.inkSoft,
            ),
          ),
          SizedBox(height: escala.espaco * 0.7),
          _Beneficios(itens: beneficios, ligados: ligada && !falta),
          if (falta) ...[
            SizedBox(height: escala.espaco * 0.7),
            _PassoQueFalta(aoPermitir: aoPermitir),
          ],
          SizedBox(height: escala.espaco * 0.8),
          Wrap(
            spacing: escala.espaco * 0.6,
            runSpacing: escala.espaco * 0.5,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              BotaoFocavel(
                rotulo: ligada
                    ? t.protecaoPararDeUsar
                    : t.protecaoUsarComoTelaInicial,
                icone: ligada ? Icone.fechar : Icone.inicio,
                cor: ligada ? Colors.white : CoresCrianca.violeta,
                compacto: ligada,
                debugRotulo: 'alternar-tela-inicial',
                aoAtivar: aoAlternar,
              ),
            ],
          ),
          if (rodape != null) ...[
            SizedBox(height: escala.espaco * 0.5),
            Text(
              rodape!,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: escala.t(11.5),
                height: 1.3,
                color: CoresCrianca.inkSoft,
              ),
            ),
          ],
          if (porta != null) ...[
            SizedBox(height: escala.espaco * 0.9),
            Text(
              t.protecaoSoParaVoce,
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: escala.t(14),
                color: CoresCrianca.ink,
              ),
            ),
            SizedBox(height: escala.espaco * 0.4),
            porta!,
          ],
        ],
      ),
    );

    return Padding(
      padding: EdgeInsets.only(bottom: escala.espaco * 0.9),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: raio,
          boxShadow: CoresCrianca.sombra(y: 6, opacidade: 0.16),
          border: Border.all(
            color: ligada ? CoresCrianca.mintDeep : CoresCrianca.lavanda,
            width: 3,
          ),
        ),
        child: ClipRRect(
          borderRadius: raio,
          child: Stack(
            children: [
              Positioned.fill(
                child: Image.asset(
                  'assets/cenarios/seletor.jpg',
                  fit: BoxFit.cover,
                  alignment: Alignment.bottomCenter,
                ),
              ),
              LayoutBuilder(
                builder: (context, r) {
                  // Larga, o painel fica no meio e deixa o urso e a raposa
                  // aparecerem nos cantos de baixo. Estreita, ocupa tudo.
                  final largo = r.maxWidth >= 620;
                  final margem = largo
                      ? r.maxWidth * 0.17
                      : escala.espaco * 0.8;
                  return Padding(
                    padding: EdgeInsets.fromLTRB(
                      margem,
                      escala.espaco * 1.1,
                      margem,
                      escala.espaco * (largo ? 2.4 : 1.1),
                    ),
                    child: painel,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// O que a tela inicial faz pela criança, em duas colunas quando cabe.
/// Ligada, cada item ganha o "certinho" verde: já está valendo.
class _Beneficios extends StatelessWidget {
  const _Beneficios({required this.itens, required this.ligados});

  final List<(Icone, String)> itens;
  final bool ligados;

  @override
  Widget build(BuildContext context) {
    final escala = Escala.de(context);
    return LayoutBuilder(
      builder: (context, r) {
        final colunas = r.maxWidth >= 420 ? 2 : 1;
        final vao = escala.espaco * 0.5;
        final largura = (r.maxWidth - vao * (colunas - 1)) / colunas;
        return Wrap(
          spacing: vao,
          runSpacing: vao,
          children: [
            for (final (icone, texto) in itens)
              SizedBox(
                width: largura,
                child: Row(
                  children: [
                    FichaDeIcone(
                      ligados ? Icone.confirmar : icone,
                      tamanho: escala.t(30),
                      sombra: false,
                    ),
                    SizedBox(width: escala.espaco * 0.45),
                    Expanded(
                      child: Text(
                        texto,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: escala.t(12.5),
                          height: 1.2,
                          color: CoresCrianca.ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

/// O passo que falta para a tela inicial barrar os outros apps: dar ao
/// Burrow o "Acesso ao uso". Em amarelo, porque sem ele a proteção é pela
/// metade.
class _PassoQueFalta extends StatelessWidget {
  const _PassoQueFalta({required this.aoPermitir});

  final VoidCallback aoPermitir;

  @override
  Widget build(BuildContext context) {
    final escala = Escala.de(context);
    return Container(
      padding: EdgeInsets.all(escala.espaco * 0.7),
      decoration: BoxDecoration(
        color: CoresCrianca.sun.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(escala.raio * 0.5),
        border: Border.all(color: CoresCrianca.sunDeep, width: 1.5),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              context.textos.protecaoFaltaAcessoAoUso(Marca.nome),
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: escala.t(12.5),
                height: 1.3,
                color: CoresCrianca.ink,
              ),
            ),
          ),
          SizedBox(width: escala.espaco * 0.6),
          BotaoFocavel(
            compacto: true,
            rotulo: context.textos.protecaoPermitir,
            icone: Icone.olho,
            debugRotulo: 'permitir-acesso-ao-uso',
            aoAtivar: aoPermitir,
          ),
        ],
      ),
    );
  }
}

/// O limite de volume em barras, com `−` e `+` de 10 em 10. Tocar numa
/// barra define aquele limite; o − e o + cobrem o controle remoto e o
/// teclado, então as barras não precisam de foco.
///
/// A mesma peça serve ao volume deste aparelho e ao do tablet controlado
/// pelo celular (aba Controle). [sufixo] separa os rótulos de depuração dos
/// dois.
class MedidorDeVolume extends StatelessWidget {
  const MedidorDeVolume({
    super.key,
    required this.limite,
    required this.aoEscolher,
    required this.aoMudar,
    this.sufixo = 'volume',
    this.ativo = true,
    this.mostrarRotulo = true,
  });

  final int limite;
  final ValueChanged<int> aoEscolher;

  /// −10 ou +10.
  final ValueChanged<int> aoMudar;
  final String sufixo;

  /// Desligado, as barras ficam apagadas e nada responde (o tablet ainda
  /// não respondeu, ou está mandando).
  final bool ativo;
  final bool mostrarRotulo;

  @override
  Widget build(BuildContext context) {
    final escala = Escala.de(context);
    final passos = [
      for (
        var v = LimiteDeVolume.minimo;
        v <= LimiteDeVolume.maximo;
        v += LimiteDeVolume.passo
      )
        v,
    ];
    // Cada barra, com o vão, tem uns 20 px de largura e 40 de altura para o
    // dedo: menos que isso e o toque cai na vizinha.
    final alturaMaxima = escala.t(30);
    final largura = escala.t(12);
    final vao = escala.t(8);
    return Opacity(
      opacity: ativo ? 1 : 0.5,
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: escala.espaco * 0.6,
        runSpacing: escala.espaco * 0.3,
        children: [
          BotaoFocavel(
            compacto: true,
            rotulo: '−',
            cor: Colors.white,
            debugRotulo: '$sufixo-menos',
            aoAtivar: () {
              if (ativo) aoMudar(-LimiteDeVolume.passo);
            },
          ),
          Semantics(
            label: context.textos.protecaoLimiteDoVolume(limite),
            child: ExcludeSemantics(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i < passos.length; i++)
                    GestureDetector(
                      key: ValueKey('barra-do-$sufixo-${passos[i]}'),
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        if (ativo) aoEscolher(passos[i]);
                      },
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: vao / 2,
                          vertical: escala.t(5),
                        ),
                        child: Container(
                          width: largura,
                          height:
                              alturaMaxima *
                              (0.35 + 0.65 * i / (passos.length - 1)),
                          decoration: BoxDecoration(
                            color: passos[i] <= limite
                                ? CoresCrianca.mintDeep
                                : CoresCrianca.contorno,
                            borderRadius: BorderRadius.circular(largura / 2),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          BotaoFocavel(
            compacto: true,
            rotulo: '+',
            cor: Colors.white,
            debugRotulo: '$sufixo-mais',
            aoAtivar: () {
              if (ativo) aoMudar(LimiteDeVolume.passo);
            },
          ),
          if (mostrarRotulo)
            Text(
              context.textos.protecaoAte(limite),
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: escala.t(14),
                color: CoresCrianca.ink,
              ),
            ),
        ],
      ),
    );
  }
}
