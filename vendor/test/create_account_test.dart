import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:passwala_vendor/core/api/vendor_api.dart';
import 'package:passwala_vendor/core/state/vendor_session.dart';
import 'package:passwala_vendor/core/state/vendor_sync.dart';
import 'package:passwala_vendor/core/theme/vendor_theme.dart';
import 'package:passwala_vendor/core/utils/id_validators.dart';
import 'package:passwala_vendor/core/widgets/vendor_category_card.dart';
import 'package:passwala_vendor/features/authentication/presentation/screens/vendor_otp_screen.dart';
import 'package:passwala_vendor/features/authentication/presentation/screens/vendor_registration_screen.dart';
import 'package:passwala_vendor/features/dashboard/presentation/screens/vendor_main_dashboard_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

String _aadhaar() {
  for (var d = 0; d <= 9; d++) {
    if (IdValidators.verhoeffValid('23456789012$d')) return '23456789012$d';
  }
  throw StateError('none');
}

Future<void> _type(WidgetTester tester, String hint, String text) async {
  final field = find.widgetWithText(TextFormField, hint);
  // The form is long: scroll (either way) until the field is built.
  for (var i = 0; i < 30 && field.evaluate().isEmpty; i++) {
    await tester.drag(find.byType(ListView), Offset(0, i < 15 ? -300 : 300));
    await tester.pump();
  }
  await tester.ensureVisible(field);
  await tester.enterText(field, text);
  await tester.pump();
}

/// Scrolls the form (up first, then down) until [text] is on screen.
Future<Finder> _find(WidgetTester tester, String text) async {
  final f = find.text(text);
  for (var i = 0; i < 30 && f.evaluate().isEmpty; i++) {
    await tester.drag(find.byType(ListView), Offset(0, i < 15 ? 300 : -300));
    await tester.pump();
  }
  return f;
}

/// A fake vendor server: records requests and answers like the real one.
class _FakeServer {
  final requests = <http.Request>[];
  Map<String, dynamic>? sentRegistration;

  late final client = MockClient((req) async {
    requests.add(req);
    final path = req.url.path.replaceFirst(RegExp(r'^/api/vendor'), '');
    final body = req.body.isEmpty ? <String, dynamic>{} : jsonDecode(req.body);
    Map<String, dynamic> out;
    switch ('${req.method} $path') {
      case 'POST /auth/send-otp':
        sentRegistration = body['registration'] as Map<String, dynamic>?;
        out = {'message': 'OTP sent'};
        break;
      case 'POST /auth/verify-otp':
        if (body['otp'] != '123456') {
          return http.Response(
            jsonEncode({'error': 'That code is not right. Please try again.'}),
            400,
          );
        }
        out = {
          'token': 'test-token',
          'isNewVendor': true,
          'vendor': {
            'id': 'v1',
            'phone': '9876501234',
            'name': 'Karan Patel',
            'businessName': 'Patel AC Repair',
            'vendorType': 'service',
            'status': 'active',
          },
        };
        break;
      case 'GET /shops':
        out = {'shops': []};
        break;
      case 'GET /services':
        out = {'services': []};
        break;
      case 'GET /events':
        out = {'events': []};
        break;
      case 'GET /orders':
        out = {'orders': []};
        break;
      case 'GET /dashboard':
        out = {
          'dashboard': {
            'ordersToday': 2,
            'earnedToday': 450,
            'activeOrders': 1,
          },
        };
        break;
      default:
        out = {};
    }
    return http.Response(
      jsonEncode(out),
      200,
      headers: {'content-type': 'application/json'},
    );
  });
}

