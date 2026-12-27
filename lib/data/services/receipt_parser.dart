import 'dart:math';

import '../models/parsed_receipt.dart';
import '../models/transaction.dart';

enum _K { totalStrong, totalWeak, subtotal, discount, tax, payment, info, other }

class _Tail {
  final String head;
  final List<int> nums;
  final bool mult;
  const _Tail(this.head, this.nums, this.mult);
}

class _Cand {
  final int amount;
  final int priority;
  const _Cand(this.amount, this.priority);
}

/// Mengubah teks OCR mentah menjadi data struk terstruktur.
/// Murni Dart (tanpa Flutter) sehingga bisa diuji dengan `dart test`.
class ReceiptParser {
  static const _merchants = <String>[
    'indomaret', 'alfamart', 'alfamidi', 'alfa express', 'lawson', 'circle k',
    'familymart', 'family mart', 'shell', 'pertamina', 'bp akr', 'starbucks',
    'kfc', 'mcdonald', 'burger king', 'pizza hut', 'hypermart', 'superindo',
    'super indo', 'giant', 'carrefour', 'transmart', 'lotte mart', 'guardian',
    'kimia farma', 'watsons', 'century', 'k24', 'ranch market', 'dunkin',
    'janji jiwa', 'kopi kenangan', 'chatime', 'mixue', 'yomart',
  ];

  static const _months = <String, int>{
    'jan': 1, 'feb': 2, 'mar': 3, 'apr': 4, 'mei': 5, 'may': 5, 'jun': 6,
    'jul': 7, 'agu': 8, 'agt': 8, 'aug': 8, 'sep': 9, 'okt': 10, 'oct': 10,
    'nov': 11, 'des': 12, 'dec': 12,
  };

  static final _totalStrongRe = RegExp(
      r'grand\s*total|total\s*(bayar|belanja|tagihan|akhir|pembayaran|harga|transaksi)|jumlah\s*(bayar|total|tagihan|harus)|net\s*total|amount\s*due|total\s*due');
  static final _subtotalRe = RegExp(r'sub\s*-?\s*total|harga\s*jual');
  static final _discountRe = RegExp(r'diskon|discount|potongan|hemat|\bdisc\b');
  static final _taxRe = RegExp(r'\bppn\b|pajak|\btax\b|\bpb1\b|service|servis|\bsvc\b');
  static final _paymentRe = RegExp(
      r'\b(tunai|cash|kembali|kembalian|change|debit|kredit|credit|qris|gopay|ovo|dana|shopeepay|linkaja|emoney|e-money|flazz|brizzi|tapcash|ewallet|uang|bayar|dibayar)\b');
  static final _totalWeakRe = RegExp(r'\btotal\b');
  static final _totalExcludeRe = RegExp(r'item|qty|pcs|barang|produk|diskon|discount|hemat|point|poin');
  static final _infoRe = RegExp(
      r'kasir|cashier|npwp|telp|\btel\b|\bhp\b|\bwa\b|whatsapp|www|\.com|\.id\b|terima\s*kasih|thank|selamat|member|\bpoin\b|\bpoint\b|saldo|\bjl\b|jalan|\bkec\b|\bkel\b|\bkota\b|\brt\b|\brw\b|alamat|pelanggan|customer|struk|nota\b|invoice|faktur|\border\b|\bmeja\b|\btable\b|\bpax\b|shift|operator|\bref\b|\bkode\b|\bno\b|\bid\b|\bgerai\b|\bcabang\b');
  static final _receiptNoRe = RegExp(
      r'\b(?:no(?:mor)?|trx|trans(?:aksi)?|nota|struk|inv|ref)[\s.:#\-]*([A-Z0-9][A-Z0-9\-/]{5,})',
      caseSensitive: false);

