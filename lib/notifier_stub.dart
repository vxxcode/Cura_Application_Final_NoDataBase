/// Web stub: system notifications are not available, callers fall back to
/// in-app messages.
class Notifier {
  static Future<void> init() async {}
  static Future<bool> requestPermission() async => false;
  static Future<bool> show(String title, String body) async => false;
}
