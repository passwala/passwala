import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' hide Text;
import 'core/widgets/app_text_scale.dart';
import 'package:google_fonts/google_fonts.dart';
import 'core/theme/vendor_theme.dart';
import 'features/onboarding/presentation/screens/vendor_splash_screen.dart';
import 'features/tours/data/vendor_tour_store.dart';
import 'core/i18n/app_i18n.dart';
import 'core/services/notifier.dart';
import 'core/widgets/app_lock.dart';
import 'features/settings/data/models/vendor_security_settings.dart';
import 'features/settings/data/vendor_settings_store.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await VendorTourStore.instance.load();
  await VendorSettingsStore.instance.load();
  Notifier.instance.init();
  // Poppins is bundled in assets/fonts: no download, works offline.
  GoogleFonts.config.allowRuntimeFetching = false;
  runApp(const PasswalaVendorApp());
}

class PasswalaVendorApp extends StatelessWidget {
  const PasswalaVendorApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Redraws every Text when the language changes in App Settings.
    return ListenableBuilder(
      listenable: VendorSettingsStore.instance,
      builder: (context, _) => LanguageScope(
        language: VendorSettingsStore.instance.language,
        child: MaterialApp(
          title: 'Passwala Vendor',
          debugShowCheckedModeBanner: false,
          theme: VendorTheme.lightTheme,
          locale: Locale(VendorSettingsStore.instance.language.code),
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          supportedLocales: const [Locale('en'), Locale('hi'), Locale('gu')],
          builder: (context, child) {
            final scaled = AppLock(child: clampTextScale(context, child));
            if (kIsWeb || !Platform.isIOS) return scaled;
            return GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
              child: scaled,
            );
          },
          home: const VendorSplashScreen(),
        ),
      ),
    );
  }
}