  static ParsedReceipt parse(String raw, {DateTime? now}) {
    final lines = raw
        .split('\n')
        .map((l) => l.replaceAll(RegExp(r'\s+'), ' ').trim())
        .where((l) => l.isNotEmpty)
        .toList();

    final items = <TransactionItem>[];
    final totals = <_Cand>[];
    int? subtotal;
    var discount = 0;
    int? tax;
    var maxAmount = 0;
    _K? pendingKind;
    String? pendingName;

    for (final line in lines) {
      final lower = line.toLowerCase();
      final tail = _tail(line);
      final kind = _classify(lower);
      final hasNums = tail.nums.isNotEmpty;
      final hasName = RegExp(r'[a-z]{2,}').hasMatch(tail.head.toLowerCase());

      if (!hasNums) {
        // Label/nama tanpa angka: angkanya mungkin ada di baris berikutnya.
        pendingKind = null;
        pendingName = null;
        if (hasName) {
          if (kind == _K.other) {
            pendingName = tail.head;
          } else if (kind != _K.info && kind != _K.payment) {
            pendingKind = kind;
          }
        }
        continue;
      }

      var effKind = kind;
      var name = tail.head;
      if (!hasName) {
        // Baris hanya angka: pakai label dari baris sebelumnya.
        if (pendingKind != null) {
          effKind = pendingKind;
        } else if (pendingName != null) {
          name = pendingName;
          effKind = _K.other;
        } else {
          continue;
        }
      }
      pendingKind = null;
      pendingName = null;

      final amount = tail.nums.last;
      if (effKind != _K.payment && effKind != _K.info && amount < 100000000) {
        maxAmount = max(maxAmount, amount);
      }

      switch (effKind) {
        case _K.totalStrong:
          totals.add(_Cand(amount, 3));
        case _K.totalWeak:
          totals.add(_Cand(amount, 2));
        case _K.subtotal:
          subtotal = amount;
        case _K.discount:
          discount += amount;
        case _K.tax:
          tax = amount;
        case _K.payment:
        case _K.info:
          break;
        case _K.other:
          final it = _toItem(name, tail.nums, tail.mult);
          if (it != null) items.add(it);
      }
    }

    final itemsSum = items.fold<int>(0, (s, i) => s + i.price);
    final net = itemsSum - discount;

    int? total;
    if (totals.isNotEmpty) {
      if (items.isNotEmpty) {
        final matches = totals
            .where((c) => _close(c.amount, net) || _close(c.amount, net + (tax ?? 0)) || _close(c.amount, itemsSum))
            .toList();
        if (matches.isNotEmpty) total = _best(matches);
      }
      total ??= _best(totals);
    }
    total ??= subtotal != null
        ? max(0, subtotal - discount + (tax ?? 0))
        : (items.isNotEmpty ? max(0, net) : maxAmount);

    String? receiptNo;
    for (final l in lines) {
      final m = _receiptNoRe.firstMatch(l);
      if (m != null && RegExp(r'\d').hasMatch(m.group(1)!)) {
        receiptNo = m.group(1);
        break;
      }
    }

    return ParsedReceipt(
      merchant: _findMerchant(lines),
      date: _findDate(lines, now ?? DateTime.now()),
      receiptNo: receiptNo,
      items: items,
      subtotal: subtotal,
      discount: discount == 0 ? null : discount,
      tax: tax,
      total: total,
      rawText: raw,
    );
  }

  // ---------- klasifikasi baris ----------
  static _K _classify(String l) {
    if (_totalStrongRe.hasMatch(l)) return _K.totalStrong;
    if (_subtotalRe.hasMatch(l)) return _K.subtotal;
    if (_discountRe.hasMatch(l)) return _K.discount;
    if (_taxRe.hasMatch(l)) return _K.tax;
    if (_paymentRe.hasMatch(l)) return _K.payment;
    if (_totalWeakRe.hasMatch(l)) return _totalExcludeRe.hasMatch(l) ? _K.info : _K.totalWeak;
    if (_infoRe.hasMatch(l)) return _K.info;
    return _K.other;
  }

  static bool _close(int a, int b) => (a - b).abs() <= max(100, (b * 0.01).round());

