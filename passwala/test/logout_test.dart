// Logout must work with one tap, even when the server is asleep and does
// not answer (Render free plan).
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:passwala/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('logout clears the session at once while the server hangs', () async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});

    final hung = <HttpRequest>[];
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((req) async {
      if (req.uri.path.endsWith('/auth/verify-otp')) {
        req.response
          ..headers.contentType = ContentType.json
          ..write(
            jsonEncode({
              'token': 'tok-1',
              'user': {'id': 'u1', 'phone': '9876501234', 'name': 'Tester'},
            }),
          );
        await req.response.close();
      } else {
        hung.add(req); // never answers, like a sleeping server
      }
    });
    final api = ApiService()..setBaseUrl('http://127.0.0.1:${server.port}');

    await api.verifyOtp('9876501234', '123456');
    expect(await api.isLoggedIn(), isTrue);

    final watch = Stopwatch()..start();
    await api.logout().timeout(const Duration(seconds: 3));
    watch.stop();

    expect(await api.isLoggedIn(), isFalse);
    expect(watch.elapsed, lessThan(const Duration(seconds: 2)));
    // The server is still told, in the background, with the old token.
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(hung.single.uri.path, '/api/app/auth/logout');
    expect(hung.single.headers.value('authorization'), 'Bearer tok-1');

    for (final r in hung) {
      unawaited(r.response.close());
    }
    await server.close(force: true);
  });
}
