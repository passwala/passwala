// Draws every main screen at several Android phone sizes and font-size
// settings, and reports each screen that overflows or throws, so layouts that
// do not fit a real phone are found without owning that phone.
//   flutter test test/device_matrix_test.dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:passwala_vendor/core/theme/vendor_theme.dart';
import 'package:passwala_vendor/core/widgets/app_text_scale.dart';
import 'package:passwala_vendor/features/vendor_registration/data/models/vendor_registration_draft.dart';
import 'package:passwala_vendor/features/onboarding/presentation/screens/vendor_splash_screen.dart';
import 'package:passwala_vendor/features/onboarding/presentation/screens/vendor_welcome_screen.dart';
import 'package:passwala_vendor/features/onboarding/presentation/screens/vendor_get_started_screen.dart';
import 'package:passwala_vendor/features/onboarding/presentation/screens/vendor_introduction_screen.dart';
import 'package:passwala_vendor/features/onboarding/presentation/screens/vendor_benefits_screen.dart';
import 'package:passwala_vendor/features/authentication/presentation/screens/vendor_login_screen.dart';
import 'package:passwala_vendor/features/authentication/presentation/screens/vendor_phone_login_screen.dart';
import 'package:passwala_vendor/features/vendor_registration/presentation/screens/vendor_type_screen.dart';
import 'package:passwala_vendor/features/vendor_registration/presentation/screens/business_category_screen.dart';
import 'package:passwala_vendor/features/dashboard/presentation/screens/vendor_main_dashboard_screen.dart';
import 'package:passwala_vendor/features/dashboard/presentation/screens/vendor_shop_dashboard_screen.dart';
import 'package:passwala_vendor/features/product_catalog/presentation/screens/vendor_product_catalog_screen.dart';
import 'package:passwala_vendor/features/product_catalog/presentation/screens/vendor_add_product_screen.dart';
import 'package:passwala_vendor/features/orders/presentation/screens/vendor_orders_screen.dart';
import 'package:passwala_vendor/features/account/presentation/screens/vendor_account_screen.dart';
import 'package:passwala_vendor/features/account/presentation/screens/vendor_edit_profile_screen.dart';
import 'package:passwala_vendor/features/authentication/presentation/screens/vendor_registration_screen.dart';
import 'package:passwala_vendor/features/authentication/presentation/screens/vendor_otp_screen.dart';
import 'package:passwala_vendor/core/widgets/vendor_category_card.dart';
import 'package:passwala_vendor/features/events/presentation/screens/vendor_create_event_screen.dart';
import 'package:passwala_vendor/features/services/presentation/screens/vendor_add_service_screen.dart';
import 'package:passwala_vendor/features/offers/presentation/screens/vendor_create_offer_screen.dart';
import 'package:passwala_vendor/features/vendor_registration/presentation/screens/vendor_business_information_screen.dart';
import 'package:passwala_vendor/features/finance/presentation/screens/vendor_earnings_screen.dart';
import 'package:passwala_vendor/features/team/presentation/screens/vendor_team_members_screen.dart';
import 'package:passwala_vendor/features/ticket_orders/presentation/screens/vendor_ticket_orders_screen.dart';
import 'package:passwala_vendor/features/appointments/presentation/screens/vendor_appointments_screen.dart';
import 'package:passwala_vendor/features/inventory/presentation/screens/vendor_inventory_screen.dart';
import 'package:passwala_vendor/features/analytics/presentation/screens/vendor_analytics_overview_screen.dart';
import 'package:passwala_vendor/features/reviews/presentation/screens/vendor_reviews_screen.dart';
import 'package:passwala_vendor/features/offers/presentation/screens/vendor_offers_screen.dart';
import 'package:passwala_vendor/features/events/presentation/screens/vendor_events_screen.dart';
import 'package:passwala_vendor/features/tours/presentation/screens/vendor_tours_screen.dart';
import 'package:passwala_vendor/features/attendees/presentation/screens/vendor_attendees_screen.dart';
import 'package:passwala_vendor/features/finance/presentation/screens/vendor_transactions_screen.dart';
import 'package:passwala_vendor/features/finance/presentation/screens/vendor_payout_methods_screen.dart';
import 'package:passwala_vendor/features/dashboard/presentation/screens/vendor_activity_screen.dart';
import 'package:passwala_vendor/features/dashboard/presentation/screens/vendor_event_dashboard_screen.dart';
import 'package:passwala_vendor/features/dashboard/presentation/screens/vendor_service_dashboard_screen.dart';
import 'package:passwala_vendor/features/communications/presentation/screens/vendor_inbox_screen.dart';
import 'package:passwala_vendor/features/dashboard/presentation/screens/vendor_business_overview_screen.dart';
import 'package:passwala_vendor/features/approval/presentation/screens/vendor_complete_profile_screen.dart';
import 'package:passwala_vendor/features/approval/presentation/screens/vendor_approval_wait_screen.dart';
import 'package:passwala_vendor/features/accounts/presentation/screens/vendor_add_business_screen.dart';

