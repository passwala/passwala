import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:passwala_vendor/features/dashboard/presentation/screens/vendor_event_dashboard_screen.dart';
import 'package:passwala_vendor/features/settings/presentation/screens/vendor_security_privacy_screen.dart';
import 'package:passwala_vendor/features/vendor_registration/data/models/vendor_registration_draft.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Small phone with a gesture-bar inset, so bottom content must clear it.
Widget _phone(Widget home) {
  return MediaQuery(
    data: const MediaQueryData(
      size: Size(360, 640),
      padding: EdgeInsets.only(bottom: 24),
      viewPadding: EdgeInsets.only(bottom: 24),
    ),
    child: MaterialApp(home: home),
  );
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  setUp(() => SharedPreferences.setMockInitialValues({}));

  // These pages used to nest a scroll view inside the page's own scroll view,
  // so the lower part of the page could not be reached.
  testWidgets('security & privacy: the danger zone at the bottom is reachable', (
    tester,
  ) async {
    await tester.pumpWidget(_phone(const VendorSecurityPrivacyScreen()));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(
      find.text('Request Account Deactivation'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Request Account Deactivation'), findsOneWidget);
  });

  testWidgets('event hub: the sections after Tours are reachable', (
    tester,
  ) async {
    await tester.pumpWidget(
      _phone(VendorEventDashboardScreen(draft: VendorRegistrationDraft())),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(
      find.text('Event Geographic Coverage Scope'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Event Geographic Coverage Scope'), findsOneWidget);
  });
}
