import 'dart:async';

import 'package:flutter/material.dart';

import '../auth/porta_com_pin.dart';
import '../dados/banco.dart';
import '../kid/cores.dart';
import '../kid/secoes.dart';
import '../kid/temas.dart';
import '../l10n/idioma.dart';
import '../ui/escala.dart';
import '../ui/fofo.dart';
import '../ui/icones.dart';
import '../ui/item_focavel.dart';
import '../ui/marca.dart';
import '../ui/modo_tv.dart';
import '../ui/shell_paisagem.dart';

/// A criança escolhe o fundo da home dela: o cenário de sempre, um dos temas
/// ou uma foto da galeria.
///
/// O fundo desta tela é o escolhido, e muda no toque: a criança vê na hora
/// como fica, sem ir e voltar. Cada toque já grava — não há "salvar", e a
/// volta é o "voltar" de sempre.
///
/// A foto da galeria é o pai quem libera, na aba Crianças da área dos pais ("Galeria nos temas"):
/// a galeria do aparelho pode ter qualquer foto da família. Liberada, a
/// criança escolhe sozinha; bloqueada, a foto pede o PIN. A foto escolhida
/// fica guardada no perfil: voltar para ela depois de experimentar um tema
/// não passa pela galeria de novo.
class TelaDeTemas extends StatefulWidget {
  const TelaDeTemas({
    super.key,
    required this.banco,
    required this.perfil,
    this.fotos = const SemFotos(),
  });

  final Banco banco;
  final PerfilDeCrianca perfil;
  final FotosDeFundo fotos;

  @override
  State<TelaDeTemas> createState() => _TelaDeTemasState();
}

