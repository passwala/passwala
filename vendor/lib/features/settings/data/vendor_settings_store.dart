import 'package:flutter/material.dart';
import 'models/vendor_security_settings.dart';

/// In-memory store for vendor security and application preferences.
/// Conforms to Passwala's Honest Data Policy:
/// Local in-memory preferences only; does not store sensitive plaintext credentials.
class VendorSettingsStore extends ChangeNotifier {
  VendorSettingsStore._();
  static final VendorSettingsStore instance = VendorSettingsStore._();

  VendorSecuritySettings _security = const VendorSecuritySettings();
  AppLanguage _language = AppLanguage.english;
  bool _darkModePreview = false;

  VendorSecuritySettings get security => _security;
  AppLanguage get language => _language;
  bool get darkModePreview => _darkModePreview;

  /// Back to defaults (logout / account delete).
  void clear() {
    _security = const VendorSecuritySettings();
    _darkModePreview = false;
  }

  void toggleBiometrics(bool enabled) {
    _security = _security.copyWith(biometricLoginEnabled: enabled);
    notifyListeners();
  }

  void toggleTwoFactor(bool enabled) {
    _security = _security.copyWith(twoFactorAuthEnabled: enabled);
    notifyListeners();
  }

  void setLanguage(AppLanguage language) {
    _language = language;
    notifyListeners();
  }

  void setDarkModePreview(bool enabled) {
    _darkModePreview = enabled;
    notifyListeners();
  }

  void recordPasswordChangePreview() {
    final now = DateTime.now();
    final dateStr =
        '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';
    _security = _security.copyWith(lastPasswordChange: dateStr);
    notifyListeners();
  }
}
