import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'translations.dart';

/// Satu bahasa yang didukung aplikasi.
class AppLanguage {
  final String code;
  final String nativeName;
  final String localeTag;
  const AppLanguage(this.code, this.nativeName, this.localeTag);
}

/// Terjemahan berbasis "teks sumber sebagai kunci": `Text('Simpan')` otomatis
/// menjadi "Save"/"Simpan"/"保存" sesuai bahasa. Teks yang tidak ada di kamus
/// ditampilkan apa adanya. Untuk teks dengan nilai, pakai `{nama}`:
/// `context.tr('Hi, {name}', {'name': 'Abel'})`.
///
/// Menambah bahasa: tambahkan di [languages], tambahkan kolom di
/// `translations.dart` (urutan sesuai `translationLanguages`), dan pastikan
/// Flutter mendukung locale-nya (GlobalMaterialLocalizations).
class AppL10n {
  final String code;
  const AppL10n(this.code);

  static const languages = <AppLanguage>[
    AppLanguage('id', 'Bahasa Indonesia', 'id_ID'),
    AppLanguage('en', 'English', 'en_US'),
    AppLanguage('ms', 'Bahasa Melayu', 'ms_MY'),
    AppLanguage('zh', '中文 (简体)', 'zh_CN'),
    AppLanguage('ja', '日本語', 'ja_JP'),
  ];

  static List<Locale> get supportedLocales => [for (final l in languages) Locale(l.code)];

  static bool isSupportedCode(String code) => languages.any((l) => l.code == code);

  static const LocalizationsDelegate<AppL10n> delegate = _AppL10nDelegate();

  /// Bahasa yang sedang aktif (diperbarui otomatis saat locale berubah).
  /// Dipakai oleh kode yang tidak punya BuildContext.
  static AppL10n current = const AppL10n('id');

  static AppL10n of(BuildContext context) => Localizations.of<AppL10n>(context, AppL10n) ?? current;

  static Locale resolve(Locale? device, Iterable<Locale> supported) {
    if (device != null) {
      for (final l in supported) {
        if (l.languageCode == device.languageCode) return l;
      }
    }
    return const Locale('en');
  }

  AppLanguage get language => languages.firstWhere((l) => l.code == code, orElse: () => languages.first);
  String get localeTag => language.localeTag;

  String t(String key, [Map<String, Object?>? args]) {
    final row = translationRows[key];
    final idx = translationLanguages.indexOf(code);
    var s = (row != null && idx >= 0 && idx < row.length) ? row[idx] : key;
    if (args != null) {
      for (final e in args.entries) {
        s = s.replaceAll('{${e.key}}', '${e.value}');
      }
    }
    return s;
  }
}

class _AppL10nDelegate extends LocalizationsDelegate<AppL10n> {
  const _AppL10nDelegate();

  @override
  bool isSupported(Locale locale) => AppL10n.isSupportedCode(locale.languageCode);

  @override
  Future<AppL10n> load(Locale locale) {
    final l = AppL10n(AppL10n.isSupportedCode(locale.languageCode) ? locale.languageCode : 'en');
    AppL10n.current = l;
    return SynchronousFuture<AppL10n>(l);
  }

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppL10n> old) => false;
}

extension TrContext on BuildContext {
  /// Terjemahkan [key]; dependen pada locale sehingga widget ikut dibangun ulang.
  String tr(String key, [Map<String, Object?>? args]) => AppL10n.of(this).t(key, args);
}
