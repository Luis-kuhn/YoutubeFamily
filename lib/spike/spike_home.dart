import 'package:flutter/material.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../dados/enums.dart';
import '../player/end_guard.dart';
import '../player/player_config.dart';
import '../player/preflight.dart';
import '../player/safe_player.dart';

/// Spike do item 0 da §15.
///
/// Existe para provar três coisas antes de qualquer outra linha de código:
///   * `controls=0` de fato remove a interface do YouTube;
///   * o corte antes da tela final impede a grade de sugestões;
///   * 101/150 disparam já no cue, então o pré-voo pega o vídeo no adulto.
class SpikeHome extends StatelessWidget {
  const SpikeHome({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFFFF7EC),
        appBar: AppBar(
          backgroundColor: const Color(0xFF9FE0E8),
          foregroundColor: const Color(0xFF4A4458),
          title: const Text('SafeYoutube · spike do player'),
          bottom: const TabBar(
            labelColor: Color(0xFF4A4458),
            indicatorColor: Color(0xFFFF8FAE),
            tabs: [
              Tab(text: 'Pré-voo'),
              Tab(text: 'Player travado'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [_AbaPreVoo(), _AbaPlayer()],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- pré-voo

class _AbaPreVoo extends StatefulWidget {
  const _AbaPreVoo();

  @override
  State<_AbaPreVoo> createState() => _AbaPreVooState();
}

class _AbaPreVooState extends State<_AbaPreVoo> {
  late final YoutubePlayerController _controller;
  final _entrada = TextEditingController();

  /// Casos levantados por sonda de oEmbed antes do spike. Todos devolveram
  /// 200, inclusive os clipes musicais — o que o pré-voo faz é justamente
  /// descobrir quais deles o player recusa mesmo assim.
  final _ids = <String>[
    'fFScGqpkth8',
    'dQw4w9WgXcQ',
    'jNQXAC9IVRw',
    'fJ9rUzIMcZQ',
    'hTWKbfoikeg',
    'YQHsXMglC9A',
    'kJQP7kiw5Fk',
    'AAAAAAAAAAA',
  ];

  final _resultados = <String, ResultadoPreVoo>{};
  String? _emAndamento;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController(params: kParametrosPreVoo);
    // No spike o pré-voo começa sozinho, para que a verificação não dependa
    // de interação com a página.
    WidgetsBinding.instance.addPostFrameCallback((_) => _rodarTodos());
  }

  @override
  void dispose() {
    _entrada.dispose();
    _controller.close();
    super.dispose();
  }

  Future<void> _rodarTodos() async {
    final preVoo = PreVoo();
    for (final id in _ids) {
      if (!mounted) return;
      setState(() => _emAndamento = id);
      final r = await preVoo.verificar(_controller, id);
      debugPrint(
        'PREVOO $id -> ${r.aptidao.rotulo} | ${r.duracao ?? "sem duracao"} '
        '| ${r.decorrido?.inMilliseconds}ms | ${r.motivo}',
      );
      if (!mounted) return;
      setState(() => _resultados[id] = r);
    }
    if (mounted) setState(() => _emAndamento = null);
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Em produção este player fica oculto. No spike ele aparece pequeno
        // justamente para dar de ver o cue acontecendo.
        SizedBox(
          width: 180,
          height: 102,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: YoutubePlayer(
              controller: _controller,
              enableFullScreenOnVerticalDrag: false,
              autoFullScreen: false,
              gestureRecognizers: const {},
            ),
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'player de pré-voo (oculto em produção)',
          style: TextStyle(fontSize: 11, color: Color(0xFF7A7288)),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _entrada,
                decoration: const InputDecoration(
                  isDense: true,
                  border: OutlineInputBorder(),
                  labelText: 'adicionar videoId',
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              onPressed: () {
                final id = _entrada.text.trim();
                if (id.isEmpty) return;
                setState(() {
                  _ids.add(id);
                  _entrada.clear();
                });
              },
              icon: const Icon(Icons.add),
            ),
          ],
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _emAndamento == null ? _rodarTodos : null,
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFFFF8FAE),
          ),
          icon: const Icon(Icons.flight_takeoff),
          label: Text(
            _emAndamento == null
                ? 'Rodar pré-voo em ${_ids.length} vídeos'
                : 'verificando $_emAndamento…',
          ),
        ),
        const SizedBox(height: 16),
        for (final id in _ids)
          _LinhaResultado(
            id: id,
            resultado: _resultados[id],
            rodando: _emAndamento == id,
          ),
      ],
    );
  }
}

