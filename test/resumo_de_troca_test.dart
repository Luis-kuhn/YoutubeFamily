import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/dados/enums.dart';
import 'package:safeyoutube/troca/formato.dart';
import 'package:safeyoutube/troca/resumo.dart';

/// O resumo em português — a única coisa que uma pessoa lê da troca.
///
/// O arquivo é JSONL puro, para ferramenta de mercado ler. Quem traduz para
/// gente é isto aqui, e é o mesmo texto nas duas pontas: o que o pai lê antes
/// de mandar é o que o outro aparelho mostra antes de gravar.
void main() {
  test('perfil sem regra é dito como "sem limite", não omitido', () {
    final r = resumir(const [
      RegistroDePerfil(id: 'p1', nome: 'Manu', ativo: true),
    ]);
    expect(r.frases.first, contains('Manu — sem limite de tempo'));
  });

  test('a regra vira frase, com os dias quando não é a semana toda', () {
    final r = resumir(const [
      RegistroDePerfil(id: 'p1', nome: 'Heloisa', ativo: true),
      RegistroDeRegraDeTempo(
        id: 'r1',
        perfilId: 'p1',
        minutosPorDia: 60,
        horaInicio: 7,
        horaFim: 19,
        diasSemana: [1, 2],
      ),
    ]);
    expect(r.frases.first, contains('60 min/dia'));
    expect(r.frases.first, contains('das 7h às 19h'));
    expect(r.frases.first, contains('seg, ter'));
  });

  test('exclusão é dita em voz alta: importar também pode apagar', () {
    // O tombstone é a parte da troca que o pai não espera. Um resumo que só
    // somasse esconderia justamente o que ele precisa aprovar.
    final r = resumir([
      RegistroDePerfil(
        id: 'p1',
        nome: 'Manu',
        ativo: true,
        deletadoEm: DateTime.utc(2026, 9, 5),
      ),
    ]);
    expect(r.remocoes, 1);
    expect(r.frases.single, contains('remoção'));
    expect(r.perfis, 0);
  });

  test('conta os vídeos por estado', () {
    final r = resumir(const [
      RegistroDePermissao(
        youtubeId: 'dQw4w9WgXcQ',
        estado: EstadoDoVideo.aprovado,
      ),
      RegistroDePermissao(
        youtubeId: 'aaaaaaaaaaa',
        estado: EstadoDoVideo.bloqueado,
      ),
      RegistroDeVideo(
        youtubeId: 'dQw4w9WgXcQ',
        titulo: 'X',
        aptidao: Aptidao.ok,
      ),
      RegistroDeVideo(
        youtubeId: 'aaaaaaaaaaa',
        titulo: 'Y',
        aptidao: Aptidao.ok,
      ),
    ]);
    expect(r.frases.single, '2 vídeos: 1 aprovados, 1 bloqueados');
  });
}
