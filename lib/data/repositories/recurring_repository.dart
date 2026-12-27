import '../database/database_helper.dart';
import '../models/recurring.dart';

class RecurringRepository {
  Future<List<Recurring>> all() async {
    final db = await DatabaseHelper.instance.db;
    final rows = await db.rawQuery('''
      SELECT r.*, c.name AS category_name, w.name AS wallet_name
      FROM recurring_transactions r
      JOIN categories c ON c.id = r.category_id
      JOIN wallets w ON w.id = r.wallet_id
      ORDER BY r.day_of_month, r.id''');
    return rows.map(Recurring.fromMap).toList();
  }

  Future<void> save(Recurring r) async {
    final db = await DatabaseHelper.instance.db;
    final map = r.toMap();
    if (r.id == null) {
      map.remove('id');
      await db.insert('recurring_transactions', map);
    } else {
      await db.update('recurring_transactions', map, where: 'id = ?', whereArgs: [r.id]);
    }
  }

  Future<void> setLastGenerated(int id, String ym) async {
    final db = await DatabaseHelper.instance.db;
    await db.update('recurring_transactions', {'last_generated': ym}, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> setActive(int id, bool active) async {
    final db = await DatabaseHelper.instance.db;
    await db.update('recurring_transactions', {'active': active ? 1 : 0}, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> delete(int id) async {
    final db = await DatabaseHelper.instance.db;
    await db.delete('recurring_transactions', where: 'id = ?', whereArgs: [id]);
  }
}
