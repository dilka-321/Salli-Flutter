import 'package:local_auth/local_auth.dart';

/// Try fingerprint / face unlock (Android). Returns true when it succeeded.
Future<bool> tryBiometric(String reason) async {
  try {
    final la = LocalAuthentication();
    if (!await la.isDeviceSupported()) return false;
    return await la.authenticate(localizedReason: reason, options: const AuthenticationOptions(stickyAuth: true));
  } catch (_) {
    return false;
  }
}
