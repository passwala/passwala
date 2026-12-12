// Email login + Profile against the local test backend:
//   SERVE=1 POSTGREST_BIN=... node backend/test/e2e.mjs
//   flutter test test/auth_profile_test.dart --dart-define=API_BASE_URL=http://127.0.0.1:54332
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:passwala/constants/feature_flags.dart';
import 'package:passwala/screens/email_verify_screen.dart';
import 'package:passwala/screens/login_screen.dart';
import 'package:passwala/screens/sign_up_screen.dart';
import 'package:passwala/screens/profile_screen.dart';
import 'package:passwala/services/api_service.dart';

const _api = String.fromEnvironment('API_BASE_URL');

/// Makes a real account (WhatsApp OTP, mock provider) and returns its token.
Future<String> _newAccount(String phone, {String? email}) async {
  Future<Map<String, dynamic>> post(String path, Map body, [String? t]) async {
    final r = await http.post(
      Uri.parse('$_api/api/app$path'),
      headers: {
        'content-type': 'application/json',
        'x-forwarded-for': '10.7.7.${phone.substring(8)}',
        'authorization': ?(t == null ? null : 'Bearer $t'),
      },
      body: jsonEncode(body),
    );
    return jsonDecode(r.body) as Map<String, dynamic>;
  }

  final sent = await post('/auth/send-otp', {'phone': phone});
  final login = await post('/auth/verify-otp', {
    'phone': phone,
    'otp': sent['otp'],
    'fullName': 'Test User',
  });
  final token = login['token'] as String;
  if (email != null) {
    final r = await http.patch(
      Uri.parse('$_api/api/app/me'),
      headers: {
        'content-type': 'application/json',
        'authorization': 'Bearer $token',
      },
      body: jsonEncode({'email': email}),
    );
    expect(r.statusCode, 200);
  }
  return token;
}

