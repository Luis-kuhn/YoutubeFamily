import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';

import '../dados/banco.dart';
import '../kid/cores.dart';
import '../troca/exportador.dart';
import '../troca/formato.dart';
import '../troca/importador_de_catalogo.dart';
import '../troca/partes.dart';
import '../troca/pasta_de_troca.dart';
import '../troca/resumo.dart';
import '../ui/botao_focavel.dart';
import '../ui/campo_de_texto_tv.dart';
import '../ui/escala.dart';
import '../ui/rail_lateral.dart';
import '../ui/shell_paisagem.dart';

/// Levar o catálogo para outro aparelho — `docs/troca-de-catalogo.md`.
///
/// **A legibilidade mora aqui, não no arquivo.** O `.txt` é JSONL puro, para
/// qualquer leitor de mercado engolir; quem traduz para gente é esta tela, e
/// ela traduz nas duas pontas com o MESMO código ([resumir]) — o que o pai lê
/// antes de mandar é o que o outro aparelho mostra antes de gravar.
///
/// Na importação o resumo sai dos registros já validados, nunca do que o
/// arquivo diz sobre si mesmo: `origem` é texto livre de quem exportou e pode
/// mentir.
class TelaTrocaDeCatalogo extends StatefulWidget {
  const TelaTrocaDeCatalogo({
    super.key,
    required this.banco,
    required this.familiaId,
    this.comecarEm = ModoDaTroca.exportar,
    this.pasta = pastaDeTrocaDoAparelho,
  });

  final Banco banco;
  final String familiaId;
  final ModoDaTroca comecarEm;

  /// De onde vem a pasta do arquivo. Trocável para o teste apontar uma
  /// pasta temporária; `null` esconde o caminho por arquivo.
  final Future<Directory?> Function() pasta;

  @override
  State<TelaTrocaDeCatalogo> createState() => _TelaTrocaDeCatalogoState();
}

enum ModoDaTroca { exportar, importar }

class _TelaTrocaDeCatalogoState extends State<TelaTrocaDeCatalogo> {
  late ModoDaTroca _modo = widget.comecarEm;

  // Exportação.
  List<String>? _partes;
  ResumoDaTroca? _resumoDaSaida;
  int _parteAtual = 0;

  // Importação.
  late final _montador = MontadorDePartes(
    esquemaLocal: widget.banco.schemaVersion,
  );
  late final _importador = ImportadorDeCatalogo(banco: widget.banco);
  final _entrada = TextEditingController();
  final _focoDoCampo = FocusNode(debugLabel: 'colar-catalogo');
  Conferencia? _conferencia;

  /// Quem produziu a [_conferencia] — a colagem ou a leitura de um arquivo.
  /// É ele que se limpa ao importar ou cancelar.
  MontadorDePartes? _origemDaConferencia;

  // Arquivo. `null` até a pasta ser resolvida, e para sempre se não houver.
  PastaDeTroca? _pasta;
  List<ArquivoDeTroca>? _arquivos;

  String? _mensagem;
  bool _ocupado = false;

  @override
  void initState() {
    super.initState();
    if (_modo == ModoDaTroca.exportar) _gerar();
    _abrirPasta();
  }

  Future<void> _abrirPasta() async {
    final diretorio = await widget.pasta();
    if (!mounted || diretorio == null) return;
    setState(() => _pasta = PastaDeTroca(diretorio));
    await _listarArquivos();
  }

  Future<void> _listarArquivos() async {
    final pasta = _pasta;
    if (pasta == null) return;
    final arquivos = await pasta.listar();
    if (!mounted) return;
    setState(() => _arquivos = arquivos);
  }

  @override
  void dispose() {
    _entrada.dispose();
    _focoDoCampo.dispose();
    super.dispose();
  }

  Future<void> _gerar() async {
    setState(() => _ocupado = true);
    final exportador = Exportador(widget.banco);
    final registros = await exportador.registros(widget.familiaId);
    final partes = await exportador.partes(
      familiaId: widget.familiaId,
      lote: const Uuid().v4(),
    );
    if (!mounted) return;
    setState(() {
      _partes = partes;
      _resumoDaSaida = resumir(registros);
      _parteAtual = 0;
      _ocupado = false;
    });
  }

