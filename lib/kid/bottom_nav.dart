import 'package:flutter/material.dart';

import 'cores.dart';

enum AbaCrianca { inicio, buscar, perfil }

/// Nav inferior flutuante do modo criança — §11.6.
///
/// Raio total, sombra flutuando 14px do fundo, item ativo sobe 6px e ganha
/// fundo `pink` no ícone.
class BottomNavCrianca extends StatelessWidget {
  const BottomNavCrianca({
    super.key,
    required this.ativa,
    required this.aoTocarInicio,
    required this.aoTocarBuscar,
    required this.aoTocarPerfil,
  });

  final AbaCrianca ativa;
  final VoidCallback aoTocarInicio;
  final VoidCallback aoTocarBuscar;
  final VoidCallback aoTocarPerfil;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: const [
            BoxShadow(
              color: Color(0x38786496),
              offset: Offset(0, 10),
              blurRadius: 24,
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _item('🏠', 'Início', AbaCrianca.inicio, aoTocarInicio),
            _item('🔍', 'Buscar', AbaCrianca.buscar, aoTocarBuscar),
            _item('🙂', 'Perfil', AbaCrianca.perfil, aoTocarPerfil),
          ],
        ),
      ),
    );
  }

  Widget _item(
    String emoji,
    String rotulo,
    AbaCrianca aba,
    VoidCallback aoTocar,
  ) {
    final ativo = aba == ativa;
    return GestureDetector(
      onTap: aoTocar,
      behavior: HitTestBehavior.opaque,
      child: AnimatedSlide(
        duration: const Duration(milliseconds: 150),
        offset: ativo ? const Offset(0, -0.12) : Offset.zero,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: ativo ? CoresCrianca.pink : Colors.transparent,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(emoji, style: const TextStyle(fontSize: 20)),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              rotulo,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                color: ativo ? CoresCrianca.pinkDeep : CoresCrianca.inkSoft,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
