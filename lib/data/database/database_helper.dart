import 'dart:io';

import 'package:intl/intl.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../../core/constants/app_constants.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final instance = DatabaseHelper._();

  static const _fileName = 'dompetku.db';
  Database? _db;

  Future<Database> get db async => _db ??= await _open();

  Future<String> get path async => join(await getDatabasesPath(), _fileName);

  Future<Database> _open() async {
    return openDatabase(
      await path,
      version: 1,
      onConfigure: (d) async => d.execute('PRAGMA foreign_keys = ON'),
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database d, int version) async {
    final batch = d.batch();
    batch.execute('''CREATE TABLE users(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      created_at INTEGER NOT NULL)''');
    batch.execute('''CREATE TABLE wallets(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      type TEXT NOT NULL,
      initial_balance INTEGER NOT NULL DEFAULT 0,
      color INTEGER NOT NULL)''');
    batch.execute('''CREATE TABLE categories(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      type TEXT NOT NULL,
      icon TEXT NOT NULL,
      color INTEGER NOT NULL)''');
    batch.execute('''CREATE TABLE receipts(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      image_path TEXT NOT NULL,
      raw_text TEXT,
      created_at INTEGER NOT NULL)''');
    batch.execute('''CREATE TABLE recurring_transactions(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      title TEXT NOT NULL,
      type TEXT NOT NULL,
      amount INTEGER NOT NULL,
      category_id INTEGER NOT NULL REFERENCES categories(id),
      wallet_id INTEGER NOT NULL REFERENCES wallets(id),
      day_of_month INTEGER NOT NULL,
      start_ym TEXT NOT NULL,
      last_generated TEXT,
      active INTEGER NOT NULL DEFAULT 1)''');
    batch.execute('''CREATE TABLE transactions(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      type TEXT NOT NULL,
      amount INTEGER NOT NULL,
      category_id INTEGER NOT NULL REFERENCES categories(id),
      wallet_id INTEGER NOT NULL REFERENCES wallets(id),
      merchant TEXT NOT NULL DEFAULT '',
      note TEXT NOT NULL DEFAULT '',
      date INTEGER NOT NULL,
      receipt_id INTEGER REFERENCES receipts(id) ON DELETE SET NULL,
      recurring_id INTEGER REFERENCES recurring_transactions(id) ON DELETE SET NULL)''');
    batch.execute('''CREATE TABLE transaction_items(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      transaction_id INTEGER NOT NULL REFERENCES transactions(id) ON DELETE CASCADE,
      name TEXT NOT NULL,
      qty INTEGER NOT NULL DEFAULT 1,
      price INTEGER NOT NULL)''');
    batch.execute('''CREATE TABLE budgets(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      category_id INTEGER NOT NULL UNIQUE REFERENCES categories(id),
      limit_amount INTEGER NOT NULL)''');
    batch.execute('CREATE TABLE settings(key TEXT PRIMARY KEY, value TEXT)');
    batch.execute('CREATE INDEX idx_tx_date ON transactions(date)');
    batch.execute('CREATE INDEX idx_items_tx ON transaction_items(transaction_id)');

    batch.insert('users', {'name': 'Pengguna', 'created_at': DateTime.now().millisecondsSinceEpoch});
    for (final (name, type, color) in const [
      ('Cash', 'Cash', 0xFF2E7D32),
      ('Bank', 'Bank', 0xFF1565C0),
      ('E-Wallet', 'E-Wallet', 0xFF6A1B9A),
    ]) {
      batch.insert('wallets', {'name': name, 'type': type, 'initial_balance': 0, 'color': color});
    }
    for (final (name, icon, color) in AppConstants.expenseSeeds) {
      batch.insert('categories', {'name': name, 'type': 'expense', 'icon': icon, 'color': color});
    }
    for (final (name, icon, color) in AppConstants.incomeSeeds) {
      batch.insert('categories', {'name': name, 'type': 'income', 'icon': icon, 'color': color});
    }
    await batch.commit(noResult: true);
  }

  /// Salin file database ke folder backups (di penyimpanan privat aplikasi).
  Future<String> backup() async {
    final d = await db;
    try {
      await d.rawQuery('PRAGMA wal_checkpoint(TRUNCATE)');
    } catch (_) {
      // tidak fatal: lanjutkan menyalin file
    }
    final dir = Directory(join((await getApplicationDocumentsDirectory()).path, 'backups'));
    await dir.create(recursive: true);
    final name = 'dompetku_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.db';
    final target = join(dir.path, name);
    await File(await path).copy(target);
    return target;
  }
}
