import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../dados/banco.dart';
import '../l10n/idioma.dart';
import '../ui/marca.dart';
import 'cores.dart';

/// Um tema de fundo da home da criança — uma das artes de `temas/`, já
/// convertida por `tool/temas/gerar.sh`.
class TemaDeFundo {
  const TemaDeFundo(this.id);

  /// O que fica gravado no perfil. Não mude o id de um tema que já existe:
  /// quem o escolheu voltaria ao cenário de sempre sem entender por quê.
  final String id;

  /// Para o leitor de tela e para a etiqueta da miniatura, na língua do
  /// app.
  String get nome => _nomesDosTemas[id]?.call(Idioma.textos) ?? id;

  String get imagem => 'assets/temas/$id.webp';
  String get miniatura => 'assets/temas/mini/$id.webp';

  static TemaDeFundo? porId(String? id) {
    if (id == null) return null;
    for (final t in temasDeFundo) {
      if (t.id == id) return t;
    }
    return null;
  }
}

final _nomesDosTemas = <String, String Function(Textos)>{
  'arco-iris': (t) => t.temaArcoIris,
  'gatinhos': (t) => t.temaGatinhos,
  'cachorrinhos': (t) => t.temaCachorrinhos,
  'bosque': (t) => t.temaBosque,
  'fundo-do-mar': (t) => t.temaFundoDoMar,
  'espaco': (t) => t.temaEspaco,
  'dinossauros': (t) => t.temaDinossauros,
  'monster-trucks': (t) => t.temaMonsterTrucks,
  'obras': (t) => t.temaObras,
  'trenzinho': (t) => t.temaTrenzinho,
  'corrida': (t) => t.temaCorrida,
  'doces': (t) => t.temaDoces,
  'bale': (t) => t.temaBale,
  'casa-na-arvore': (t) => t.temaCasaNaArvore,
  'aurora': (t) => t.temaAurora,
  'savana': (t) => t.temaSavana,
  'cidade': (t) => t.temaCidade,
  'borboletas': (t) => t.temaBorboletas,
  'campo': (t) => t.temaCampo,
  'estradinha': (t) => t.temaEstradinha,
  'amanhecer': (t) => t.temaAmanhecer,
  'ceu-de-bolinhas': (t) => t.temaCeuDeBolinhas,
  'jardim': (t) => t.temaJardim,
  'oficina': (t) => t.temaOficina,
  'janela': (t) => t.temaJanela,
  'neon': (t) => t.temaNeon,
  'ondas-rosa': (t) => t.temaOndasRosa,
  'ondas-azuis': (t) => t.temaOndasAzuis,
};

/// Os temas, na ordem da tela de escolha: os mais fofos primeiro.
const temasDeFundo = <TemaDeFundo>[
  TemaDeFundo('arco-iris'),
  TemaDeFundo('gatinhos'),
  TemaDeFundo('cachorrinhos'),
  TemaDeFundo('bosque'),
  TemaDeFundo('fundo-do-mar'),
  TemaDeFundo('espaco'),
  TemaDeFundo('dinossauros'),
  TemaDeFundo('monster-trucks'),
  TemaDeFundo('obras'),
  TemaDeFundo('trenzinho'),
  TemaDeFundo('corrida'),
  TemaDeFundo('doces'),
  TemaDeFundo('bale'),
  TemaDeFundo('casa-na-arvore'),
  TemaDeFundo('aurora'),
  TemaDeFundo('savana'),
  TemaDeFundo('cidade'),
  TemaDeFundo('borboletas'),
  TemaDeFundo('campo'),
  TemaDeFundo('estradinha'),
  TemaDeFundo('amanhecer'),
  TemaDeFundo('ceu-de-bolinhas'),
  TemaDeFundo('jardim'),
  TemaDeFundo('oficina'),
  TemaDeFundo('janela'),
  TemaDeFundo('neon'),
  TemaDeFundo('ondas-rosa'),
  TemaDeFundo('ondas-azuis'),
];

/// O fundo da home de um perfil: o cenário de sempre, um tema ou uma foto.
sealed class Fundo {
  const Fundo();

