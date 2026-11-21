import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/dados/enums.dart';
import 'package:safeyoutube/troca/formato.dart';
import 'package:safeyoutube/troca/validador.dart';

/// O formato de troca — §2 de `docs/troca-de-catalogo.md`.
///
/// O teste que importa é o de ida-e-volta: exportador e validador leem os
/// nomes das chaves do mesmo arquivo, e um nome que mude de um lado só é um
/// catálogo que sai e não entra.
void main() {
  final agora = DateTime.utc(2026, 9, 6, 17);

  Object lerUma(String linha) {
    final lida = lerLinhaDeDados(1, linha);
    if (lida is Recusa) return lida;
    return validarLinha(lida as LinhaLida, agora: agora);
  }

  group('ida e volta', () {
    test('título com aspas, emoji, barra e quebra de linha sobrevive', () {
      // O escape é do `dart:convert`, não nosso — é metade do motivo de o
      // formato ser JSON. Nome de criança tem acento e emoji.
      const titulo = 'Galinha "Pintadinha" | 🐔\ncom quebra';
      final original = RegistroDeVideo(
        youtubeId: 'dQw4w9WgXcQ',
        titulo: titulo,
        aptidao: Aptidao.ok,
        atualizadoEm: DateTime.utc(2026, 9, 5, 12),
      );

      final volta = lerUma(linhaDe(original));

      expect(volta, isA<RegistroDeVideo>());
      volta as RegistroDeVideo;
      // O `\n` interno vira escape `\n` do JSON, não uma segunda linha.
      expect(linhaDe(original).contains('\n'), isFalse);
      // Caracteres de controle são removidos pelo validador; o resto fica.
      expect(volta.titulo, contains('🐔'));
      expect(volta.titulo, contains('"Pintadinha"'));
      expect(volta.youtubeId, 'dQw4w9WgXcQ');
      expect(volta.atualizadoEm, DateTime.utc(2026, 9, 5, 12));
    });

    test('nulo some da linha, mas false fica', () {
      final linha = linhaDe(
        const RegistroDePerfil(id: 'p1', nome: 'Heloisa', ativo: false),
      );
      final json = jsonDecode(linha) as Map<String, Object?>;

      expect(json.containsKey('avatar'), isFalse, reason: 'nulo não vai');
      expect(
        json['ativo'],
        isFalse,
        reason:
            'ativo:false que sumisse viraria true pelo padrão da '
            'coluna, e o perfil removido ressuscitaria',
      );
    });

    test('a regra de tempo viaja como lista de inteiros, não CSV', () {
      final linha = linhaDe(
        const RegistroDeRegraDeTempo(
          id: 'r1',
          perfilId: 'p1',
          minutosPorDia: 60,
          horaInicio: 7,
          horaFim: 19,
          diasSemana: [1, 2, 3],
        ),
      );

      expect(jsonDecode(linha), containsPair('diasSemana', [1, 2, 3]));
      expect((lerUma(linha) as RegistroDeRegraDeTempo).diasSemana, [1, 2, 3]);
    });
  });

  group('linha ilegível', () {
    test('não derruba o arquivo, e a recusa tem endereço', () {
      final r = lerLinhaDeDados(44, '{isso não é json');
      expect(r, isA<Recusa>());
      expect((r as Recusa).linha, 44);
      expect(r.toString(), contains('linha 44'));
    });

    test('tipo desconhecido é recusa com aviso, não silêncio', () {
      final r = lerLinhaDeDados(2, '{"t":"configuracaoLocal","pinHash":"x"}');
      expect(r, isA<Recusa>());
      expect((r as Recusa).motivo, contains('configuracaoLocal'));
    });

    test('linha sem "t" é recusada', () {
      expect(lerLinhaDeDados(2, '{"titulo":"oi"}'), isA<Recusa>());
    });

    test('linha gigante morre antes do jsonDecode', () {
      final gigante = '{"t":"video","titulo":"${'a' * 20000}"}';
      expect(lerLinhaDeDados(2, gigante), isA<Recusa>());
    });

    test('array no lugar de objeto é recusado', () {
      expect(lerLinhaDeDados(2, '[1,2,3]'), isA<Recusa>());
    });
  });

  group('cabeçalho e soma', () {
    test('a soma pega colagem truncada', () {
      final corpo = [
        linhaDe(const RegistroDePerfil(id: 'p1', nome: 'Manu', ativo: true)),
        linhaDe(const RegistroDePerfil(id: 'p2', nome: 'Helô', ativo: true)),
      ];
      expect(somaDe(corpo), isNot(somaDe(corpo.sublist(0, 1))));
    });

    test('arquivo de esquema mais novo é recusado com instrução', () {
      final linha = linhaDeCabecalho(
        Cabecalho(
          esquema: 9,
          gerado: agora,
          registros: 0,
          soma: somaDe(const []),
        ),
      );
      final r = lerCabecalho(linha, esquemaLocal: 3);
      expect(r, isA<Recusa>());
      expect((r as Recusa).motivo, contains('Atualize o app'));
    });

    test('cabeçalho ida e volta', () {
      final linha = linhaDeCabecalho(
        Cabecalho(
          esquema: 3,
          gerado: agora,
          registros: 2,
          soma: 'sha256:abc',
          origem: 'tablet da sala',
        ),
      );
      final lido = lerCabecalho(linha, esquemaLocal: 3);
      expect(lido, isA<Cabecalho>());
      expect((lido as Cabecalho).origem, 'tablet da sala');
      expect(lido.emPartes, isFalse);
    });

    test('texto que não começa no cabeçalho dá mensagem que ajuda', () {
      final r = lerCabecalho('{"t":"video"}', esquemaLocal: 3);
      expect(r, isA<Recusa>());
      expect((r as Recusa).motivo, contains('formato desconhecido'));
    });
  });
}
