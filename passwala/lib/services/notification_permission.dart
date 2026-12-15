import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The phone's "allow notifications" permission (Android 13+ asks for it;
/// older phones allow it by default).
class NotificationPermission {
  static const _askedKey = 'askedNotificationPermission';

  static Future<bool> isGranted() async {
    try {
      if (!kIsWeb && Platform.isIOS) {
        final status = await Permission.notification.status;
        return status.isGranted || status.isProvisional;
      }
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

  /// From settings: shows the system "Allow notifications?" dialog. Only when
  /// the phone will no longer show it (blocked earlier) does it ask, inside the
  /// app, before opening the phone's settings, and then waits for the user to
  /// come back before reading the result. Returns true when allowed.
  static Future<bool> turnOn(BuildContext context) async {
    try {
      final status = await Permission.notification.request();
      if (status.isGranted || status.isProvisional) return true;
      if (!context.mounted) return false;
      final open = await _askToOpenSettings(
        context,
        'Notifications are blocked',
        'Your phone has blocked notifications for Passwala. Open phone settings, tap Notifications and turn them on.',
      );
      if (!open) return false;
      await _openSettingsAndWait();
      return await isGranted();
    } catch (e) {
      debugPrint('Notification permission request failed: $e');
      return false;
    }
  }

  /// Apps cannot switch notifications off themselves: after asking, open the
  /// phone's settings and wait for the user to return. Returns the new state.
  static Future<bool> turnOff(BuildContext context) async {
    final isIos = !kIsWeb && Platform.isIOS;
    final open = await _askToOpenSettings(
      context,
      'Turn off notifications?',
      isIos
          ? 'iPhone lets you turn off app notifications only from Settings. Open Settings now?'
          : 'Android lets you turn off app notifications only from phone settings. Open settings now?',
    );
    if (open) await _openSettingsAndWait();
    return isGranted();
  }

  static Future<bool> _askToOpenSettings(
    BuildContext context,
    String title,
    String message,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Not now'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFFF6B00),
            ),
            child: const Text('Open settings'),
          ),
        ],
      ),
    );
    return result == true;
  }

  /// Opens the app's page in phone settings and completes when the user
  /// comes back to the app (or after 2 minutes).
  static Future<void> _openSettingsAndWait() async {
    final back = Completer<void>();
    final listener = AppLifecycleListener(
      onResume: () {
        if (!back.isCompleted) back.complete();
      },
    );
    try {
      final opened = await openAppSettings();
      if (opened) {
        await back.future.timeout(const Duration(minutes: 2), onTimeout: () {});
      }
    } finally {
      listener.dispose();
    }
  }

  /// Opens the app's page in phone settings.
  static Future<void> openSettings() async {
    try {
      await openAppSettings();
    } catch (_) {}
  }
}