  Future<void> _copiar() async {
    final partes = _partes;
    if (partes == null) return;
    await Clipboard.setData(ClipboardData(text: partes[_parteAtual]));
    if (!mounted) return;
    setState(() {
      _mensagem = partes.length == 1
          ? 'Copiado. Cole na área de pais do outro aparelho.'
          : 'Parte ${_parteAtual + 1} copiada. Cole ela lá antes de vir '
                'buscar a próxima.';
    });
  }

  /// Grava o catálogo inteiro, em parte única — arquivo não passa pela ponte
  /// de digitação, então não tem por que sair cortado.
  Future<void> _salvarArquivo() async {
    final pasta = _pasta;
    if (pasta == null) return;

    setState(() => _ocupado = true);
    final texto = await Exportador(widget.banco)
        .texto(familiaId: widget.familiaId);
    final File arquivo;
    try {
      arquivo = await pasta.salvar(texto);
    } on FileSystemException catch (erro) {
      if (!mounted) return;
      setState(() {
        _ocupado = false;
        _mensagem =
            'Não deu para salvar o arquivo (${erro.osError?.message ?? erro.message}). '
            'Copiar e colar continua funcionando.';
      });
      return;
    }
    if (!mounted) return;
    setState(() {
      _ocupado = false;
      _mensagem =
          'Salvo: ${arquivo.uri.pathSegments.last}. No outro aparelho, '
          'abra Receber e escolha o arquivo. Pelo computador: '
          'adb pull ${arquivo.path}';
    });
    await _listarArquivos();
  }

  /// Recebe uma colagem: pode ser o arquivo inteiro ou uma parte dele.
  Future<void> _conferir() async {
    final texto = _entrada.text.trim();
    if (texto.isEmpty) return;

    setState(() {
      _ocupado = true;
      _mensagem = null;
    });

    final recebida = _montador.aceitar(texto);

    if (recebida is ParteRecusada) {
      setState(() {
        _ocupado = false;
        _mensagem = recebida.recusa.motivo;
      });
      return;
    }

    final aceita = recebida as ParteAceita;
    _entrada.clear();

    if (!aceita.completo) {
      setState(() {
        _ocupado = false;
        _mensagem =
            'Parte ${aceita.parte} de ${aceita.total} recebida'
            '${aceita.repetida ? ' (essa já tinha vindo)' : ''}. '
            'Falta colar: ${aceita.faltando.join(', ')}.';
      });
      return;
    }

    await _conferirCorpo(_montador);
  }

  /// Recebe um arquivo da pasta — o caminho do `adb push`.
  ///
  /// Com um montador PRÓPRIO: o arquivo chega inteiro, e não pode nem se
  /// misturar com as partes que o pai talvez esteja colando pelo QR, nem
  /// descartá-las. Colar quatro partes pelo celular dá trabalho.
  Future<void> _abrirArquivo(ArquivoDeTroca arquivo) async {
    final pasta = _pasta;
    if (pasta == null) return;

    setState(() {
      _ocupado = true;
      _mensagem = null;
    });

    final lido = await pasta.ler(arquivo);
    if (!mounted) return;
    if (lido is Recusa) {
      setState(() {
        _ocupado = false;
        _mensagem = '${arquivo.nome}: ${lido.motivo}';
      });
      return;
    }

    final montador = MontadorDePartes(esquemaLocal: widget.banco.schemaVersion);
    final recebida = montador.aceitar(lido as String);
    if (recebida is ParteRecusada) {
      setState(() {
        _ocupado = false;
        _mensagem = '${arquivo.nome}: ${recebida.recusa.motivo}';
      });
      return;
    }
    if (!(recebida as ParteAceita).completo) {
      setState(() {
        _ocupado = false;
        _mensagem =
            '${arquivo.nome} é só a parte ${recebida.parte} de '
            '${recebida.total} — partes são para colar na TV. Use o arquivo '
            'que o "Salvar arquivo" gera, que vem inteiro.';
      });
      return;
    }

    await _conferirCorpo(montador);
  }

