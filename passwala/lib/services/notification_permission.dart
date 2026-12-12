import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The phone's "allow notifications" permission (Android 13+ asks for it;
/// older phones allow it by default).
class NotificationPermission {
  static const _askedKey = 'askedNotificationPermission';

  static Future<bool> isGranted() async {
    try {
      return await Permission.notification.isGranted;
    } catch (e) {
      debugPrint('Notification permission check failed: $e');
      return false;
    }
  }

  /// Shows the system "Allow notifications?" dialog once per install.
  static Future<void> askOnce() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getBool(_askedKey) == true) return;
      await prefs.setBool(_askedKey, true);
      final status = await Permission.notification.status;
      if (status.isGranted || status.isPermanentlyDenied) return;
      await Permission.notification.request();
    } catch (e) {
      debugPrint('Notification permission request failed: $e');
    }
  }

  /// From settings: ask again, or open the app's system settings when the
  /// phone no longer shows the dialog. Returns true when allowed.
  static Future<bool> turnOn() async {
    try {
      var status = await Permission.notification.request();
      if (!status.isGranted) {
        await openAppSettings();
        status = await Permission.notification.status;
      }
      return status.isGranted;
    } catch (e) {
      debugPrint('Notification permission request failed: $e');
      return false;
    }
  }

  /// Apps cannot switch it off themselves: open the system settings.
  static Future<void> openSettings() async {
    try {
      await openAppSettings();
    } catch (_) {}
  }
}
