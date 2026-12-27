import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'textos.dart';

export 'textos.dart';

/// As línguas que o pai escolhe nos Ajustes, na ordem em que aparecem.
///
/// Cada uma com a bandeira e o nome na própria língua: quem não lê a língua
/// atual do app precisa achar a sua pelo desenho e pela escrita dela. O
/// espanhol é o da América Latina ("celular", não "móvil"), por isso o
/// México; o inglês é o americano, que põe o mês antes do dia.
enum Lingua {
  ingles('en', Locale('en', 'US'), '🇺🇸', 'English'),
  portugues('pt', Locale('pt'), '🇧🇷', 'Português'),
  espanhol('es', Locale('es'), '🇲🇽', 'Español'),
  hindi('hi', Locale('hi'), '🇮🇳', 'हिन्दी'),
  arabe('ar', Locale('ar'), '🇸🇦', 'العربية');

  const Lingua(this.codigo, this.locale, this.bandeira, this.nome);

  /// O que fica gravado no banco e o que o lado nativo recebe.
  final String codigo;
  final Locale locale;
  final String bandeira;

  /// O nome na própria língua, igual em qualquer língua do app.
  final String nome;

  /// A que vale num aparelho em língua que o app não tem (francês,
  /// alemão...).
  static const reserva = Lingua.ingles;

  /// A língua gravada com [codigo]; `null` para nada ou um código que o app
  /// não conhece mais.
  static Lingua? doCodigo(String? codigo) =>
      values.where((l) => l.codigo == codigo).firstOrNull;

  /// A língua com que o app começa antes de o pai escolher uma: a primeira
  /// das [preferidas] do aparelho que o app tem, pelo idioma (`pt_PT` e
  /// `es_ES` caem em português e espanhol), ou [reserva].
  static Lingua doAparelho(Iterable<Locale> preferidas) {
    for (final preferida in preferidas) {
      final lingua = values
          .where((l) => l.locale.languageCode == preferida.languageCode)
          .firstOrNull;
      if (lingua != null) return lingua;
    }
    return reserva;
  }
}

/// A língua em que o app fala — a que o pai escolheu nos Ajustes ou, até
/// ele escolher, a do aparelho ([Lingua.doAparelho]).
///
/// O app tem cinco ([Lingua]); os textos estão nos `.arb` desta pasta.
///
/// As telas leem os textos por `context.textos`. O código fora das telas
/// (mensagens de erro do importador, nomes dos temas...) não tem contexto, e
/// lê por [Idioma.textos], que acompanha a língua escolhida.
abstract final class Idioma {
  /// Português até o app escolher: é a língua dos testes, que montam as
  /// telas sem o `MaterialApp` do app. O `main` troca para a do aparelho
  /// antes do primeiro quadro.
  static final _atual = ValueNotifier(Lingua.portugues);
  static Textos _textos = lookupTextos(Lingua.portugues.locale);

  /// A língua atual. O `MaterialApp` escuta: trocar aqui refaz o app
  /// inteiro na nova língua, sem fechar nenhuma tela.
  static ValueListenable<Lingua> get atual => _atual;

  /// Os textos da língua atual, para quem não tem um `BuildContext`.
  static Textos get textos => _textos;

  /// Passa a falar [lingua]. Quem chama grava a escolha; isto só muda a
  /// língua que está valendo.
  static void definir(Lingua lingua) {
    if (lingua == _atual.value) return;
    _textos = lookupTextos(lingua.locale);
    _atual.value = lingua;
  }
}

extension TextosDoContexto on BuildContext {
  /// Os textos da língua do app, para usar numa tela.
  ///
  /// Sem os textos na árvore (um teste que monta a tela num `MaterialApp`
  /// simples) ou com o widget já fora dela (a volta de um `await`), vale
  /// [Idioma.textos].
  Textos get textos {
    if (!mounted) return Idioma.textos;
    return Textos.of(this) ?? Idioma.textos;
  }
}

/// O que se monta a partir dos textos, igual em toda tela.
extension TextosMontados on Textos {
  /// O nome do dia da semana [d], de 0 (domingo) a 6 (sábado) — o
  /// `weekday % 7` do Dart.
  String nomeDoDia(int d) => [
    diaDomingo,
    diaSegunda,
    diaTerca,
    diaQuarta,
    diaQuinta,
    diaSexta,
    diaSabado,
  ][d];

  /// A sigla do dia da semana [d], de 0 (domingo) a 6 (sábado).
  String siglaDoDia(int d) => [
    diaSiglaDomingo,
    diaSiglaSegunda,
    diaSiglaTerca,
    diaSiglaQuarta,
    diaSiglaQuinta,
    diaSiglaSexta,
    diaSiglaSabado,
  ][d];

  /// Dia e mês com dois dígitos, na ordem da língua ("18/12", "12/18").
  String diaEMes(DateTime d) => comumDiaEMes(
    d.day.toString().padLeft(2, '0'),
    d.month.toString().padLeft(2, '0'),
  );
}
