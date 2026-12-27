import 'dart:async';

import 'package:flutter/material.dart';

import '../apps/apps_da_crianca.dart';
import '../apps/apps_do_aparelho.dart';
import '../auth/trava_no_app.dart';
import '../dados/banco.dart';
import '../kid/cores.dart';
import '../l10n/idioma.dart';
import '../ui/botao_focavel.dart';
import '../ui/cabecalho_dos_pais.dart';
import '../ui/escala.dart';
import '../ui/icones.dart';
import '../ui/item_focavel.dart';
import '../ui/marca.dart';
import '../ui/shell_paisagem.dart';

/// O pai escolhe, perfil por perfil, quais apps do aparelho a criança usa.
///
/// Os marcados aparecem na home dela: a câmera e a galeria em "Fotos", o
/// resto em "Jogos". Vale só para este aparelho — os apps do tablet não são
/// os da TV —, e por isso a escolha não vai na troca de catálogo.
///
/// Como as outras telas de pais, não tem "Salvar": cada toque grava.
class TelaDeAppsDaCrianca extends StatefulWidget {
  const TelaDeAppsDaCrianca({
    super.key,
    required this.banco,
    required this.familiaId,
    this.perfilId,
    this.instalados = AppsDoAparelho.instalados,
  });

  final Banco banco;
  final String familiaId;

  /// Abre já nesta criança, sem a escolha de perfil (a aba Crianças). Nulo,
  /// começa na primeira e deixa trocar.
  final String? perfilId;

  /// Os apps do aparelho. Trocável para o teste e para a prévia das telas.
  final Future<List<AppDaCrianca>> Function() instalados;

  @override
  State<TelaDeAppsDaCrianca> createState() => _TelaDeAppsDaCriancaState();
}

class _TelaDeAppsDaCriancaState extends State<TelaDeAppsDaCrianca> {
  List<PerfilDeCrianca>? _perfis;
  String? _perfilId;
  final _liberados = <String, Set<String>>{};

  /// `null` enquanto o Android monta a lista: com os ícones, leva um
  /// instante num aparelho com muitos apps.
  List<AppDaCrianca>? _instalados;

  @override
  void initState() {
    super.initState();
    unawaited(_carregarPerfis());
    unawaited(_carregarInstalados());
  }

  Future<void> _carregarPerfis() async {
    final perfis = await widget.banco.perfisDaFamilia(widget.familiaId);
    for (final perfil in perfis) {
      _liberados[perfil.id] = await widget.banco.pacotesLiberados(perfil.id);
    }
    if (!mounted) return;
    setState(() {
      _perfis = perfis;
      _perfilId =
          perfis.where((p) => p.id == widget.perfilId).firstOrNull?.id ??
          (perfis.isEmpty ? null : perfis.first.id);
    });
  }

  Future<void> _carregarInstalados() async {
    final apps = await widget.instalados();
    if (!mounted) return;
    setState(() => _instalados = apps);
  }