  /// O fundo em uso no perfil.
  static Future<Fundo> doPerfil(
    Banco banco,
    String perfilId,
    FotosDeFundo fotos,
  ) async => (await FundosGuardados.ler(banco, perfilId, fotos)).atual;
}

/// O que um perfil tem guardado: o fundo em uso e a foto da galeria, em uso
/// ou não.
class FundosGuardados {
  const FundosGuardados({required this.atual, this.foto});

  final Fundo atual;
  final FundoDeFoto? foto;

  /// Tema que saiu do app, ou foto cujo arquivo sumiu, volta ao cenário de
  /// sempre em vez de deixar a tela sem fundo.
  static Future<FundosGuardados> ler(
    Banco banco,
    String perfilId,
    FotosDeFundo fotos,
  ) async {
    final gravado = await banco.fundoDoPerfil(perfilId);
    if (gravado == null) return const FundosGuardados(atual: FundoPadrao());
    final nome = gravado.foto;
    final arquivo = nome == null ? null : await fotos.arquivo(nome);
    final foto = arquivo == null ? null : FundoDeFoto(nome!, arquivo);
    final tema = TemaDeFundo.porId(gravado.tema);
    final Fundo atual = gravado.usaFoto && foto != null
        ? foto
        : tema != null
        ? FundoDeTema(tema)
        : const FundoPadrao();
    return FundosGuardados(atual: atual, foto: foto);
  }
}

/// O cenário de sempre, com os bichinhos.
class FundoPadrao extends Fundo {
  const FundoPadrao();

  @override
  bool operator ==(Object other) => other is FundoPadrao;

  @override
  int get hashCode => 0;
}

class FundoDeTema extends Fundo {
  const FundoDeTema(this.tema);
  final TemaDeFundo tema;

  @override
  bool operator ==(Object other) =>
      other is FundoDeTema && other.tema.id == tema.id;

  @override
  int get hashCode => tema.id.hashCode;
}

class FundoDeFoto extends Fundo {
  const FundoDeFoto(this.nome, this.arquivo);

  /// O nome gravado no banco.
  final String nome;
  final File arquivo;

  @override
  bool operator ==(Object other) => other is FundoDeFoto && other.nome == nome;

  @override
  int get hashCode => nome.hashCode;
}

/// As fotos da galeria usadas como fundo: escolher, guardar e achar de novo.
///
/// Costura para os testes: a galeria e a pasta do app são canais nativos, e
/// canal nativo sem resposta trava um widget test para sempre.
abstract class FotosDeFundo {
  const FotosDeFundo();

  /// Se este aparelho tem galeria para oferecer. A TV não tem.
  bool get disponivel;

  /// Abre a galeria e guarda uma cópia da foto escolhida, para ela não
  /// sumir quando o sistema limpar o cache. Devolve o nome da cópia, ou
  /// `null` se a criança desistiu.
  Future<String?> escolher(String perfilId);

  /// O arquivo da foto [nome], ou `null` se ele não existe mais.
  Future<File?> arquivo(String nome);

  /// Apaga a foto [nome]. Sem erro se ela já não existe.
  Future<void> apagar(String nome);
}

/// A galeria de verdade: o seletor de fotos do sistema e uma pasta do app.
class FotosDaGaleria extends FotosDeFundo {
  const FotosDaGaleria();

  @override
  bool get disponivel =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<Directory> _pasta() async {
    final base = await getApplicationSupportDirectory();
    return Directory('${base.path}/fundos').create(recursive: true);
  }

