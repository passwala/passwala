import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:passwala_vendor/core/state/vendor_session.dart';
import 'package:passwala_vendor/core/theme/vendor_theme.dart';
import 'package:passwala_vendor/core/utils/id_validators.dart';
import 'package:passwala_vendor/core/widgets/vendor_category_card.dart';
import 'package:passwala_vendor/features/authentication/presentation/screens/vendor_otp_screen.dart';
import 'package:passwala_vendor/features/authentication/presentation/screens/vendor_registration_screen.dart';
import 'package:passwala_vendor/features/dashboard/presentation/screens/vendor_main_dashboard_screen.dart';

String _aadhaar() {
  for (var d = 0; d <= 9; d++) {
    if (IdValidators.verhoeffValid('23456789012$d')) return '23456789012$d';
  }
  throw StateError('none');
}

Future<void> _type(WidgetTester tester, String hint, String text) async {
  final field = find.widgetWithText(TextFormField, hint);
  await tester.ensureVisible(field);
  await tester.enterText(field, text);
  await tester.pump();
}

void main() {
  GoogleFonts.config.allowRuntimeFetching = false;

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

  testWidgets('starts with the type picked on the first screen, no number filled',
      (tester) async {
    await open(tester);
    expect(find.text('Business / service name'), findsOneWidget);
    final mobile = tester.widget<TextFormField>(
      find.widgetWithText(TextFormField, '10-digit mobile number'),
    );
    expect(mobile.controller!.text, isEmpty);
  });

  testWidgets('bad Aadhaar and GST are refused, good details go to OTP then dashboard',
      (tester) async {
    await open(tester);
    await _type(tester, 'As on your Aadhaar', 'Karan Patel');
    await _type(tester, '10-digit mobile number', '9876501234');
    await _type(tester, 'e.g. Patel AC Repair', 'Patel AC Repair');
    await _type(tester, '15 characters, e.g. 24ABCDE1234F1Z5', '27aapfu0939f1za');
    await _type(tester, '1234 5678 9012', '234567890123');

    await tester.tap(find.text('Create account').last);
    await tester.pump();
    expect(find.text('This GST number is not valid'), findsOneWidget);
    expect(find.byType(VendorOtpScreen), findsNothing);

    await _type(tester, '15 characters, e.g. 24ABCDE1234F1Z5', '27AAPFU0939F1ZV');
    await _type(tester, '1234 5678 9012', _aadhaar());
    await tester.tap(find.text('Create account').last);
    await tester.pump();
    // Terms not ticked yet.
    expect(find.byType(VendorOtpScreen), findsNothing);

    await tester.ensureVisible(find.byType(Checkbox));
    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    await tester.tap(find.text('Create account').last);
    await tester.pumpAndSettle();
    expect(find.byType(VendorOtpScreen), findsOneWidget);
    expect(find.textContaining('+91 98765 01234'), findsOneWidget);

    // Empty code is refused.
    await tester.tap(find.text('Verify'));
    await tester.pump();
    expect(find.text('Enter the 6-digit code'), findsOneWidget);

    final boxes = find.byType(TextField);
    for (var i = 0; i < 6; i++) {
      await tester.enterText(boxes.at(i), '${i + 1}');
    }
    await tester.tap(find.text('Verify'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(VendorMainDashboardScreen), findsOneWidget);
    expect(find.text('Add a service'), findsOneWidget);
    expect(find.text('Patel AC Repair'), findsWidgets);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 40));
  });
}
