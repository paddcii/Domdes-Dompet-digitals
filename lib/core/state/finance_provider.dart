import 'package:flutter/foundation.dart';

import '../../data/models/budget.dart';
import '../../data/models/category.dart';
import '../../data/models/recurring.dart';
import '../../data/models/transaction.dart';
import '../../data/models/tx_filter.dart';
import '../../data/models/tx_type.dart';
import '../../data/models/wallet.dart';
import '../../data/repositories/budget_repository.dart';
import '../../data/repositories/category_repository.dart';
import '../../data/repositories/recurring_repository.dart';
import '../../data/repositories/transaction_repository.dart';
import '../../data/repositories/wallet_repository.dart';
import '../../data/services/recurring_service.dart';
import '../utils/date_range.dart';
import '../../l10n/app_l10n.dart';

/// Pusat state keuangan. Setiap perubahan data menaikkan [version] sehingga
/// layar yang memakai AsyncData otomatis memuat ulang datanya.
class FinanceProvider extends ChangeNotifier {
  final _walletRepo = WalletRepository();
  final _categoryRepo = CategoryRepository();
  final _txRepo = TransactionRepository();
  final _budgetRepo = BudgetRepository();
  final _recurringRepo = RecurringRepository();
  late final _recurringService = RecurringService(_recurringRepo, _txRepo);

  List<Wallet> wallets = [];
  List<TxCategory> categories = [];
  List<Recurring> recurring = [];
  int version = 0;
  bool ready = false;

  int get totalBalance => wallets.fold(0, (s, w) => s + w.balance);

  List<TxCategory> categoriesOf(TxType t) => categories.where((c) => c.type == t).toList();

  TxCategory? category(int? id) {
    for (final c in categories) {
      if (c.id == id) return c;
    }
    return null;
  }

  Future<void> init() async {
    await _recurringService.generateDue();
    await refresh();
    ready = true;
    notifyListeners();
  }

  Future<void> refresh() async {
    wallets = await _walletRepo.all();
    categories = await _categoryRepo.all();
    recurring = await _recurringRepo.all();
    version++;
    notifyListeners();
  }

  // ---- Transaksi ----
  Future<List<FinanceTransaction>> fetch(TxFilter f, {int? limit}) => _txRepo.query(f, limit: limit);
  Future<List<TransactionItem>> itemsOf(int txId) => _txRepo.items(txId);

  /// Mengembalikan pesan peringatan budget (jika ada).
  Future<String?> addTransaction(
    FinanceTransaction tx, {
    List<TransactionItem> items = const [],
    String? receiptPath,
    String? rawText,
  }) async {
    await _txRepo.insert(tx, items: items, receiptPath: receiptPath, rawText: rawText);
    await refresh();
    return _budgetAlert(tx);
  }

  Future<void> updateTransaction(FinanceTransaction tx) async {
    await _txRepo.update(tx);
    await refresh();
  }

  Future<void> deleteTransaction(int id) async {
    await _txRepo.delete(id);
    await refresh();
  }

  // ---- Dompet ----
  Future<void> saveWallet(Wallet w) async {
    await _walletRepo.save(w);
    await refresh();
  }

  /// false jika dompet masih punya transaksi.
  Future<bool> deleteWallet(int id) async {
    if (await _walletRepo.transactionCount(id) > 0) return false;
    await _walletRepo.delete(id);
    await refresh();
    return true;
  }

  // ---- Budget ----
  Future<List<BudgetInfo>> budgetInfos() async {
    final range = DateRange.month(DateTime.now());
    final budgets = await _budgetRepo.all();
    final spent = await _budgetRepo.spentByCategory(range.start, range.end);
    return [
      for (final b in budgets) BudgetInfo(budget: b, category: category(b.categoryId), spent: spent[b.categoryId] ?? 0),
    ];
  }

  Future<void> setBudget(int categoryId, int limit) async {
    await _budgetRepo.upsert(categoryId, limit);
    version++;
    notifyListeners();
  }

  Future<void> deleteBudget(int id) async {
    await _budgetRepo.delete(id);
    version++;
    notifyListeners();
  }

  Future<String?> _budgetAlert(FinanceTransaction tx) async {
    if (tx.type != TxType.expense) return null;
    final now = DateTime.now();
    if (tx.date.year != now.year || tx.date.month != now.month) return null;
    for (final info in await budgetInfos()) {
      if (info.budget.categoryId != tx.categoryId) continue;
      final pct = (info.ratio * 100).round();
      if (info.exceeded) return AppL10n.current.t('Budget {name} has been exceeded ({pct}%).', {'name': AppL10n.current.t(info.name), 'pct': pct});
      if (info.warning) return AppL10n.current.t('Budget {name} is almost used up ({pct}%).', {'name': AppL10n.current.t(info.name), 'pct': pct});
    }
    return null;
  }

  // ---- Transaksi berulang ----
  Future<void> saveRecurring(Recurring r) async {
    await _recurringRepo.save(r);
    await _recurringService.generateDue();
    await refresh();
  }

  Future<void> setRecurringActive(int id, bool active) async {
    await _recurringRepo.setActive(id, active);
    await _recurringService.generateDue();
    await refresh();
  }

  Future<void> deleteRecurring(int id) async {
    await _recurringRepo.delete(id);
    await refresh();
  }
}
