import '../database/database_helper.dart';
import '../models/category.dart';

class CategoryRepository {
  Future<List<TxCategory>> all() async {
    final db = await DatabaseHelper.instance.db;
    final rows = await db.query('categories', orderBy: 'id');
    return rows.map(TxCategory.fromMap).toList();
  }
}
