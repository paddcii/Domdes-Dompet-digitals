import '../../data/models/transaction.dart';
import '../../data/models/tx_type.dart';

class CategoryTotal {
  final String name;
  final int color;
  final int total;
  const CategoryTotal(this.name, this.color, this.total);
}

class MerchantStat {
  final String name;
  final int visits;
  final int total;
  const MerchantStat(this.name, this.visits, this.total);
}

/// Perhitungan statistik murni (tanpa akses database) agar mudah diuji.
class AnalyticsCalculator {
  static Iterable<FinanceTransaction> _expenses(List<FinanceTransaction> l) => l.where((t) => t.type == TxType.expense);

  static int totalExpense(List<FinanceTransaction> l) => _expenses(l).fold(0, (s, t) => s + t.amount);

  static List<CategoryTotal> byCategory(List<FinanceTransaction> l) {
    final map = <String, CategoryTotal>{};
    for (final t in _expenses(l)) {
      final name = t.categoryName ?? '-';
      final prev = map[name];
      map[name] = CategoryTotal(name, t.categoryColor ?? 0xFF757575, (prev?.total ?? 0) + t.amount);
    }
    final out = map.values.toList()..sort((a, b) => b.total.compareTo(a.total));
    return out;
  }

  /// Pengeluaran per hari (indeks 0 = tanggal 1).
  static List<double> dailyExpense(List<FinanceTransaction> l, int daysInMonth) {
    final out = List<double>.filled(daysInMonth, 0);
    for (final t in _expenses(l)) {
      final i = t.date.day - 1;
      if (i >= 0 && i < daysInMonth) out[i] += t.amount;
    }
    return out;
  }

  static List<MerchantStat> topMerchants(List<FinanceTransaction> l, {int n = 5}) {
    final visits = <String, int>{};
    final totals = <String, int>{};
    final display = <String, String>{};
    for (final t in _expenses(l)) {
      final name = t.merchant.trim();
      if (name.isEmpty) continue;
      final key = name.toLowerCase();
      display.putIfAbsent(key, () => name);
      visits[key] = (visits[key] ?? 0) + 1;
      totals[key] = (totals[key] ?? 0) + t.amount;
    }
    final out = [for (final k in visits.keys) MerchantStat(display[k]!, visits[k]!, totals[k]!)]
      ..sort((a, b) => b.visits != a.visits ? b.visits.compareTo(a.visits) : b.total.compareTo(a.total));
    return out.take(n).toList();
  }
}