  static int _best(List<_Cand> list) {
    var best = list.first;
    for (final c in list) {
      if (c.priority >= best.priority) best = c;
    }
    return best.amount;
  }

  // ---------- angka ----------
  /// Perbaiki salah baca OCR pada token angka (O→0, l→1, S→5).
  static String _fix(String tok) {
    if (!RegExp(r'^(?:rp\.?)?[0-9OoIl|Ss.,\-()]{2,}$', caseSensitive: false).hasMatch(tok)) return tok;
    if (!RegExp(r'\d').hasMatch(tok)) return tok;
    return tok.replaceAll(RegExp(r'[Oo]'), '0').replaceAll(RegExp(r'[Il|]'), '1').replaceAll(RegExp(r'[Ss]'), '5');
  }

  static int? _money(String tok) {
    final t = tok
        .replaceFirst(RegExp(r'^rp\.?', caseSensitive: false), '')
        .replaceAll(RegExp(r'^[(\-]+|[)\-]+$'), '');
    if (t.isEmpty) return null;
    if (RegExp(r'^\d+$').hasMatch(t)) return t.length > 9 ? null : int.parse(t);
    if (RegExp(r'^\d{1,3}(?:[.,]\d{3})+$').hasMatch(t)) {
      final d = t.replaceAll(RegExp(r'[.,]'), '');
      return d.length > 9 ? null : int.parse(d);
    }
    final dec = RegExp(r'^(\d{1,3}(?:[.,]\d{3})*)[.,]\d{2}$').firstMatch(t);
    if (dec != null) {
      final d = dec.group(1)!.replaceAll(RegExp(r'[.,]'), '');
      return d.length > 9 ? null : int.parse(d);
    }
    return null;
  }

  /// Pisahkan baris menjadi bagian teks (kepala) dan deretan angka di ujung.
  static _Tail _tail(String line) {
    var tokens = line.split(' ');
    if (tokens.length >= 3 &&
        RegExp(r'^[A-Za-z*#]$').hasMatch(tokens.last) &&
        _money(_fix(tokens[tokens.length - 2])) != null) {
      tokens = tokens.sublist(0, tokens.length - 1); // buang penanda pajak ("T", "*")
    }
    final nums = <int>[];
    var mult = false;
    var end = tokens.length;
    while (end > 0) {
      final tok = _fix(tokens[end - 1]);
      final low = tok.toLowerCase();
      if (low == 'rp' || low == 'rp.') {
        end--;
        continue;
      }
      if (RegExp(r'^[x@×]$', caseSensitive: false).hasMatch(tok)) {
        mult = true;
        end--;
        continue;
      }
      final qx = RegExp(r'^(\d{1,3})[x×@]$', caseSensitive: false).firstMatch(tok);
      if (qx != null) {
        nums.add(int.parse(qx.group(1)!));
        mult = true;
        end--;
        continue;
      }
      final v = _money(tok);
      if (v == null) break;
      nums.add(v);
      end--;
    }
    return _Tail(tokens.sublist(0, end).join(' '), nums.reversed.toList(), mult);
  }

