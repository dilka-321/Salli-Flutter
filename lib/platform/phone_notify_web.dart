import '../core/store.dart';

/// Web: phone notification-panel reminders are not available in the browser; the in-app bell list still works.
class PhoneNotify {
  PhoneNotify._();
  static final PhoneNotify I = PhoneNotify._();
  Future<void> start(AppStore s) async {}
}