class _TelaDeTemasState extends State<TelaDeTemas> {
  bool _carregando = true;
  Fundo _atual = const FundoPadrao();
  FundoDeFoto? _foto;
  bool _temPin = false;
  bool _galeriaLiberada = false;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final guardados = await FundosGuardados.ler(
      widget.banco,
      widget.perfil.id,
      widget.fotos,
    );
    final pin = await widget.banco.configuracaoDoPin();
    final liberada = await widget.banco.galeriaLiberada();
    if (!mounted) return;
    setState(() {
      _atual = guardados.atual;
      _foto = guardados.foto;
      _temPin = pin != null;
      _galeriaLiberada = liberada;
      _carregando = false;
    });
  }

  /// A galeria só aparece onde existe, e liberada pelo pai ou com PIN
  /// definido: bloqueada e sem PIN, não há adulto para liberar a foto, e um
  /// botão que não faz nada é pior que nenhum.
  bool get _ofereceGaleria =>
      widget.fotos.disponivel &&
      !ModoTv.ativo.value &&
      (_galeriaLiberada || _temPin);

  Future<void> _escolher(Fundo fundo) async {
    if (fundo == _atual) return;
    setState(() => _atual = fundo);
    final perfilId = widget.perfil.id;
    switch (fundo) {
      case FundoPadrao():
        await widget.banco.escolherTemaDoPerfil(perfilId, null);
      case FundoDeTema(:final tema):
        await widget.banco.escolherTemaDoPerfil(perfilId, tema.id);
      case FundoDeFoto():
        await widget.banco.usarFotoDoPerfil(perfilId);
    }
  }

  Future<void> _fotoNova() async {
    if (!_galeriaLiberada) {
      final liberou = await confirmarComPin(
        context,
        widget.banco,
        titulo: context.textos.temasPinParaFoto,
      );
      if (!liberou || !mounted) return;
    }

    final perfilId = widget.perfil.id;
    final nome = await widget.fotos.escolher(perfilId);
    if (nome == null || !mounted) return;
    final arquivo = await widget.fotos.arquivo(nome);
    if (arquivo == null || !mounted) return;

    final substituida = await widget.banco.guardarFotoDoPerfil(perfilId, nome);
    if (substituida != null) unawaited(widget.fotos.apagar(substituida));
    if (!mounted) return;
    final foto = FundoDeFoto(nome, arquivo);
    setState(() {
      _foto = foto;
      _atual = foto;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ShellPaisagem(
      fundo: FundoDaCrianca(_atual),
      corpo: (context) {
        final escala = Escala.de(context);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _barraDoTopo(context, escala),
            Expanded(
              child: _carregando
                  ? const Center(child: CircularProgressIndicator())
                  : _miniaturas(escala),
            ),
          ],
        );
      },
    );
  }

  Widget _barraDoTopo(BuildContext context, Escala escala) {
    return Padding(
      padding: EdgeInsets.only(
        top: escala.espaco * 0.6,
        bottom: escala.espaco * 0.3,
      ),
      child: SizedBox(
        height: escala.alvoDaCrianca,
        child: Row(
          children: [
            PilulaDaCrianca(
              debugRotulo: 'temas-Voltar',
              estilo: EstiloDePilula.buscar,
              icone: Icone.voltar,
              rotulo: context.textos.comumVoltar,
              aoAtivar: () => Navigator.of(context).maybePop(),
            ),
            SizedBox(width: escala.espaco * 0.8),
            Flexible(
              child: TextoAdesivo(
                context.textos.temasEscolhaOFundo,
                contorno: escala.t(5),
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: escala.t(24),
                  color: CoresCrianca.violeta,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _miniaturas(Escala escala) {
    final foto = _foto;
    final largura = escala.larguraCard * 0.92;

    Widget miniatura({
      required String chave,
      required String rotulo,
      required Fundo fundo,
      required Widget imagem,
    }) {
      return _Miniatura(
        chave: chave,
        rotulo: rotulo,
        largura: largura,
        escolhida: fundo == _atual,
        // O foco do controle começa no fundo em uso.
        autofocus: fundo == _atual,
        aoTocar: () => unawaited(_escolher(fundo)),
        imagem: imagem,
      );
    }

    return SingleChildScrollView(
      padding: EdgeInsets.only(
        top: escala.espaco * 0.5,
        bottom: escala.espaco * 1.5,
      ),
      child: Wrap(
        spacing: escala.espaco * 0.8,
        runSpacing: escala.espaco * 0.8,
        children: [
          miniatura(
            chave: 'burrow',
            rotulo: Marca.nome,
            fundo: const FundoPadrao(),
            imagem: _ImagemDaMiniatura(
              const AssetImage('assets/cenarios/home.jpg'),
              largura: largura,
              alinhamento: Alignment.bottomCenter,
            ),
          ),
          if (foto != null)
            miniatura(
              chave: 'foto',
              rotulo: context.textos.temasMinhaFoto,
              fundo: foto,
              imagem: _ImagemDaMiniatura(
                FileImage(foto.arquivo),
                largura: largura,
              ),
            ),
          if (_ofereceGaleria)
            _Miniatura(
              chave: 'galeria',
              rotulo: foto == null
                  ? context.textos.temasFoto
                  : context.textos.temasOutraFoto,
              largura: largura,
              escolhida: false,
              aoTocar: () => unawaited(_fotoNova()),
              imagem: _BotaoDaGaleria(trancada: !_galeriaLiberada),
            ),
          for (final tema in temasDeFundo)
            miniatura(
              chave: tema.id,
              rotulo: tema.nome,
              fundo: FundoDeTema(tema),
              imagem: _ImagemDaMiniatura(
                AssetImage(tema.miniatura),
                largura: largura,
                alinhamento: Alignment.bottomCenter,
              ),
            ),
        ],
      ),
    );
  }
}

/// Um fundo para escolher: a miniatura 16:9 num cartão branco e o nome
/// embaixo. O escolhido ganha a borda violeta e o visto amarelo; o focado
/// pelo controle, a borda coral e um pulinho, como os cards de vídeo.
class _Miniatura extends StatelessWidget {
  const _Miniatura({
    required this.chave,
    required this.rotulo,
    required this.largura,
    required this.escolhida,
    required this.aoTocar,
    required this.imagem,
    this.autofocus = false,
  });

  final String chave;
  final String rotulo;
  final double largura;
  final bool escolhida;
  final bool autofocus;
  final VoidCallback aoTocar;
  final Widget imagem;

  @override
  Widget build(BuildContext context) {
    final escala = Escala.de(context);
    final raio = escala.raio * 0.7;

    return Semantics(
      selected: escolhida,
      child: ItemFocavel(
        debugRotulo: 'fundo-$chave',
        autofocus: autofocus,
        aoAtivar: aoTocar,
        construir: (context, focado, pressionado) {
          final borda = focado
              ? CoresCrianca.coral
              : escolhida
              ? CoresCrianca.violeta
              : Colors.white;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            curve: Curves.easeOut,
            width: largura,
            padding: EdgeInsets.all(escala.espaco * 0.3),
            transform: Matrix4.identity()
              ..translateByDouble(
                0.0,
                focado || pressionado ? -4.0 : 0.0,
                0.0,
                1.0,
              )
              ..scaleByDouble(
                focado ? 1.06 : 1.0,
                focado ? 1.06 : 1.0,
                1.0,
                1.0,
              ),
            transformAlignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(raio + escala.espaco * 0.3),
              border: Border.all(
                color: borda,
                width: focado || escolhida ? 4 : 2,
              ),
              boxShadow: CoresCrianca.sombra(
                y: focado ? 8 : 5,
                opacidade: focado ? 0.24 : 0.14,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(raio),
                      child: AspectRatio(aspectRatio: 16 / 9, child: imagem),
                    ),
                    if (escolhida)
                      PositionedDirectional(
                        end: -escala.espaco * 0.25,
                        top: -escala.espaco * 0.25,
                        child: _Visto(tamanho: escala.t(30)),
                      ),
                  ],
                ),
                SizedBox(height: escala.espaco * 0.3),
                Text(
                  rotulo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: escala.t(14),
                    color: escolhida ? CoresCrianca.violeta : CoresCrianca.ink,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// A imagem de uma miniatura, decodificada no tamanho em que aparece: são
/// quase trinta de uma vez, e o Fire Stick tem pouca memória.
class _ImagemDaMiniatura extends StatelessWidget {
  const _ImagemDaMiniatura(
    this.imagem, {
    required this.largura,
    this.alinhamento = Alignment.center,
  });

  final ImageProvider imagem;
  final double largura;
  final Alignment alinhamento;

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return Image(
      image: ResizeImage.resizeIfNeeded((largura * dpr).ceil(), null, imagem),
      fit: BoxFit.cover,
      alignment: alinhamento,
      gaplessPlayback: true,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) =>
          const ColoredBox(color: CoresCrianca.tintaLavanda),
    );
  }
}

/// O "botão" da galeria, no lugar de uma miniatura: o desenho das fotos e,
/// se o pai não liberou a galeria, o cadeado que diz que é coisa de adulto.
class _BotaoDaGaleria extends StatelessWidget {
  const _BotaoDaGaleria({required this.trancada});

  final bool trancada;

  @override
  Widget build(BuildContext context) {
    final escala = Escala.de(context);
    return ColoredBox(
      color: CoresCrianca.tintaLavanda,
      child: Stack(
        children: [
          Center(
            child: FichaDeIcone(
              Icone.fotos,
              tamanho: escala.t(46),
              corDoGlifo: CoresCrianca.violeta,
            ),
          ),
          if (trancada)
            PositionedDirectional(
              end: escala.espaco * 0.4,
              bottom: escala.espaco * 0.4,
              child: FichaDeIcone(
                Icone.cadeado,
                tamanho: escala.t(26),
                corDoGlifo: CoresCrianca.violeta,
              ),
            ),
        ],
      ),
    );
  }
}

/// O visto amarelo do fundo escolhido, com o contorno branco de adesivo.
class _Visto extends StatelessWidget {
  const _Visto({required this.tamanho});

  final double tamanho;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: tamanho,
      height: tamanho,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: CoresCrianca.amarelo,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: CoresCrianca.sombra(y: 2, opacidade: 0.2),
      ),
      child: Icon(
        Icone.confirmar.glifo,
        size: tamanho * 0.62,
        color: CoresCrianca.violeta,
      ),
    );
  }
}
