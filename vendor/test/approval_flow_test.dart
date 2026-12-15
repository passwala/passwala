// The new-account screens against a local copy of the vendor server:
// profile steps (100%) → send for approval → waiting → dashboard.
//
// Start the servers:  cd backend && SERVE=1 node test/e2e.mjs
// Run:  flutter test test/approval_flow_test.dart --dart-define=LIVE_E2E=true
//         --dart-define=VENDOR_API_URL=http://127.0.0.1:54342/api/vendor
// Skipped in a normal `flutter test`.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:passwala_vendor/core/api/vendor_api.dart';
import 'package:passwala_vendor/core/utils/id_validators.dart';
import 'package:passwala_vendor/features/approval/presentation/screens/vendor_approval_wait_screen.dart';
import 'package:passwala_vendor/features/approval/presentation/screens/vendor_complete_profile_screen.dart';
import 'package:passwala_vendor/features/dashboard/presentation/screens/vendor_main_dashboard_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _live = bool.fromEnvironment('LIVE_E2E');
const _shotDir = String.fromEnvironment('SHOT_DIR');

final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
);

void main() {
  setUpAll(() => HttpOverrides.global = null);

  Future<void> settle(WidgetTester tester, bool Function() done) async {
    for (var i = 0; i < 160 && !done(); i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> shot(WidgetTester tester, String name) async {
    if (_shotDir.isEmpty) return;
    await tester.pump(const Duration(milliseconds: 800));
    final boundary =
        tester.renderObject(find.byKey(const Key('shot')))
            as RenderRepaintBoundary;
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 1.5);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$_shotDir/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  }

  Widget app(Widget home) => RepaintBoundary(
    key: const Key('shot'),
    child: MaterialApp(debugShowCheckedModeBanner: false, home: home),
  );

  testWidgets('profile steps, then waiting, then the dashboard opens', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    VendorApprovalWaitScreen.pollEvery = const Duration(seconds: 1);
    final api = VendorApi.instance;
    final phone = '97${DateTime.now().millisecondsSinceEpoch % 100000000}'
        .padRight(10, '3')
        .substring(0, 10);
    String aadhaar() {
      for (var d = 0; d <= 9; d++) {
        if (IdValidators.verhoeffValid('34567890123$d')) {
          return '34567890123$d';
        }
      }
      throw StateError('none');
    }

    // Account made the way the Create account form makes it (no state).
    final reg = {
      'fullName': 'Meena Shah',
      'businessName': 'Meena Sarees',
      'vendorType': 'retailShop',
      'email': 'meena$phone@example.com',
      'aadhaarNumber': aadhaar(),
      'acceptedTerms': true,
      'address': {
        'addressLine': 'Shop 9, Ratan Pol',
        'city': 'Ahmedabad',
        'pincode': '380001',
      },
    };
    await tester.runAsync(() async {
      final r = await http.post(
        Uri.parse('${VendorApi.baseUrl}/auth/send-otp'),
        headers: {
          'Content-Type': 'application/json',
          // A fresh address each run, so the OTP limit per address is not hit.
          'X-Forwarded-For':
              '10.9.${phone.substring(6, 8)}.${phone.substring(8)}',
        },
        body: jsonEncode({
          'phone': phone,
          'purpose': 'register',
          'registration': reg,
        }),
      );
      await api.verifyOtp(
        phone,
        jsonDecode(r.body)['otp'] as String,
        registration: reg,
      );
    });

    // ---- step 1: profile at 50% (state, verified email and photo missing)
    await tester.pumpWidget(app(const VendorCompleteProfileScreen()));
    String percent() =>
        find.byKey(const Key('profile-percent')).evaluate().isEmpty
        ? ''
        : tester.widget<Text>(find.byKey(const Key('profile-percent'))).data!;
    await settle(tester, () => percent() == '50%');
    expect(percent(), '50%');
    expect(find.text('Complete 3 more steps'), findsOneWidget);
    expect(find.text('Add the state and PIN code'), findsOneWidget);
    expect(api.profile!.missingSteps, ['address', 'email', 'photo']);
    final button = find.byKey(const Key('submit-profile'));
    expect(tester.widget<ButtonStyleButton>(button).onPressed, isNull);
    expect(tester.takeException(), isNull);
    await shot(tester, 'approval_1_profile_50');

    // Fill the rest the way the step sheets do.
    await tester.runAsync(() async {
      await api.updateProfile({
        'address': {
          'addressLine': 'Shop 9, Ratan Pol',
          'city': 'Ahmedabad',
          'state': 'Gujarat',
          'pincode': '380001',
        },
      });
      final sent = await api.sendEmailCode(email: 'meena$phone@example.com');
      await api.verifyEmailCode(
        '${sent['code']}',
        email: 'meena$phone@example.com',
      );
      final logo = File('${Directory.systemTemp.path}/pw_meena.png')
        ..writeAsBytesSync(_png);
      await api.updateProfile({'photoUrl': await api.uploadPhoto(logo.path)});
    });
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(app(const VendorCompleteProfileScreen()));
    await settle(
      tester,
      () =>
          percent() == '100%' &&
          tester.widget<ButtonStyleButton>(button).onPressed != null,
    );
    expect(percent(), '100%');
    expect(find.text('Send for approval'), findsOneWidget);
    expect(tester.widget<ButtonStyleButton>(button).onPressed, isNotNull);
    await shot(tester, 'approval_2_profile_100');

    // ---- step 2: send it → waiting screen with the countdown
    await tester.tap(button);
    await settle(
      tester,
      () =>
          find.text('Passwala is checking your profile').evaluate().isNotEmpty,
    );
    expect(find.text('Passwala is checking your profile'), findsOneWidget);
    expect(find.byKey(const Key('approval-countdown')), findsOneWidget);
    expect(api.profile!.approvalState, 'pending');
    expect(tester.takeException(), isNull);
    await shot(tester, 'approval_3_waiting');

    // ---- the test server approves after 3 s: the screen notices by itself
    await settle(
      tester,
      () => find.text('You are approved!').evaluate().isNotEmpty,
    );
    expect(find.text('You are approved!'), findsOneWidget);
    await shot(tester, 'approval_4_approved');
    await tester.pump(const Duration(seconds: 2));
    await settle(
      tester,
      () => find.byType(VendorMainDashboardScreen).evaluate().isNotEmpty,
    );
    expect(find.byType(VendorMainDashboardScreen), findsOneWidget);
    await shot(tester, 'approval_5_dashboard');
    expect(api.profile!.approvedBy, 'auto');

    await tester.pumpWidget(const SizedBox());
    await tester.pump(
      const Duration(seconds: 75),
    ); // dashboard request timeouts
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
  }, skip: !_live);
}
