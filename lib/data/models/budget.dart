import '../../core/constants/app_constants.dart';
import 'category.dart';

class Budget {
  final int? id;
  final int categoryId;
  final int limit;

  const Budget({this.id, required this.categoryId, required this.limit});

  factory Budget.fromMap(Map<String, Object?> m) => Budget(
        id: m['id'] as int,
        categoryId: m['category_id'] as int,
        limit: (m['limit_amount'] as num).toInt(),
      );
}

class BudgetInfo {
  final Budget budget;
  final TxCategory? category;
  final int spent;

  const BudgetInfo({required this.budget, required this.category, required this.spent});

  String get name => category?.name ?? 'Kategori';
  double get ratio => budget.limit == 0 ? 0 : spent / budget.limit;
  bool get exceeded => ratio >= 1;
  bool get warning => ratio >= AppConstants.budgetWarningRatio && ratio < 1;
  int get remaining => budget.limit - spent;
}
