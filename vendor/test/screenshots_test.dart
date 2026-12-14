// Renders the main screens to PNG files so the design can be reviewed:
//   flutter test test/screenshots_test.dart --dart-define=SHOTS_DIR=<folder>
// Without SHOTS_DIR it only checks that every screen builds without errors.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:passwala_vendor/core/theme/vendor_theme.dart';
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

const _dir = String.fromEnvironment('SHOTS_DIR');

Future<void> _loadFonts() async {
  const weights = {
    'Regular': FontWeight.w400,
    'Medium': FontWeight.w500,
    'SemiBold': FontWeight.w600,
    'Bold': FontWeight.w700,
    'ExtraBold': FontWeight.w800,
    'Black': FontWeight.w900,
    'Light': FontWeight.w300,
  };
  for (final e in weights.entries) {
    final bytes = File('assets/fonts/Poppins-${e.key}.ttf').readAsBytesSync();
    // google_fonts registers each weight as its own family name.
    final w = e.value.value;
    for (final family in ['Poppins', 'Poppins_$w', 'Poppins_regular']) {
      await (FontLoader(
        family,
      )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    }
  }
  final roboto = File(
    '${Platform.environment['FLUTTER_ROOT'] ?? ''}/bin/cache/artifacts/material_fonts/Roboto-Regular.ttf',
  );
  if (roboto.existsSync()) {
    await (FontLoader('Roboto')..addFont(
          Future.value(ByteData.sublistView(roboto.readAsBytesSync())),
        ))
        .load();
  }
  final icons = File(
    '${Platform.environment['FLUTTER_ROOT'] ?? ''}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
  if (icons.existsSync()) {
    await (FontLoader(
          'MaterialIcons',
        )..addFont(Future.value(ByteData.sublistView(icons.readAsBytesSync()))))
        .load();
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
  };

  for (final entry in screens.entries) {
    testWidgets(entry.key, (tester) async {
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final key = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: VendorTheme.lightTheme,
            home: entry.value(),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 600));
      // Let asset images decode.
      await tester.runAsync(() async {
        for (final e in find.byType(Image).evaluate()) {
          final img = e.widget as Image;
          await precacheImage(img.image, e);
        }
      });
      await tester.pump(const Duration(milliseconds: 600));
      expect(tester.takeException(), isNull);

      if (_dir.isNotEmpty) {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: 1);
          final png = await image.toByteData(format: ui.ImageByteFormat.png);
          File('$_dir/${entry.key}.png')
            ..createSync(recursive: true)
            ..writeAsBytesSync(png!.buffer.asUint8List());
        });
      }
      // Leave the screen so its timers (splash, animations) end.
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 10));
    });
  }
}
