import 'package:sqflite/sqflite.dart';

import '../database/database_helper.dart';
import '../models/budget.dart';

class BudgetRepository {
  Future<List<Budget>> all() async {
    final db = await DatabaseHelper.instance.db;
    final rows = await db.query('budgets', orderBy: 'id');
    return rows.map(Budget.fromMap).toList();
  }

  Future<void> upsert(int categoryId, int limit) async {
    final db = await DatabaseHelper.instance.db;
    await db.insert(
      'budgets',
      {'category_id': categoryId, 'limit_amount': limit},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> delete(int id) async {
    final db = await DatabaseHelper.instance.db;
    await db.delete('budgets', where: 'id = ?', whereArgs: [id]);
  }

  /// Total pengeluaran per kategori pada rentang [from, to).
  Future<Map<int, int>> spentByCategory(DateTime from, DateTime to) async {
    final db = await DatabaseHelper.instance.db;
    final rows = await db.rawQuery(
      '''SELECT category_id, SUM(amount) AS total FROM transactions
         WHERE type = 'expense' AND date >= ? AND date < ? GROUP BY category_id''',
      [from.millisecondsSinceEpoch, to.millisecondsSinceEpoch],
    );
    return {for (final r in rows) r['category_id'] as int: (r['total'] as num).toInt()};
  }
}
