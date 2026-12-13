import 'package:flutter/material.dart';

/// Passwala Vendor App Design System Color Palette.
/// Premium, minimal, Apple-inspired with Passwala brand orange accents.
class VendorColors {
  // Brand Orange Accents
  static const Color primaryOrange = Color(0xFFFF6B00);
  static const Color secondaryOrange = Color(0xFFFF8A24);
  static const Color lightOrange = Color(0xFFFFF1E6);
  static const Color accentOrange = Color(0xFFFFE5D0);
  static const Color orangeGlow = Color(0x33FF6B00);

  // Background & Surfaces
  static const Color white = Color(0xFFFFFFFF);
  // Orange + white theme: pages are pure white, soft areas a warm off-white.
  static const Color background = Color(0xFFFFFFFF);
  static const Color surfaceSubtle = Color(0xFFFFF8F2);
  static const Color cardBg = Color(0xFFFFFFFF);

  // Typography & Neutral Text
  static const Color primaryText = Color(0xFF171717);
  static const Color secondaryText = Color(0xFF777777);
  static const Color tertiaryText = Color(0xFF9E9E9E);

  // Borders & Dividers
  static const Color border = Color(0xFFE5E5E5);
  static const Color borderSubtle = Color(0xFFF0F0F0);

  // Status & Utility Colors
  static const Color success = Color(0xFF16A34A);
  static const Color successLight = Color(0xFFDCFCE7);
  static const Color warning = Color(0xFFD97706);
  static const Color warningLight = Color(0xFFFFF1E6);
  static const Color info = Color(0xFFFF8A24);
  static const Color infoLight = Color(0xFFFFF1E6);

  // Gradient Helpers
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryOrange, secondaryOrange],
  );

  static const LinearGradient softOrangeGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [lightOrange, white],
  );

  static const LinearGradient cardHeaderGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [white, surfaceSubtle],
  );
}
