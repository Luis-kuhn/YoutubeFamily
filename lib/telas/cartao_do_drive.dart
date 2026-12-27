import 'dart:async';

import 'package:flutter/material.dart';

import '../kid/cores.dart';
import '../l10n/idioma.dart';
import '../sincronia/conta_google.dart';
import '../sincronia/controle.dart';
import '../sincronia/rodada.dart';
import '../ui/botao_focavel.dart';
import '../ui/cabecalho_dos_pais.dart';
import '../ui/escala.dart';
import '../ui/icones.dart';
import '../ui/marca.dart';

/// O cartão "Google Drive" da aba Sincronizar: conectar, ver se está em
/// dia e desconectar.
///
/// "Sincronizar agora" saiu daqui: a aba tem o cartão "Atualizar agora",
/// que manda para o Drive e ainda avisa os tablets por perto. Dois botões
/// de sincronizar na mesma tela, um que avisava os tablets e outro que não,
/// eram a confusão.
///
/// Sem caixa de diálogo, como o resto do app: a pergunta "juntar com o
/// catálogo que já está no Drive?" aparece dentro do próprio cartão, com os
/// botões focáveis pelo controle remoto.
class CartaoDoDrive extends StatefulWidget {
  const CartaoDoDrive({super.key, required this.controle});

  final ControleDoDrive controle;

  @override
  State<CartaoDoDrive> createState() => _CartaoDoDriveState();
}

class _CartaoDoDriveState extends State<CartaoDoDrive> {
  /// O Drive já tinha um catálogo, e o pai ainda não disse se junta.
  CatalogoNoDrive? _pendente;

  /// Por que a última tentativa de conectar não deu certo.
  String? _aviso;

  bool _conectando = false;

  ControleDoDrive get _controle => widget.controle;

  Future<void> _conectar() async {
    setState(() {
      _conectando = true;
      _aviso = null;
    });
    final pedido = await _controle.conectar();
    if (!mounted) return;
    setState(() {
      _conectando = false;
      switch (pedido) {
        case Conectado():
          _pendente = null;
        case CatalogoNoDrive():
          _pendente = pedido;
        case NaoConectou(:final falha, :final situacao):
          _aviso = _textoDeQuemNaoConectou(falha, situacao);
      }
    });
  }

  Future<void> _juntar() async {
    final pedido = _pendente;
    if (pedido == null) return;
    setState(() => _pendente = null);
    await _controle.juntar(pedido);
  }

  Future<void> _desistir() async {
    final pedido = _pendente;
    if (pedido == null) return;
    setState(() {
      _pendente = null;
      _aviso = context.textos.driveNadaMudou;
    });
    await _controle.desistirDaJuncao(pedido);
  }

  Future<void> _desconectar() async {
    await _controle.desconectar();
    if (!mounted) return;
    setState(() => _aviso = context.textos.driveDesconectado);
  }

  @override
  Widget build(BuildContext context) {
    final pendente = _pendente;
    if (pendente != null) return _perguntaDaJuncao(context, pendente);
    return ValueListenableBuilder<VistaDoDrive>(
      valueListenable: _controle.vista,
      builder: (context, vista, _) => vista.estado.conectado
          ? _conectado(context, vista)
          : _desconectado(context),
    );
  }

  Widget _desconectado(BuildContext context) {
    final t = context.textos;
    return CartaoDeAjuste(
      icone: Icone.nuvem,
      titulo: t.sincGoogleDrive,
      selo: t.comumDesligado,
      texto: t.driveExplicacao(Marca.nome),
      botoes: [
        BotaoFocavel(
          rotulo: _conectando ? t.driveConectando : t.driveConectar,
          icone: Icone.nuvem,
          cor: Colors.white,
          debugRotulo: 'conectar-drive',
          aoAtivar: () {
            if (!_conectando) unawaited(_conectar());
          },
        ),
      ],
      extra: _aviso == null ? null : _textoMiudo(context, _aviso!, forte: true),
    );
  }

