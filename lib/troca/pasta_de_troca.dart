/// Onde o arquivo de troca mora no aparelho — §7 do plano.
///
/// O desenho original mandava o arquivo para a `Download` pública. Não serve:
/// até o Android 9 (a Fire OS 7) escrever lá exige permissão pedida em tempo
/// de execução; do 10 em diante só pelo MediaStore; e do 11 em diante o app
/// não consegue nem LER um `.txt` que o `adb push` deixou lá — o arquivo
/// existe, aparece no `ls`, e o app recebe "permissão negada".
///
/// A pasta do próprio app no armazenamento externo
/// (`/sdcard/Android/data/<pacote>/files`) é a única que atende as duas pontas
/// em todas as versões, sem pedir nada a ninguém: o app lê e escreve nela, e o
/// `adb` alcança ela de fora. O preço é que desinstalar o app apaga a pasta
/// junto — quem for desinstalar tira o arquivo antes com `adb pull`.
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import '../l10n/idioma.dart';
import 'formato.dart';

/// A pasta de troca deste aparelho, ou `null` quando não há nenhuma.
///
/// `null` acontece de verdade: armazenamento externo desmontado, e o widget
/// test, onde não existe plugin do outro lado do canal. A tela some com os
/// botões de arquivo nesse caso, e copiar-e-colar continua funcionando.
Future<Directory?> pastaDeTrocaDoAparelho() async {
  try {
    if (Platform.isAndroid) {
      final externa = await getExternalStorageDirectory();
      if (externa != null) return externa;
    }
    return await getApplicationDocumentsDirectory();
  } on MissingPluginException {
    return null;
  } on PlatformException {
    return null;
  }
}

/// Um `.txt` encontrado na pasta, com o que a tela precisa para listá-lo.
class ArquivoDeTroca {
  const ArquivoDeTroca({
    required this.arquivo,
    required this.bytes,
    required this.modificadoEm,
  });

  final File arquivo;
  final int bytes;
  final DateTime modificadoEm;

  String get nome => arquivo.uri.pathSegments.last;
}

class PastaDeTroca {
  const PastaDeTroca(this.diretorio);

  final Directory diretorio;

  /// Teto de leitura em BYTES, conferido antes de abrir o arquivo.
  ///
  /// O teto de verdade é [limiteDeCaracteres], aplicado depois pelo
  /// `MontadorDePartes` — o mesmo da colagem. Este aqui só impede que um
  /// arquivo de 2 GB seja carregado inteiro na memória de um Fire Stick
  /// 32-bit para então ser recusado. Quatro bytes por caractere é o máximo
  /// do UTF-8, então nada que a colagem aceitaria é barrado aqui.
  static const limiteDeBytes = limiteDeCaracteres * 4;

  /// `burrow-AAAA-MM-DD.txt`, na data local de [dia].
  ///
  /// Até a troca de nome do app era `safeyoutube-…`. Receber continua
  /// aceitando qualquer `.txt` da pasta ([listar]), então os arquivos
  /// salvos antes ainda entram.
  static String nomePara(DateTime dia) {
    final local = dia.toLocal();
    String dois(int n) => n.toString().padLeft(2, '0');
    return 'burrow-${local.year}-${dois(local.month)}-${dois(local.day)}.txt';
  }

  /// Grava [texto] e devolve o arquivo.
  ///
  /// Exportar de novo no mesmo dia substitui o anterior: o mais novo contém
  /// tudo que o outro tinha, com carimbos iguais ou mais recentes.
  ///
  /// Escreve num `.parcial` e renomeia. Um app morto no meio da escrita deixa
  /// para trás um arquivo com nome de rascunho, nunca um `.txt` pela metade —
  /// que o outro aparelho recusaria pela soma, mas só depois de o pai ter
  /// atravessado a casa com ele.
  Future<File> salvar(String texto, {DateTime? agora}) async {
    await diretorio.create(recursive: true);
    final destino = File(
      '${diretorio.path}/${nomePara(agora ?? DateTime.now())}',
    );
    final rascunho = File('${destino.path}.parcial');
    await rascunho.writeAsString(texto, encoding: utf8, flush: true);
    return rascunho.rename(destino.path);
  }

  /// Os `.txt` da pasta, o mais recente primeiro.
  ///
  /// Não segue link simbólico: a lista é do que está NESTA pasta, e um link
  /// apontando para fora dela seria o app lendo arquivo que ninguém pôs aqui.
  Future<List<ArquivoDeTroca>> listar() async {
    if (!await diretorio.exists()) return const [];

    final achados = <ArquivoDeTroca>[];
    await for (final entrada in diretorio.list(followLinks: false)) {
      if (entrada is! File) continue;
      if (!entrada.path.toLowerCase().endsWith('.txt')) continue;
      final info = await entrada.stat();
      achados.add(
        ArquivoDeTroca(
          arquivo: entrada,
          bytes: info.size,
          modificadoEm: info.modified,
        ),
      );
    }
    achados.sort((a, b) => b.modificadoEm.compareTo(a.modificadoEm));
    return achados;
  }

  /// O conteúdo de [arquivo] como texto, ou uma [Recusa] com o motivo.
  ///
  /// Nunca lança: o arquivo é dado hostil (§5), e arquivo estranho tem que
  /// virar frase na tela, não tela vermelha.
  Future<Object> ler(ArquivoDeTroca arquivo) async {
    try {
      if (await arquivo.arquivo.length() > limiteDeBytes) {
        return Recusa(0, Idioma.textos.trocaArquivoGrandeDemais);
      }
      final bytes = await arquivo.arquivo.readAsBytes();
      return utf8.decode(bytes);
    } on FormatException {
      return Recusa(0, Idioma.textos.trocaArquivoNaoETexto);
    } on FileSystemException {
      return Recusa(0, Idioma.textos.trocaArquivoNaoAbriu);
    }
  }
}
