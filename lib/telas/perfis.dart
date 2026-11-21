import 'package:flutter/material.dart';

import '../dados/banco.dart';
import '../kid/cores.dart';
import '../ui/botao_focavel.dart';
import '../ui/campo_de_texto_tv.dart';
import '../ui/escala.dart';
import '../ui/item_focavel.dart';
import '../ui/shell_paisagem.dart';

/// Perfis de criança — §13.6.
///
/// Esta tela nasceu antes da camada de foco da §12 e ficou para trás: era
/// `Scaffold` + `AppBar`, `TextField` cru e `GestureDetector` nas bolinhas de
/// cor. No Fire Stick isso dava quatro problemas, todos do mesmo tipo — o
/// controle não alcança o que não é focável:
///
///  1. **As cores eram inalcançáveis.** `GestureDetector` não é alvo de foco,
///     então a seta passava por cima e todo perfil saía da cor padrão.
///  2. **A seta caía dentro do campo de texto.** Ele é focável o tempo todo e
///     a travessia escolhe por proximidade; o teclado de tela cheia da Fire OS
///     abria por cima e não dava para chegar em mais nada. Mesmo bug que a
///     busca da home já teve, e que [CampoDeTextoTv] existe para não repetir.
///  3. **Sem [ShellPaisagem] não havia overscan nem escala**: a TV cortava a
///     borda e o texto ficava do tamanho de celular a três metros de distância.
///  4. **"Remover" não removia nada visível.** Marcava só `ativo = false`, e a
///     lista daqui não filtrava por `ativo` — o perfil sumia para a criança e
///     continuava aqui, com o botão parecendo morto. Agora quem remove é
///     `Banco.removerPerfil`, e as duas telas leem a mesma consulta.
///
/// Minutos por dia, faixa de horário e coleções liberadas seguem de fora: sem
/// `AcessoDoPerfil`, todo perfil vê tudo que estiver aprovado (§4).
class TelaPerfis extends StatefulWidget {
  const TelaPerfis({super.key, required this.banco, required this.familiaId});

  final Banco banco;
  final String familiaId;

  @override
  State<TelaPerfis> createState() => _TelaPerfisState();
}

class _TelaPerfisState extends State<TelaPerfis> {
  static const _cores = [
    CoresCrianca.pinkDeep,
    CoresCrianca.skyDeep,
    CoresCrianca.sunDeep,
    CoresCrianca.mintDeep,
    CoresCrianca.grapeDeep,
  ];

  final _entradaNome = TextEditingController();
  final _focoDoCriar = FocusNode(debugLabel: 'criar-perfil');

  /// Um nó por linha, criado aqui e não dentro do [BotaoFocavel].
  ///
  /// São nossos por duas razões: para a confirmação poder ser cancelada
  /// quando o foco sai do botão, e para o foco ter para onde voltar depois
  /// que uma linha some da lista.
  final _focosDeRemover = <String, FocusNode>{};

  Color _corEscolhida = _cores.first;
  List<PerfilDeCrianca> _perfis = [];
  bool _carregando = true;
  String? _aviso;

  /// Id do perfil cujo "Remover" está armado, esperando o segundo OK.
  String? _confirmando;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  @override
  void dispose() {
    _entradaNome.dispose();
    _focoDoCriar.dispose();
    for (final no in _focosDeRemover.values) {
      no.dispose();
    }
    super.dispose();
  }

  /// O rótulo leva o NOME, não o id: é por `debugLabel` que se descobre
  /// onde o foco está num Fire Stick, e um UUID no log não diz nada.
  FocusNode _focoDeRemover(PerfilDeCrianca perfil) {
    return _focosDeRemover.putIfAbsent(perfil.id, () {
      final no = FocusNode(debugLabel: 'remover-${perfil.nome}');
      // Sair do botão desarma a confirmação: no controle não existe "clicar
      // fora", desistir é levar a seta para outro lugar.
      no.addListener(() {
        if (!no.hasFocus && _confirmando == perfil.id && mounted) {
          setState(() => _confirmando = null);
        }
      });
      return no;
    });
  }