  Widget _conectado(BuildContext context, VistaDoDrive vista) {
    final email = vista.estado.email!;
    final situacao = vista.situacao;
    final pedeConexao =
        situacao == Situacao.reconectar || situacao == Situacao.contaDiferente;
    final emDia = situacao == null || situacao == Situacao.emDia;
    final t = context.textos;

    return CartaoDeAjuste(
      icone: Icone.nuvem,
      titulo: t.sincGoogleDrive,
      selo: pedeConexao
          ? t.drivePrecisaDeVoce
          : emDia || vista.sincronizando
          ? t.driveLigado
          : t.driveComProblema,
      corDoSelo: pedeConexao || !(emDia || vista.sincronizando)
          ? CoresCrianca.sun
          : CoresCrianca.mint,
      texto: _textoDaSituacao(vista, email),
      botoes: [
        if (pedeConexao)
          BotaoFocavel(
            rotulo: _conectando ? t.driveConectando : t.driveConectarDeNovo,
            icone: Icone.nuvem,
            debugRotulo: 'reconectar-drive',
            aoAtivar: () {
              if (!_conectando) unawaited(_conectar());
            },
          ),
        BotaoFocavel(
          compacto: pedeConexao,
          rotulo: t.driveDesconectar,
          icone: Icone.fechar,
          cor: Colors.white,
          debugRotulo: 'desconectar-drive',
          aoAtivar: () => unawaited(_desconectar()),
        ),
      ],
      extra: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_aviso != null) ...[
            _textoMiudo(context, _aviso!, forte: true),
            SizedBox(height: Escala.de(context).espaco * 0.4),
          ],
          _textoMiudo(context, t.driveConecteOsOutros),
        ],
      ),
    );
  }

  Widget _perguntaDaJuncao(BuildContext context, CatalogoNoDrive pedido) {
    final escala = Escala.de(context);
    final gerado = pedido.espiada.gerado;
    final frases = pedido.espiada.resumo?.frases ?? const <String>[];
    final t = context.textos;
    return CartaoDeAjuste(
      icone: Icone.nuvem,
      titulo: t.driveJaTemCatalogo,
      texto: gerado == null
          ? t.driveJuntarPergunta(pedido.email, Marca.nome)
          : t.driveJuntarPerguntaGravado(
              pedido.email,
              Marca.nome,
              _quando(gerado),
            ),
      botoes: [
        BotaoFocavel(
          rotulo: t.driveJuntar,
          icone: Icone.confirmar,
          autofocus: true,
          debugRotulo: 'juntar-drive',
          aoAtivar: () => unawaited(_juntar()),
        ),
        BotaoFocavel(
          compacto: true,
          rotulo: t.comumAgoraNao,
          icone: Icone.fechar,
          cor: Colors.white,
          debugRotulo: 'nao-juntar-drive',
          aoAtivar: () => unawaited(_desistir()),
        ),
      ],
      extra: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final frase in frases)
            Padding(
              padding: EdgeInsets.only(bottom: escala.espaco * 0.2),
              child: _textoMiudo(context, '• $frase'),
            ),
        ],
      ),
    );
  }

  Widget _textoMiudo(BuildContext context, String texto, {bool forte = false}) {
    final escala = Escala.de(context);
    return Text(
      texto,
      style: TextStyle(
        fontWeight: forte ? FontWeight.w800 : FontWeight.w600,
        fontSize: escala.t(12.5),
        height: 1.3,
        color: forte ? CoresCrianca.ink : CoresCrianca.inkSoft,
      ),
    );
  }
}

String _textoDaSituacao(VistaDoDrive vista, String email) {
  final t = Idioma.textos;
  final conectado = t.driveConectadoComo(email);
  if (vista.sincronizando) return '$conectado ${t.driveSincronizando}';
  final emDia = vista.estado.emDiaEm;
  return switch (vista.situacao) {
    null || Situacao.emDia =>
      emDia == null ? conectado : '$conectado ${t.driveEmDia(_quando(emDia))}',
    Situacao.semInternet => '$conectado ${t.driveSemInternet(Marca.nome)}',
    Situacao.reconectar => t.driveReconectar,
    Situacao.contaDiferente => t.driveContaDiferente(email),
    Situacao.driveCheio => '$conectado ${t.driveCheio}',
    Situacao.limite => '$conectado ${t.driveLimite(Marca.nome)}',
    Situacao.atualizarApp => '$conectado ${t.driveAtualizarApp(Marca.nome)}',
    Situacao.falha =>
      '$conectado ${vista.detalhe == null ? t.driveFalha(Marca.nome) : t.driveFalhaDetalhe(vista.detalhe!, Marca.nome)}',
  };
}

String? _textoDeQuemNaoConectou(FalhaAoConectar? falha, Situacao? situacao) {
  if (falha == FalhaAoConectar.desistiu) return null;
  final t = Idioma.textos;
  if (falha == FalhaAoConectar.configuracao) {
    return t.driveRecusouApp(Marca.nome);
  }
  if (falha != null) return t.driveConexaoNaoTerminou;
  return switch (situacao) {
    Situacao.semInternet => t.driveSemInternetTente,
    Situacao.atualizarApp => t.driveCatalogoMaisNovo(Marca.nome),
    Situacao.driveCheio => t.driveCheioTente,
    _ => t.driveNaoDeuParaFalar,
  };
}

/// "às 14:32" hoje; "em 12/12 às 14:32" nos outros dias.
String _quando(DateTime momento) {
  final local = momento.toLocal();
  final agora = DateTime.now();
  String dois(int n) => n.toString().padLeft(2, '0');
  final hora = '${dois(local.hour)}:${dois(local.minute)}';
  final hoje =
      local.year == agora.year &&
      local.month == agora.month &&
      local.day == agora.day;
  final t = Idioma.textos;
  return hoje
      ? t.driveQuandoHoje(hora)
      : t.driveQuandoOutroDia(dois(local.day), dois(local.month), hora);
}
