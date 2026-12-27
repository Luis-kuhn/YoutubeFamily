/// O lado do celular do pai no controle por perto: acha os tablets, pareia
/// e manda o estado desejado.
library;

import 'dart:async';
import 'dart:convert';

import 'guarda.dart';
import 'memoria.dart';
import 'meio.dart';
import 'mensagens.dart';
import 'pareamento.dart';

/// Por que um pedido não deu certo. Cada um tem uma frase na tela.
enum FalhaDoControle {
  /// Nenhum meio achou o tablet: longe, desligado, outra rede, app fechado.
  naoAchou,

  /// Achou, mas a conversa caiu ou o tablet não respondeu a tempo.
  semResposta,

  /// O tablet não conhece mais este celular: parear de novo.
  desconhecido,

  /// O tablet recusou a assinatura (chave trocada, por exemplo).
  recusado,
}

/// Como um tablet respondeu ao "sincronize agora".
class AvisoDeSincronia {
  const AvisoDeSincronia(this.tablet, {this.vai, this.falha});

  final Pareado tablet;

  /// `true`: começou a sincronizar. `false`: o tablet não está ligado ao
  /// Google Drive. Nulo com [falha] nula: o tablet tem o app de antes desta
  /// versão, que não entende o pedido.
  final bool? vai;

  /// Não deu para falar com o tablet.
  final FalhaDoControle? falha;
}

class ErroDoControle implements Exception {
  const ErroDoControle(this.falha);
  final FalhaDoControle falha;

  @override
  String toString() => 'ErroDoControle(${falha.name})';
}

/// Um pareamento em andamento, do lado do celular.
class PareamentoNoCelular {
  PareamentoNoCelular._(this.codigo, this.concluido, this._conexao);

  /// "123 456": o adulto confere com o do tablet.
  final String codigo;

  /// Termina com o tablet pareado quando o adulto confirma no tablet;
  /// com [ErroDoControle] se ele recusar ou a conversa cair.
  final Future<Pareado> concluido;

  final Conexao _conexao;

  Future<void> cancelar() => _conexao.fechar();
}

class ControleDoPai {
  ControleDoPai({
    required this.memoria,
    required this.meios,
    required this.nomeDoAparelho,
    this.prazoDaResposta = const Duration(seconds: 8),
    this.duracaoDaBusca = const Duration(seconds: 3),
    DateTime Function()? relogio,
  }) : _relogio = relogio ?? DateTime.now;

  final MemoriaDoControle memoria;
  final List<MeioDoControle> meios;
  final String nomeDoAparelho;
  final Duration prazoDaResposta;
  final Duration duracaoDaBusca;
  final DateTime Function() _relogio;

  Iterable<Pareado> get tablets => memoria.atual.controladosPorEste;

  /// Os tablets que respondem em todos os meios, sem repetir (o primeiro
  /// meio que acha cada um é o que fica).
  Stream<Encontrado> buscar() async* {
    final vistos = <String>{};
    final saida = StreamController<Encontrado>();
    final buscas = <StreamSubscription<Encontrado>>[];
    var abertos = 0;
    for (final meio in meios) {
      if (!await meio.disponivel()) continue;
      abertos++;
      buscas.add(
        meio
            .buscar(duracao: duracaoDaBusca)
            .listen(
              (e) {
                if (vistos.add(e.id)) saida.add(e);
              },
              onError: (Object _) {},
              onDone: () {
                if (--abertos == 0) saida.close();
              },
            ),
      );
    }
    if (abertos == 0) await saida.close();
    try {
      yield* saida.stream;
    } finally {
      // Quem achou o que queria para de ouvir: as buscas param junto.
      for (final b in buscas) {
        await b.cancel();
      }
    }
  }

  /// Começa o pareamento com um tablet que está esperando.
  Future<PareamentoNoCelular> parear(Encontrado tablet) async {
    final conexao = await tablet.meio.conectar(tablet);
    final eu = await LadoDoPareamento.comecar();
    final respostas = StreamIterator(conexao.mensagens);
    conexao.enviar({
      'tipo': Tipo.parearInicio,
      'v': versaoDoProtocolo,
      'id': memoria.atual.aparelhoId,
      'nome': nomeDoAparelho,
      'publica': base64.encode(eu.publica),
    });

    final ResultadoDoPareamento resultado;
    try {
      final chegou = await respostas.moveNext().timeout(prazoDaResposta);
      final resposta = chegou ? respostas.current : null;
      final publica = resposta?['publica'];
      if (resposta?['tipo'] != Tipo.parearResposta || publica is! String) {
        throw const ErroDoControle(FalhaDoControle.recusado);
      }
      resultado = await eu.concluir(base64.decode(publica));
    } on TimeoutException {
      await conexao.fechar();
      throw const ErroDoControle(FalhaDoControle.semResposta);
    } on FormatException {
      await conexao.fechar();
      throw const ErroDoControle(FalhaDoControle.recusado);
    } on ErroDoControle {
      await conexao.fechar();
      rethrow;
    }

    Future<Pareado> esperarConfirmacao() async {
      try {
        // Sem prazo curto: o adulto pode levar um tempo para ir até o
        // tablet. O tablet desiste sozinho no fim do pareamento dele.
        if (!await respostas.moveNext()) {
          throw const ErroDoControle(FalhaDoControle.recusado);
        }
        final ok = respostas.current;
        if (ok['tipo'] != Tipo.parearOk ||
            !Assinatura.confere(ok, resultado.chave)) {
          throw const ErroDoControle(FalhaDoControle.recusado);
        }
        final pareado = Pareado(
          id: tablet.id,
          nome: tablet.apresentacao.nome,
          chave: resultado.chave,
          papel: Papel.controladoPorEste,
          pareadoEm: _relogio(),
        );
        await memoria.atualizar((e) => e.comPareado(pareado));
        return pareado;
      } finally {
        await conexao.fechar();
      }
    }

    return PareamentoNoCelular._(
      resultado.codigoParaMostrar,
      esperarConfirmacao(),
      conexao,
    );
  }

