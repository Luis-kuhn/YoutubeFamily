import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';

import '../dados/banco.dart';
import '../kid/cores.dart';
import '../l10n/idioma.dart';
import '../troca/exportador.dart';
import '../troca/formato.dart';
import '../troca/importador_de_catalogo.dart';
import '../troca/partes.dart';
import '../troca/pasta_de_troca.dart';
import '../troca/resumo.dart';
import '../ui/botao_focavel.dart';
import '../ui/cabecalho_dos_pais.dart';
import '../ui/campo_de_texto_tv.dart';
import '../ui/escala.dart';
import '../ui/shell_paisagem.dart';
import '../ui/icones.dart';

/// Levar o catálogo para outro aparelho por um arquivo de texto —
/// `docs/troca-de-catalogo.md`. Abre pela aba Sincronizar da área dos pais,
/// em "Enviar" ou "Receber".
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
          ? context.textos.trocaCopiado
          : context.textos.trocaParteCopiada(_parteAtual + 1);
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
        _mensagem = context.textos.trocaNaoSalvou(
          erro.osError?.message ?? erro.message,
        );
      });
      return;
    }
    if (!mounted) return;
    setState(() {
      _ocupado = false;
      _mensagem = context.textos.trocaSalvo(
        arquivo.uri.pathSegments.last,
        arquivo.path,
      );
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
        _mensagem = aceita.repetida
            ? context.textos.trocaParteRecebidaRepetida(
                aceita.parte,
                aceita.total,
                aceita.faltando.join(', '),
              )
            : context.textos.trocaParteRecebida(
                aceita.parte,
                aceita.total,
                aceita.faltando.join(', '),
              );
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
        _mensagem = context.textos.trocaArquivoEhParte(
          arquivo.nome,
          recebida.parte,
          recebida.total,
        );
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
          ? context.textos.trocaArquivoDescartado
          : context.textos.trocaColagemDescartada;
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
          ? context.textos.trocaNadaMudou
          : context.textos.trocaItensEntraram(gravados);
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
      mostrarManchas: false,
      corpo: (context) => _modo == ModoDaTroca.exportar
          ? _exportar(context)
          : _importar(context),
    );
  }

  Widget _exportar(BuildContext context) {
    final escala = Escala.de(context);
    final t = context.textos;
    final partes = _partes;
    final resumo = _resumoDaSaida;

    return ListView(
      children: [
        _topo(context, escala, t.trocaEnviarParaOutro),
        if (partes == null || resumo == null)
          const Center(child: CircularProgressIndicator())
        else ...[
          _cartaoDeResumo(escala, t.trocaVaiNesteTexto, resumo.frases),
          SizedBox(height: escala.espaco),
          Text(
            partes.length == 1
                ? t.trocaCopieECole
                : t.trocaCatalogoGrande(partes.length),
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
                    ? t.trocaCopiarTexto
                    : t.trocaCopiarParte(_parteAtual + 1, partes.length),
                icone: Icone.colar,
                autofocus: true,
                debugRotulo: 'copiar',
                aoAtivar: _copiar,
              ),
              if (partes.length > 1)
                BotaoFocavel(
                  rotulo: t.trocaProximaParte,
                  icone: Icone.avancar,
                  cor: CoresCrianca.sky,
                  debugRotulo: 'proxima-parte',
                  aoAtivar: () => setState(
                    () => _parteAtual = (_parteAtual + 1) % partes.length,
                  ),
                ),
              if (_pasta != null)
                BotaoFocavel(
                  rotulo: t.trocaSalvarArquivo,
                  icone: Icone.arquivo,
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
    final t = context.textos;
    final conferencia = _conferencia;

    return ListView(
      children: [
        _topo(context, escala, t.trocaReceberDeOutro),
        Text(t.trocaColeAqui, style: _corpoDeTexto(escala)),
        SizedBox(height: escala.espaco),
        CampoDeTextoTv(
          controlador: _entrada,
          dica: t.trocaColarCatalogo,
          linhas: 6,
          focusNode: _focoDoCampo,
          debugRotulo: 'colar-catalogo',
          aoConcluir: _conferir,
        ),
        SizedBox(height: escala.espaco),
        Row(
          children: [
            BotaoFocavel(
              rotulo: t.trocaConferir,
              icone: Icone.buscar,
              debugRotulo: 'conferir',
              aoAtivar: _ocupado ? () {} : _conferir,
            ),
            if (conferencia != null) ...[
              SizedBox(width: escala.espaco),
              BotaoFocavel(
                rotulo: t.trocaImportar,
                icone: Icone.confirmar,
                cor: CoresCrianca.mint,
                debugRotulo: 'importar',
                aoAtivar: _ocupado ? () {} : _aplicar,
              ),
              SizedBox(width: escala.espaco),
              BotaoFocavel(
                rotulo: t.comumCancelar,
                icone: Icone.fechar,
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
            t.trocaIstoVaiEntrar,
            conferencia.resumo.frases,
          ),
          for (final aviso in conferencia.avisos.toSet()) _faixa(escala, aviso),
          // Nada some em silêncio: o que foi recusado aparece com o motivo,
          // mesmo princípio do "Não foi possível adicionar" (§13.4).
          if (conferencia.recusas.isNotEmpty) ...[
            SizedBox(height: escala.espaco),
            Text(
              t.trocaLinhasDeFora(conferencia.recusas.length),
              style: _corpoDeTexto(escala),
            ),
            for (final recusa in conferencia.recusas.take(5))
              Text('• $recusa', style: _corpoDeTexto(escala)),
            if (conferencia.recusas.length > 5)
              Text(
                '• ${t.trocaEMais(conferencia.recusas.length - 5)}',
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
    final t = context.textos;
    return [
      SizedBox(height: escala.espaco * 1.4),
      Text(
        t.trocaOuAbraArquivo,
        style: TextStyle(
          fontWeight: FontWeight.w800,
          fontSize: escala.t(16),
          color: CoresCrianca.ink,
        ),
      ),
      SizedBox(height: escala.espaco * 0.4),
      if (arquivos.isEmpty)
        Text(t.trocaNenhumArquivo(pasta), style: _corpoDeTexto(escala))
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
                icone: Icone.arquivo,
                cor: Colors.white,
                debugRotulo: 'arquivo:${arquivo.nome}',
                aoAtivar: _ocupado ? () {} : () => _abrirArquivo(arquivo),
              ),
          ],
        ),
      SizedBox(height: escala.espaco * 0.6),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: BotaoFocavel(
          rotulo: t.controleProcurarDeNovo,
          icone: Icone.atualizar,
          cor: CoresCrianca.sky,
          compacto: true,
          debugRotulo: 'procurar-arquivos',
          aoAtivar: _listarArquivos,
        ),
      ),
    ];
  }

  static String _tamanho(int bytes) => bytes < 1024
      ? Idioma.textos.trocaBytes(bytes)
      : '${(bytes / 1024).ceil()} KB';

  /// Cabeçalho e as duas abas, Enviar e Receber — o que antes ficava num
  /// rail lateral de emojis.
  Widget _topo(BuildContext context, Escala escala, String titulo) {
    Widget aba(Icone icone, String rotulo, ModoDaTroca modo) => BotaoFocavel(
      rotulo: rotulo,
      icone: icone,
      cor: _modo == modo ? CoresCrianca.pinkDeep : Colors.white,
      debugRotulo: 'aba-$rotulo',
      aoAtivar: () => _trocarDeModo(modo),
    );

    return Padding(
      padding: EdgeInsets.only(bottom: escala.espaco),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CabecalhoDosPais(
            titulo: context.textos.trocaArquivoDeTexto,
            subtitulo: titulo,
          ),
          FocusTraversalGroup(
            child: Wrap(
              spacing: escala.espaco * 0.6,
              children: [
                aba(
                  Icone.enviar,
                  context.textos.sincEnviar,
                  ModoDaTroca.exportar,
                ),
                aba(
                  Icone.receber,
                  context.textos.sincReceber,
                  ModoDaTroca.importar,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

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
              Text(Idioma.textos.trocaNadaAinda, style: _corpoDeTexto(escala))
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
