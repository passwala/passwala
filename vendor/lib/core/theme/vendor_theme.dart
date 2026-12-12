import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'vendor_colors.dart';

class VendorTheme {
  static ThemeData get lightTheme {
    final baseTextTheme = Typography.material2021().black;
    final jakartaTextTheme = GoogleFonts.plusJakartaSansTextTheme(baseTextTheme);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: VendorColors.primaryOrange,
      scaffoldBackgroundColor: VendorColors.background,
      colorScheme: const ColorScheme.light(
        primary: VendorColors.primaryOrange,
        secondary: VendorColors.secondaryOrange,
        surface: VendorColors.white,
        error: Color(0xFFDC2626),
        onPrimary: VendorColors.white,
        onSecondary: VendorColors.white,
        onSurface: VendorColors.primaryText,
      ),
      textTheme: jakartaTextTheme.copyWith(
        displayLarge: GoogleFonts.plusJakartaSans(
          fontSize: 32,
          fontWeight: FontWeight.w800,
          color: VendorColors.primaryText,
          letterSpacing: -0.8,
          height: 1.2,
        ),
        displayMedium: GoogleFonts.plusJakartaSans(
          fontSize: 28,
          fontWeight: FontWeight.w700,
          color: VendorColors.primaryText,
          letterSpacing: -0.6,
          height: 1.25,
        ),
        headlineLarge: GoogleFonts.plusJakartaSans(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: VendorColors.primaryText,
          letterSpacing: -0.5,
          height: 1.3,
        ),
        headlineMedium: GoogleFonts.plusJakartaSans(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: VendorColors.primaryText,
          letterSpacing: -0.4,
          height: 1.35,
        ),
        titleLarge: GoogleFonts.plusJakartaSans(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: VendorColors.primaryText,
          letterSpacing: -0.3,
        ),
        titleMedium: GoogleFonts.plusJakartaSans(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: VendorColors.primaryText,
          letterSpacing: -0.2,
        ),
        titleSmall: GoogleFonts.plusJakartaSans(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: VendorColors.primaryText,
        ),
        bodyLarge: GoogleFonts.plusJakartaSans(
          fontSize: 15,
          fontWeight: FontWeight.w400,
          color: VendorColors.primaryText,
          height: 1.5,
        ),
        bodyMedium: GoogleFonts.plusJakartaSans(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: VendorColors.secondaryText,
          height: 1.5,
        ),
        bodySmall: GoogleFonts.plusJakartaSans(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: VendorColors.secondaryText,
          height: 1.4,
        ),
        labelLarge: GoogleFonts.plusJakartaSans(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: VendorColors.white,
          letterSpacing: 0.1,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: VendorColors.white,
        foregroundColor: VendorColors.primaryText,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
        ),
        titleTextStyle: GoogleFonts.plusJakartaSans(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: VendorColors.primaryText,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: VendorColors.cardBg,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: VendorColors.border, width: 1),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: VendorColors.borderSubtle,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