  Future<void> _alternar(AppDaCrianca app) async {
    final perfilId = _perfilId;
    if (perfilId == null) return;
    final marcados = _liberados[perfilId] ?? {};
    final liberar = !marcados.contains(app.pacote);
    await widget.banco.definirAppLiberado(
      perfilId: perfilId,
      pacote: app.pacote,
      liberado: liberar,
    );
    if (!mounted) return;
    setState(() {
      _liberados[perfilId] = {
        ...marcados.where((p) => p != app.pacote),
        if (liberar) app.pacote,
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    return ShellPaisagem(
      mostrarManchas: false,
      corpo: (context) => _perfis == null
          ? const Center(child: CircularProgressIndicator())
          : _corpo(context),
    );
  }

  Widget _corpo(BuildContext context) {
    final escala = Escala.de(context);
    final perfis = _perfis!;
    final perfil = perfis.where((p) => p.id == _perfilId).firstOrNull;
    final t = context.textos;

    return ListView(
      padding: EdgeInsets.only(bottom: escala.espaco * 2),
      children: [
        CabecalhoDosPais(
          titulo: t.protecaoAppsDaCrianca,
          subtitulo: widget.perfilId != null ? perfil?.nome : null,
          autofocusNoVoltar: true,
        ),
        _texto(escala, t.appsExplicacao(t.homeFotos, t.homeJogos, Marca.nome)),
        if (TravaNoApp.ligada)
          Padding(
            padding: EdgeInsets.only(top: escala.espaco * 0.5),
            child: _texto(
              escala,
              t.appsTravaLigada(Marca.nome),
              destaque: true,
            ),
          ),
        SizedBox(height: escala.espaco * 0.8),
        if (perfil == null)
          _texto(escala, t.appsNenhumPerfil)
        else ...[
          if (perfis.length > 1 && widget.perfilId == null) ...[
            _escolhaDePerfil(escala, perfis),
            SizedBox(height: escala.espaco * 0.8),
          ],
          _apps(escala, perfil),
        ],
      ],
    );
  }

  Widget _escolhaDePerfil(Escala escala, List<PerfilDeCrianca> perfis) {
    return FocusTraversalGroup(
      child: Wrap(
        spacing: escala.espaco * 0.5,
        runSpacing: escala.espaco * 0.5,
        children: [
          for (final p in perfis)
            BotaoFocavel(
              compacto: true,
              rotulo: '${p.nome} · ${_liberados[p.id]?.length ?? 0}',
              cor: p.id == _perfilId ? CoresCrianca.pink : Colors.white,
              debugRotulo: 'perfil-${p.nome}',
              aoAtivar: () => setState(() => _perfilId = p.id),
            ),
        ],
      ),
    );
  }

  Widget _apps(Escala escala, PerfilDeCrianca perfil) {
    final instalados = _instalados;
    if (instalados == null) {
      return Padding(
        padding: EdgeInsets.all(escala.espaco),
        child: const Center(child: CircularProgressIndicator()),
      );
    }
    if (instalados.isEmpty) {
      return _texto(escala, context.textos.appsNenhumApp);
    }
    final marcados = _liberados[perfil.id] ?? const {};
    return FocusTraversalGroup(
      child: Wrap(
        spacing: escala.espaco * 0.6,
        runSpacing: escala.espaco * 0.6,
        children: [
          for (final app in instalados)
            _LinhaDeApp(
              // A chave é do perfil e do app: trocando de perfil, cada linha
              // nasce de novo com o estado certo, sem herdar animação.
              key: ValueKey('${perfil.id}/${app.pacote}'),
              app: app,
              liberado: marcados.contains(app.pacote),
              aoTocar: () => unawaited(_alternar(app)),
            ),
        ],
      ),
    );
  }

  Widget _texto(Escala escala, String texto, {bool destaque = false}) {
    return Text(
      texto,
      style: TextStyle(
        fontWeight: destaque ? FontWeight.w800 : FontWeight.w600,
        fontSize: escala.t(13),
        height: 1.3,
        color: destaque ? CoresCrianca.ink : CoresCrianca.inkSoft,
      ),
    );
  }
}

/// Um app da lista: o ícone, o nome, para onde vai na home e a marca de
/// liberado. A linha inteira é o botão.
class _LinhaDeApp extends StatelessWidget {
  const _LinhaDeApp({
    super.key,
    required this.app,
    required this.liberado,
    required this.aoTocar,
  });

  final AppDaCrianca app;
  final bool liberado;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final escala = Escala.de(context);
    final lado = escala.t(44);

    return Semantics(
      button: true,
      toggled: liberado,
      label: app.nome,
      excludeSemantics: true,
      child: ItemFocavel(
        debugRotulo: 'liberar-${app.pacote}',
        aoAtivar: aoTocar,
        construir: (context, focado, pressionado) => AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: escala.t(260),
          padding: EdgeInsets.all(escala.espaco * 0.55),
          decoration: BoxDecoration(
            color: liberado ? CoresCrianca.mint : Colors.white,
            borderRadius: BorderRadius.circular(escala.raio * 0.8),
            border: Border.all(
              color: focado ? CoresCrianca.ink : Colors.transparent,
              width: 3,
            ),
            boxShadow: CoresCrianca.sombra(
              y: pressionado ? 2 : 4,
              opacidade: 0.1,
            ),
          ),
          child: Row(
            children: [
              SizedBox(
                width: lado,
                height: lado,
                child: app.icone == null
                    ? FichaDeIcone(
                        app.ehDeFotos ? Icone.fotos : Icone.jogos,
                        tamanho: lado,
                        sombra: false,
                      )
                    : Image.memory(
                        app.icone!,
                        cacheWidth: (lado * 3).ceil(),
                        gaplessPlayback: true,
                      ),
              ),
              SizedBox(width: escala.espaco * 0.6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      app.nome,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: escala.t(14),
                        color: CoresCrianca.ink,
                      ),
                    ),
                    Text(
                      liberado
                          ? (app.ehDeFotos
                                ? context.textos.appsEm(
                                    context.textos.homeFotos,
                                  )
                                : context.textos.appsEm(
                                    context.textos.homeJogos,
                                  ))
                          : context.textos.appsEscondido,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: escala.t(12),
                        color: CoresCrianca.inkSoft,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: escala.espaco * 0.4),
              Container(
                width: escala.t(28),
                height: escala.t(28),
                decoration: BoxDecoration(
                  color: liberado ? CoresCrianca.ink : Colors.transparent,
                  shape: BoxShape.circle,
                  border: Border.all(color: CoresCrianca.ink, width: 2.5),
                ),
                child: liberado
                    ? Icon(
                        Icons.check_rounded,
                        size: escala.t(18),
                        color: Colors.white,
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
