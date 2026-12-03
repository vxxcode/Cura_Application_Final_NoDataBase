import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Thin wrapper around flutter_local_notifications.
/// show() returns true only if the system accepted the notification.
class Notifier {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static bool _ready = false;
  static int _id = 0;

  static Future<void> init() async {
    try {
      const settings = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      );
      await _plugin.initialize(settings);
      _ready = true;
    } catch (_) {
      _ready = false;
    }
  }

  static AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  /// Asks for the Android 13+ notification permission. Safe to call often.
  static Future<bool> requestPermission() async {
    if (!_ready) return false;
    try {
      final granted = await _android?.requestNotificationsPermission();
      return granted ?? true;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> show(String title, String body) async {
    if (!_ready) return false;
    try {
      final enabled = await _android?.areNotificationsEnabled();
      if (enabled == false) return false;
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          'cura_general',
          'Cura notifications',
          channelDescription: 'Verification codes, orders and listing updates',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      );
      await _plugin.show(_id++, title, body, details);
      return true;
    } catch (_) {
      return false;
    }
  }
}
