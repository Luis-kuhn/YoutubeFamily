import 'banco.dart';

/// Bootstrap de uma família local, sem conta — §5 fica para depois.
///
/// A especificação inteira gira em torno de `Family`/`ParentUser`. Sem tela
/// de login ainda, o app precisa de UM `familiaId` estável para gravar
/// catálogo, ou nada tem onde pendurar. Isto cria a família na primeira
/// execução e reaproveita nas seguintes — id fixo e conhecido, não um usuário
/// de verdade.
class FamiliaLocal {
  const FamiliaLocal._();

  static const id = 'familia-local';

  static Future<void> garantir(Banco banco) async {
    final existente = await (banco.select(
      banco.familias,
    )..where((f) => f.id.equals(id))).getSingleOrNull();
    if (existente != null) return;

    await banco
        .into(banco.familias)
        .insert(
          FamiliasCompanion.insert(
            id: id,
            nome: 'Minha família',
            criadaEm: DateTime.now(),
          ),
        );
  }
}
