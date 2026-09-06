import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../dados/banco.dart';

/// Perfis de criança — §13.6.
///
/// Versão mínima: criar com nome e cor. Minutos por dia, faixa de horário e
/// coleções liberadas ficam para quando `TimeRule` e `Collection` tiverem
/// telas próprias — por ora todo perfil vê tudo que estiver aprovado
/// (ausência de `AcessoDoPerfil` = sem restrição, por design da §4).
class TelaPerfis extends StatefulWidget {
  const TelaPerfis({super.key, required this.banco, required this.familiaId});

  final Banco banco;
  final String familiaId;

  @override
  State<TelaPerfis> createState() => _TelaPerfisState();
}

class _TelaPerfisState extends State<TelaPerfis> {
  static const _tinta = Color(0xFF4A4458);
  static const _rosaForte = Color(0xFFFF8FAE);

  static const _cores = [
    Color(0xFFFF8FAE),
    Color(0xFF6FCBD8),
    Color(0xFFFFC233),
    Color(0xFF8EDD9E),
    Color(0xFFC79BE6),
  ];

  final _uuid = const Uuid();
  final _entradaNome = TextEditingController();
  Color _corEscolhida = _cores.first;
  List<PerfilDeCrianca> _perfis = [];

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  @override
  void dispose() {
    _entradaNome.dispose();
    super.dispose();
  }

  Future<void> _carregar() async {
    final perfis = await (widget.banco.select(widget.banco.perfisDeCrianca)
          ..where(
            (p) => (p.familiaId.equals(widget.familiaId)) & (p.deletadoEm.isNull()),
          ))
        .get();
    if (!mounted) return;
    setState(() => _perfis = perfis);
  }

  Future<void> _criar() async {
    final nome = _entradaNome.text.trim();
    if (nome.isEmpty) return;

    final hex =
        '#${_corEscolhida.toARGB32().toRadixString(16).substring(2).toUpperCase()}';
    await widget.banco.into(widget.banco.perfisDeCrianca).insert(
      PerfisDeCriancaCompanion.insert(
        id: _uuid.v4(),
        familiaId: widget.familiaId,
        nome: nome,
        corTema: Value(hex),
      ),
    );
    _entradaNome.clear();
    await _carregar();
  }

  Future<void> _desativar(PerfilDeCrianca perfil) async {
    await (widget.banco.update(widget.banco.perfisDeCrianca)
          ..where((p) => p.id.equals(perfil.id)))
        .write(const PerfisDeCriancaCompanion(ativo: Value(false)));
    await _carregar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF7EC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF9FE0E8),
        foregroundColor: _tinta,
        title: const Text('Perfis'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x22A08CB4),
                  offset: Offset(0, 6),
                  blurRadius: 0,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Criar perfil',
                  style: TextStyle(fontWeight: FontWeight.w800, color: _tinta),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _entradaNome,
                  decoration: const InputDecoration(
                    isDense: true,
                    border: OutlineInputBorder(),
                    hintText: 'Nome da criança',
                  ),
                  onSubmitted: (_) => _criar(),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    for (final cor in _cores)
                      GestureDetector(
                        onTap: () => setState(() => _corEscolhida = cor),
                        child: Container(
                          margin: const EdgeInsets.only(right: 8),
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: cor,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: cor == _corEscolhida
                                  ? _tinta
                                  : Colors.transparent,
                              width: 3,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton(
                    onPressed: _criar,
                    style: FilledButton.styleFrom(backgroundColor: _rosaForte),
                    child: const Text('Criar'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Perfis (${_perfis.length})',
            style: const TextStyle(fontWeight: FontWeight.w800, color: _tinta),
          ),
          const SizedBox(height: 8),
          for (final perfil in _perfis) _linha(perfil),
        ],
      ),
    );
  }

  Widget _linha(PerfilDeCrianca perfil) {
    final cor = _corDoHex(perfil.corTema);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(backgroundColor: cor, child: Text(perfil.nome[0].toUpperCase())),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              perfil.nome,
              style: const TextStyle(fontWeight: FontWeight.w700, color: _tinta),
            ),
          ),
          TextButton(
            onPressed: () => _desativar(perfil),
            child: const Text('Remover'),
          ),
        ],
      ),
    );
  }

  Color _corDoHex(String? hex) {
    if (hex == null) return _cores.first;
    final limpo = hex.replaceFirst('#', '');
    final valor = int.tryParse(limpo, radix: 16);
    if (valor == null) return _cores.first;
    return Color(0xFF000000 | valor);
  }
}
