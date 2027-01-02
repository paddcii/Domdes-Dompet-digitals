import 'dart:math';

import 'package:flutter/material.dart' show DateUtils;

import '../models/recurring.dart';
import '../models/transaction.dart';
import '../repositories/recurring_repository.dart';
import '../repositories/transaction_repository.dart';
import '../../l10n/app_l10n.dart';

/// Membuat transaksi otomatis dari transaksi berulang yang sudah jatuh tempo.
class RecurringService {
  RecurringService(this._recurringRepo, this._txRepo);

  final RecurringRepository _recurringRepo;
  final TransactionRepository _txRepo;

  static String ymOf(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}';

  static DateTime _parse(String ym) {
    final parts = ym.split('-');
    return DateTime(int.parse(parts[0]), int.parse(parts[1]));
  }

  Future<int> generateDue([DateTime? now]) async {
    now ??= DateTime.now();
    var created = 0;
    for (final r in await _recurringRepo.all()) {
      if (!r.active) continue;
      var ym = r.lastGenerated == null
          ? _parse(r.startYm)
          : DateTime(_parse(r.lastGenerated!).year, _parse(r.lastGenerated!).month + 1);

      while (ym.year < now.year || (ym.year == now.year && ym.month <= now.month)) {
        final dim = DateUtils.getDaysInMonth(ym.year, ym.month);
        final due = DateTime(ym.year, ym.month, min(r.dayOfMonth, dim), 8);
        if (due.isAfter(now)) break;
        await _create(r, due);
        await _recurringRepo.setLastGenerated(r.id!, ymOf(ym));
        created++;
        ym = DateTime(ym.year, ym.month + 1);
      }
    }
    return created;
  }

  Future<void> _create(Recurring r, DateTime date) => _txRepo.insert(
        FinanceTransaction(
          type: r.type,
          amount: r.amount,
          categoryId: r.categoryId,
          walletId: r.walletId,
          merchant: r.title,
          note: AppL10n.current.t('Transaksi berulang'),
          date: date,
          recurringId: r.id,
        ),
      );
}
