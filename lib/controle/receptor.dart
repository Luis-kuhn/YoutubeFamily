/// O lado do tablet da criança no controle por perto: anuncia, aceita o
/// pareamento que o adulto confirmar e aplica o que o celular pareado pedir.
library;

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'guarda.dart';
import 'memoria.dart';
import 'meio.dart';
import 'mensagens.dart';
import 'pareamento.dart';

/// Um celular pedindo para parear, esperando o adulto conferir o código.
class PedidoDePareamento {
  PedidoDePareamento._(this.nomeDoCelular, this.codigo, this._resposta);

  final String nomeDoCelular;

  /// "123 456": o mesmo que o celular mostra.
  final String codigo;

  final Completer<bool> _resposta;

  void confirmar() {
    if (!_resposta.isCompleted) _resposta.complete(true);
  }

  void recusar() {
    if (!_resposta.isCompleted) _resposta.complete(false);
  }
}

/// Aplica o estado pedido de verdade (tela de pausa, volume) e diz como o
/// tablet ficou. Quem implementa é `PausaDosPais`; os testes passam outro.
abstract interface class AplicadorDoEstado {
  EstadoDoTablet get atual;
  Future<EstadoDoTablet> aplicar(EstadoDoTablet desejado);
}

/// Começa uma rodada do Google Drive sem esperar por ela, e diz se começou
/// (`false`: este aparelho não está ligado ao Drive).
typedef PedirSincronia = Future<bool> Function();

class ReceptorDoControle {
  ReceptorDoControle({
    required this.memoria,
    required this.meios,
    required this.aplicador,
    required this.nomeDoAparelho,
    this.aoPedirSincronia,
    this.duracaoDoPareamento = const Duration(minutes: 2),
  });

  final MemoriaDoControle memoria;
  final List<MeioDoControle> meios;
  final AplicadorDoEstado aplicador;
  final String nomeDoAparelho;

  /// O que fazer quando o celular pareado pede "sincronize agora". Nulo:
  /// este aparelho não sincroniza (responde `false`).
  final PedirSincronia? aoPedirSincronia;

  final Duration duracaoDoPareamento;

  /// O pedido de pareamento na tela agora. `null`: nenhum.
  final pedido = ValueNotifier<PedidoDePareamento?>(null);

  /// Se o tablet está aceitando pareamento.
  final pareando = ValueNotifier<bool>(false);

  final _anuncios = <Anuncio>[];
  final _assinaturas = <StreamSubscription<Object?>>[];
  Timer? _fimDoPareamento;
  Completer<bool>? _esperaDoPareamento;

  /// Se está anunciando (algum meio subiu).
  bool get ligado => _anuncios.isNotEmpty;

  Apresentacao get _apresentacao => Apresentacao(
    id: memoria.atual.aparelhoId,
    nome: nomeDoAparelho,
    pareando: pareando.value,
  );

  /// Ligar, desligar e religar, um de cada vez. Sem a fila, o "religar ao
  /// voltar para o app" (que a pergunta de permissão do Android dispara)
  /// desligava o anúncio que o pareamento tinha acabado de ligar.
  Future<void> _fila = Future.value();

  Future<void> _enfileirar(Future<void> Function() operacao) {
    final feita = _fila.then((_) => operacao());
    _fila = feita.catchError((Object _) {});
    return feita;
  }

  /// Começa a anunciar em todos os meios disponíveis. Um meio que falha não
  /// impede os outros. Chamar de novo com tudo ligado não faz nada.
  Future<void> ligar() => _enfileirar(_ligar);

  /// Para de anunciar e encerra um pareamento em andamento.
  Future<void> desligar() {
    encerrarPareamento();
    return _enfileirar(_desligar);
  }

  /// Liga se deve (algum celular controla este aparelho, ou está esperando
  /// pareamento) e desliga se não deve, decidido na hora em que roda. Com
  /// [reiniciar], derruba e sobe de novo, fora de um pareamento: é o que
  /// pega um meio que acabou de ganhar permissão, ou a rede que o Android
  /// cortou com o app em segundo plano.
  Future<void> acompanhar({bool reiniciar = false}) => _enfileirar(() async {
    final deve = pareando.value || memoria.atual.quemControlaEste.isNotEmpty;
    if (!deve || (reiniciar && !pareando.value)) await _desligar();
    if (deve) await _ligar();
  });

  Future<void> _ligar() async {
    if (ligado) return;
    for (final meio in meios) {
      try {
        if (!await meio.disponivel()) continue;
        final anuncio = await meio.anunciar(_apresentacao);
        _anuncios.add(anuncio);
        _assinaturas.add(anuncio.conexoes.listen(_atender));
        debugPrint('Controle por perto: anunciando pela ${meio.nome}');
      } catch (erro) {
        debugPrint('Controle por perto: ${meio.nome} não anunciou: $erro');
      }
    }
  }

  Future<void> _desligar() async {
    for (final a in _assinaturas) {
      await a.cancel();
    }
    _assinaturas.clear();
    for (final a in _anuncios) {
      await a.parar();
    }
    _anuncios.clear();
  }

  /// Fica aceitando pareamento por [duracaoDoPareamento]. Termina `true`
  /// quando um celular foi pareado, `false` se o tempo acabou ou o adulto
  /// cancelou.
  ///
  /// Religa o anúncio antes: um meio que acabou de ganhar permissão (o
  /// Nearby) entra junto.
  Future<bool> esperarPareamento() async {
    _esperaDoPareamento?.complete(false);
    final espera = _esperaDoPareamento = Completer<bool>();
    _mudarPareando(true);
    _fimDoPareamento?.cancel();
    _fimDoPareamento = Timer(duracaoDoPareamento, encerrarPareamento);
    await _enfileirar(() async {
      await _desligar();
      await _ligar();
    });
    return espera.future;
  }

