import 'dart:io';

import '../database/database_helper.dart';
import '../models/transaction.dart';
import '../models/tx_filter.dart';

class TransactionRepository {
  static const _select = '''
    SELECT t.*, c.name AS category_name, c.icon AS category_icon, c.color AS category_color,
           w.name AS wallet_name, r.image_path AS receipt_path
    FROM transactions t
    JOIN categories c ON c.id = t.category_id
    JOIN wallets w ON w.id = t.wallet_id
    LEFT JOIN receipts r ON r.id = t.receipt_id''';

  Future<List<FinanceTransaction>> query(TxFilter f, {int? limit}) async {
    final db = await DatabaseHelper.instance.db;
    final where = <String>[];
    final args = <Object?>[];

    if (f.type != null) {
      where.add('t.type = ?');
      args.add(f.type!.name);
    }
    if (f.categoryId != null) {
      where.add('t.category_id = ?');
      args.add(f.categoryId);
    }
    if (f.walletId != null) {
      where.add('t.wallet_id = ?');
      args.add(f.walletId);
    }
    if (f.from != null) {
      where.add('t.date >= ?');
      args.add(f.from!.millisecondsSinceEpoch);
    }
    if (f.to != null) {
      where.add('t.date < ?');
      args.add(f.to!.millisecondsSinceEpoch);
    }
    if (f.minAmount != null) {
      where.add('t.amount >= ?');
      args.add(f.minAmount);
    }
    if (f.maxAmount != null) {
      where.add('t.amount <= ?');
      args.add(f.maxAmount);
    }
    final q = f.search.trim();
    if (q.isNotEmpty) {
      where.add('''(t.merchant LIKE ? OR t.note LIKE ? OR c.name LIKE ?
        OR EXISTS (SELECT 1 FROM transaction_items i WHERE i.transaction_id = t.id AND i.name LIKE ?))''');
      args.addAll(['%$q%', '%$q%', '%$q%', '%$q%']);
    }

    final sql = '$_select'
        '${where.isEmpty ? '' : ' WHERE ${where.join(' AND ')}'}'
        ' ORDER BY t.date DESC, t.id DESC'
        '${limit != null ? ' LIMIT $limit' : ''}';
    final rows = await db.rawQuery(sql, args);
    return rows.map(FinanceTransaction.fromMap).toList();
  }

  Future<List<TransactionItem>> items(int transactionId) async {
    final db = await DatabaseHelper.instance.db;
    final rows = await db.query('transaction_items', where: 'transaction_id = ?', whereArgs: [transactionId], orderBy: 'id');
    return rows.map(TransactionItem.fromMap).toList();
  }

  Future<int> insert(
    FinanceTransaction tx, {
    List<TransactionItem> items = const [],
    String? receiptPath,
    String? rawText,
  }) async {
    final db = await DatabaseHelper.instance.db;
    return db.transaction((txn) async {
      int? receiptId = tx.receiptId;
      if (receiptPath != null) {
        receiptId = await txn.insert('receipts', {
          'image_path': receiptPath,
          'raw_text': rawText,
          'created_at': DateTime.now().millisecondsSinceEpoch,
        });
      }
      final map = tx.toMap();
      map.remove('id');
      map['receipt_id'] = receiptId;
      final id = await txn.insert('transactions', map);
      for (final it in items) {
        await txn.insert('transaction_items', {
          'transaction_id': id,
          'name': it.name,
          'qty': it.qty,
          'price': it.price,
        });
      }
      return id;
    });
  }

  Future<void> update(FinanceTransaction tx) async {
    final db = await DatabaseHelper.instance.db;
    final map = tx.toMap();
    map.remove('id');
    await db.update('transactions', map, where: 'id = ?', whereArgs: [tx.id]);
  }

  Future<void> delete(int id) async {
    final db = await DatabaseHelper.instance.db;
    final rows = await db.rawQuery(
      'SELECT r.id AS rid, r.image_path AS path FROM transactions t JOIN receipts r ON r.id = t.receipt_id WHERE t.id = ?',
      [id],
    );
    await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
    if (rows.isNotEmpty) {
      await db.delete('receipts', where: 'id = ?', whereArgs: [rows.first['rid']]);
      final file = File(rows.first['path'] as String);
      if (await file.exists()) await file.delete();
    }
  }
}
