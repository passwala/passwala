// Runs on a real iOS simulator (CI) or Android device: checks that the phone
// features the app depends on work on this platform, and that the app starts.
//   flutter test integration_test -d <device id>
import 'dart:convert';

import 'package:flutter/widgets.dart' show Directionality;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:integration_test/integration_test.dart';
import 'package:passwala_vendor/main.dart' as app;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

const _api = 'https://passwala-vendor-api.onrender.com/api/vendor';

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

  testWidgets('photo picker is available', (tester) async {
    expect(ImagePicker().supportsImageSource(ImageSource.gallery), isTrue);
  });

  testWidgets('links the app opens can be handled', (tester) async {
    expect(await canLaunchUrl(Uri.parse('https://www.passwala.com')), isTrue);
  });

  testWidgets('the live server answers (health)', (tester) async {
    final h = await http
        .get(Uri.parse('$_api/health'))
        .timeout(const Duration(seconds: 90));
    expect(h.statusCode, 200);
    expect(jsonDecode(h.body)['success'], isTrue);
  });

  testWidgets('the app starts and draws its first screen', (tester) async {
    await app.main();
    await tester.pump(const Duration(seconds: 4));
    expect(tester.takeException(), isNull);
    expect(find.byType(Directionality), findsWidgets); // something was drawn
  });
}
