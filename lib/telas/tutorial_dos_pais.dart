import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../kid/cores.dart';
import '../l10n/idioma.dart';
import '../ui/escala.dart';
import '../ui/item_focavel.dart';
import '../ui/marca.dart';
import '../ui/modo_tv.dart';
import '../ui/shell_paisagem.dart';
import '../ui/icones.dart';

/// Explica ao pai como voltar à área de pais — mostrado sozinho logo depois
/// de criar o PIN pela primeira vez, e de novo quando ele pede, na aba
/// "Ajustes".
///
/// Antes esta tela ensinava um gesto secreto (três toques no coelho). O
/// gesto foi aposentado: num controle remoto ninguém o descobria, e o
/// coelho ainda estava dentro do perfil da criança. Agora a porta é
/// visível e o que a tranca é o PIN — então o que resta explicar é só onde
/// ela fica e o que fazer lá dentro.
class TutorialDosPais extends StatelessWidget {
  const TutorialDosPais({super.key, this.primeiraVez = true});

  /// Logo depois de criar o PIN o título comemora; aberto da aba, não
  /// há PIN nenhum recém-criado para comemorar.
  final bool primeiraVez;

  static Future<void> mostrar(BuildContext context, {bool primeiraVez = true}) {
    return Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TutorialDosPais(primeiraVez: primeiraVez),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ShellPaisagem(
      mostrarManchas: false,
      corpo: (context) => _conteudo(context),
    );
  }

  Widget _conteudo(BuildContext context) {
    final escala = Escala.de(context);
    final t = context.textos;

    return Center(
      child: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: escala.t(560)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LogoBurrow(altura: escala.t(52)),
              SizedBox(height: escala.espaco),
              Text(
                primeiraVez ? t.tutorialPinCriado : t.senhaComoFunciona,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: escala.t(24),
                  color: CoresCrianca.ink,
                ),
              ),
              SizedBox(height: escala.espaco * 0.5),
              Text(
                primeiraVez ? t.tutorialPinCriadoTexto : t.tutorialAreaTrancada,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: escala.t(14),
                  color: CoresCrianca.inkSoft,
                ),
              ),
              SizedBox(height: escala.espaco * 1.5),
              _passo(
                escala,
                emoji: Icone.cadeado,
                titulo: t.tutorialProcurePais(t.seletorBotaoPais),
                descricao: t.tutorialProcurePaisTexto,
              ),
              SizedBox(height: escala.espaco),
              _passo(
                escala,
                emoji: Icone.pin,
                titulo: primeiraVez
                    ? t.tutorialDigiteOPinCriado
                    : t.tutorialDigiteOPin,
                descricao: t.tutorialPortaVisivel,
              ),
              SizedBox(height: escala.espaco),
              _passo(
                escala,
                emoji: Icone.link,
                titulo: t.tutorialColeOsLinks,
                descricao: t.tutorialColeOsLinksTexto,
              ),
              // A TV não tem "Compartilhar": o app do YouTube de lá não
              // manda link para lugar nenhum.
              if (!ModoTv.ativo.value) ...[
                SizedBox(height: escala.espaco),
                _passo(
                  escala,
                  emoji: Icone.receber,
                  titulo: t.tutorialCompartilhe,
                  descricao: t.tutorialCompartilheTexto(Marca.nome),
                ),
              ],
              // Tela inicial, trava e volume só existem no Android.
              if (!ModoTv.ativo.value &&
                  defaultTargetPlatform == TargetPlatform.android) ...[
                SizedBox(height: escala.espaco),
                _passo(
                  escala,
                  emoji: Icone.protecao,
                  titulo: t.tutorialAProvaDeCrianca,
                  descricao: t.tutorialAProvaDeCriancaTexto(Marca.nome),
                ),
              ],
              SizedBox(height: escala.espaco * 1.5),
              ItemFocavel(
                autofocus: true,
                aoAtivar: () => Navigator.of(context).pop(),
                construir: (context, focado, pressionado) {
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 120),
                    padding: EdgeInsets.symmetric(
                      horizontal: escala.espaco * 2,
                      vertical: escala.espaco * 0.8,
                    ),
                    decoration: BoxDecoration(
                      color: CoresCrianca.pinkDeep,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: focado ? CoresCrianca.ink : Colors.transparent,
                        width: 3,
                      ),
                    ),
                    child: Text(
                      t.tutorialEntendi,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: escala.t(16),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _passo(
    Escala escala, {
    required Icone emoji,
    required String titulo,
    required String descricao,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FichaDeIcone(emoji, tamanho: escala.t(46)),
        SizedBox(width: escala.espaco * 0.75),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titulo,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: escala.t(15),
                  color: CoresCrianca.ink,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                descricao,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: escala.t(12.5),
                  color: CoresCrianca.inkSoft,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
