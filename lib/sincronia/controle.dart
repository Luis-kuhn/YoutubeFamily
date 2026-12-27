/// Quando sincronizar, uma rodada por vez, e o que a tela mostra.
///
/// A rodada (`rodada.dart`) sabe COMO sincronizar; aqui fica o QUANDO, como
/// no MiaLuceApp:
///
///  * depois de cada mudança no catálogo, com uns segundos de espera, para
///    uma fila de aprovações virar um envio só;
///  * ao voltar para o app, no máximo uma vez por minuto;
///  * a cada 5 minutos com o app aberto, para o tablet da criança receber
///    o que o pai aprovou no celular sem ninguém mexer nele;
///  * quando o pai toca em "Sincronizar agora".
///
/// Pedido durante uma rodada não começa outra: marca "repetir" e é atendido
/// por uma rodada a mais no fim, cujo resultado volta para quem pediu.
library;

import 'dart:async';

import 'package:drift/drift.dart' show TableUpdateQuery;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;

import '../dados/banco.dart';
import '../kid/temas.dart';
import 'conta_google.dart';
import 'drive_google.dart';
import 'estado_do_drive.dart';
import 'provedor.dart';
import 'rodada.dart';

/// O que a tela de ajustes mostra.
@immutable
class VistaDoDrive {
  const VistaDoDrive({
    this.estado = EstadoDoDrive.desligado,
    this.situacao,
    this.sincronizando = false,
    this.detalhe,
  });

  final EstadoDoDrive estado;

  /// Como terminou a última rodada. Nulo: nenhuma rodada desde que o app
  /// abriu.
  final Situacao? situacao;

  final bool sincronizando;
  final String? detalhe;
}

/// Resultado do toque em "Conectar".
sealed class PedidoDeConexao {
  const PedidoDeConexao();
}

/// Conectou e já está sincronizando (o Drive estava vazio).
class Conectado extends PedidoDeConexao {
  const Conectado();
}

/// A conta já tem um catálogo do Burrow. Nada foi gravado ainda: o pai lê o
/// resumo e decide entre [ControleDoDrive.juntar] e
/// [ControleDoDrive.desistirDaJuncao].
class CatalogoNoDrive extends PedidoDeConexao {
  const CatalogoNoDrive(this.email, this.espiada, this._token);
  final String email;
  final EspiadaNoDrive espiada;
  final String _token;
}

/// Não conectou. [falha] vem da escolha de conta; [situacao], do Drive.
class NaoConectou extends PedidoDeConexao {
  const NaoConectou({this.falha, this.situacao});
  final FalhaAoConectar? falha;
  final Situacao? situacao;
}

typedef FabricaDoProvedor = ProvedorDeArquivos Function(PedirToken pedir);

class ControleDoDrive {
  ControleDoDrive({
    required this.banco,
    required this.familiaId,
    ContaDoGoogle? conta,
    GuardaDoEstado? guarda,
    FabricaDoProvedor? fabrica,
    this.fundos,
    this.espera = const Duration(seconds: 4),
    this.periodo = const Duration(minutes: 5),
  }) : _conta = conta ?? ContaGoogleReal(),
       _guarda = guarda ?? GuardaEmArquivo(),
       _fabrica = fabrica ?? _driveDeVerdade;

  /// O do app, criado na abertura no Android. Nulo nos testes de tela e
  /// onde o Drive não existe (web, iOS por enquanto): aí o cartão nem
  /// aparece nos ajustes.
  static ControleDoDrive? doApp;

  final Banco banco;
  final String familiaId;
  final ContaDoGoogle _conta;
  final GuardaDoEstado _guarda;
  final FabricaDoProvedor _fabrica;

  /// As fotos de fundo deste aparelho, que vão e vêm pelo Drive. Nulo: só o
  /// catálogo viaja (os testes que não precisam das fotos).
  final ArquivosDeFundo? fundos;

  /// As fotos que já se sabe estarem no Drive, nesta vida do app.
  final _fotosNoDrive = <String>{};

  /// Chamado quando uma rodada deste aparelho gravou no Drive: é a deixa
  /// para avisar os aparelhos por perto (`ControlePorPerto`), que assim
  /// recebem na hora, sem esperar a rodada de 5 minutos deles.
  VoidCallback? aoEnviar;

  /// Quanto esperar depois de uma mudança antes de sincronizar.
  final Duration espera;

  /// De quanto em quanto tempo sincronizar com o app aberto.
  final Duration periodo;

  final ValueNotifier<VistaDoDrive> vista = ValueNotifier(const VistaDoDrive());