  Future<void> esquecer(String tabletId) =>
      memoria.atualizar((e) => e.semPareado(tabletId, Papel.controladoPorEste));

  /// Manda [desejado] ao tablet e devolve como ele ficou. Sem [desejado],
  /// só pergunta o estado atual.
  Future<EstadoDoTablet> enviar(
    Pareado tablet, {
    EstadoDoTablet? desejado,
  }) async {
    final encontrado = await _achar(tablet.id);
    if (encontrado == null) {
      throw const ErroDoControle(FalhaDoControle.naoAchou);
    }
    final r = await _conversar(tablet, encontrado, {
      'desejado': desejado?.paraJson(),
    });
    return r.estado;
  }

  /// Pede aos tablets pareados ([so], ou todos) uma rodada do Google Drive
  /// agora. Uma busca só para todos; cada um responde por si.
  Future<List<AvisoDeSincronia>> pedirSincronia({Iterable<Pareado>? so}) async {
    final alvo = (so ?? tablets).toList();
    if (alvo.isEmpty) return const [];
    final achados = await _acharVarios({for (final t in alvo) t.id});
    return Future.wait([
      for (final tablet in alvo)
        () async {
          final encontrado = achados[tablet.id];
          if (encontrado == null) {
            return AvisoDeSincronia(tablet, falha: FalhaDoControle.naoAchou);
          }
          try {
            final r = await _conversar(tablet, encontrado, {
              'desejado': null,
              PedidoDeSincronia.campo: true,
            });
            return AvisoDeSincronia(tablet, vai: r.sincronia);
          } on ErroDoControle catch (e) {
            return AvisoDeSincronia(tablet, falha: e.falha);
          }
        }(),
    ]);
  }

  /// Uma conversa: manda o pedido de estado (com [campos]) e confere a
  /// resposta.
  Future<({EstadoDoTablet estado, bool? sincronia})> _conversar(
    Pareado tablet,
    Encontrado encontrado,
    Map<String, Object?> campos,
  ) async {
    final Conexao conexao;
    try {
      conexao = await encontrado.meio.conectar(encontrado);
    } catch (_) {
      throw const ErroDoControle(FalhaDoControle.semResposta);
    }
    try {
      final sequencia = await _proximaSequencia();
      conexao.enviar(
        Assinatura.assinar({
          'tipo': Tipo.estado,
          'v': versaoDoProtocolo,
          'de': memoria.atual.aparelhoId,
          'seq': sequencia,
          ...campos,
        }, tablet.chave),
      );
      final Map<String, Object?> resposta;
      try {
        resposta = await conexao.mensagens.first.timeout(prazoDaResposta);
      } on StateError {
        throw const ErroDoControle(FalhaDoControle.semResposta);
      } on TimeoutException {
        throw const ErroDoControle(FalhaDoControle.semResposta);
      }
      if (resposta['tipo'] == Tipo.recusado) {
        throw ErroDoControle(
          resposta['motivo'] == Motivo.desconhecido
              ? FalhaDoControle.desconhecido
              : FalhaDoControle.recusado,
        );
      }
      final estado = EstadoDoTablet.deJson(resposta['estado']);
      if (resposta['tipo'] != Tipo.aplicado ||
          resposta['seq'] != sequencia ||
          !Assinatura.confere(resposta, tablet.chave) ||
          estado == null) {
        throw const ErroDoControle(FalhaDoControle.recusado);
      }
      final sincronia = resposta[PedidoDeSincronia.resposta];
      return (estado: estado, sincronia: sincronia is bool ? sincronia : null);
    } finally {
      await conexao.fechar();
    }
  }

  Future<Encontrado?> _achar(String id) async {
    await for (final e in buscar()) {
      if (e.id == id) return e;
    }
    return null;
  }

  /// Os de [ids] que responderem à busca; para assim que achar todos.
  Future<Map<String, Encontrado>> _acharVarios(Set<String> ids) async {
    final achados = <String, Encontrado>{};
    await for (final e in buscar()) {
      if (!ids.contains(e.id)) continue;
      achados[e.id] = e;
      if (achados.length == ids.length) break;
    }
    return achados;
  }

  /// Milissegundos do relógio, mas sempre maior que a anterior: o tablet
  /// recusa sequência repetida, e o relógio do celular pode voltar atrás.
  Future<int> _proximaSequencia() async {
    final novo = await memoria.atualizar((e) {
      final agora = _relogio().millisecondsSinceEpoch;
      final anterior = e.ultimaSequenciaEnviada;
      return e.copiar(
        ultimaSequenciaEnviada: agora > anterior ? agora : anterior + 1,
      );
    });
    return novo.ultimaSequenciaEnviada;
  }
}
