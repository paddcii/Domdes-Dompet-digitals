import 'tx_type.dart';

class TxFilter {
  final TxType? type;
  final int? categoryId;
  final int? walletId;
  final DateTime? from;

  /// Eksklusif.
  final DateTime? to;
  final int? minAmount;
  final int? maxAmount;
  final String search;

  const TxFilter({
    this.type,
    this.categoryId,
    this.walletId,
    this.from,
    this.to,
    this.minAmount,
    this.maxAmount,
    this.search = '',
  });

  bool get hasAdvanced =>
      type != null ||
      categoryId != null ||
      walletId != null ||
      from != null ||
      to != null ||
      minAmount != null ||
      maxAmount != null;

  TxFilter withSearch(String s) => TxFilter(
        type: type,
        categoryId: categoryId,
        walletId: walletId,
        from: from,
        to: to,
        minAmount: minAmount,
        maxAmount: maxAmount,
        search: s,
      );
}
