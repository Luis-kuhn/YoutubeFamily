import 'package:flutter/material.dart';

import '../auth/porta_com_pin.dart';
import '../dados/banco.dart';
import '../kid/cores.dart';
import '../kid/mascote.dart';
import '../main.dart';
import '../tempo/politica_de_tempo.dart';
import '../ui/botao_focavel.dart';
import '../ui/escala.dart';
import '../ui/item_focavel.dart';
import '../ui/shell_paisagem.dart';
import 'home_crianca.dart';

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

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_carregando) _carregar();
  }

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

    final voltouBloqueado = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => HomeCrianca(banco: sessao.banco, perfil: perfil),
      ),
    );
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
      titulo: 'PIN para liberar mais tempo',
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
            MascoteAnimado(tamanho: escala.t(88)),
            SizedBox(height: escala.espaco * 0.75),
            Text(
              _perfis.isEmpty
                  ? 'Nenhum perfil cadastrado ainda'
                  : 'Quem vai assistir hoje?',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: escala.t(24),
                color: CoresCrianca.ink,
              ),
            ),
            SizedBox(height: escala.espaco * 1.5),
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
                _AvatarDosPais(
                  autofocus: _perfis.isEmpty,
                  aoEscolher: _abrirAreaDePais,
                ),
              ],
            ),
            if (!_temPin) ...[
              SizedBox(height: escala.espaco * 1.2),
              Text(
                'Responsável: use 🔒 Pais para adicionar vídeos e criar '
                'os perfis. Você vai criar um PIN na primeira vez.',
                textAlign: TextAlign.center,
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

    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: escala.espaco * 2,
          vertical: escala.espaco,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            MascoteAnimado(tamanho: escala.t(88)),
            SizedBox(height: escala.espaco),
            Text(
              switch (motivo) {
                MotivoDoBloqueio.foraDoDia => 'Hoje não é dia de assistir',
                MotivoDoBloqueio.foraDaJanela => 'Agora não é hora de assistir',
                _ => 'Acabou o tempo de hoje',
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
                MotivoDoBloqueio.foraDoDia =>
                  '${perfil.nome} pode voltar no dia combinado.',
                MotivoDoBloqueio.foraDaJanela =>
                  '${perfil.nome} pode voltar no horário combinado.',
                _ => '${perfil.nome} já assistiu tudo o que dava hoje.',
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
                  rotulo: 'Voltar',
                  icone: '⬅️',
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
                    rotulo: 'Mais tempo',
                    icone: '⏱️',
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

  Color get _cor {
    final hex = perfil.corTema;
    if (hex == null) return CoresCrianca.mintDeep;
    final limpo = hex.replaceFirst('#', '');
    final valor = int.tryParse(limpo, radix: 16);
    if (valor == null) return CoresCrianca.mintDeep;
    return Color(limpo.length == 6 ? 0xFF000000 | valor : valor);
  }

  @override
  Widget build(BuildContext context) {
    final escala = Escala.de(context);
    final diametro = escala.t(104);

    return ItemFocavel(
      debugRotulo: 'avatar-${perfil.nome}',
      autofocus: autofocus,
      aoAtivar: aoEscolher,
      construir: (context, focado, pressionado) {
        return AnimatedScale(
          duration: const Duration(milliseconds: 150),
          scale: focado ? 1.08 : 1.0,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: diametro,
                height: diametro,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _cor,
                  // O anel de foco precisa ser inequívoco a três metros de
                  // distância — na TV é a única indicação de onde se está.
                  border: Border.all(
                    color: focado ? CoresCrianca.pinkDeep : Colors.white,
                    width: focado ? 5 : 4,
                  ),
                  boxShadow: CoresCrianca.sombra(
                    y: focado ? 10 : 5,
                    opacidade: focado ? 0.28 : 0.08,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  perfil.nome.isEmpty ? '?' : perfil.nome[0].toUpperCase(),
                  style: TextStyle(
                    fontSize: escala.t(32),
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
              SizedBox(height: escala.espaco * 0.5),
              Text(
                perfil.nome,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: escala.t(14),
                  color: CoresCrianca.ink,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// A entrada da área de pais, ao lado dos perfis das crianças.
///
/// Visualmente irmã do [_Avatar] — mesma silhueta, mesmo anel de foco — mas
/// deliberadamente diferente em cor e ícone: a criança precisa saber que
/// aquilo não é dela, e o adulto precisa achar de primeira, do outro lado da
/// sala, com um controle na mão.
///
/// Ser visível não a torna aberta: quem tranca é o PIN, atrás daqui.
class _AvatarDosPais extends StatelessWidget {
  const _AvatarDosPais({required this.aoEscolher, required this.autofocus});

  final VoidCallback aoEscolher;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final escala = Escala.de(context);
    final diametro = escala.t(104);

    return ItemFocavel(
      debugRotulo: 'avatar-pais',
      autofocus: autofocus,
      aoAtivar: aoEscolher,
      construir: (context, focado, pressionado) {
        return AnimatedScale(
          duration: const Duration(milliseconds: 150),
          scale: focado ? 1.08 : 1.0,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: diametro,
                height: diametro,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: CoresCrianca.cream,
                  border: Border.all(
                    color: focado
                        ? CoresCrianca.pinkDeep
                        : CoresCrianca.inkSoft,
                    width: focado ? 5 : 3,
                  ),
                  boxShadow: CoresCrianca.sombra(
                    y: focado ? 10 : 5,
                    opacidade: focado ? 0.28 : 0.08,
                  ),
                ),
                alignment: Alignment.center,
                child: Text('🔒', style: TextStyle(fontSize: escala.t(38))),
              ),
              SizedBox(height: escala.espaco * 0.5),
              Text(
                'Pais',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: escala.t(14),
                  color: CoresCrianca.inkSoft,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
