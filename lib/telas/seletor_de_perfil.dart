import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';

import '../auth/porta_com_pin.dart';
import '../dados/banco.dart';
import '../kid/cores.dart';
import '../kid/mascote.dart';
import '../main.dart';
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

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_carregando) _carregar();
  }

  Future<void> _carregar() async {
    final sessao = SessaoDoApp.de(context);
    final perfis =
        await (sessao.banco.select(sessao.banco.perfisDeCrianca)..where(
              (p) =>
                  (p.familiaId.equals(sessao.familiaId)) &
                  (p.ativo.equals(true)) &
                  (p.deletadoEm.isNull()),
            ))
            .get();
    final pin = await sessao.banco.configuracaoDoPin();
    if (!mounted) return;
    setState(() {
      _perfis = perfis;
      _temPin = pin != null;
      _carregando = false;
    });
  }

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
                    aoEscolher: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => HomeCrianca(
                          banco: SessaoDoApp.de(context).banco,
                          perfil: _perfis[i],
                        ),
                      ),
                    ),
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
