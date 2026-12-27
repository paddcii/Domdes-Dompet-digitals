import 'package:flutter/foundation.dart';

import '../../data/repositories/settings_repository.dart';

/// Pengaturan notifikasi. Saat ini memengaruhi peringatan di dalam aplikasi;
/// notifikasi push menyusul di versi berikutnya.
class NotificationPrefs extends ChangeNotifier {
  final _settings = SettingsRepository();
  final Map<String, bool> _v = {'budget': true, 'recurring': true, 'tips': true, 'updates': true};

  bool get budgetAlerts => _v['budget'] ?? true;
  bool value(String key) => _v[key] ?? true;

  Future<void> init() async {
    try {
      for (final k in _v.keys.toList()) {
        final x = await _settings.get('notif_$k');
        if (x != null) _v[k] = x == '1';
      }
    } catch (_) {}
    notifyListeners();
  }

  Future<void> set(String key, bool on) async {
    _v[key] = on;
    notifyListeners();
    try {
      await _settings.set('notif_$key', on ? '1' : '0');
    } catch (_) {}
  }
}