  void encerrarPareamento({bool pareou = false}) {
    _fimDoPareamento?.cancel();
    _fimDoPareamento = null;
    pedido.value?.recusar();
    pedido.value = null;
    _mudarPareando(false);
    final espera = _esperaDoPareamento;
    _esperaDoPareamento = null;
    if (espera != null && !espera.isCompleted) espera.complete(pareou);
  }

  void _mudarPareando(bool valor) {
    pareando.value = valor;
    for (final a in _anuncios) {
      a.apresentacao = _apresentacao;
    }
  }

  Future<void> esquecer(String celularId) =>
      memoria.atualizar((e) => e.semPareado(celularId, Papel.controlaEste));

  Future<void> _atender(Conexao conexao) async {
    // Uma conversa parada não segura o tablet: sem nada em 30 s, fecha.
    final prazo = Timer(const Duration(seconds: 30), conexao.fechar);
    try {
      await for (final mensagem in conexao.mensagens) {
        switch (mensagem['tipo']) {
          case Tipo.parearInicio:
            // O adulto pode levar um tempo até o tablet: o prazo do
            // pareamento é o do [esperarPareamento], não o da conversa.
            prazo.cancel();
            await _parear(conexao, mensagem);
            return;
          case Tipo.estado:
            await _pedido(conexao, mensagem);
          default:
            conexao.enviar({'tipo': Tipo.recusado, 'motivo': Motivo.invalida});
        }
      }
    } finally {
      prazo.cancel();
      await conexao.fechar();
    }
  }

  Future<void> _parear(Conexao conexao, Map<String, Object?> mensagem) async {
    final id = mensagem['id'];
    final nome = mensagem['nome'];
    final publica = mensagem['publica'];
    if (!pareando.value || pedido.value != null) {
      conexao.enviar({'tipo': Tipo.recusado, 'motivo': Motivo.naoPareando});
      return;
    }
    if (id is! String || nome is! String || publica is! String) {
      conexao.enviar({'tipo': Tipo.recusado, 'motivo': Motivo.invalida});
      return;
    }

    final ResultadoDoPareamento resultado;
    final LadoDoPareamento eu;
    try {
      eu = await LadoDoPareamento.comecar();
      resultado = await eu.concluir(base64.decode(publica));
    } on FormatException {
      conexao.enviar({'tipo': Tipo.recusado, 'motivo': Motivo.invalida});
      return;
    }
    conexao.enviar({
      'tipo': Tipo.parearResposta,
      'id': memoria.atual.aparelhoId,
      'nome': nomeDoAparelho,
      'publica': base64.encode(eu.publica),
    });

    final resposta = Completer<bool>();
    final novo = PedidoDePareamento._(
      nome,
      resultado.codigoParaMostrar,
      resposta,
    );
    pedido.value = novo;
    // O celular desistiu (fechou a tela): o pedido sai da tela do tablet.
    final caiu = conexao.mensagens.drain<void>().then((_) => novo.recusar());

    final confirmado = await resposta.future;
    if (pedido.value == novo) pedido.value = null;
    unawaited(caiu);
    if (!confirmado) return;

    await memoria.atualizar(
      (e) => e.comPareado(
        Pareado(
          id: id,
          nome: nome,
          chave: resultado.chave,
          papel: Papel.controlaEste,
          pareadoEm: DateTime.now(),
        ),
      ),
    );
    conexao.enviar(
      Assinatura.assinar({
        'tipo': Tipo.parearOk,
        'id': memoria.atual.aparelhoId,
        'estado': aplicador.atual.paraJson(),
      }, resultado.chave),
    );
    encerrarPareamento(pareou: true);
  }

  Future<void> _pedido(Conexao conexao, Map<String, Object?> mensagem) async {
    final id = mensagem['de'];
    final sequencia = mensagem['seq'];
    final celular = id is String
        ? memoria.atual.pareado(id, Papel.controlaEste)
        : null;
    if (celular == null) {
      conexao.enviar({'tipo': Tipo.recusado, 'motivo': Motivo.desconhecido});
      return;
    }
    if (sequencia is! int ||
        sequencia <= celular.ultimaSequencia ||
        !Assinatura.confere(mensagem, celular.chave)) {
      conexao.enviar({'tipo': Tipo.recusado, 'motivo': Motivo.assinatura});
      return;
    }

    final desejadoJson = mensagem['desejado'];
    final desejado = desejadoJson == null
        ? null
        : EstadoDoTablet.deJson(desejadoJson);
    if (desejadoJson != null && desejado == null) {
      conexao.enviar({'tipo': Tipo.recusado, 'motivo': Motivo.invalida});
      return;
    }

    // A sequência é gravada antes de aplicar: o mesmo pedido repetido não
    // passa nem se o aplicar falhar no meio.
    await memoria.atualizar(
      (e) => e.comPareado(celular.comSequencia(sequencia)),
    );
    final ficou = desejado == null
        ? aplicador.atual
        : await aplicador.aplicar(desejado);

    // Só começa: a rodada leva segundos e o celular não espera por ela.
    bool? sincronia;
    if (mensagem[PedidoDeSincronia.campo] == true) {
      try {
        sincronia = await aoPedirSincronia?.call() ?? false;
      } catch (_) {
        sincronia = false;
      }
    }

    conexao.enviar(
      Assinatura.assinar({
        'tipo': Tipo.aplicado,
        'seq': sequencia,
        'estado': ficou.paraJson(),
        PedidoDeSincronia.resposta: ?sincronia,
      }, celular.chave),
    );
  }
}
