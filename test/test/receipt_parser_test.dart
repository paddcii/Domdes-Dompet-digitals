import 'package:dompetku/data/services/category_suggester.dart';
import 'package:dompetku/data/services/receipt_parser.dart';
import 'package:dompetku/data/services/row_grouper.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 12);

  test('Indomaret: qty × satuan = total, ribuan pakai koma', () {
    final r = ReceiptParser.parse('''
INDOMARET
JL. RAYA PONDOK GEDE NO 12
TELP 021 7654321
29/11/2026 10:21   KASIR 01
INDOMIE GRG SPCL  3  2,900  8,700
AQUA 600ML  1  3,500  3,500
ROTI TAWAR GARDENIA  1  15.500  15.500
TOTAL ITEM  5
HARGA JUAL  27,700
TOTAL  27,700
TUNAI  50,000
KEMBALI  22,300
''', now: now);
    expect(r.merchant, 'Indomaret');
    expect(r.date, DateTime(2026, 11, 29, 10, 21));
    expect(r.items.length, 3);
    expect(r.items.first.qty, 3);
    expect(r.items.first.price, 8700);
    expect(r.total, 27700);
  });

  test('Alfamart: nama item dan angka beda baris, ada diskon', () {
    final r = ReceiptParser.parse('''
ALFAMART
28-11-2026 18:45
BERAS RAMOS 5KG
1 x 65.000   65.000
MINYAK GORENG 2L
2 x 38.500   77.000
SUBTOTAL 142.000
DISKON 2.000
TOTAL BELANJA 140.000
TUNAI 150.000
''', now: now);
    expect(r.items.length, 2);
    expect(r.items[1].qty, 2);
    expect(r.items[1].price, 77000);
    expect(r.discount, 2000);
    expect(r.total, 140000);
  });

  test('Warung dengan awalan Rp', () {
    final r = ReceiptParser.parse('WARUNG MAKAN BU SRI\nNasi Ayam Goreng  Rp 25.000\nEs Teh  Rp 5.000\nTotal  Rp 30.000\nBayar  Rp 50.000', now: now);
    expect(r.items.length, 2);
    expect(r.total, 30000);
  });

  test('Salah baca OCR (O→0, l→1) diperbaiki', () {
    final r = ReceiptParser.parse('INDOMARET\nKOPI KAPAL API  1  l.500  l.500\nSUSU UHT  1  12.5OO  12.5OO\nTOTAL  14.0OO', now: now);
    expect(r.items[0].price, 1500);
    expect(r.items[1].price, 12500);
    expect(r.total, 14000);
  });

  test('Total dihitung dari item bila tidak terbaca', () {
    final r = ReceiptParser.parse('TOKO BAROKAH\nGula 1kg   16.000\nTelur 1kg   28.000\nTunai 50.000', now: now);
    expect(r.total, 44000);
  });

  test('Alamat dan telepon tidak dianggap item', () {
    final r = ReceiptParser.parse('TOKO SINAR JAYA\nJL MERDEKA 17 BLOK B 5\nTelp 0812 3456 7890\nSabun Mandi  4.500\nTOTAL 4.500', now: now);
    expect(r.items.length, 1);
    expect(r.items.first.name, 'Sabun Mandi');
  });

  test('Tanggal dengan nama bulan', () {
    final r = ReceiptParser.parse('KOPI KENANGAN\n12 Des 2026 09:30\nKopi Susu Aren  1 x 22.000  22.000\nTOTAL 22.000', now: now);
    expect(r.date, DateTime(2026, 12, 12, 9, 30));
  });

  test('Pengelompok baris menggabungkan nama dan harga (foto miring)', () {
    final text = RowGrouper.toText([
      const OcrBox('INDOMIE', 10, 100, 120, 120),
      const OcrBox('3.500', 300, 112, 360, 132),
      const OcrBox('AQUA', 10, 140, 90, 160),
      const OcrBox('3.000', 300, 152, 360, 172),
    ]);
    expect(text.split('\n').length, 2);
  });

  test('saran kategori', () {
    expect(CategorySuggester.suggest('Indomaret', ['Indomie', 'Roti', 'Teh']), 'Makanan');
    expect(CategorySuggester.suggest('Shell', ['Pertalite']), 'Transportasi');
    expect(CategorySuggester.suggest('', ['Pulsa', 'Internet']), 'Tagihan');
  });
}
