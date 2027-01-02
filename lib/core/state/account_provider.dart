import 'package:flutter/foundation.dart';

import '../../data/repositories/settings_repository.dart';
import '../../l10n/app_l10n.dart';

/// Akun pengguna. SAAT INI akun bersifat lokal (data tersimpan di HP ini).
/// Metode-metode di sini adalah titik sambung untuk login Google/Facebook/Apple
/// dan penyimpanan cloud di versi mendatang.
class AccountProvider extends ChangeNotifier {
  final _settings = SettingsRepository();

  bool ready = false;
  bool loggedIn = false;
  bool rememberMe = true;
  String name = '';
  String email = '';

  String get displayName => AppL10n.current.t(name.isNotEmpty ? name : 'Guest');

  Future<void> init() async {
    try {
      name = await _settings.get('profile_name') ?? '';
      email = await _settings.get('profile_email') ?? '';
      rememberMe = (await _settings.get('remember_me')) != '0';
      loggedIn = rememberMe && (await _settings.get('logged_in')) == '1';
    } catch (_) {
      loggedIn = false;
    }
    ready = true;
    notifyListeners();
  }

  static String nameFromEmail(String email) {
    final local = email.split('@').first.trim();
    if (local.isEmpty) return '';
    return local[0].toUpperCase() + local.substring(1);
  }

  /// Masuk secara lokal. Kata sandi tidak disimpan.
  Future<void> signIn({required String email, String? name, bool remember = true}) async {
    this.email = email.trim();
    this.name = (name != null && name.trim().isNotEmpty) ? name.trim() : (this.name.isNotEmpty ? this.name : nameFromEmail(email));
    rememberMe = remember;
    loggedIn = true;
    await _settings.set('profile_name', this.name);
    await _settings.set('profile_email', this.email);
    await _settings.set('remember_me', remember ? '1' : '0');
    await _settings.set('logged_in', '1');
    notifyListeners();
  }

  Future<void> updateProfile({required String name, required String email}) async {
    this.name = name.trim();
    this.email = email.trim();
    await _settings.set('profile_name', this.name);
    await _settings.set('profile_email', this.email);
    notifyListeners();
  }

  /// Keluar dari akun. Data transaksi di HP TIDAK dihapus.
  Future<void> signOut() async {
    loggedIn = false;
    await _settings.set('logged_in', '0');
    notifyListeners();
  }

  /// Login sosial belum tersedia.
  static String socialUnavailable(String provider) =>
      AppL10n.current.t("Login with {provider} isn't available yet. Your data stays on this device.", {'provider': provider});
}
