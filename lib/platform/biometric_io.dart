import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

/// Try Face ID / Touch ID (iPhone) or fingerprint / face unlock (Android). Returns true when it succeeded.
/// If Face ID fails a few times, iPhone offers the phone passcode instead.
Future<bool> tryBiometric(String reason) async {
  try {
    final la = LocalAuthentication();
    if (!await la.isDeviceSupported()) return false;
    return await la.authenticate(localizedReason: reason, options: const AuthenticationOptions(stickyAuth: true));
  } catch (_) {
    return false;
  }
}

bool get _isApple => defaultTargetPlatform == TargetPlatform.iOS || defaultTargetPlatform == TargetPlatform.macOS;

/// Which kind of biometric this phone has: 'face', 'finger' or '' (none set up).
Future<String> biometricKind() async {
  try {
    final la = LocalAuthentication();
    if (!await la.isDeviceSupported() || !await la.canCheckBiometrics) return '';
    final list = await la.getAvailableBiometrics();
    if (list.contains(BiometricType.face)) return 'face';
    if (list.isNotEmpty) return 'finger';
    return '';
  } catch (_) {
    return '';
  }
}

/// "Face ID", "Touch ID", "Fingerprint" or "Biometric" for the kind above.
String biometricName(String kind) {
  if (kind == 'face') return _isApple ? 'Face ID' : 'Face Unlock';
  if (kind == 'finger') return _isApple ? 'Touch ID' : 'Fingerprint';
  return 'Biometric';
}

// ---------------------------------------------------------------- Face ID sign-in
// The email + password are kept in the iPhone Keychain (Android: encrypted storage),
// only on this phone, and are only read after Face ID / fingerprint succeeds.
const _store = FlutterSecureStorage();
const _key = 'salli_bio_login';

Future<void> saveBioLogin(String email, String password) async {
  try {
    await _store.write(key: _key, value: jsonEncode({'e': email.trim(), 'p': password}));
  } catch (_) {}
}

/// Email of the saved Face ID sign-in, or null when none is saved.
Future<String?> bioLoginEmail() async {
  try {
    final raw = await _store.read(key: _key);
    if (raw == null) return null;
    final m = jsonDecode(raw);
    return m is Map ? m['e']?.toString() : null;
  } catch (_) {
    return null;
  }
}

/// Asks for Face ID first, then returns the saved (email, password), or null.
Future<(String, String)?> readBioLogin(String reason) async {
  if (await bioLoginEmail() == null) return null;
  if (!await tryBiometric(reason)) return null;
  try {
    final m = jsonDecode(await _store.read(key: _key) ?? '');
    if (m is Map && m['e'] != null && m['p'] != null) return ('${m['e']}', '${m['p']}');
  } catch (_) {}
  return null;
}

Future<void> clearBioLogin() async {
  try {
    await _store.delete(key: _key);
  } catch (_) {}
}
