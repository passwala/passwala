import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'core/theme/vendor_theme.dart';
import 'features/onboarding/presentation/screens/vendor_splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Poppins is bundled in assets/fonts: no download, works offline.
  GoogleFonts.config.allowRuntimeFetching = false;
  runApp(const PasswalaVendorApp());
}

class PasswalaVendorApp extends StatelessWidget {
  const PasswalaVendorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Passwala Vendor',
      debugShowCheckedModeBanner: false,
      theme: VendorTheme.lightTheme,
      builder: (!kIsWeb && Platform.isIOS)
          ? (context, child) => GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
                child: child ?? const SizedBox.shrink(),
              )
          : null,
      home: const VendorSplashScreen(),
    );
  }
}