  /// O conjunto fechou: confere o todo e mostra o resumo. Nada é gravado.
  Future<void> _conferirCorpo(MontadorDePartes montador) async {
    final corpo = montador.corpo();
    if (corpo is Recusa) {
      setState(() {
        _ocupado = false;
        _mensagem = corpo.motivo;
      });
      return;
    }

    final conferencia = await _importador.conferir(
      corpo as List<String>,
      familiaId: widget.familiaId,
    );
    if (!mounted) return;
    setState(() {
      _conferencia = conferencia;
      _origemDaConferencia = montador;
      _ocupado = false;
    });
  }

  /// Descarta a conferência em tela e o que a produziu.
  void _cancelar() {
    final deArquivo = !identical(_origemDaConferencia, _montador);
    _origemDaConferencia?.limpar();
    setState(() {
      _conferencia = null;
      _origemDaConferencia = null;
      _mensagem = deArquivo
          ? 'Arquivo descartado. Nada foi gravado.'
          : 'Colagem descartada. Nada foi gravado.';
    });
  }

  /// Só aqui alguma coisa é escrita — depois de o pai ler o resumo e dizer
  /// sim.
  Future<void> _aplicar() async {
    final conferencia = _conferencia;
    if (conferencia == null) return;

    setState(() => _ocupado = true);
    final gravados = await _importador.aplicar(
      conferencia,
      familiaId: widget.familiaId,
    );
    if (!mounted) return;

    _origemDaConferencia?.limpar();
    setState(() {
      _conferencia = null;
      _origemDaConferencia = null;
      _ocupado = false;
      _mensagem = gravados == 0
          ? 'Nada mudou: este aparelho já estava em dia com esse arquivo.'
          : 'Pronto. $gravados ${gravados == 1 ? 'item entrou' : 'itens entraram'} '
                'no catálogo deste aparelho.';
    });
  }

  void _trocarDeModo(ModoDaTroca modo) {
    setState(() {
      _modo = modo;
      _mensagem = null;
    });
    if (modo == ModoDaTroca.exportar && _partes == null) _gerar();
    // Voltar para "Receber" relê a pasta: é o jeito de ver o arquivo que o
    // `adb push` acabou de deixar, sem sair da tela.
    if (modo == ModoDaTroca.importar) _listarArquivos();
  }

  @override
  Widget build(BuildContext context) {
    return ShellPaisagem(
      mostrarNuvens: false,
      rail: [
        ItemDoRail(
          emoji: '📤',
          rotulo: 'Enviar',
          ativo: _modo == ModoDaTroca.exportar,
          aoTocar: () => _trocarDeModo(ModoDaTroca.exportar),
        ),
        ItemDoRail(
          emoji: '📥',
          rotulo: 'Receber',
          ativo: _modo == ModoDaTroca.importar,
          aoTocar: () => _trocarDeModo(ModoDaTroca.importar),
        ),
        ItemDoRail(
          emoji: '⬅️',
          rotulo: 'Sair',
          aoTocar: () => Navigator.of(context).pop(),
        ),
      ],
      corpo: (context) => _modo == ModoDaTroca.exportar
          ? _exportar(context)
          : _importar(context),
    );
  }

  Widget _exportar(BuildContext context) {
    final escala = Escala.de(context);
    final partes = _partes;
    final resumo = _resumoDaSaida;

    return ListView(
      children: [
        _topo(context, escala, 'Enviar para outro aparelho'),
        if (partes == null || resumo == null)
          const Center(child: CircularProgressIndicator())
        else ...[
          _cartaoDeResumo(escala, 'Vai neste texto', resumo.frases),
          SizedBox(height: escala.espaco),
          Text(
            partes.length == 1
                ? 'Copie o texto e cole na área de pais do outro aparelho.'
                : 'O catálogo é grande, então saiu em ${partes.length} partes. '
                      'Copie e cole UMA de cada vez — o outro aparelho vai '
                      'dizendo o que falta.',
            style: _corpoDeTexto(escala),
          ),
          SizedBox(height: escala.espaco),
          // `Wrap`, não `Row`: com o terceiro botão, a linha não cabe num
          // celular deitado.
          Wrap(
            spacing: escala.espaco,
            runSpacing: escala.espaco * 0.6,
            children: [
              BotaoFocavel(
                rotulo: partes.length == 1
                    ? 'Copiar o texto'
                    : 'Copiar a parte ${_parteAtual + 1} de ${partes.length}',
                icone: '📋',
                autofocus: true,
                debugRotulo: 'copiar',
                aoAtivar: _copiar,
              ),
              if (partes.length > 1)
                BotaoFocavel(
                  rotulo: 'Próxima parte',
                  icone: '➡️',
                  cor: CoresCrianca.sky,
                  debugRotulo: 'proxima-parte',
                  aoAtivar: () => setState(
                    () => _parteAtual = (_parteAtual + 1) % partes.length,
                  ),
                ),
              if (_pasta != null)
                BotaoFocavel(
                  rotulo: 'Salvar arquivo',
                  icone: '💾',
                  cor: CoresCrianca.mint,
                  debugRotulo: 'salvar-arquivo',
                  aoAtivar: _ocupado ? () {} : _salvarArquivo,
                ),
            ],
          ),
          // Logo abaixo dos botões, não depois da caixa de texto: lá embaixo
          // ela caía fora da tela, e na TV o pai apertava "Salvar" sem ver
          // resposta nenhuma.
          if (_mensagem != null) _faixa(escala, _mensagem!),
          SizedBox(height: escala.espaco),
          _caixaDeTexto(escala, partes[_parteAtual]),
        ],
      ],
    );
  }