void main() {
  GoogleFonts.config.allowRuntimeFetching = false;

  late _FakeServer server;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    server = _FakeServer();
    VendorApi.instance.client = server.client;
  });

  tearDown(() => VendorApi.instance.clearSession());

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    VendorSession.instance.selectedType = VendorCategoryType.localServices;
    await tester.pumpWidget(
      MaterialApp(
        theme: VendorTheme.lightTheme,
        home: const VendorRegistrationScreen(),
      ),
    );
    await tester.pump();
  }

  testWidgets(
    'starts with the type picked on the first screen, no number filled',
    (tester) async {
      await open(tester);
      expect(find.text('Business / service name'), findsOneWidget);
      final mobile = tester.widget<TextFormField>(
        find.widgetWithText(TextFormField, '10-digit mobile number'),
      );
      expect(mobile.controller!.text, isEmpty);
    },
  );

  testWidgets(
    'bad Aadhaar and GST are refused; good details are sent to the server, '
    'the OTP is checked there and the dashboard opens',
    (tester) async {
      await open(tester);
      await _type(tester, 'As on your Aadhaar', 'Karan Patel');
      await _type(tester, '10-digit mobile number', '9876501234');
      await _type(tester, 'Your business name', 'Patel AC Repair');
      await _type(
        tester,
        '15 characters, e.g. 24ABCDE1234F1Z5',
        '27aapfu0939f1za',
      );
      await _type(tester, '1234 5678 9012', '234567890123');
      await _type(
        tester,
        'e.g. Shop 4, Sahjanand Complex, CG Road',
        'Shop 7, Vastrapur Market',
      );
      await _type(tester, 'e.g. Ahmedabad', 'Ahmedabad');
      await _type(tester, '6-digit PIN code', '012345');

      await tester.tap(find.text('Create account').last);
      await tester.pump();
      expect(
        await _find(tester, 'This GST number is not valid'),
        findsOneWidget,
      );
      expect(
        await _find(tester, 'PIN codes do not start with 0'),
        findsOneWidget,
      );
      expect(find.byType(VendorOtpScreen), findsNothing);

      await _type(
        tester,
        '15 characters, e.g. 24ABCDE1234F1Z5',
        '27AAPFU0939F1ZV',
      );
      await _type(tester, '1234 5678 9012', _aadhaar());
      await _type(tester, '6-digit PIN code', '380015');
      await tester.tap(find.text('Create account').last);
      await tester.pump();
      // Terms not ticked yet: nothing goes to the server.
      expect(find.byType(VendorOtpScreen), findsNothing);
      expect(server.requests, isEmpty);

      await tester.ensureVisible(find.byType(Checkbox));
      await tester.tap(find.byType(Checkbox));
      await tester.pump();
      await tester.tap(find.text('Create account').last);
      await tester.pumpAndSettle();
      expect(find.byType(VendorOtpScreen), findsOneWidget);
      expect(find.textContaining('+91 98765 01234'), findsOneWidget);

      // The details reached the server with the right type and numbers.
      final reg = server.sentRegistration!;
      expect(reg['fullName'], 'Karan Patel');
      expect(reg['businessName'], 'Patel AC Repair');
      expect(reg['gstNumber'], '27AAPFU0939F1ZV');
      expect(reg['aadhaarNumber'], _aadhaar());
      expect(reg['acceptedTerms'], true);
      expect(reg['address'], {
        'addressLine': 'Shop 7, Vastrapur Market',
        'city': 'Ahmedabad',
        'state': 'Gujarat',
        'pincode': '380015',
      });

      // Empty code is refused on the phone.
      await tester.tap(find.text('Verify'));
      await tester.pump();
      expect(find.text('Enter the 6-digit code'), findsOneWidget);

      // A wrong code: the server's message is shown, we stay on OTP.
      final boxes = find.byType(TextField);
      for (var i = 0; i < 6; i++) {
        await tester.enterText(boxes.at(i), '9');
      }
      await tester.tap(find.text('Verify'));
      await tester.pumpAndSettle();
      expect(
        find.text('That code is not right. Please try again.'),
        findsOneWidget,
      );
      expect(find.byType(VendorMainDashboardScreen), findsNothing);
      ScaffoldMessenger.of(
        tester.element(find.byType(VendorOtpScreen)),
      ).removeCurrentSnackBar();
      await tester.pumpAndSettle();

      for (var i = 0; i < 6; i++) {
        await tester.enterText(boxes.at(i), '${i + 1}');
      }
      await tester.tap(find.text('Verify'));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(VendorMainDashboardScreen), findsOneWidget);
      expect(find.text('Add a service'), findsOneWidget);
      expect(find.text('Patel AC Repair'), findsWidgets);
      expect(VendorApi.instance.isLoggedIn, isTrue);
      // Today's numbers come from the server.
      expect(find.text('₹450'), findsOneWidget);

      // The dashboard watches for new orders on a timer; stop it.
      VendorSync.instance.reset();
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 70));
    },
  );
}
