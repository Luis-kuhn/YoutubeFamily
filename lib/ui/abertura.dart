import 'dart:async';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

/// A abertura de marca: o vídeo que roda enquanto o app acorda.
///
/// Vale uma regra só aqui, e ela manda em todo o resto do arquivo: **a
/// abertura é enfeite e nunca segura o app**. Arquivo que não abre,
/// decodificador que trava, aparelho que não dá conta — em todos esses
/// casos o app entra assim mesmo, direto no seletor de perfil. Por isso
/// cada caminho de erro devolve `null` em vez de propagar: isto roda antes
/// do `runApp`, e uma exceção aqui deixaria a criança olhando para o
/// launcher.
class Abertura {
  Abertura._();

  static const _asset = 'assets/video/loading.mp4';

  /// Quanto se espera pelo decodificador antes de desistir da abertura.
  ///
  /// A Fire Stick de teste é 32-bit e leva seu tempo para abrir o
  /// `MediaCodec`; três segundos cobrem ela com sobra. O teto existe menos
  /// pelo caso lento e mais pelo caso preso — sem ele, um decodificador que
  /// nunca responde trava o `main` para sempre.
  static const _tetoDeCarga = Duration(seconds: 3);

  /// Deixa o vídeo decodificado e parado no primeiro quadro.
  ///
  /// Chamada no `main`, **antes** do `runApp`. É isso que faz a abertura
  /// começar no quadro um: quando o Flutter desenha pela primeira vez, o
  /// decodificador já está aberto e o primeiro quadro já existe, então não
  /// sobra aquele buraco de tela vazia entre o splash nativo e o vídeo. O
  /// preço é o splash nativo ficar visível um instante a mais — troca boa,
  /// porque ele é um degradê parado nas cores do primeiro quadro, e não um
  /// piscar branco.
  ///
  /// Quem recebe o controlador vira dono dele e responde pelo `dispose` —
  /// na prática, a [TelaDeAbertura].
  static Future<VideoPlayerController?> carregar() async {
    final controlador = VideoPlayerController.asset(_asset);
    try {
      await controlador.initialize().timeout(_tetoDeCarga);
      return controlador;
    } catch (erro) {
      // Engolir em silêncio é certo para o usuário e péssimo para quem
      // depura: sem esta linha, uma abertura que não aparece é
      // indistinguível de uma abertura que ninguém pediu.
      debugPrint('Abertura: não deu para carregar o vídeo — $erro');
      // Sem `await`: se o `initialize` estourou o teto porque o
      // decodificador está preso, o `dispose` pode ficar preso junto, e
      // esperar por ele seria repetir o problema que o teto resolveu.
      unawaited(controlador.dispose());
      return null;
    }
  }
}

/// Toca a abertura uma vez, do começo ao fim, e avisa quando acabou.
class TelaDeAbertura extends StatefulWidget {
  const TelaDeAbertura({
    super.key,
    required this.controlador,
    required this.aoTerminar,
  });

  /// O controlador já inicializado por [Abertura.carregar], ou `null`
  /// quando a carga falhou — aí esta tela é só o fundo e termina no quadro
  /// seguinte, sem nenhum aviso ao usuário.
  ///
  /// Esta tela é a dona: descarta o controlador no próprio `dispose`.
  final VideoPlayerController? controlador;

  final VoidCallback aoTerminar;

  @override
  State<TelaDeAbertura> createState() => _TelaDeAberturaState();
}

class _TelaDeAberturaState extends State<TelaDeAbertura> {
  /// Só aparece se o vídeo não carregar. Com vídeo, o `BoxFit.cover` cobre
  /// a tela inteira em qualquer proporção e este fundo nunca é visto — por
  /// isso é a cor do app, e não uma cor do vídeo: a tela do fracasso tem
  /// que parecer o app, não um retângulo azul sem explicação.
  static const _fundo = Color(0xFFFFF7EC);

  static const _margemDaRede = Duration(seconds: 2);

  Timer? _rede;
  bool _terminou = false;

  @override
  void initState() {
    super.initState();

    final controlador = widget.controlador;
    if (controlador == null) {
      // Fora do build: `aoTerminar` mexe no estado de quem está acima.
      WidgetsBinding.instance.addPostFrameCallback((_) => _terminar());
      return;
    }

    controlador.addListener(_observar);
    controlador.play();

    // Rede de segurança. O fim do vídeo é detectado pela posição, e posição
    // depende do decodificador continuar mandando notícias; se ele emudecer
    // no meio, ninguém chama `_terminar` e o app fica preso na abertura
    // para sempre. O timer garante que a tela sai, com vídeo ou sem.
    _rede = Timer(controlador.value.duration + _margemDaRede, _terminar);
  }

  void _observar() {
    final estado = widget.controlador!.value;
    if (estado.hasError) {
      _terminar();
      return;
    }
    if (estado.duration > Duration.zero && estado.position >= estado.duration) {
      _terminar();
    }
  }

  void _terminar() {
    if (_terminou) return;
    _terminou = true;
    _rede?.cancel();
    widget.controlador?.removeListener(_observar);
    widget.aoTerminar();
  }

  @override
  void dispose() {
    _rede?.cancel();
    // Descartar já, e não no fim do app: a Fire Stick tem poucas instâncias
    // de decodificador de hardware, e o player do YouTube vai querer uma
    // assim que a criança abrir um vídeo.
    widget.controlador
      ?..removeListener(_observar)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controlador = widget.controlador;
    if (controlador == null) {
      return const ColoredBox(color: _fundo, child: SizedBox.expand());
    }

    final tamanho = controlador.value.size;
    return ColoredBox(
      color: _fundo,
      child: SizedBox.expand(
        child: FittedBox(
          fit: BoxFit.cover,
          clipBehavior: Clip.hardEdge,
          child: SizedBox(
            width: tamanho.width,
            height: tamanho.height,
            child: VideoPlayer(controlador),
          ),
        ),
      ),
    );
  }
}
