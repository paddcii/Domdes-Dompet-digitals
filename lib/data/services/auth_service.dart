import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';
import '../../l10n/app_l10n.dart';

/// PIN disimpan sebagai hash SHA-256 + salt acak di secure storage (Android Keystore).
class AuthService {
  static const _kHash = 'pin_hash';
  static const _kSalt = 'pin_salt';

  final _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );
  final _bio = LocalAuthentication();

  Future<bool> hasPin() async => (await _storage.read(key: _kHash)) != null;

  Future<void> setPin(String pin) async {
    final rnd = Random.secure();
    final salt = base64Url.encode(List<int>.generate(16, (_) => rnd.nextInt(256)));
    await _storage.write(key: _kSalt, value: salt);
    await _storage.write(key: _kHash, value: _hash(salt, pin));
  }

  Future<bool> verifyPin(String pin) async {
    final salt = await _storage.read(key: _kSalt);
    final hash = await _storage.read(key: _kHash);
    if (salt == null || hash == null) return false;
    return _hash(salt, pin) == hash;
  }

  Future<void> removePin() async {
    await _storage.delete(key: _kHash);
    await _storage.delete(key: _kSalt);
  }

  Future<bool> biometricAvailable() async {
    try {
      return await _bio.canCheckBiometrics && await _bio.isDeviceSupported();
    } catch (_) {
      return false;
    }
  }

  Future<bool> authenticateBiometric() async {
    try {
      return await _bio.authenticate(
        localizedReason: AppL10n.current.t('Buka Dompetku'),
        options: const AuthenticationOptions(biometricOnly: true),
      );
    } catch (_) {
      return false;
    }
  }

  /// Uji biometrik. Mengembalikan null jika berhasil, atau pesan error yang jelas.
  Future<String?> testBiometric() async {
    try {
      final ok = await _bio.authenticate(
        localizedReason: AppL10n.current.t('Aktifkan buka kunci dengan biometrik'),
        options: const AuthenticationOptions(biometricOnly: true),
      );
      return ok ? null : 'Autentikasi dibatalkan atau gagal.';
    } on PlatformException catch (e) {
      return AppL10n.current.t('Biometrics error ({code}): {message}', {'code': e.code, 'message': e.message ?? ''});
    } catch (e) {
      return AppL10n.current.t('Biometrics error: {message}', {'message': e});
    }
  }

  String _hash(String salt, String pin) => sha256.convert(utf8.encode('$salt:$pin')).toString();
}
