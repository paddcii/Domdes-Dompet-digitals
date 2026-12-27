import 'package:sqflite/sqflite.dart';

import '../database/database_helper.dart';
import '../models/wallet.dart';

class WalletRepository {
  Future<List<Wallet>> all() async {
    final db = await DatabaseHelper.instance.db;
    final rows = await db.rawQuery('''
      SELECT w.*,
        w.initial_balance + COALESCE((
          SELECT SUM(CASE WHEN t.type = 'income' THEN t.amount ELSE -t.amount END)
          FROM transactions t WHERE t.wallet_id = w.id), 0) AS balance
      FROM wallets w ORDER BY w.id''');
    return rows.map(Wallet.fromMap).toList();
  }

  Future<void> save(Wallet w) async {
    final db = await DatabaseHelper.instance.db;
    if (w.id == null) {
      final map = w.toMap()..remove('id');
      await db.insert('wallets', map);
    } else {
      await db.update('wallets', w.toMap(), where: 'id = ?', whereArgs: [w.id]);
    }
  }

  Future<int> transactionCount(int id) async {
    final db = await DatabaseHelper.instance.db;
    return Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM transactions WHERE wallet_id = ?', [id])) ?? 0;
  }

  Future<void> delete(int id) async {
    final db = await DatabaseHelper.instance.db;
    await db.delete('wallets', where: 'id = ?', whereArgs: [id]);
  }
}
