import 'dart:async';

import 'package:flutter/material.dart';

import '../apps/apps_da_crianca.dart';
import '../apps/apps_do_aparelho.dart';
import '../kid/cores.dart';
import '../kid/grade_de_apps.dart';
import '../l10n/idioma.dart';
import '../ui/cabecalho_dos_pais.dart';
import '../ui/escala.dart';
import '../ui/icones.dart';
import '../ui/marca.dart';
import '../ui/shell_paisagem.dart';

/// A gaveta de apps do aparelho, para o pai — a porta dos pais para o que a
/// criança não vê, com o Burrow como tela inicial.
///
/// Cada app abre fora dos apps recentes (ver `AppsDoAparelho.abrirComoPai`):
/// o pai usa, aperta o botão de início, e a criança não acha o caminho de
/// volta para ele.
class TelaDeTodosOsApps extends StatefulWidget {
  const TelaDeTodosOsApps({
    super.key,
    this.instalados = AppsDoAparelho.instalados,
    this.abrir = _abrirComoPai,
  });

  /// Os apps do aparelho e quem os abre. Trocáveis para o teste.
  final Future<List<AppDaCrianca>> Function() instalados;
  final Future<bool> Function(AppDaCrianca app) abrir;

  static Future<bool> _abrirComoPai(AppDaCrianca app) =>
      AppsDoAparelho.abrirComoPai(pacote: app.pacote);

  @override
  State<TelaDeTodosOsApps> createState() => _TelaDeTodosOsAppsState();
}

class _TelaDeTodosOsAppsState extends State<TelaDeTodosOsApps> {
  List<AppDaCrianca>? _apps;
  String? _aviso;

  @override
  void initState() {
    super.initState();
    unawaited(_carregar());
  }

  Future<void> _carregar() async {
    final apps = await widget.instalados();
    if (mounted) setState(() => _apps = apps);
  }

  Future<void> _abrir(AppDaCrianca app) async {
    final abriu = await widget.abrir(app);
    if (!mounted || abriu) return;
    setState(() => _aviso = context.textos.todosAppsNaoAbriu(app.nome));
  }

  @override
  Widget build(BuildContext context) {
    return ShellPaisagem(
      mostrarManchas: false,
      corpo: (context) {
        final escala = Escala.de(context);
        final apps = _apps;
        final t = context.textos;
        return ListView(
          padding: EdgeInsets.only(bottom: escala.espaco * 2),
          children: [
            CabecalhoDosPais(
              titulo: t.paisTodosOsApps,
              autofocusNoVoltar: true,
            ),
            _texto(
              escala,
              _aviso ?? t.todosAppsExplicacao(Marca.nome),
              destaque: _aviso != null,
            ),
            SizedBox(height: escala.espaco * 0.9),
            if (apps == null)
              const Center(child: CircularProgressIndicator())
            else if (apps.isEmpty)
              _texto(escala, t.todosAppsNenhum)
            else
              GradeDeApps(
                titulo: t.todosAppsNesteAparelho,
                icone: Icone.todosOsApps,
                apps: apps,
                aoAbrir: (app) => unawaited(_abrir(app)),
              ),
          ],
        );
      },
    );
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
}
