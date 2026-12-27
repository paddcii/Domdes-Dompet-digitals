import 'dart:math';

/// Satu potongan teks hasil OCR beserta kotak pembatasnya.
class OcrBox {
  final String text;
  final double left;
  final double top;
  final double right;
  final double bottom;
  const OcrBox(this.text, this.left, this.top, this.right, this.bottom);

  double get height => bottom - top;
  double get cx => (left + right) / 2;
  double get cy => (top + bottom) / 2;
}

class _Row {
  double cy;
  double height;
  final List<MapEntry<double, OcrBox>> items = [];
  _Row(this.cy, this.height);
}

/// Menggabungkan potongan teks yang sejajar menjadi satu baris
/// (nama item + harganya), dengan koreksi kemiringan foto struk.
class RowGrouper {
  static String toText(List<OcrBox> boxes) {
    final valid = boxes.where((b) => b.text.trim().isNotEmpty && b.height > 0).toList();
    if (valid.isEmpty) return '';

    // Cari sudut kemiringan yang membuat jumlah baris paling sedikit.
    var bestDeg = 0.0;
    var bestRows = _group(valid, 0).length;
    for (var deg = -10.0; deg <= 10.0; deg += 1.0) {
      if (deg == 0) continue;
      final n = _group(valid, deg * pi / 180).length;
      if (n < bestRows || (n == bestRows && deg.abs() < bestDeg.abs())) {
        bestRows = n;
        bestDeg = deg;
      }
    }

    final rows = _group(valid, bestDeg * pi / 180);
    final out = <String>[];
    for (final r in rows) {
      r.items.sort((a, b) => a.key.compareTo(b.key));
      final sb = StringBuffer();
      double? prevEnd;
      for (final e in r.items) {
        final b = e.value;
        final w = b.right - b.left;
        if (prevEnd != null) {
          final gap = (e.key - w / 2) - prevEnd;
          sb.write(gap > b.height * 1.2 ? '  ' : ' ');
        }
        sb.write(b.text.trim());
        prevEnd = e.key + w / 2;
      }
      out.add(sb.toString());
    }
    return out.join('\n');
  }

  static List<_Row> _group(List<OcrBox> boxes, double theta) {
    final c = cos(theta);
    final s = sin(theta);
    final pts = [
      for (final b in boxes) (rx: b.cx * c + b.cy * s, ry: -b.cx * s + b.cy * c, box: b),
    ]..sort((a, b) => a.ry.compareTo(b.ry));

    final rows = <_Row>[];
    for (final p in pts) {
      _Row? target;
      for (var i = rows.length - 1; i >= 0 && i >= rows.length - 3; i--) {
        final r = rows[i];
        final tol = 0.5 * min(p.box.height, r.height);
        if ((p.ry - r.cy).abs() < tol) {
          target = r;
          break;
        }
      }
      if (target == null) {
        target = _Row(p.ry, p.box.height);
        rows.add(target);
      } else {
        final n = target.items.length;
        target.cy = (target.cy * n + p.ry) / (n + 1);
        target.height = (target.height * n + p.box.height) / (n + 1);
      }
      target.items.add(MapEntry(p.rx, p.box));
    }
    rows.sort((a, b) => a.cy.compareTo(b.cy));
    return rows;
  }
}
