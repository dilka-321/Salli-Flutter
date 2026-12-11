/// Web (iPhone browser / home-screen app): no fingerprint or Face ID API — the PIN is used instead.
/// Face ID works in the installed iPhone app (IPA) and the Android APK.
Future<bool> tryBiometric(String reason) async => false;
Future<String> biometricKind() async => '';
String biometricName(String kind) => 'Biometric';
Future<void> saveBioLogin(String email, String password) async {}
Future<String?> bioLoginEmail() async => null;
Future<(String, String)?> readBioLogin(String reason) async => null;
Future<void> clearBioLogin() async {}
