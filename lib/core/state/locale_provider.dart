import 'package:flutter/material.dart';

import '../../data/repositories/settings_repository.dart';
import '../../l10n/app_l10n.dart';

/// Bahasa aplikasi. `locale == null` berarti mengikuti bahasa sistem. Disimpan di database.
class LocaleProvider extends ChangeNotifier {
  final _settings = SettingsRepository();
  Locale? locale;

  Future<void> init() async {
    try {
      final v = await _settings.get('locale');
      if (v != null && v != 'system' && AppL10n.isSupportedCode(v)) {
        locale = Locale(v);
        AppL10n.current = AppL10n(v);
      }
    } catch (_) {}
    notifyListeners();
  }

  Future<void> setLocale(Locale? l) async {
    locale = l;
    if (l != null) AppL10n.current = AppL10n(l.languageCode);
    notifyListeners();
    try {
      await _settings.set('locale', l?.languageCode ?? 'system');
    } catch (_) {}
  }
}
