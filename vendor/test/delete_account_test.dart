// Play Store rule: the business account can be deleted in the app, after a
// WhatsApp code.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:passwala_vendor/core/api/vendor_api.dart';
import 'package:passwala_vendor/features/onboarding/presentation/screens/vendor_welcome_screen.dart';
import 'package:passwala_vendor/features/settings/presentation/screens/vendor_delete_account_screen.dart';

void main() {
  GoogleFonts.config.allowRuntimeFetching = false;

  testWidgets('code on WhatsApp, wrong code refused, right code deletes', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final calls = <String>[];
    VendorApi.instance.client = MockClient((req) async {
      calls.add('${req.method} ${req.url.path}');
      if (req.url.path.endsWith('/me/delete/send-code')) {
        return http.Response(
          jsonEncode({'success': true, 'to': '+91 98******34'}),
          200,
        );
      }
      final otp = (jsonDecode(req.body) as Map)['otp'];
      if (otp != '123456') {
        return http.Response(
          jsonEncode({
            'success': false,
            'error': 'Incorrect code. Please try again.',
          }),
          400,
        );
      }
      return http.Response(jsonEncode({'success': true}), 200);
    });

    await tester.pumpWidget(
      const MaterialApp(home: VendorDeleteAccountScreen()),
    );
    expect(find.text('This cannot be undone'), findsOneWidget);

    await tester.tap(find.byKey(const Key('delete-send-code')));
    await tester.pumpAndSettle();
    expect(find.textContaining('+91 98******34'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('delete-code-field')),
      '111111',
    );
    await tester.tap(find.byKey(const Key('delete-confirm')));
    await tester.pumpAndSettle();
    expect(find.text('Incorrect code. Please try again.'), findsOneWidget);
    expect(find.byType(VendorWelcomeScreen), findsNothing);

    await tester.enterText(
      find.byKey(const Key('delete-code-field')),
      '123456',
    );
    await tester.tap(find.byKey(const Key('delete-confirm')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(VendorWelcomeScreen), findsOneWidget);
    expect(calls.where((c) => c == 'DELETE /api/vendor/me').length, 2);
  });
}