  EstadoDoDrive _estado = EstadoDoDrive.desligado;
  ProvedorDeArquivos? _provedor;
  Future<Situacao?>? _emCurso;
  bool _repetir = false;
  Completer<Situacao?>? _proxima;
  DateTime? _ultimaTentativa;

  Timer? _espera;
  Timer? _periodico;
  StreamSubscription<void>? _mudancas;
  AppLifecycleListener? _ciclo;
  bool _fechado = false;

  EstadoDoDrive get estado => _estado;

  static ProvedorDeArquivos _driveDeVerdade(PedirToken pedir) =>
      DriveDoGoogle(http.Client(), pedir);

  /// As fotos da pasta dos fundos, para o controle do app de verdade.
  static ArquivosDeFundo fotosDoAparelho() =>
      const _FotosDoAparelho(FotosDaGaleria());

  /// Na abertura do app: lê o estado e, se já estava conectado, liga os
  /// gatilhos e sincroniza logo.
  Future<void> iniciar() async {
    _estado = await _guarda.ler();
    _publicar();
    if (_estado.conectado) {
      _ligarGatilhos();
      _agendar(const Duration(seconds: 2));
    }
  }

  // --- Conectar e desconectar ---------------------------------------------

  /// Abre a escolha de conta do Google. Só a partir de um toque do pai.
  Future<PedidoDeConexao> conectar() async {
    final conexao = await _conta.conectar();
    final token = conexao.token;
    if (token == null) return NaoConectou(falha: conexao.falha);

    // Um provedor só para esta conversa: a conta ainda não está guardada,
    // e a chave que acabou de chegar é a única que existe.
    var usada = false;
    final provedor = _fabrica((velho) async {
      if (velho == null && !usada) {
        usada = true;
        return token;
      }
      return null;
    });
    try {
      final email = await provedor.email();

      // "Conectar de novo" depois de a permissão vencer, com a mesma conta:
      // o catálogo do Drive já é o deste aparelho, não há o que perguntar.
      final atual = _estado.email;
      if (atual != null && atual.toLowerCase() == email.toLowerCase()) {
        _provedor = null;
        vista.value = VistaDoDrive(estado: _estado);
        _ligarGatilhos();
        unawaited(sincronizar());
        return const Conectado();
      }

      final espiada = await RodadaDoDrive(
        banco: banco,
        familiaId: familiaId,
        provedor: provedor,
      ).espiar();
      if (espiada == null) {
        await _comecar(email);
        return const Conectado();
      }
      if (espiada.atualizarApp) {
        await _conta.desconectar(token);
        return const NaoConectou(situacao: Situacao.atualizarApp);
      }
      return CatalogoNoDrive(email, espiada, token);
    } on ErroDoDrive catch (e) {
      await _conta.desconectar(token);
      return NaoConectou(
        situacao: switch (e.tipo) {
          TipoDeErro.semInternet => Situacao.semInternet,
          TipoDeErro.reconectar => Situacao.reconectar,
          TipoDeErro.driveCheio => Situacao.driveCheio,
          TipoDeErro.limite => Situacao.limite,
          _ => Situacao.falha,
        },
      );
    }
  }

  /// O pai leu o resumo do que já está no Drive e disse "juntar".
  Future<void> juntar(CatalogoNoDrive pedido) => _comecar(pedido.email);

  /// O pai não quis juntar: esquece a conta, nada foi gravado.
  Future<void> desistirDaJuncao(CatalogoNoDrive pedido) =>
      _conta.desconectar(pedido._token);

  Future<void> _comecar(String email) async {
    _estado = EstadoDoDrive.conectado(email);
    _provedor = null;
    await _guarda.gravar(_estado);
    _publicar();
    _ligarGatilhos();
    unawaited(sincronizar());
  }

  /// Desliga a sincronização neste aparelho. O catálogo daqui fica como
  /// está, e o do Drive também: os outros aparelhos seguem sincronizando.
  Future<void> desconectar() async {
    _desligarGatilhos();
    final token = switch (_provedor) {
      final DriveDoGoogle d => d.tokenAtual,
      _ => null,
    };
    _estado = EstadoDoDrive.desligado;
    _provedor = null;
    await _guarda.gravar(_estado);
    vista.value = const VistaDoDrive();
    await _conta.desconectar(token);
  }

  // --- Rodadas ------------------------------------------------------------

  /// Uma rodada agora (ou logo depois da que está rodando). Nulo: a
  /// sincronização está desligada.
  Future<Situacao?> sincronizar() {
    _espera?.cancel();
    if (!_estado.conectado || _fechado) return Future.value();
    if (_emCurso != null) {
      _repetir = true;
      return (_proxima ??= Completer<Situacao?>()).future;
    }
    return _emCurso = _laco();
  }

