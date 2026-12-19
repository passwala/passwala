import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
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

  static const _kBiometric = 'vendor_biometric_lock';
  static const _kLanguage = 'vendor_language';

  /// Reads the saved language and fingerprint-lock choice (call before runApp).
  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final code = prefs.getString(_kLanguage);
      _language = AppLanguage.values.firstWhere(
        (l) => l.code == code,
        orElse: () => AppLanguage.english,
      );
      _security = _security.copyWith(
        biometricLoginEnabled: prefs.getBool(_kBiometric) ?? false,
      );
    } catch (_) {}
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kLanguage, _language.code);
      await prefs.setBool(_kBiometric, _security.biometricLoginEnabled);
    } catch (_) {}
  }

  /// Back to defaults (logout / account delete). The language stays: it is a
  /// phone preference, not part of the account.
  void clear() {
    _security = const VendorSecuritySettings();
    _darkModePreview = false;
    _save();
  }

  void toggleBiometrics(bool enabled) {
    _security = _security.copyWith(biometricLoginEnabled: enabled);
    notifyListeners();
    _save();
  }

  void toggleTwoFactor(bool enabled) {
    _security = _security.copyWith(twoFactorAuthEnabled: enabled);
    notifyListeners();
  }

  void setLanguage(AppLanguage language) {
    _language = language;
    notifyListeners();
    _save();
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
