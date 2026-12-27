import 'package:flutter/material.dart';

import '../../data/repositories/settings_repository.dart';

/// Mode tampilan: ikuti sistem, siang (terang), atau malam (gelap). Disimpan di database.
class ThemeProvider extends ChangeNotifier {
  final _settings = SettingsRepository();
  ThemeMode mode = ThemeMode.system;

  Future<void> init() async {
    try {
      mode = switch (await _settings.get('theme_mode')) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };
    } catch (_) {
      mode = ThemeMode.system;
    }
    notifyListeners();
  }

  Future<void> setMode(ThemeMode m) async {
    mode = m;
    notifyListeners();
    final value = switch (m) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    try {
      await _settings.set('theme_mode', value);
    } catch (_) {}
  }

  /// Pintasan siang <-> malam berdasarkan tampilan yang sedang terlihat.
  Future<void> toggle(Brightness current) =>
      setMode(current == Brightness.dark ? ThemeMode.light : ThemeMode.dark);
}
