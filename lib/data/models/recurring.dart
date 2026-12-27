import 'tx_type.dart';

class Recurring {
  final int? id;
  final String title;
  final TxType type;
  final int amount;
  final int categoryId;
  final int walletId;
  final int dayOfMonth;

  /// Bulan mulai ("yyyy-MM") dan bulan terakhir yang sudah dibuatkan transaksi.
  final String startYm;
  final String? lastGenerated;
  final bool active;

  final String? categoryName;
  final String? walletName;

  const Recurring({
    this.id,
    required this.title,
    required this.type,
    required this.amount,
    required this.categoryId,
    required this.walletId,
    required this.dayOfMonth,
    required this.startYm,
    this.lastGenerated,
    this.active = true,
    this.categoryName,
    this.walletName,
  });

  factory Recurring.fromMap(Map<String, Object?> m) => Recurring(
        id: m['id'] as int,
        title: m['title'] as String,
        type: txTypeFrom(m['type'] as String),
        amount: (m['amount'] as num).toInt(),
        categoryId: m['category_id'] as int,
        walletId: m['wallet_id'] as int,
        dayOfMonth: (m['day_of_month'] as num).toInt(),
        startYm: m['start_ym'] as String,
        lastGenerated: m['last_generated'] as String?,
        active: (m['active'] as num) == 1,
        categoryName: m['category_name'] as String?,
        walletName: m['wallet_name'] as String?,
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'title': title,
        'type': type.name,
        'amount': amount,
        'category_id': categoryId,
        'wallet_id': walletId,
        'day_of_month': dayOfMonth,
        'start_ym': startYm,
        'last_generated': lastGenerated,
        'active': active ? 1 : 0,
      };
}
