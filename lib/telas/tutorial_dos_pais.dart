import 'package:flutter/material.dart';

import '../kid/cores.dart';
import '../kid/mascote.dart';
import '../ui/escala.dart';
import '../ui/item_focavel.dart';
import '../ui/shell_paisagem.dart';

/// Explica ao pai como voltar à área de pais — mostrado uma única vez,
/// logo depois de criar o PIN pela primeira vez.
///
/// Antes esta tela ensinava um gesto secreto (três toques no coelho). O
/// gesto foi aposentado: num controle remoto ninguém o descobria, e o
/// coelho ainda estava dentro do perfil da criança. Agora a porta é
/// visível e o que a tranca é o PIN — então o que resta explicar é só onde
/// ela fica e o que fazer lá dentro.
class TutorialDosPais extends StatelessWidget {
  const TutorialDosPais({super.key});

  static Future<void> mostrar(BuildContext context) {
    return Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const TutorialDosPais()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ShellPaisagem(
      mostrarNuvens: false,
      corpo: (context) => _conteudo(context),
    );
  }

  Widget _conteudo(BuildContext context) {
    final escala = Escala.de(context);

    return Center(
      child: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: escala.t(560)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              MascoteAnimado(tamanho: escala.t(72)),
              SizedBox(height: escala.espaco),
              Text(
                'PIN criado!',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: escala.t(24),
                  color: CoresCrianca.ink,
                ),
              ),
              SizedBox(height: escala.espaco * 0.5),
              Text(
                'É com ele que você volta aqui. Sem o PIN, ninguém entra.',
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
                emoji: '🔒',
                titulo: 'Procure "Pais" na tela de escolher perfil',
                descricao:
                    'Fica ao lado dos perfis das crianças. Na TV, navegue '
                    'até ele com as setas e aperte OK.',
              ),
              SizedBox(height: escala.espaco),
              _passo(
                escala,
                emoji: '🔢',
                titulo: 'Digite o PIN que você acabou de criar',
                descricao:
                    'A porta é visível de propósito, para você achá-la de '
                    'longe. Quem tranca é o PIN.',
              ),
              SizedBox(height: escala.espaco),
              _passo(
                escala,
                emoji: '🔗',
                titulo: 'Lá dentro, cole os links dos vídeos',
                descricao:
                    'Pode colar vários de uma vez, separados por ponto-e-'
                    'vírgula ( ; ) ou um por linha. O app confere sozinho se '
                    'cada vídeo toca e libera para as crianças.',
              ),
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
                      'Entendi',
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
    required String emoji,
    required String titulo,
    required String descricao,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: escala.t(44),
          height: escala.t(44),
          decoration: const BoxDecoration(
            color: CoresCrianca.sky,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(emoji, style: TextStyle(fontSize: escala.t(20))),
        ),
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
