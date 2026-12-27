import 'transaction.dart';

/// Hasil Receipt Parser dari teks OCR mentah.
class ParsedReceipt {
  final String merchant;
  final DateTime? date;
  final String? receiptNo;
  final List<TransactionItem> items;
  final int? subtotal;
  final int? discount;
  final int? tax;
  final int total;
  final String rawText;

  const ParsedReceipt({
    required this.merchant,
    required this.date,
    required this.receiptNo,
    required this.items,
    required this.subtotal,
    required this.discount,
    required this.tax,
    required this.total,
    required this.rawText,
  });
}
