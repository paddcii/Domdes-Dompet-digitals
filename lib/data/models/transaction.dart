import 'tx_type.dart';

class TransactionItem {
  final int? id;
  final String name;
  final int qty;

  /// Total harga baris item (qty × harga satuan).
  final int price;

  const TransactionItem({this.id, required this.name, this.qty = 1, required this.price});

  factory TransactionItem.fromMap(Map<String, Object?> m) => TransactionItem(
        id: m['id'] as int,
        name: m['name'] as String,
        qty: (m['qty'] as num).toInt(),
        price: (m['price'] as num).toInt(),
      );
}

class FinanceTransaction {
  final int? id;
  final TxType type;
  final int amount;
  final int categoryId;
  final int walletId;
  final String merchant;
  final String note;
  final DateTime date;
  final int? receiptId;
  final int? recurringId;

  // Hasil join (hanya terisi saat dibaca dari database).
  final String? categoryName;
  final String? categoryIcon;
  final int? categoryColor;
  final String? walletName;
  final String? receiptPath;

  const FinanceTransaction({
    this.id,
    required this.type,
    required this.amount,
    required this.categoryId,
    required this.walletId,
    this.merchant = '',
    this.note = '',
    required this.date,
    this.receiptId,
    this.recurringId,
    this.categoryName,
    this.categoryIcon,
    this.categoryColor,
    this.walletName,
    this.receiptPath,
  });

  String get title => merchant.isNotEmpty ? merchant : (categoryName ?? 'Transaksi');

  factory FinanceTransaction.fromMap(Map<String, Object?> m) => FinanceTransaction(
        id: m['id'] as int,
        type: txTypeFrom(m['type'] as String),
        amount: (m['amount'] as num).toInt(),
        categoryId: m['category_id'] as int,
        walletId: m['wallet_id'] as int,
        merchant: (m['merchant'] as String?) ?? '',
        note: (m['note'] as String?) ?? '',
        date: DateTime.fromMillisecondsSinceEpoch((m['date'] as num).toInt()),
        receiptId: m['receipt_id'] as int?,
        recurringId: m['recurring_id'] as int?,
        categoryName: m['category_name'] as String?,
        categoryIcon: m['category_icon'] as String?,
        categoryColor: (m['category_color'] as num?)?.toInt(),
        walletName: m['wallet_name'] as String?,
        receiptPath: m['receipt_path'] as String?,
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'type': type.name,
        'amount': amount,
        'category_id': categoryId,
        'wallet_id': walletId,
        'merchant': merchant,
        'note': note,
        'date': date.millisecondsSinceEpoch,
        'receipt_id': receiptId,
        'recurring_id': recurringId,
      };
}