  Future<Situacao?> _laco() async {
    Situacao? ultima;
    try {
      while (true) {
        // Quem pediu ANTES desta rodada começar recebe o resultado dela.
        final aguardando = _proxima;
        _proxima = null;
        _repetir = false;
        ultima = await _umaRodada();
        aguardando?.complete(ultima);
        if (!_repetir) break;
      }
    } finally {
      _emCurso = null;
    }
    return ultima;
  }

  Future<Situacao?> _umaRodada() async {
    final estado = _estado;
    final email = estado.email;
    if (email == null || _fechado) return null;
    _ultimaTentativa = DateTime.now();
    vista.value = VistaDoDrive(
      estado: estado,
      situacao: vista.value.situacao,
      sincronizando: true,
    );

    final provedor = _provedor ??= _fabrica(
      (velho) => _conta.token(email, velho: velho),
    );
    final r = await RodadaDoDrive(
      banco: banco,
      familiaId: familiaId,
      provedor: provedor,
      fundos: fundos,
      fotosNoDrive: _fotosNoDrive,
    ).rodar(estado);

    // Desconectou (ou trocou de conta) no meio: o resultado é de outra
    // vida e não pode ressuscitar o estado.
    if (_estado.email != email || _fechado) return r.situacao;

    if (r.situacao == Situacao.emDia) {
      _estado = r.estado;
      await _guarda.gravar(r.estado);
    } else if (r.situacao == Situacao.falha ||
        r.situacao == Situacao.reconectar) {
      // Lição do MiaLuceApp: depois de uma falha desconhecida, um cliente
      // novo, para não ficar preso no velho até reiniciar o app.
      _provedor = null;
    }
    vista.value = VistaDoDrive(
      estado: _estado,
      situacao: r.situacao,
      detalhe: r.detalhe,
    );
    if (r.enviou) aoEnviar?.call();
    return r.situacao;
  }

  void _agendar(Duration depois) {
    _espera?.cancel();
    _espera = Timer(depois, () => unawaited(sincronizar()));
  }

  // --- Gatilhos -----------------------------------------------------------

  void _ligarGatilhos() {
    _desligarGatilhos();
    // Só as tabelas que viajam. O estado da própria sincronização mora num
    // arquivo, fora do banco, para a rodada não disparar a seguinte.
    _mudancas = banco
        .tableUpdates(
          TableUpdateQuery.onAllTables([
            banco.videos,
            banco.videosDaFamilia,
            banco.fontes,
            banco.videosDaFonte,
            banco.perfisDeCrianca,
            banco.colecoes,
            banco.itensDaColecao,
            banco.acessosDoPerfil,
            banco.regrasDeTempo,
            banco.fundosDosPerfis,
          ]),
        )
        .listen((_) => _agendar(espera));
    _periodico = Timer.periodic(periodo, (_) => unawaited(sincronizar()));
    _ciclo = AppLifecycleListener(
      onResume: () {
        final ultima = _ultimaTentativa;
        if (ultima == null ||
            DateTime.now().difference(ultima) > const Duration(minutes: 1)) {
          unawaited(sincronizar());
        }
      },
    );
  }

  void _desligarGatilhos() {
    _espera?.cancel();
    _espera = null;
    _periodico?.cancel();
    _periodico = null;
    unawaited(_mudancas?.cancel());
    _mudancas = null;
    _ciclo?.dispose();
    _ciclo = null;
  }

  void _publicar() {
    vista.value = VistaDoDrive(
      estado: _estado,
      situacao: vista.value.situacao,
      sincronizando: vista.value.sincronizando,
      detalhe: vista.value.detalhe,
    );
  }

  void fechar() {
    _fechado = true;
    _desligarGatilhos();
  }

  // --- Onde o Drive existe ------------------------------------------------

  static const _canal = MethodChannel('safeyoutube/dispositivo');

  /// Se este aparelho consegue conectar ao Google: Android com os serviços
  /// do Google. A Fire TV não tem, e lá a troca de catálogo continua sendo
  /// pelo QR. Nunca lança; sem resposta do lado nativo, é "não".
  static Future<bool> disponivelNoAparelho() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return false;
    }
    try {
      return await _canal.invokeMethod<bool>('temServicosDoGoogle') ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}

/// A pasta dos fundos ([FotosDaGaleria]) vista pela rodada.
class _FotosDoAparelho implements ArquivosDeFundo {
  const _FotosDoAparelho(this.fotos);

  final FotosDaGaleria fotos;

  @override
  Future<Uint8List?> ler(String nome) async =>
      (await fotos.arquivo(nome))?.readAsBytes();

  @override
  Future<void> gravar(String nome, Uint8List dados) =>
      fotos.gravar(nome, dados);
}
