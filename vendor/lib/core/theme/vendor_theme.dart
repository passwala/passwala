import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'vendor_colors.dart';

class VendorTheme {
  static ThemeData get lightTheme {
    final baseTextTheme = Typography.material2021().black;
    final jakartaTextTheme = GoogleFonts.poppinsTextTheme(baseTextTheme);
    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: VendorColors.border),
    );

    return ThemeData(
      useMaterial3: true,
      // Poppins everywhere, also where a widget sets no font of its own.
      fontFamily: GoogleFonts.poppins().fontFamily,
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: VendorColors.primaryOrange,
          foregroundColor: VendorColors.white,
          elevation: 0,
          textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: VendorColors.primaryOrange,
          foregroundColor: VendorColors.white,
          textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: VendorColors.primaryOrange,
          side: const BorderSide(color: VendorColors.primaryOrange),
          textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: VendorColors.primaryOrange,
          textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: VendorColors.white,
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: inputBorder.copyWith(
          borderSide: const BorderSide(
            color: VendorColors.primaryOrange,
            width: 1.5,
          ),
        ),
        labelStyle: GoogleFonts.poppins(color: VendorColors.secondaryText),
        hintStyle: GoogleFonts.poppins(color: VendorColors.tertiaryText),
        floatingLabelStyle: GoogleFonts.poppins(
          color: VendorColors.primaryOrange,
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.all(VendorColors.white),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? VendorColors.primaryOrange
              : VendorColors.border,
        ),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? VendorColors.primaryOrange
              : null,
        ),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? VendorColors.primaryOrange
              : VendorColors.tertiaryText,
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: VendorColors.primaryOrange,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: VendorColors.primaryOrange,
        foregroundColor: VendorColors.white,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: VendorColors.primaryText,
        contentTextStyle: GoogleFonts.poppins(color: VendorColors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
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
        displayLarge: GoogleFonts.poppins(
          fontSize: 32,
          fontWeight: FontWeight.w800,
          color: VendorColors.primaryText,
          letterSpacing: -0.8,
          height: 1.2,
        ),
        displayMedium: GoogleFonts.poppins(
          fontSize: 28,
          fontWeight: FontWeight.w700,
          color: VendorColors.primaryText,
          letterSpacing: -0.6,
          height: 1.25,
        ),
        headlineLarge: GoogleFonts.poppins(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: VendorColors.primaryText,
          letterSpacing: -0.5,
          height: 1.3,
        ),
        headlineMedium: GoogleFonts.poppins(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: VendorColors.primaryText,
          letterSpacing: -0.4,
          height: 1.35,
        ),
        titleLarge: GoogleFonts.poppins(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: VendorColors.primaryText,
          letterSpacing: -0.3,
        ),
        titleMedium: GoogleFonts.poppins(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: VendorColors.primaryText,
          letterSpacing: -0.2,
        ),
        titleSmall: GoogleFonts.poppins(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: VendorColors.primaryText,
        ),
        bodyLarge: GoogleFonts.poppins(
          fontSize: 15,
          fontWeight: FontWeight.w400,
          color: VendorColors.primaryText,
          height: 1.5,
        ),
        bodyMedium: GoogleFonts.poppins(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: VendorColors.secondaryText,
          height: 1.5,
        ),
        bodySmall: GoogleFonts.poppins(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: VendorColors.secondaryText,
          height: 1.4,
        ),
        labelLarge: GoogleFonts.poppins(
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
          statusBarBrightness: Brightness.light,
        ),
        titleTextStyle: GoogleFonts.poppins(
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
      // ---- Shared look (same in the customer and vendor apps): clean white,
      // soft borders, rounded 16 px cards, orange pill actions.
      chipTheme: ChipThemeData(
        backgroundColor: Colors.white,
        selectedColor: VendorColors.primaryOrange.withValues(alpha: 0.12),
        side: const BorderSide(color: VendorColors.border),
        shape: const StadiumBorder(),
        labelStyle: GoogleFonts.poppins(fontSize: 12.5, fontWeight: FontWeight.w600, color: VendorColors.primaryText),
        secondaryLabelStyle: GoogleFonts.poppins(fontSize: 12.5, fontWeight: FontWeight.w700, color: VendorColors.primaryOrange),
        checkmarkColor: VendorColors.primaryOrange,
        padding: const EdgeInsets.symmetric(horizontal: 6),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        showDragHandle: false,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titleTextStyle: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w700, color: VendorColors.primaryText),
      ),
    );
  }
}
