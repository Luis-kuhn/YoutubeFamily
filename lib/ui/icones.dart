import 'package:flutter/material.dart';

import '../kid/cores.dart';
import 'fofo.dart';

/// Os ícones do Burrow.
///
/// O app usava emoji para tudo, e emoji não é ícone: cada aparelho desenha
/// o seu (o Fire Stick tem um conjunto antigo, o iPhone outro), nenhum
/// combina com o resto, e a mistura de 🔒 metálico com 🗂️ de escritório
/// era o que deixava a cara de "feito às pressas".
///
/// O desenho dos glifos vem do Material Symbols Rounded — feito por quem
/// desenha ícone, com peso e cantos iguais em todos, e já embutido no
/// Flutter. A personalidade do Burrow está em volta, na [FichaDeIcone]: a
/// forma arredondada, a cor pastel de cada função e a sombra sólida de
/// adesivo que o resto do app já usa.
///
/// Regras que vêm de pesquisa com crianças (ver `docs/icones.md`):
/// - Do lado da criança, só objetos que ela conhece de verdade — lupa,
///   seta, cadeado, bola. Nada de metáfora de adulto (disquete, engrenagem).
/// - Alvo grande: criança abaixo de 7 anos erra alvo pequeno muito mais que
///   adulto. Ver `Escala.alvoDaCrianca`.
/// - Do lado dos pais, as convenções de sempre, e sempre com texto ao lado.
enum Icone {
  voltar(Icons.arrow_back_rounded, CoresCrianca.sky),
  avancar(Icons.arrow_forward_rounded, CoresCrianca.sky),
  buscar(Icons.search_rounded, CoresCrianca.sky),
  fechar(Icons.close_rounded, CoresCrianca.pink),
  mais(Icons.add_rounded, CoresCrianca.sun),
  confirmar(Icons.check_rounded, CoresCrianca.mint),
  play(Icons.play_arrow_rounded, CoresCrianca.pink),
  pausa(Icons.pause_rounded, CoresCrianca.pink),
  cadeado(Icons.lock_rounded, CoresCrianca.sun),
  lixeira(Icons.delete_rounded, CoresCrianca.pink),
  bloquear(Icons.block_rounded, CoresCrianca.pink),
  atualizar(Icons.sync_rounded, CoresCrianca.mint),
  dado(Icons.casino_rounded, CoresCrianca.grape),
  colar(Icons.content_paste_rounded, CoresCrianca.sun),
  arquivo(Icons.description_rounded, CoresCrianca.grape),
  enviar(Icons.upload_rounded, CoresCrianca.sky),
  receber(Icons.download_rounded, CoresCrianca.mint),
  link(Icons.link_rounded, CoresCrianca.sky),
  pin(Icons.pin_rounded, CoresCrianca.grape),
  aparelho(Icons.smartphone_rounded, CoresCrianca.grape),
  controle(Icons.settings_remote_rounded, CoresCrianca.mint),
  fixar(Icons.push_pin_rounded, CoresCrianca.pink),
  protecao(Icons.shield_rounded, CoresCrianca.mint),
  inicio(Icons.home_rounded, CoresCrianca.mint),
  // As seções da home da criança.
  videos(Icons.smart_display_rounded, CoresCrianca.pink),
  jogos(Icons.sports_esports_rounded, CoresCrianca.grape),
  fotos(Icons.photo_library_rounded, CoresCrianca.sky),
  camera(Icons.photo_camera_rounded, CoresCrianca.sky),
  // O fundo da home, que a criança escolhe.
  temas(Icons.palette_rounded, CoresCrianca.sun),
  // A porta dos pais para o resto do aparelho.
  loja(Icons.shop_rounded, CoresCrianca.mint),
  ajustesDoAndroid(Icons.settings_rounded, CoresCrianca.contorno),
  todosOsApps(Icons.apps_rounded, CoresCrianca.sky),
  volume(Icons.volume_up_rounded, CoresCrianca.mint),
  // A sincronização pelo Google Drive, nos ajustes dos pais.
  nuvem(Icons.cloud_sync_rounded, CoresCrianca.sky),
  olho(Icons.visibility_rounded, CoresCrianca.sky),
  olhoFechado(Icons.visibility_off_rounded, CoresCrianca.sky),
  lampada(Icons.lightbulb_rounded, CoresCrianca.sun),
  despertador(Icons.alarm_rounded, CoresCrianca.sun),
  ampulheta(Icons.hourglass_bottom_rounded, CoresCrianca.sun),
  historico(Icons.history_rounded, CoresCrianca.grape),
  trocar(Icons.swap_horiz_rounded, CoresCrianca.mint),
  ajustes(Icons.tune_rounded, CoresCrianca.grape),
  // A língua do app, nos Ajustes dos pais.
  lingua(Icons.language_rounded, CoresCrianca.sky),
  prateleira(Icons.category_rounded, CoresCrianca.sky),
  perfis(Icons.face_rounded, CoresCrianca.pink),
  brilho(Icons.auto_awesome_rounded, CoresCrianca.sun),
  coracao(Icons.favorite_rounded, CoresCrianca.pink),
  aviso(Icons.warning_rounded, CoresCrianca.sun),
  caixa(Icons.check_box_outline_blank_rounded, CoresCrianca.mint),
  caixaMarcada(Icons.check_box_rounded, CoresCrianca.mint),

