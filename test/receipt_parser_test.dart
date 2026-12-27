import 'package:dompetku/data/services/category_suggester.dart';
import 'package:dompetku/data/services/receipt_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const raw =
      'INDOMARET\n29/11/2026 10:21\nINDOMIE GORENG  15.000\nROTI TAWAR  12.000\nTOTAL  27.000\nTUNAI 30.000';

  test('parser membaca toko, tanggal, item, dan total', () {
    final r = ReceiptParser.parse(raw);
    expect(r.merchant, 'Indomaret');
    expect(r.total, 27000);
    expect(r.items.length, 2);
    expect(r.items.first.name, 'INDOMIE GORENG');
    expect(r.items.first.price, 15000);
    expect(r.date?.year, 2026);
    expect(r.date?.month, 11);
    expect(r.date?.day, 29);
  });

  test('saran kategori', () {
    expect(CategorySuggester.suggest('Indomaret', ['Indomie', 'Roti', 'Teh']),
        'Makanan');
    expect(CategorySuggester.suggest('Shell', ['Pertalite']), 'Transportasi');
    expect(CategorySuggester.suggest('', ['Pulsa', 'Internet']), 'Tagihan');
  });
}