// Logical size, pixel ratio: small, common and big Android phones.
const _phones = <String, (double, double, double)>{
  'small 320x640': (320, 640, 2.0),
  'compact 360x640': (360, 640, 3.0),
  'common 360x800': (360, 800, 3.0),
  'tall 393x873': (393, 873, 2.75),
  'big 412x915': (412, 915, 2.6),
};
const _textScales = [1.0, 1.15, 1.3, 1.6];

Future<void> _loadFonts() async {
  const weights = {
    'Regular': FontWeight.w400, 'Medium': FontWeight.w500, 'SemiBold': FontWeight.w600,
    'Bold': FontWeight.w700, 'ExtraBold': FontWeight.w800, 'Black': FontWeight.w900, 'Light': FontWeight.w300,
  };
  for (final e in weights.entries) {
    final bytes = File('assets/fonts/Poppins-${e.key}.ttf').readAsBytesSync();
    final w = e.value.value;
    for (final family in ['Poppins', 'Poppins_$w', 'Poppins_regular']) {
      await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    }
  }
}

void main() {
  GoogleFonts.config.allowRuntimeFetching = false;
  setUpAll(_loadFonts);

  final draft = VendorRegistrationDraft()
    ..businessName = 'Shree Krishna General Store'
    ..ownerLegalName = 'Karan Patel'
    ..businessCategory = 'Grocery';

  final screens = <String, Widget Function()>{
    '01_splash': () => const VendorSplashScreen(),
    '02_welcome': () => const VendorWelcomeScreen(),
    '03_get_started': () => const VendorGetStartedScreen(),
    '04_introduction': () => const VendorIntroductionScreen(),
    '05_benefits': () => const VendorBenefitsScreen(),
    '06_login': () => const VendorLoginScreen(),
    '07_phone_login': () => const VendorPhoneLoginScreen(),
    '08_vendor_type': () => VendorTypeScreen(draft: draft),
    '09_business_category': () => BusinessCategoryScreen(draft: draft),
    '10_main_dashboard': () => VendorMainDashboardScreen(draft: draft),
    '11_shop_dashboard': () => VendorShopDashboardScreen(draft: draft),
    '12_products': () => VendorProductCatalogScreen(draft: draft),
    '13_add_product': () => VendorAddProductScreen(draft: draft),
    '14_orders': () => VendorOrdersScreen(draft: draft),
    '15_account': () => VendorAccountScreen(draft: draft),
    '16_create_event': () => VendorCreateEventScreen(draft: draft),
    '17_add_service': () => VendorAddServiceScreen(draft: draft),
    '18_create_offer': () => const VendorCreateOfferScreen(),
    '19_business_info': () => VendorBusinessInformationScreen(draft: draft),
    '20_create_account': () => const VendorRegistrationScreen(),
    '21_otp': () => const VendorOtpScreen(
      flow: VendorOtpFlow.registration,
      mobileNumber: '9876501234',
    ),
    '22_dashboard_service': () => VendorMainDashboardScreen(
      draft: VendorRegistrationDraft(
        vendorType: VendorCategoryType.localServices,
        businessName: 'Patel AC Repair',
      ),
    ),
    '23_dashboard_event': () => VendorMainDashboardScreen(
      draft: VendorRegistrationDraft(
        vendorType: VendorCategoryType.eventOrganizer,
        businessName: 'Rangtaali Events',
      ),
    ),
    '24_edit_profile': () => VendorEditProfileScreen(draft: draft),
    '30_earnings': () => const VendorEarningsScreen(),
    '31_team': () => const VendorTeamMembersScreen(),
    '32_ticket_orders': () => const VendorTicketOrdersScreen(),
    '33_appointments': () => const VendorAppointmentsScreen(),
    '34_inventory': () => const VendorInventoryScreen(),
    '35_analytics': () => const VendorAnalyticsOverviewScreen(),
    '36_reviews': () => const VendorReviewsScreen(),
    '37_offers': () => const VendorOffersScreen(),
    '38_events': () => const VendorEventsScreen(),
    '39_tours': () => const VendorToursScreen(),
    '40_attendees': () => const VendorAttendeesScreen(),
    '41_transactions': () => const VendorTransactionsScreen(),
    '42_payout_methods': () => const VendorPayoutMethodsScreen(),
    '43_activity': () => VendorActivityScreen(draft: draft),
    '44_event_dashboard': () => VendorEventDashboardScreen(draft: draft),
    '45_service_dashboard': () => VendorServiceDashboardScreen(draft: draft),
    '46_inbox': () => const VendorInboxScreen(),
    '47_business_overview': () => VendorBusinessOverviewScreen(draft: draft),
    '48_complete_profile': () => const VendorCompleteProfileScreen(),
    '49_approval_wait': () => const VendorApprovalWaitScreen(),
    '50_add_business': () => const VendorAddBusinessScreen(),
  };

  final problems = <String>[];

  for (final entry in screens.entries) {
    testWidgets('fits: ${entry.key}', (tester) async {
      for (final phone in _phones.entries) {
        for (final scale in _textScales) {
          final (w, h, dpr) = phone.value;
          tester.view.physicalSize = Size(w * dpr, h * dpr);
          tester.view.devicePixelRatio = dpr;
          final errors = <String>[];
          final old = FlutterError.onError;
          FlutterError.onError = (d) {
            final full = d.toString();
            final where = RegExp(r'(lib/[A-Za-z0-9_/]+\.dart:\d+)').firstMatch(full.replaceAll('%5C', '/').replaceAll('\\', '/'));
            errors.add('${d.exceptionAsString().split('\n').first} [${where?.group(1) ?? 'unknown'}]');
          };
          try {
            await tester.pumpWidget(
              MediaQuery(
                data: MediaQueryData(
                  size: Size(w, h),
                  devicePixelRatio: dpr,
                  textScaler: TextScaler.linear(scale),
                  padding: const EdgeInsets.only(top: 28, bottom: 16),
                ),
                child: MaterialApp(
                  debugShowCheckedModeBanner: false,
                  theme: VendorTheme.lightTheme,
                  builder: clampTextScale,
                  home: entry.value(),
                ),
              ),
            );
            await tester.pump(const Duration(milliseconds: 700));
            await tester.pump(const Duration(milliseconds: 700));
          } catch (e) {
            errors.add('$e'.split('\n').first);
          } finally {
            FlutterError.onError = old;
          }
          final taken = tester.takeException();
          if (taken != null) errors.add('$taken'.split('\n').first);
          if (errors.isNotEmpty) {
            problems.add('${entry.key} @ ${phone.key}, text x$scale: ${errors.toSet().join(' | ')}');
          }
          await tester.pumpWidget(const SizedBox());
          await tester.pump(const Duration(seconds: 10));
        }
      }
      tester.view.reset();
    });
  }

  tearDownAll(() {
    final out = StringBuffer('${problems.length} problem(s)\n');
    for (final p in problems) {
      out.writeln(p);
    }
    File('device_matrix_report.txt').writeAsStringSync(out.toString());
  });
}