  static TransactionItem? _toItem(String head, List<int> n, bool mult) {
    var name = head.trim();
    var qty = 1;
    final last = n.last;
    int price;
    if (n.length >= 3 && n[n.length - 3] * n[n.length - 2] == last) {
      qty = n[n.length - 3]; // qty × harga satuan = total
      price = last;
    } else if (mult && n.length >= 2 && n[n.length - 2] <= 99) {
      qty = n[n.length - 2]; // "2 x 3.500"
      price = qty * last;
    } else {
      price = last;
    }

    name = name.replaceFirst(RegExp(r'^\d{5,}\s+'), ''); // kode barang
    final lead = RegExp(r'^(\d{1,3})\s*[xX]\s+').firstMatch(name);
    if (lead != null) {
      qty = int.parse(lead.group(1)!);
      name = name.substring(lead.end);
    }
    name = name
        .replaceAll(RegExp(r'[|_~`]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceFirst(RegExp(r'[\s\-:.,;*#@]+$'), '')
        .trim();

    if (!RegExp(r'[A-Za-z]{2,}').hasMatch(name)) return null;
    if (price < 100 || price > 99999999) return null;
    return TransactionItem(name: _pretty(name), qty: max(1, qty), price: price);
  }

  static String _pretty(String s) {
    if (s != s.toUpperCase()) return s;
    return s.split(' ').map((w) => w.isEmpty ? w : w[0] + w.substring(1).toLowerCase()).join(' ');
  }

  // ---------- toko ----------
  static String _findMerchant(List<String> lines) {
    final head = lines.take(10).join(' ').toLowerCase();
    for (final m in _merchants) {
      if (head.contains(m)) return _title(m);
    }
    for (final l in lines.take(6)) {
      final letters = RegExp(r'[A-Za-z]').allMatches(l).length;
      final lower = l.toLowerCase();
      if (letters >= 3 && letters / l.length >= 0.6 && !_infoRe.hasMatch(lower) && !_paymentRe.hasMatch(lower)) {
        return _title(l);
      }
    }
    return '';
  }

  static String _title(String s) {
    if (s.length <= 3) return s.toUpperCase();
    return s
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .map((w) => w[0].toUpperCase() + w.substring(1).toLowerCase())
        .join(' ');
  }

  // ---------- tanggal ----------
  static final _ymd = RegExp(r'(?<!\d)(\d{4})[/\-.](\d{1,2})[/\-.](\d{1,2})(?!\d)');
  static final _dmy = RegExp(r'(?<!\d)(\d{1,2})[/\-.](\d{1,2})[/\-.](\d{4}|\d{2})(?!\d)');
  static final _dMonY = RegExp(r'(?<!\d)(\d{1,2})[\s\-/.]*([a-z]{3,9})[\s\-/.,]*(\d{4}|\d{2})(?!\d)');
  static final _time = RegExp(r'(?<!\d)(\d{1,2}):(\d{2})(?!\d)');

  static DateTime? _findDate(List<String> lines, DateTime now) {
    for (final l in lines) {
      DateTime? d;
      final a = _ymd.firstMatch(l);
      if (a != null) {
        d = _make(int.parse(a.group(1)!), int.parse(a.group(2)!), int.parse(a.group(3)!), now);
      } else {
        final b = _dmy.firstMatch(l);
        if (b != null) {
          var day = int.parse(b.group(1)!);
          var mon = int.parse(b.group(2)!);
          var y = int.parse(b.group(3)!);
          if (y < 100) y += 2000;
          if (mon > 12 && day <= 12) {
            final t = day;
            day = mon;
            mon = t; // format bulan/tanggal
          }
          d = _make(y, mon, day, now);
        } else {
          final c = _dMonY.firstMatch(l.toLowerCase());
          if (c != null) {
            final mon = _months[c.group(2)!.substring(0, 3)];
            if (mon != null) {
              var y = int.parse(c.group(3)!);
              if (y < 100) y += 2000;
              d = _make(y, mon, int.parse(c.group(1)!), now);
            }
          }
        }
      }
      if (d != null) {
        final t = _time.firstMatch(l);
        if (t != null) {
          final h = int.parse(t.group(1)!);
          final mi = int.parse(t.group(2)!);
          if (h < 24 && mi < 60) d = DateTime(d.year, d.month, d.day, h, mi);
        }
        return d;
      }
    }
    return null;
  }

  static DateTime? _make(int y, int m, int d, DateTime now) {
    if (y < 2015 || y > now.year + 1) return null;
    final dt = DateTime(y, m, d, 12);
    if (dt.month != m || dt.day != d) return null;
    if (dt.isAfter(now.add(const Duration(days: 2)))) return null;
    return dt;
  }

  /// Angka terakhir pada sebuah baris (dipakai pengujian & kompatibilitas).
  static int? lastAmount(String line) {
    final t = _tail(line);
    return t.nums.isEmpty ? null : t.nums.last;
  }
}
