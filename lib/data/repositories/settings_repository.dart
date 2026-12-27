import 'package:sqflite/sqflite.dart';

import '../database/database_helper.dart';

class SettingsRepository {
  Future<String?> get(String key) async {
    final db = await DatabaseHelper.instance.db;
    final rows = await db.query('settings', where: 'key = ?', whereArgs: [key]);
    return rows.isEmpty ? null : rows.first['value'] as String?;
  }

  Future<void> set(String key, String value) async {
    final db = await DatabaseHelper.instance.db;
    await db.insert('settings', {'key': key, 'value': value}, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}