  Widget _importar(BuildContext context) {
    final escala = Escala.de(context);
    final conferencia = _conferencia;

    return ListView(
      children: [
        _topo(context, escala, 'Receber de outro aparelho'),
        Text(
          'Cole aqui o texto que o outro aparelho gerou. Na TV, abra o campo '
          'e leia o QR com o celular: dá para colar de lá.',
          style: _corpoDeTexto(escala),
        ),
        SizedBox(height: escala.espaco),
        CampoDeTextoTv(
          controlador: _entrada,
          dica: 'Colar o catálogo',
          linhas: 6,
          focusNode: _focoDoCampo,
          debugRotulo: 'colar-catalogo',
          aoConcluir: _conferir,
        ),
        SizedBox(height: escala.espaco),
        Row(
          children: [
            BotaoFocavel(
              rotulo: 'Conferir',
              icone: '🔎',
              debugRotulo: 'conferir',
              aoAtivar: _ocupado ? () {} : _conferir,
            ),
            if (conferencia != null) ...[
              SizedBox(width: escala.espaco),
              BotaoFocavel(
                rotulo: 'Importar',
                icone: '✅',
                cor: CoresCrianca.mint,
                debugRotulo: 'importar',
                aoAtivar: _ocupado ? () {} : _aplicar,
              ),
              SizedBox(width: escala.espaco),
              BotaoFocavel(
                rotulo: 'Cancelar',
                icone: '✖️',
                cor: Colors.white,
                debugRotulo: 'cancelar',
                aoAtivar: _cancelar,
              ),
            ],
          ],
        ),
        if (_mensagem != null) _faixa(escala, _mensagem!),
        if (conferencia != null) ...[
          SizedBox(height: escala.espaco),
          _cartaoDeResumo(
            escala,
            'Isto é o que vai entrar neste aparelho',
            conferencia.resumo.frases,
          ),
          for (final aviso in conferencia.avisos.toSet()) _faixa(escala, aviso),
          // Nada some em silêncio: o que foi recusado aparece com o motivo,
          // mesmo princípio do "Não foi possível adicionar" (§13.4).
          if (conferencia.recusas.isNotEmpty) ...[
            SizedBox(height: escala.espaco),
            Text(
              '${conferencia.recusas.length} '
              '${conferencia.recusas.length == 1 ? 'linha ficou de fora' : 'linhas ficaram de fora'}:',
              style: _corpoDeTexto(escala),
            ),
            for (final recusa in conferencia.recusas.take(5))
              Text('• $recusa', style: _corpoDeTexto(escala)),
            if (conferencia.recusas.length > 5)
              Text(
                '• e mais ${conferencia.recusas.length - 5}…',
                style: _corpoDeTexto(escala),
              ),
          ],
        ],
        // Abaixo da conferência, não acima: com o resumo na tela, o próximo
        // passo é "Importar", e a lista de arquivos no meio empurraria o
        // resumo para fora da vista.
        if (_pasta != null) ..._arquivosParaAbrir(escala),
      ],
    );
  }

