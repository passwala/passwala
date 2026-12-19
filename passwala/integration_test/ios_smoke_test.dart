// Runs on a real iOS simulator (CI) or Android device: checks that the phone
// features the app depends on work on this platform, and that the app starts.
//   flutter test integration_test -d <device id>
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart' show Directionality;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:integration_test/integration_test.dart';
import 'package:passwala/main.dart' as app;
import 'package:passwala/services/google_auth_service.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

const _api = 'https://passwala-app-api.onrender.com/api/app';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('login token storage (secure storage) works', (tester) async {
    const s = FlutterSecureStorage();
    await s.write(key: 'it_token', value: 'abc123');
    expect(await s.read(key: 'it_token'), 'abc123');
    await s.delete(key: 'it_token');
    expect(await s.read(key: 'it_token'), isNull);
  });

  testWidgets('saved settings (shared preferences) work', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final p = await SharedPreferences.getInstance();
    await p.setString('it_key', 'v');
    expect(p.getString('it_key'), 'v');
  });

  testWidgets('location and notification permission checks do not crash', (
    tester,
  ) async {
    final enabled = await Geolocator.isLocationServiceEnabled();
    final perm = await Geolocator.checkPermission();
    final notif = await Permission.notification.status;
    // ignore: avoid_print
    print('location service: $enabled, permission: $perm, notifications: $notif');
  });

  testWidgets('links the app opens can be handled', (tester) async {
    expect(await canLaunchUrl(Uri.parse('https://www.google.com/maps')), isTrue);
    // tel: and upi: need a phone / a UPI app; just must not throw.
    // ignore: avoid_print
    print('tel: ${await canLaunchUrl(Uri(scheme: "tel", path: "100"))}, '
        'upi: ${await canLaunchUrl(Uri.parse("upi://pay?pa=a@b"))}');
  });

  testWidgets('Google sign-in without an iOS client id fails safely', (
    tester,
  ) async {
    if (!Platform.isIOS) return;
    final r = await GoogleAuthService().signInWithGoogle();
    expect(r['success'], isFalse);
    expect(r['notConfigured'], isTrue);
  });

  testWidgets('the live server answers (health and categories)', (tester) async {
    final h = await http
        .get(Uri.parse('$_api/health'))
        .timeout(const Duration(seconds: 90));
    expect(h.statusCode, 200);
    expect(jsonDecode(h.body)['success'], isTrue);
    final c = await http
        .get(Uri.parse('$_api/categories'))
        .timeout(const Duration(seconds: 60));
    expect(c.statusCode, 200);
  });

  testWidgets('the app starts and draws its first screen', (tester) async {
    app.main();
    await tester.pump(const Duration(seconds: 4));
    expect(tester.takeException(), isNull);
    expect(find.byType(Directionality), findsWidgets); // something was drawn
  });
}
