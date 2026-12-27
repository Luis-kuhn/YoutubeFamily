import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/auth/protecoes_do_aparelho.dart';

/// O resumo e o subtítulo da aba "Este aparelho": só texto
/// e contas sobre o que cada aparelho oferece e o que está ligado.
void main() {
  group('contagens', () {
    test('sem nada disponível', () {
      const p = ProtecoesDoAparelho();
      expect(p.disponiveis, 0);
      expect(p.ligadas, 0);
      expect(p.algumaDisponivel, isFalse);
    });

    test('só conta o que o aparelho oferece', () {
      const p = ProtecoesDoAparelho(telaInicial: true, trava: false);
      expect(p.disponiveis, 2);
      expect(p.ligadas, 1);
      expect(p.algumaDisponivel, isTrue);
    });
  });

  group('resumo', () {
    test('nenhuma ligada lista as disponíveis', () {
      expect(
        const ProtecoesDoAparelho(
          telaInicial: false,
          trava: false,
          volume: false,
        ).resumo,
        'Tela inicial, trava e volume',
      );
      expect(
        const ProtecoesDoAparelho(telaInicial: false, volume: false).resumo,
        'Tela inicial e volume',
      );
      expect(
        const ProtecoesDoAparelho(trava: false, volume: false).resumo,
        'Trava e volume',
      );
      expect(const ProtecoesDoAparelho(volume: false).resumo, 'Volume');
    });

    test('algumas ligadas conta', () {
      expect(
        const ProtecoesDoAparelho(
          telaInicial: true,
          trava: false,
          volume: false,
        ).resumo,
        '1 de 3 ligadas',
      );
      expect(
        const ProtecoesDoAparelho(telaInicial: true, volume: false).resumo,
        '1 de 2 ligadas',
      );
    });

    test('todas ligadas', () {
      expect(
        const ProtecoesDoAparelho(
          telaInicial: true,
          trava: true,
          volume: true,
        ).resumo,
        'Tudo ligado',
      );
      expect(const ProtecoesDoAparelho(volume: true).resumo, 'Tudo ligado');
    });
  });

  group('subtítulo', () {
    test('nenhuma ligada', () {
      expect(
        const ProtecoesDoAparelho(telaInicial: false, trava: false).subtitulo,
        'Para o aparelho que fica com a criança',
      );
    });

    test('algumas ligadas', () {
      expect(
        const ProtecoesDoAparelho(
          telaInicial: true,
          trava: true,
          volume: false,
        ).subtitulo,
        '2 de 3 proteções ligadas',
      );
    });

    test('todas ligadas', () {
      expect(
        const ProtecoesDoAparelho(telaInicial: true, trava: true).subtitulo,
        'Tudo ligado neste aparelho',
      );
    });
  });
}