  /// Os `.txt` da pasta do app, cada um um botão — na TV não há seletor de
  /// arquivos do sistema, e o controle precisa alcançar cada um.
  List<Widget> _arquivosParaAbrir(Escala escala) {
    final arquivos = _arquivos ?? const <ArquivoDeTroca>[];
    final pasta = _pasta!.diretorio.path;
    return [
      SizedBox(height: escala.espaco * 1.4),
      Text(
        'Ou abra um arquivo deste aparelho',
        style: TextStyle(
          fontWeight: FontWeight.w800,
          fontSize: escala.t(16),
          color: CoresCrianca.ink,
        ),
      ),
      SizedBox(height: escala.espaco * 0.4),
      if (arquivos.isEmpty)
        Text(
          'Nenhum arquivo ainda. Pelo computador: '
          'adb push safeyoutube-AAAA-MM-DD.txt $pasta/',
          style: _corpoDeTexto(escala),
        )
      else
        Wrap(
          spacing: escala.espaco,
          runSpacing: escala.espaco * 0.6,
          children: [
            // Os cinco mais recentes. A pasta só junta arquivo de quem
            // exportou ou empurrou; mais que isso é sobra antiga.
            for (final arquivo in arquivos.take(5))
              BotaoFocavel(
                rotulo: '${arquivo.nome} · ${_tamanho(arquivo.bytes)}',
                icone: '📄',
                cor: Colors.white,
                debugRotulo: 'arquivo:${arquivo.nome}',
                aoAtivar: _ocupado ? () {} : () => _abrirArquivo(arquivo),
              ),
          ],
        ),
      SizedBox(height: escala.espaco * 0.6),
      Align(
        alignment: Alignment.centerLeft,
        child: BotaoFocavel(
          rotulo: 'Procurar de novo',
          icone: '🔄',
          cor: CoresCrianca.sky,
          compacto: true,
          debugRotulo: 'procurar-arquivos',
          aoAtivar: _listarArquivos,
        ),
      ),
    ];
  }

  static String _tamanho(int bytes) =>
      bytes < 1024 ? '$bytes bytes' : '${(bytes / 1024).ceil()} KB';

  Widget _topo(BuildContext context, Escala escala, String titulo) => Padding(
    padding: EdgeInsets.only(bottom: escala.espaco),
    child: Row(
      children: [
        BotaoFocavel(
          rotulo: 'Voltar',
          icone: '⬅️',
          cor: Colors.white,
          debugRotulo: 'voltar',
          aoAtivar: () => Navigator.of(context).pop(),
        ),
        SizedBox(width: escala.espaco),
        Expanded(
          child: Text(
            titulo,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: escala.t(22),
              color: CoresCrianca.ink,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _cartaoDeResumo(Escala escala, String titulo, List<String> frases) =>
      Container(
        padding: EdgeInsets.all(escala.espaco),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              titulo,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: escala.t(16),
                color: CoresCrianca.ink,
              ),
            ),
            SizedBox(height: escala.espaco * 0.4),
            if (frases.isEmpty)
              Text('Nada ainda.', style: _corpoDeTexto(escala))
            else
              for (final frase in frases)
                Padding(
                  padding: EdgeInsets.only(bottom: escala.espaco * 0.2),
                  child: Text('• $frase', style: _corpoDeTexto(escala)),
                ),
          ],
        ),
      );

  /// O texto cru, para quem quiser conferir ou copiar à mão.
  Widget _caixaDeTexto(Escala escala, String texto) => Container(
    height: escala.t(120),
    padding: EdgeInsets.all(escala.espaco * 0.6),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
    ),
    child: SingleChildScrollView(
      child: SelectableText(
        texto,
        style: TextStyle(
          fontFamily: 'monospace',
          fontSize: escala.t(10),
          color: CoresCrianca.inkSoft,
        ),
      ),
    ),
  );

  Widget _faixa(Escala escala, String texto) => Padding(
    padding: EdgeInsets.only(top: escala.espaco * 0.6),
    child: Text(
      texto,
      style: TextStyle(
        fontWeight: FontWeight.w700,
        fontSize: escala.t(14),
        color: CoresCrianca.ink,
      ),
    ),
  );

  TextStyle _corpoDeTexto(Escala escala) => TextStyle(
    fontWeight: FontWeight.w600,
    fontSize: escala.t(14),
    color: CoresCrianca.inkSoft,
  );
}