  // Categorias — o que o pai escolhe para cada prateleira.
  tv(Icons.live_tv_rounded, CoresCrianca.grape),
  playlist(Icons.video_library_rounded, CoresCrianca.grape),
  musica(Icons.music_note_rounded, CoresCrianca.pink),
  arte(Icons.palette_rounded, CoresCrianca.sun),
  bichos(Icons.pets_rounded, CoresCrianca.pink),
  foguete(Icons.rocket_launch_rounded, CoresCrianca.sky),
  bola(Icons.sports_soccer_rounded, CoresCrianca.mint),
  livros(Icons.menu_book_rounded, CoresCrianca.grape),
  brinquedos(Icons.smart_toy_rounded, CoresCrianca.sun),
  comida(Icons.icecream_rounded, CoresCrianca.pink),
  natureza(Icons.park_rounded, CoresCrianca.mint),
  ciencia(Icons.science_rounded, CoresCrianca.sky),
  carros(Icons.directions_car_rounded, CoresCrianca.sun);

  const Icone(this.glifo, this.cor);

  final IconData glifo;

  /// A cor pastel da função — o fundo da [FichaDeIcone].
  final Color cor;
}

/// O glifo sozinho, na cor de tinta — dentro de botões que já têm cor.
class IconeBurrow extends StatelessWidget {
  const IconeBurrow(
    this.icone, {
    super.key,
    required this.tamanho,
    this.cor = CoresCrianca.ink,
    this.rotulo,
  });

  final Icone icone;
  final double tamanho;
  final Color cor;

  /// Para o leitor de tela, quando o ícone aparece sem texto ao lado.
  final String? rotulo;

  @override
  Widget build(BuildContext context) {
    final glifo = Icon(icone.glifo, size: tamanho, color: cor);
    if (rotulo == null) return ExcludeSemantics(child: glifo);
    return Semantics(label: rotulo, image: true, child: glifo);
  }
}

/// O ícone dentro da ficha do Burrow: forma arredondada, cor pastel e a
/// sombra sólida de adesivo. É o que dá cara própria ao conjunto.
class FichaDeIcone extends StatelessWidget {
  const FichaDeIcone(
    this.icone, {
    super.key,
    required this.tamanho,
    this.cor,
    this.corDoGlifo = CoresCrianca.ink,
    this.sombra = true,
  });

  final Icone icone;

  /// A cor do desenho dentro da ficha.
  final Color corDoGlifo;

  /// Lado da ficha; o glifo ocupa pouco mais da metade.
  final double tamanho;

  /// Nula, a cor da função ([Icone.cor]).
  final Color? cor;
  final bool sombra;

  @override
  Widget build(BuildContext context) {
    final fundo = cor ?? icone.cor;
    if (!sombra) {
      return Container(
        width: tamanho,
        height: tamanho,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: fundo,
          borderRadius: BorderRadius.circular(tamanho * 0.3),
        ),
        child: IconeBurrow(icone, tamanho: tamanho * 0.56, cor: corDoGlifo),
      );
    }
    // Ficha "fofa": degradê, brilho no alto e a beirada de baixo — o mesmo
    // relevo das pílulas e dos selos da referência.
    return Fofo(
      width: tamanho,
      height: tamanho,
      raio: tamanho * 0.3,
      cor: fundo,
      corClara: Fofo.clarear(fundo, 0.1),
      labio: CoresCrianca.fechado(fundo),
      alturaDoLabio: tamanho * 0.08,
      child: IconeBurrow(icone, tamanho: tamanho * 0.58, cor: corDoGlifo),
    );
  }
}

/// O ícone de uma categoria, a partir do emoji que está gravado nela.
///
/// O banco e o arquivo de texto da troca de catálogo guardam emoji (`Colecao.icone`) — é
/// o formato desde o começo e o que outro aparelho entende. A tela traduz:
/// os emojis que o app oferece viram ficha; um emoji que veio de fora e não
/// tem par continua aparecendo, dentro de uma ficha neutra.
class IconeDaCategoria extends StatelessWidget {
  const IconeDaCategoria(this.emoji, {super.key, required this.tamanho});

  final String? emoji;
  final double tamanho;

  /// Os emojis que o seletor de "Nova categoria" oferece, na ordem dele.
  static const pares = <String, Icone>{
    '🎵': Icone.musica,
    '🎨': Icone.arte,
    '🐾': Icone.bichos,
    '🚀': Icone.foguete,
    '⚽': Icone.bola,
    '📚': Icone.livros,
    '🧸': Icone.brinquedos,
    '🍎': Icone.comida,
    '🌳': Icone.natureza,
    '🔬': Icone.ciencia,
    '🚗': Icone.carros,
  };

  /// Parentes próximos que chegam de catálogos antigos ou de fora.
  static const _sinonimos = <String, Icone>{
    '📺': Icone.tv,
    '🎶': Icone.musica,
    '🦁': Icone.bichos,
    '🐶': Icone.bichos,
    '🐱': Icone.bichos,
    '📖': Icone.livros,
    '🎞': Icone.playlist,
    '🌱': Icone.natureza,
  };

  static Icone? desenhoPara(String? emoji) {
    if (emoji == null) return Icone.tv;
    // O seletor de variação (U+FE0F) muda conforme o teclado que digitou.
    final limpo = emoji.replaceAll('️', '').trim();
    if (limpo.isEmpty) return Icone.tv;
    return pares[limpo] ?? _sinonimos[limpo];
  }

  @override
  Widget build(BuildContext context) {
    final desenho = desenhoPara(emoji);
    if (desenho != null) return FichaDeIcone(desenho, tamanho: tamanho);
    return Container(
      width: tamanho,
      height: tamanho,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(tamanho * 0.32),
        boxShadow: CoresCrianca.sombra(y: tamanho * 0.06, opacidade: 0.16),
      ),
      child: Text(
        emoji!,
        style: TextStyle(fontSize: tamanho * 0.52, height: 1),
      ),
    );
  }
}
