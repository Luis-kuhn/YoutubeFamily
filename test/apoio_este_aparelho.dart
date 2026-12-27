import 'package:flutter/material.dart';
import 'package:safeyoutube/dados/banco.dart';
import 'package:safeyoutube/telas/este_aparelho.dart';
import 'package:safeyoutube/ui/shell_paisagem.dart';

/// A aba "Este aparelho" sozinha numa tela, como era a antiga "À prova de
/// criança": os testes das proteções montam só ela, sem a área dos pais
/// inteira (que traz o pré-voo, os recebidos e a busca nos canais).
Widget telaEsteAparelho(Banco banco) => ShellPaisagem(
  mostrarManchas: false,
  corpo: (context) => ListView(children: [AbaEsteAparelho(banco: banco)]),
);
