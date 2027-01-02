import 'package:dompetku/l10n/app_l10n.dart';
import 'package:dompetku/l10n/translations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('setiap baris punya terjemahan untuk semua bahasa', () {
    translationRows.forEach((key, row) {
      expect(row.length, translationLanguages.length, reason: key);
      expect(row.every((e) => e.isNotEmpty), isTrue, reason: key);
    });
  });

  test('placeholder {nama} konsisten di semua bahasa', () {
    final re = RegExp(r'\{(\w+)\}');
    translationRows.forEach((key, row) {
      final base = re.allMatches(key).map((m) => m.group(1)).toList()..sort();
      for (final v in row) {
        final got = re.allMatches(v).map((m) => m.group(1)).toList()..sort();
        expect(got, base, reason: '$key -> $v');
      }
    });
  });

  test('lookup, template, dan fallback', () {
    expect(const AppL10n('en').t('Simpan'), 'Save');
    expect(const AppL10n('ms').t('Hi, {name}', {'name': 'Abel'}), 'Hai, Abel');
    expect(const AppL10n('zh').t('Makanan'), '餐饮');
    expect(const AppL10n('ja').t('teks tidak ada di kamus'), 'teks tidak ada di kamus');
  });
}