  @override
  Future<String?> escolher(String perfilId) async {
    // Já reduzida pelo próprio seletor: uma foto de celular tem 4000 px e
    // vários MB, e o fundo nunca precisa de mais que a tela de uma TV.
    final escolhida = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1920,
      maxHeight: 1920,
      imageQuality: 85,
      requestFullMetadata: false,
    );
    if (escolhida == null) return null;
    final ponto = escolhida.path.lastIndexOf('.');
    final extensao = ponto < 0
        ? '.jpg'
        : escolhida.path.substring(ponto).toLowerCase();
    // Nome novo a cada escolha: com o mesmo nome, o cache de imagens do
    // Flutter mostraria a foto anterior.
    final nome = '$perfilId-${DateTime.now().millisecondsSinceEpoch}$extensao';
    final pasta = await _pasta();
    await escolhida.saveTo('${pasta.path}/$nome');
    return nome;
  }

  @override
  Future<File?> arquivo(String nome) async {
    final arquivo = File('${(await _pasta()).path}/$nome');
    return await arquivo.exists() ? arquivo : null;
  }

  @override
  Future<void> apagar(String nome) async {
    final arquivo = File('${(await _pasta()).path}/$nome');
    if (await arquivo.exists()) await arquivo.delete();
  }

  /// Guarda a foto [nome] que chegou de outro aparelho pelo Google Drive.
  /// Escreve ao lado e troca: com o app morrendo no meio, nunca sobra meia
  /// foto com o nome certo.
  Future<void> gravar(String nome, List<int> dados) async {
    final pasta = await _pasta();
    final temporario = File('${pasta.path}/$nome.parcial');
    await temporario.writeAsBytes(dados, flush: true);
    await temporario.rename('${pasta.path}/$nome');
  }
}

/// Aparelho sem galeria (e os testes que não precisam dela).
class SemFotos extends FotosDeFundo {
  const SemFotos();

  @override
  bool get disponivel => false;

  @override
  Future<String?> escolher(String perfilId) async => null;

  @override
  Future<File?> arquivo(String nome) async => null;

  @override
  Future<void> apagar(String nome) async {}
}

/// O fundo cobrindo a tela da criança. Trocar de fundo é um esmaecer
/// rápido, e não um corte seco.
class FundoDaCrianca extends StatelessWidget {
  const FundoDaCrianca(this.fundo, {super.key});

  final Fundo fundo;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      layoutBuilder: (atual, anteriores) =>
          Stack(fit: StackFit.expand, children: [...anteriores, ?atual]),
      child: KeyedSubtree(key: ValueKey(fundo), child: _imagem()),
    );
  }

  Widget _imagem() {
    return switch (fundo) {
      FundoPadrao() => const FundoIlustrado(Cenario.home),
      FundoDeTema(:final tema) => FundoDeImagem(
        imagem: AssetImage(tema.imagem),
        // Arte que não abre (não deveria acontecer) vira o cenário de
        // sempre, e não uma tela creme lisa.
        reserva: const FundoIlustrado(Cenario.home),
      ),
      // A foto vai centrada: nela não há chão nem bichinho para preservar
      // embaixo, e o assunto de uma foto costuma estar no meio.
      FundoDeFoto(:final arquivo) => FundoDeImagem(
        imagem: FileImage(arquivo),
        alinhamento: Alignment.center,
        reserva: const FundoIlustrado(Cenario.home),
      ),
    };
  }
}

/// Avisa aos títulos da home que o fundo não é o cenário de sempre.
///
/// O cenário foi desenhado para o violeta dos títulos aparecer sobre ele;
/// um tema escuro (o espaço, o neon) ou uma foto qualquer, não. Com fundo
/// escolhido, cada título ganha uma plaquinha clara por trás
/// ([PlaquinhaDoTitulo]) — e no cenário de sempre a tela fica como é.
class FundoEscolhido extends InheritedWidget {
  const FundoEscolhido({super.key, required this.ativo, required super.child});

  final bool ativo;

  static bool de(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FundoEscolhido>()?.ativo ??
      false;

  @override
  bool updateShouldNotify(FundoEscolhido oldWidget) => oldWidget.ativo != ativo;
}

/// Uma plaquinha clara atrás de um título da home, só quando o fundo foi
/// escolhido pela criança ([FundoEscolhido]). No cenário de sempre devolve
/// o título como está.
class PlaquinhaDoTitulo extends StatelessWidget {
  const PlaquinhaDoTitulo({
    super.key,
    required this.child,
    this.padding = const EdgeInsetsDirectional.fromSTEB(8, 5, 16, 5),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    if (!FundoEscolhido.de(context)) return child;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: CoresCrianca.bordaSuave, width: 2),
        boxShadow: CoresCrianca.sombra(y: 3, opacidade: 0.14),
      ),
      child: child,
    );
  }
}
