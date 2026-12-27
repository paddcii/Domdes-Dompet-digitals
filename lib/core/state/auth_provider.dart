import 'package:flutter/foundation.dart';

import '../../data/repositories/settings_repository.dart';
import '../../data/services/auth_service.dart';
import '../constants/app_constants.dart';

class AuthProvider extends ChangeNotifier {
  final _service = AuthService();
  final _settings = SettingsRepository();

  bool ready = false;
  bool hasPin = false;
  bool biometricEnabled = false;
  bool biometricAvailable = false;
  bool locked = false;

  /// Set true sebelum membuka kamera/galeri agar aplikasi tidak terkunci
  /// hanya karena berpindah ke aplikasi kamera.
  bool skipNextLock = false;
  DateTime? _pausedAt;

  Future<void> init() async {
    hasPin = await _service.hasPin();
    biometricEnabled = (await _settings.get('biometric')) == '1';
    biometricAvailable = await _service.biometricAvailable();
    locked = hasPin;
    ready = true;
    notifyListeners();
  }

  void onPaused() => _pausedAt = DateTime.now();

  void onResumed() {
    final paused = _pausedAt;
    _pausedAt = null;
    if (skipNextLock) {
      skipNextLock = false;
      return;
    }
    if (hasPin && !locked && paused != null && DateTime.now().difference(paused).inSeconds >= AppConstants.lockAfterSeconds) {
      locked = true;
      notifyListeners();
    }
  }

  Future<bool> verifyPin(String pin) => _service.verifyPin(pin);

  Future<bool> unlockWithPin(String pin) async {
    final ok = await _service.verifyPin(pin);
    if (ok) {
      locked = false;
      notifyListeners();
    }
    return ok;
  }

  Future<bool> unlockWithBiometric() async {
    final ok = await _service.authenticateBiometric();
    if (ok) {
      locked = false;
      notifyListeners();
    }
    return ok;
  }

  Future<void> setPin(String pin) async {
    await _service.setPin(pin);
    hasPin = true;
    notifyListeners();
  }

  Future<void> removePin() async {
    await _service.removePin();
    hasPin = false;
    biometricEnabled = false;
    await _settings.set('biometric', '0');
    notifyListeners();
  }

  Future<void> refreshBiometric() async {
    biometricAvailable = await _service.biometricAvailable();
    notifyListeners();
  }

  /// Mengaktifkan biometrik setelah uji berhasil. Mengembalikan pesan error jika gagal.
  Future<String?> enableBiometric() async {
    if (!hasPin) return 'Aktifkan PIN terlebih dahulu.';
    skipNextLock = true;
    final err = await _service.testBiometric();
    skipNextLock = false;
    if (err != null) return err;
    await setBiometric(true);
    return null;
  }

  Future<void> setBiometric(bool enabled) async {
    biometricEnabled = enabled;
    await _settings.set('biometric', enabled ? '1' : '0');
    notifyListeners();
  }
}
