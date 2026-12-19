import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Phone notifications (status bar + sound) for new orders, bookings and
/// ticket sales. Works while the app is open or in the background; a closed
/// app needs server push (Firebase), which is not set up yet.
class Notifier {
  Notifier._();
  static final Notifier instance = Notifier._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _ready = false;
  int _nextId = 1;

  static const _channel = AndroidNotificationDetails(
    'passwala_vendor_alerts',
    'Orders & bookings',
    channelDescription: 'New orders, bookings, ticket sales and payouts',
    importance: Importance.high,
    priority: Priority.high,
    icon: '@mipmap/ic_launcher',
  );

  Future<void> init() async {
    if (_ready || kIsWeb || !Platform.isAndroid) return;
    try {
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        ),
      );
      _ready = true;
    } catch (e) {
      debugPrint('notifier: init failed: $e');
    }
  }

  /// Asks Android 13+ for permission. Returns true when allowed.
  Future<bool> requestPermission() async {
    if (kIsWeb || !Platform.isAndroid) return false;
    await init();
    try {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      return await android?.requestNotificationsPermission() ?? false;
    } catch (e) {
      debugPrint('notifier: permission failed: $e');
      return false;
    }
  }

  Future<bool> get allowed async {
    if (kIsWeb || !Platform.isAndroid) return false;
    await init();
    try {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      return await android?.areNotificationsEnabled() ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> show(String title, String body) async {
    if (kIsWeb || !Platform.isAndroid) return;
    await init();
    if (!_ready) return;
    try {
      await _plugin.show(
        id: _nextId++,
        title: title,
        body: body,
        notificationDetails: const NotificationDetails(android: _channel),
      );
    } catch (e) {
      debugPrint('notifier: show failed: $e');
    }
  }
}
