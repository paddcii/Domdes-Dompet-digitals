import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../l10n/app_l10n.dart';

class Fmt {
  static final _rp = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp', decimalDigits: 0);
  static final _num = NumberFormat.decimalPattern('id_ID');

  static String rp(int v) => _rp.format(v);
  static String number(int v) => _num.format(v);
  static String get _tag => AppL10n.current.localeTag;
  static String date(DateTime d) => DateFormat.yMMMd(_tag).format(d);
  static String dayHeader(DateTime d) => DateFormat.yMMMMEEEEd(_tag).format(d);
  static String monthYear(DateTime d) => DateFormat.yMMMM(_tag).format(d);
  static String monthShort(DateTime d) => DateFormat.yMMM(_tag).format(d);

  /// Ambil angka saja dari teks (mis. "15.000" -> 15000).
  static int? parseInt(String s) {
    final digits = s.replaceAll(RegExp(r'[^0-9]'), '');
    return digits.isEmpty ? null : int.parse(digits);
  }
}

/// Format input nominal otomatis dengan pemisah ribuan (15.000).
class ThousandsFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    var digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return const TextEditingValue();
    if (digits.length > 12) digits = digits.substring(0, 12);
    final text = Fmt.number(int.parse(digits));
    return TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
  }
}
