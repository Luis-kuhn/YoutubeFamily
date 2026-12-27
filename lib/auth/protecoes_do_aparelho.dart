import '../l10n/idioma.dart';
import '../player/limite_de_volume.dart';
import '../ui/modo_tv.dart';
import 'tela_inicial.dart';
import 'trava_no_app.dart';

/// O que o pai já deixou ligado neste aparelho para ele ficar à prova de
/// criança: Burrow como tela inicial, trava no app e limite de volume.
///
/// Cada campo é `null` quando o aparelho não oferece aquilo (TV, iOS, build
/// sem o canal): aí a proteção nem aparece, nem conta no resumo.
class ProtecoesDoAparelho {
  const ProtecoesDoAparelho({this.telaInicial, this.trava, this.volume});

  /// O Burrow é a tela inicial do aparelho.
  final bool? telaInicial;

  /// O app pede ao Android para se fixar na tela.
  final bool? trava;

  /// Há um limite para o volume dos vídeos.
  final bool? volume;

  /// Lê o estado de cada proteção. Num widget test sem canal tudo volta
  /// `null`; na TV também, de propósito: o controle remoto mexe no volume
  /// da TV e o app não alcança o resto.
  static Future<ProtecoesDoAparelho> ler() async {
    if (ModoTv.ativo.value) return const ProtecoesDoAparelho();
    final telaInicial = await TelaInicial.situacao();
    final trava = await TravaNoApp.situacao();
    final volumeLimitavel = await LimiteDeVolume.disponivel();
    return ProtecoesDoAparelho(
      telaInicial: telaInicial == SituacaoDaTelaInicial.indisponivel
          ? null
          : telaInicial == SituacaoDaTelaInicial.ligada,
      trava: trava == SituacaoDaTrava.indisponivel ? null : TravaNoApp.ligada,
      volume: volumeLimitavel ? LimiteDeVolume.percentual != null : null,
    );
  }

  List<bool> get _presentes => [?telaInicial, ?trava, ?volume];

  int get disponiveis => _presentes.length;

  int get ligadas => _presentes.where((ligada) => ligada).length;

  bool get algumaDisponivel => disponiveis > 0;

  /// Uma linha curta para o atalho da área de pais.
  String get resumo {
    final t = Idioma.textos;
    if (ligadas == 0) {
      final nomes = [
        if (telaInicial != null) t.protecaoNomeTelaInicial,
        if (trava != null) t.protecaoNomeTrava,
        if (volume != null) t.protecaoNomeVolume,
      ];
      final texto = switch (nomes) {
        [] => '',
        [final a] => a,
        [final a, final b] => t.comumListaDe2(a, b),
        [final a, final b, final c, ...] => t.comumListaDe3(a, b, c),
      };
      if (texto.isEmpty) return '';
      return texto[0].toUpperCase() + texto.substring(1);
    }
    if (ligadas == disponiveis) return t.protecaoTudoLigado;
    return t.protecaoLigadasDe(ligadas, disponiveis);
  }

  /// O que o cabeçalho da tela diz embaixo do título.
  String get subtitulo {
    final t = Idioma.textos;
    if (ligadas == 0) return t.protecaoSubtituloNenhuma;
    if (ligadas == disponiveis) return t.protecaoSubtituloTodas;
    return t.protecaoSubtituloAlgumas(ligadas, disponiveis);
  }
}
