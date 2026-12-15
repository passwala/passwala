// Event entry: a ticket is let in once; a second scan says "Already used".
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:passwala_vendor/core/api/vendor_api.dart';
import 'package:passwala_vendor/features/ticket_orders/presentation/screens/vendor_ticket_scan_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    VendorTicketScanScreen.useCamera = false;
  });

  testWidgets('first scan lets in, second scan is refused', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final used = <String>{};
    final sent = <String>[];
    VendorApi.instance.client = MockClient((req) async {
      final code = (jsonDecode(req.body) as Map)['code'] as String;
      sent.add('${req.url.path} $code');
      final ticket = {
        'reference': 'PW-GOOD01',
        'quantity': 2,
        'customerName': 'Asha',
        'eventTitle': 'Garba Night',
        'checkedInAt': used.contains(code) ? '2026-12-15T10:30:00Z' : null,
      };
      if (!code.endsWith('PW-GOOD01')) {
        return http.Response(
          jsonEncode({
            'success': false,
            'error': 'No ticket with this code for your events.',
            'code': 'NOT_FOUND',
          }),
          404,
        );
      }
      if (used.contains(code)) {
        return http.Response(
          jsonEncode({
            'success': false,
            'error': 'This ticket was already used.',
            'code': 'ALREADY_USED',
            'ticket': ticket,
          }),
          409,
        );
      }
      used.add(code);
      return http.Response(
        jsonEncode({
          'success': true,
          'ticket': {...ticket, 'checkedInAt': '2026-12-15T10:30:00Z'},
        }),
        200,
      );
    });

    await tester.pumpWidget(const MaterialApp(home: VendorTicketScanScreen()));
    await tester.pump();

    Future<void> check(String code) async {
      await tester.enterText(find.byKey(const Key('scan-code-field')), code);
      await tester.tap(find.byKey(const Key('scan-code-check')));
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    await check('PASSWALA-TICKET:PW-GOOD01');
    expect(find.byKey(const Key('scan-result-allowed')), findsOneWidget);
    expect(find.text('Entry allowed'), findsOneWidget);
    expect(find.text('Asha'), findsOneWidget);
    expect(find.text('2 people'), findsOneWidget);
    expect(find.text('1 in'), findsOneWidget);

    await tester.tap(find.byKey(const Key('scan-next')));
    await tester.pump();
    await check('PASSWALA-TICKET:PW-GOOD01');
    expect(find.byKey(const Key('scan-result-used')), findsOneWidget);
    expect(find.text('Already used'), findsOneWidget);
    expect(find.textContaining('Do not allow entry again'), findsOneWidget);
    expect(find.text('1 in'), findsOneWidget, reason: 'still only one let in');

    await tester.tap(find.byKey(const Key('scan-next')));
    await tester.pump();
    await check('PW-FAKE99');
    expect(find.byKey(const Key('scan-result-notFound')), findsOneWidget);

    expect(
      sent.every((s) => s.startsWith('/api/vendor/tickets/check-in')),
      isTrue,
    );
  });
}