  Future<void> _carregar() async {
    final perfis = await widget.banco.perfisDaFamilia(widget.familiaId);
    if (!mounted) return;
    setState(() {
      _perfis = perfis;
      _carregando = false;
    });
  }

  Future<void> _criar() async {
    final nome = _entradaNome.text.trim();
    if (nome.isEmpty) {
      // Antes o botão simplesmente não fazia nada — na TV isso é
      // indistinguível de app travado.
      setState(() => _aviso = 'Escreva o nome da criança antes de criar.');
      return;
    }

    await widget.banco.criarPerfil(
      familiaId: widget.familiaId,
      nome: nome,
      corTema: _hexDe(_corEscolhida),
    );
    _entradaNome.clear();
    if (!mounted) return;
    setState(() => _aviso = null);
    await _carregar();
  }

  Future<void> _remover(PerfilDeCrianca perfil) async {
    final indice = _perfis.indexWhere((p) => p.id == perfil.id);
    await widget.banco.removerPerfil(perfil.id);
    if (!mounted) return;
    setState(() => _confirmando = null);
    await _carregar();
    if (!mounted) return;

    // Devolver o foco à mão não é capricho: o botão que o tinha acabou de
    // sair da árvore, e foco em nó morto deixa a tela sem responder a
    // nenhuma seta — no controle, é igual a app travado.
    final destino = _perfis.isEmpty
        ? _focoDoCriar
        : _focoDeRemover(_perfis[indice.clamp(0, _perfis.length - 1)]);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && destino.context != null) destino.requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ShellPaisagem(
      mostrarNuvens: false,
      corpo: (context) => _carregando
          ? const Center(child: CircularProgressIndicator())
          : _corpo(context),
    );
  }

  Widget _corpo(BuildContext context) {
    final escala = Escala.de(context);

    return ListView(
      children: [
        Row(
          children: [
            BotaoFocavel(
              rotulo: 'Voltar',
              icone: '⬅️',
              cor: Colors.white,
              debugRotulo: 'voltar',
              autofocus: true,
              aoAtivar: () => Navigator.of(context).pop(),
            ),
            SizedBox(width: escala.espaco),
            Expanded(
              child: Text(
                'Perfis',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: escala.t(22),
                  color: CoresCrianca.ink,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: escala.espaco),

        _novoPerfil(escala),
        SizedBox(height: escala.espaco * 1.2),

        if (_perfis.isEmpty)
          Text(
            'Nenhum perfil ainda. Crie o primeiro aí em cima.',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: escala.t(14),
              color: CoresCrianca.inkSoft,
            ),
          )
        else ...[
          for (var i = 0; i < _perfis.length; i++) _linha(_perfis[i], escala),
          SizedBox(height: escala.espaco * 0.4),
          Text(
            'Remover tira o perfil da tela de escolha. Os vídeos liberados '
            'continuam valendo para os outros perfis.',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: escala.t(12),
              color: CoresCrianca.inkSoft,
            ),
          ),
        ],
      ],
    );
  }

  Widget _novoPerfil(Escala escala) {
    return Container(
      padding: EdgeInsets.all(escala.espaco * 0.9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(escala.raio),
        boxShadow: CoresCrianca.sombra(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Novo perfil',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: escala.t(15),
              color: CoresCrianca.ink,
            ),
          ),
          SizedBox(height: escala.espaco * 0.6),
          CampoDeTextoTv(
            controlador: _entradaNome,
            dica: 'Nome da criança',
            debugRotulo: 'nome-do-perfil',
            aoConcluir: () => setState(() => _aviso = null),
          ),
          SizedBox(height: escala.espaco * 0.6),
          Text(
            'Cor',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: escala.t(12),
              color: CoresCrianca.inkSoft,
            ),
          ),
          SizedBox(height: escala.espaco * 0.4),
          Wrap(
            spacing: escala.espaco * 0.5,
            runSpacing: escala.espaco * 0.4,
            children: [for (final cor in _cores) _seletorDeCor(cor, escala)],
          ),
          SizedBox(height: escala.espaco * 0.7),
          Row(
            children: [
              BotaoFocavel(
                rotulo: 'Criar',
                icone: '➕',
                focusNode: _focoDoCriar,
                debugRotulo: 'criar-perfil',
                aoAtivar: _criar,
              ),
              if (_aviso != null) ...[
                SizedBox(width: escala.espaco * 0.7),
                Expanded(
                  child: Text(
                    _aviso!,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: escala.t(13),
                      color: CoresCrianca.ink,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _seletorDeCor(Color cor, Escala escala) {
    final escolhida = cor.toARGB32() == _corEscolhida.toARGB32();

    return ItemFocavel(
      debugRotulo: 'cor-${_hexDe(cor)}',
      aoAtivar: () => setState(() => _corEscolhida = cor),
      construir: (context, focado, pressionado) => AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        width: escala.t(46),
        height: escala.t(46),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: cor,
          shape: BoxShape.circle,
          border: Border.all(
            color: focado ? CoresCrianca.ink : Colors.white,
            width: focado ? 4 : 3,
          ),
          boxShadow: CoresCrianca.sombra(
            y: focado ? 8 : 4,
            opacidade: focado ? 0.26 : 0.1,
          ),
        ),
        // A marca diz qual cor está ESCOLHIDA; o anel diz onde o controle
        // está. Antes os dois eram a mesma borda, e na TV não dava para
        // saber se a cor estava selecionada ou apenas sob o foco.
        child: escolhida
            ? Text(
                '✓',
                style: TextStyle(
                  fontSize: escala.t(20),
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              )
            : null,
      ),
    );
  }

  Widget _linha(PerfilDeCrianca perfil, Escala escala) {
    final cor = _corDoHex(perfil.corTema);
    final confirmando = _confirmando == perfil.id;

    return Padding(
      padding: EdgeInsets.only(bottom: escala.espaco * 0.6),
      child: Container(
        padding: EdgeInsets.all(escala.espaco * 0.7),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(escala.raio),
          boxShadow: CoresCrianca.sombra(y: 4, opacidade: 0.1),
        ),
        child: Row(
          children: [
            Container(
              width: escala.t(44),
              height: escala.t(44),
              alignment: Alignment.center,
              decoration: BoxDecoration(color: cor, shape: BoxShape.circle),
              child: Text(
                perfil.nome.isEmpty ? '?' : perfil.nome[0].toUpperCase(),
                style: TextStyle(
                  fontSize: escala.t(20),
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
            SizedBox(width: escala.espaco * 0.7),
            Expanded(
              child: Text(
                perfil.nome,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: escala.t(16),
                  color: CoresCrianca.ink,
                ),
              ),
            ),

            // Dois OK para remover, no MESMO botão.
            //
            // Um diálogo custaria uma rota nova (fora da `Escala`, com o foco
            // para reconstruir na volta); trocar o botão por outros dois
            // remontaria a linha e o foco iria parar em nó descartado. Aqui o
            // botão é o mesmo widget com o mesmo `FocusNode`: só o rótulo e a
            // cor mudam, e o foco fica onde estava.
            if (confirmando) ...[
              Text(
                'Tem certeza?',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: escala.t(13),
                  color: CoresCrianca.ink,
                ),
              ),
              SizedBox(width: escala.espaco * 0.5),
            ],
            BotaoFocavel(
              compacto: true,
              rotulo: confirmando ? 'Sim, remover' : 'Remover',
              icone: confirmando ? '⚠️' : '🗑️',
              cor: confirmando ? CoresCrianca.pinkDeep : Colors.white,
              focusNode: _focoDeRemover(perfil),
              aoAtivar: () => confirmando
                  ? _remover(perfil)
                  : setState(() => _confirmando = perfil.id),
            ),
          ],
        ),
      ),
    );
  }

  String _hexDe(Color cor) =>
      '#${cor.toARGB32().toRadixString(16).substring(2).toUpperCase()}';

  Color _corDoHex(String? hex) {
    if (hex == null) return _cores.first;
    final limpo = hex.replaceFirst('#', '');
    final valor = int.tryParse(limpo, radix: 16);
    if (valor == null) return _cores.first;
    return Color(limpo.length == 6 ? 0xFF000000 | valor : valor);
  }
}
