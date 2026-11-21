/// O resumo em português — a única coisa que uma pessoa lê.
///
/// O arquivo é para máquina: JSONL puro, sem comentário nem preâmbulo, para
/// qualquer leitor de mercado engolir. **A legibilidade mora aqui**, e é a
/// tela que traduz.
///
/// O mesmo código serve à tela de exportação e à confirmação da importação —
/// o que o pai lê antes de mandar é exatamente o que o outro aparelho mostra
/// antes de gravar. Na importação ele sai dos registros JÁ VALIDADOS, nunca
/// do que o arquivo diz sobre si mesmo: `origem` é texto livre de quem
/// exportou e pode mentir (§5).
library;

import '../dados/enums.dart';
import 'formato.dart';

class ResumoDaTroca {
  const ResumoDaTroca({
    required this.frases,
    required this.perfis,
    required this.colecoes,
    required this.videos,
    required this.aprovados,
    required this.bloqueados,
    required this.pendentes,
    required this.fontes,
    required this.remocoes,
  });

  /// Frases prontas, uma por linha da tela.
  final List<String> frases;

  final int perfis;
  final int colecoes;
  final int videos;
  final int aprovados;
  final int bloqueados;
  final int pendentes;
  final int fontes;

  /// Linhas que são exclusão viajando (§4). Precisam ser ditas em voz alta:
  /// importar não é só somar, e um tombstone pode APAGAR coisa deste
  /// aparelho.
  final int remocoes;

  bool get vazio => frases.isEmpty;
}

ResumoDaTroca resumir(List<Registro> registros) {
  final perfis = <RegistroDePerfil>[];
  final colecoes = <RegistroDeColecao>[];
  final regras = <String, RegistroDeRegraDeTempo>{};
  final itensPorColecao = <String, int>{};
  var videos = 0, aprovados = 0, bloqueados = 0, pendentes = 0, fontes = 0;
  var remocoes = 0;

  for (final r in registros) {
    if (r.deletadoEm != null) {
      remocoes++;
      continue;
    }
    switch (r) {
      case RegistroDePerfil():
        if (r.ativo) perfis.add(r);
      case RegistroDeColecao():
        colecoes.add(r);
      case RegistroDeRegraDeTempo():
        regras[r.perfilId] = r;
      case RegistroDeItemDaColecao():
        itensPorColecao.update(r.colecaoId, (n) => n + 1, ifAbsent: () => 1);
      case RegistroDeVideo():
        videos++;
      case RegistroDePermissao():
        switch (r.estado) {
          case EstadoDoVideo.aprovado:
            aprovados++;
          case EstadoDoVideo.bloqueado:
            bloqueados++;
          case EstadoDoVideo.pendente:
            pendentes++;
        }
      case RegistroDeFonte():
        fontes++;
      case RegistroDeVideoDaFonte():
      case RegistroDeAcessoDoPerfil():
        break;
    }
  }

  final frases = <String>[];

  if (perfis.isNotEmpty) {
    frases.add(
      '${_plural(perfis.length, 'perfil', 'perfis')}: '
      '${perfis.map((p) => '${p.nome} — ${_regra(regras[p.id])}').join('; ')}',
    );
  }

  if (colecoes.isNotEmpty) {
    frases.add(
      '${_plural(colecoes.length, 'categoria', 'categorias')}: '
      '${colecoes.map((c) => '${c.nome} (${itensPorColecao[c.id] ?? 0})').join(', ')}',
    );
  }

  if (videos > 0) {
    final estados = [
      if (aprovados > 0) '$aprovados aprovados',
      if (bloqueados > 0) '$bloqueados bloqueados',
      if (pendentes > 0) '$pendentes esperando revisão',
    ];
    frases.add(
      '${_plural(videos, 'vídeo', 'vídeos')}'
      '${estados.isEmpty ? '' : ': ${estados.join(', ')}'}',
    );
  }

  if (fontes > 0) {
    frases.add(
      '${_plural(fontes, 'canal ou playlist', 'canais e playlists')} '
      'cadastrados',
    );
  }

  if (remocoes > 0) {
    frases.add(
      '${_plural(remocoes, 'remoção', 'remoções')} — coisas retiradas no '
      'outro aparelho, que vão sumir também aqui',
    );
  }

  return ResumoDaTroca(
    frases: frases,
    perfis: perfis.length,
    colecoes: colecoes.length,
    videos: videos,
    aprovados: aprovados,
    bloqueados: bloqueados,
    pendentes: pendentes,
    fontes: fontes,
    remocoes: remocoes,
  );
}

String _plural(int n, String um, String muitos) =>
    n == 1 ? '1 $um' : '$n $muitos';

String _regra(RegistroDeRegraDeTempo? r) {
  if (r == null) return 'sem limite de tempo';

  final partes = <String>[];
  if (r.minutosPorDia != null) partes.add('${r.minutosPorDia} min/dia');
  if (r.horaInicio != null && r.horaFim != null) {
    partes.add('das ${r.horaInicio}h às ${r.horaFim}h');
  }
  if (r.diasSemana.length < 7) {
    partes.add(r.diasSemana.map((d) => _dias[d]).join(', '));
  }
  return partes.isEmpty ? 'sem limite de tempo' : partes.join(', ');
}

const _dias = ['dom', 'seg', 'ter', 'qua', 'qui', 'sex', 'sáb'];