class _LinhaResultado extends StatelessWidget {
  const _LinhaResultado({
    required this.id,
    required this.resultado,
    required this.rodando,
  });

  final String id;
  final ResultadoPreVoo? resultado;
  final bool rodando;

  static const _cores = {
    Aptidao.ok: Color(0xFF8EDD9E),
    Aptidao.semEmbed: Color(0xFFFFC233),
    Aptidao.indisponivel: Color(0xFFFF8FAE),
    Aptidao.naoVerificado: Color(0xFFD9BCEF),
  };

  @override
  Widget build(BuildContext context) {
    final r = resultado;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x22A08CB4),
            offset: Offset(0, 4),
            blurRadius: 0,
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  id,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF4A4458),
                  ),
                ),
                if (r != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    r.motivo,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF7A7288),
                    ),
                  ),
                  Text(
                    'duração: ${r.duracao ?? "—"} · '
                    '${r.decorrido?.inMilliseconds ?? "—"} ms',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF7A7288),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (rodando)
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else if (r != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: _cores[r.aptidao],
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                r.aptidao.rotulo,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF4A4458),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- player

class _AbaPlayer extends StatefulWidget {
  const _AbaPlayer();

  @override
  State<_AbaPlayer> createState() => _AbaPlayerState();
}

class _AbaPlayerState extends State<_AbaPlayer> {
  late final YoutubePlayerController _controller;
  final _entrada = TextEditingController(text: 'jNQXAC9IVRw');
  String _videoId = 'jNQXAC9IVRw';
  bool _corteAtivo = true;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController(params: kParametrosSeguros);
  }

  @override
  void dispose() {
    _entrada.dispose();
    _controller.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SafePlayer(
          controller: _controller,
          videoId: _videoId,
          corteAtivo: _corteAtivo,
        ),
        const SizedBox(height: 16),
        SwitchListTile(
          value: _corteAtivo,
          onChanged: (v) => setState(() => _corteAtivo = v),
          activeThumbColor: const Color(0xFFFF8FAE),
          title: const Text('Corte antes da tela final'),
          subtitle: Text(
            _corteAtivo
                ? 'ligado — o vídeo pausa e aparece o nosso card de fim'
                : 'desligado — o vídeo termina e o YouTube desenha a grade dele',
            style: const TextStyle(fontSize: 12),
          ),
        ),
        const Divider(),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _entrada,
                decoration: const InputDecoration(
                  isDense: true,
                  border: OutlineInputBorder(),
                  labelText: 'videoId',
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              onPressed: () =>
                  setState(() => _videoId = _entrada.text.trim()),
              icon: const Icon(Icons.play_arrow),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const _TabelaDeCortes(),
      ],
    );
  }
}

/// Mostra onde o corte cairia para durações típicas — inclusive as que a
/// regra literal da especificação quebraria.
class _TabelaDeCortes extends StatelessWidget {
  const _TabelaDeCortes();

  static const _casos = <String, Duration>{
    'metadata ainda não carregou': Duration.zero,
    'Short de 2s': Duration(seconds: 2),
    'Short de 3s': Duration(seconds: 3),
    'clipe de 20s': Duration(seconds: 20),
    'episódio de 10min': Duration(minutes: 10),
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Ponto de corte por duração',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: Color(0xFF4A4458),
          ),
        ),
        const SizedBox(height: 6),
        for (final caso in _casos.entries)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Text(
              '${caso.key}: '
              '${EndGuard.pontoDeCorte(caso.value)?.toString() ?? "não corta"}',
              style: const TextStyle(fontSize: 12, color: Color(0xFF7A7288)),
            ),
          ),
      ],
    );
  }
}
