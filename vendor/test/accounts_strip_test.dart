// Several businesses under one login: the swipe strip shows each business with
// its status, an "add another business" card, and tapping a business switches.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:passwala_vendor/core/api/vendor_api.dart';
import 'package:passwala_vendor/features/accounts/presentation/widgets/vendor_accounts_strip.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, dynamic> _vendor(String id, String name, String type, String state) => {
  'id': id,
  'phone': '9000000001',
  'name': 'Owner',
  'businessName': name,
  'vendorType': type,
  'status': 'active',
  'profile': {'percent': 100, 'missing': []},
  'approval': {'state': state},
};

void main() {
  testWidgets('swipe strip lists the businesses and an add card', (tester) async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    final api = VendorApi.instance;
    final autoAt = DateTime.now().add(const Duration(minutes: 20)).toUtc();
    api.client = MockClient((req) async {
      final path = req.url.path;
      http.Response json(Object o) => http.Response(
        jsonEncode(o),
        200,
        headers: {'content-type': 'application/json'},
      );
      if (path.endsWith('/auth/verify-otp')) {
        return json({
          'success': true,
          'token': 't',
          'vendor': _vendor('a', 'Sunrise Events', 'event', 'approved'),
        });
      }
      if (path.endsWith('/accounts')) {
        return json({
          'success': true,
          'accounts': [
            {
              'id': 'a', 'businessName': 'Sunrise Events', 'vendorType': 'event',
              'city': 'Surat', 'isMain': true, 'isCurrent': true, 'approval': 'approved',
            },
            {
              'id': 'b', 'businessName': 'Sunrise Mart', 'vendorType': 'shop',
              'city': 'Surat', 'isMain': false, 'isCurrent': false, 'approval': 'pending',
              'autoApproveAt': autoAt.toIso8601String(),
            },
          ],
        });
      }
      return http.Response('{}', 404);
    });
    await tester.runAsync(() => api.verifyOtp('9000000001', '666666'));

    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: VendorAccountsStrip())),
    );
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('My businesses'), findsOneWidget);
    expect(find.text('Sunrise Events'), findsOneWidget);
    expect(find.textContaining('Live · Open now'), findsOneWidget);
    expect(find.text('Sunrise Mart'), findsOneWidget);
    expect(find.textContaining('Verifying'), findsOneWidget);

    // The add card is the last page: swipe to it.
    await tester.drag(find.byType(PageView), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(find.text('Add another business'), findsOneWidget);
  });
}