Future<void> _settle(WidgetTester tester, bool Function() done) async {
  await tester.runAsync(() async {
    for (var i = 0; i < 60 && !done(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 150));
      await tester.pump();
    }
  });
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  setUpAll(() => HttpOverrides.global = null);
  setUp(() {
    SharedPreferences.setMockInitialValues({'hasSeenOnboarding': true});
    FlutterSecureStorage.setMockInitialValues({});
  });

  testWidgets('Email login needs a real account and the right password', (
    tester,
  ) async {
    final stamp = DateTime.now().millisecondsSinceEpoch % 100000000;
    final phone = '9${stamp.toString().padLeft(9, '0')}';
    final email = 'e$stamp@example.com';
    final token = await tester.runAsync(() => _newAccount(phone, email: email));
    tester.view.physicalSize = const Size(1080, 2340); // 360 x 780 phone
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Continue with Google'), findsNothing);
    expect(FeatureFlags.showGoogleLogin, isFalse);

    await tester.tap(find.text('Email Login'));
    await tester.pumpAndSettle();
    final emailField = find.widgetWithText(
      TextFormField,
      'Enter your email address',
    );
    final passField = find.widgetWithText(TextFormField, 'Enter your password');
    final loginBtn = find.text('Login').last;

    Future<void> tryLogin(String e, String p) async {
      await tester.enterText(emailField, e);
      await tester.enterText(passField, p);
      await tester.ensureVisible(loginBtn);
      await tester.tap(loginBtn);
      await _settle(tester, () => find.byType(SnackBar).evaluate().isNotEmpty);
    }

    // 1. No account with this email: not logged in, offered Sign Up.
    await tryLogin('nobody$stamp@example.com', 'Anything123');
    expect(find.textContaining('create an account first'), findsOneWidget);
    expect(find.widgetWithText(SnackBarAction, 'Sign Up'), findsOneWidget);
    expect(
      await tester.runAsync(() => ApiService().hasServerSession()),
      isFalse,
    );
    ScaffoldMessenger.of(tester.element(loginBtn)).removeCurrentSnackBar();
    await tester.pump();

    // 2. Account exists but the email is not verified.
    await tryLogin(email, 'Anything123');
    expect(find.textContaining('not verified'), findsOneWidget);
    ScaffoldMessenger.of(tester.element(loginBtn)).removeCurrentSnackBar();
    await tester.pump();

    // Verify the email with the mailed code (test server returns it).
    await tester.runAsync(() async {
      final h = {
        'content-type': 'application/json',
        'authorization': 'Bearer $token',
      };
      final sent = await http.post(
        Uri.parse('$_api/api/app/me/email/send-code'),
        headers: {...h, 'x-forwarded-for': '10.4.4.${stamp % 200}'},
      );
      final code = (jsonDecode(sent.body) as Map)['code'];
      final ok = await http.post(
        Uri.parse('$_api/api/app/me/email/verify'),
        headers: h,
        body: jsonEncode({'code': code}),
      );
      expect(ok.statusCode, 200, reason: ok.body);
    });

    // 3. Verified, but no password set yet.
    await tryLogin(email, 'Anything123');
    expect(find.textContaining('no password yet'), findsOneWidget);
    ScaffoldMessenger.of(tester.element(loginBtn)).removeCurrentSnackBar();
    await tester.pump();

    // Set a password the way Profile does.
    await tester.runAsync(() async {
      final r = await http.post(
        Uri.parse('$_api/api/app/me/password'),
        headers: {
          'content-type': 'application/json',
          'authorization': 'Bearer $token',
        },
        body: jsonEncode({'password': 'Secret123'}),
      );
      expect(r.statusCode, 200);
    });

    // 3. Wrong password.
    await tryLogin(email, 'Wrong1234');
    expect(find.text('Incorrect password.'), findsOneWidget);
    expect(
      await tester.runAsync(() => ApiService().hasServerSession()),
      isFalse,
    );
    ScaffoldMessenger.of(tester.element(loginBtn)).removeCurrentSnackBar();
    await tester.pump();

    // 4. Right password: real server session.
    await tryLogin(email, 'Secret123');
    expect(find.textContaining('Welcome back'), findsOneWidget);
    expect(
      await tester.runAsync(() => ApiService().hasServerSession()),
      isTrue,
    );
    final me = await tester.runAsync(() => ApiService().refreshProfile());
    expect(me?['email'], email);
    await tester.pumpWidget(const SizedBox()); // leave Home
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('Profile: one Edit button, password can be set', (tester) async {
    final stamp = (DateTime.now().millisecondsSinceEpoch + 7) % 100000000;
    final phone = '8${stamp.toString().padLeft(9, '0')}';
    final email = 'p$stamp@example.com';
    await tester.runAsync(() async {
      // Log the app in through the real OTP flow.
      final r = await http.post(
        Uri.parse('$_api/api/app/auth/send-otp'),
        headers: {
          'content-type': 'application/json',
          'x-forwarded-for': '10.6.6.6',
        },
        body: jsonEncode({'phone': phone}),
      );
      final otp = (jsonDecode(r.body) as Map)['otp'] as String;
      final ok = await ApiService().verifyOtp(phone, otp, fullName: 'Pro File');
      expect(ok['success'], isTrue);
      await ApiService().updateProfile(email: email);
    });

    await tester.pumpWidget(const MaterialApp(home: ProfileScreen()));
    await _settle(tester, () => find.text(email).evaluate().isNotEmpty);
    expect(find.text('Edit Profile'), findsOneWidget);
    expect(
      find.text('Edit'),
      findsNothing,
    ); // the second, duplicate one is gone

    expect(find.text('Not verified · Verify now'), findsOneWidget);

    // Set Password opens straight away, even before the email is verified
    // (email login itself still waits for verification).
    final setPw = find.text('Set Password');
    await tester.scrollUntilVisible(
      setPw,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(setPw);
    await _settle(
      tester,
      () => find.byKey(const Key('new_password')).evaluate().isNotEmpty,
    );
    expect(find.byType(EmailVerifyScreen), findsNothing);
    expect(find.byKey(const Key('new_password')), findsOneWidget);
    expect(find.textContaining('Verify this email'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('new_password')), 'short');
    await tester.enterText(find.byKey(const Key('confirm_password')), 'short');
    await tester.tap(find.text('Save Password'));
    await tester.pump();
    expect(find.textContaining('at least 8 characters'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('new_password')), 'Strong123');
    await tester.enterText(
      find.byKey(const Key('confirm_password')),
      'Strong123',
    );
    await tester.tap(find.text('Save Password'));
    await _settle(
      tester,
      () => find.text('Change Password').evaluate().isNotEmpty,
    );
    expect(find.text('Change Password'), findsOneWidget);
    expect(find.textContaining('Verify your email to log in'), findsOneWidget);

    // Not verified yet: email login is refused.
    final early = await tester.runAsync(
      () => ApiService().loginWithEmail(email, 'Strong123'),
    );
    expect(early?['success'], isFalse);

    // Verify the email (code arrives by mail; the test server returns it).
    ScaffoldMessenger.of(
      tester.element(find.byType(ProfileScreen)),
    ).removeCurrentSnackBar();
    await tester.pump();
    final verifyNow = find.text('Not verified · Verify now');
    await tester.ensureVisible(verifyNow);
    await tester.pumpAndSettle();
    await tester.tap(verifyNow);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(EmailVerifyScreen), findsOneWidget);
    await _settle(tester, () {
      final f = find.byKey(const Key('email_code'));
      return f.evaluate().isNotEmpty &&
          (tester.widget<TextField>(f).controller?.text.length ?? 0) == 6;
    });
    await tester.tap(find.byKey(const Key('email_verify_button')));
    await _settle(tester, () => find.text('Verified').evaluate().isNotEmpty);
    expect(find.text('Verified'), findsOneWidget);

    final login = await tester.runAsync(
      () => ApiService().loginWithEmail(email, 'Strong123'),
    );
    expect(login?['success'], isTrue);
    expect(tester.takeException(), isNull);
    // Leave the screen and let its timers (snack bars, the 70 s request
    // timeout of the profile refresh after verifying) run out.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 75));
  });

  testWidgets(
    'Sign Up: shows the real number, verifies phone + email, sets password',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final stamp = (DateTime.now().millisecondsSinceEpoch + 13) % 100000000;
      final phone = '7${stamp.toString().padLeft(9, '0')}';
      final email = 's$stamp@example.com';

      await tester.pumpWidget(const MaterialApp(home: SignUpScreen()));
      await tester.pumpAndSettle();
      Future<void> type(String hint, String text) async {
        final f = find.widgetWithText(TextFormField, hint);
        await tester.ensureVisible(f);
        await tester.enterText(f, text);
      }

      await type('Enter your full name', 'Sign Up Test');
      await type('Enter your email address', email);
      await type('Enter your mobile number', phone);
      await type('Create a password', 'Signup123');
      await type('Confirm your password', 'Signup123');
      final terms = find.byType(Checkbox);
      await tester.ensureVisible(terms);
      await tester.tap(terms);
      final create = find.text('Create Account').last;
      await tester.ensureVisible(create);
      await tester.tap(create);
      await _settle(
        tester,
        () => find.text('Verify & Continue').evaluate().isNotEmpty,
      );

      // The screen shows exactly the number that was typed.
      final shown = '+91 ${phone.substring(0, 5)} ${phone.substring(5)}';
      expect(find.textContaining(shown, findRichText: true), findsWidgets);
      expect(find.textContaining('+91 91', findRichText: true), findsNothing);

      await tester.tap(find.text('Verify & Continue'));
      await _settle(
        tester,
        () => find.byType(EmailVerifyScreen).evaluate().isNotEmpty,
      );
      expect(find.textContaining(email, findRichText: true), findsOneWidget);
      await _settle(tester, () {
        final f = find.byKey(const Key('email_code'));
        return f.evaluate().isNotEmpty &&
            (tester.widget<TextField>(f).controller?.text.length ?? 0) == 6;
      });
      await tester.tap(find.byKey(const Key('email_verify_button')));
      await _settle(
        tester,
        () => find.byType(EmailVerifyScreen).evaluate().isEmpty,
      );

      final me = await tester.runAsync(() => ApiService().refreshProfile());
      expect(me?['phone'], phone);
      expect(me?['email'], email);
      expect(me?['emailVerified'], isTrue);
      expect(me?['hasPassword'], isTrue);
      final login = await tester.runAsync(
        () => ApiService().loginWithEmail(email, 'Signup123'),
      );
      expect(login?['success'], isTrue);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 3));
    },
  );
}
