class VendorSecuritySettings {
  final bool biometricLoginEnabled;
  final bool twoFactorAuthEnabled;
  final String lastPasswordChange;
  final String activeDeviceSession;

  const VendorSecuritySettings({
    this.biometricLoginEnabled = false,
    this.twoFactorAuthEnabled = true,
    this.lastPasswordChange = 'Initial Setup',
    this.activeDeviceSession = 'Current Device (Local App Session)',
  });

  VendorSecuritySettings copyWith({
    bool? biometricLoginEnabled,
    bool? twoFactorAuthEnabled,
    String? lastPasswordChange,
    String? activeDeviceSession,
  }) {
    return VendorSecuritySettings(
      biometricLoginEnabled:
          biometricLoginEnabled ?? this.biometricLoginEnabled,
      twoFactorAuthEnabled:
          twoFactorAuthEnabled ?? this.twoFactorAuthEnabled,
      lastPasswordChange: lastPasswordChange ?? this.lastPasswordChange,
      activeDeviceSession:
          activeDeviceSession ?? this.activeDeviceSession,
    );
  }
}

enum AppLanguage {
  english,
  hindi,
  gujarati,
}

extension AppLanguageExtension on AppLanguage {
  String get displayName {
    switch (this) {
      case AppLanguage.english:
        return 'English (Default)';
      case AppLanguage.hindi:
        return 'हिन्दी (Hindi)';
      case AppLanguage.gujarati:
        return 'ગુજરાતી (Gujarati)';
    }
  }

  String get code {
    switch (this) {
      case AppLanguage.english:
        return 'en';
      case AppLanguage.hindi:
        return 'hi';
      case AppLanguage.gujarati:
        return 'gu';
    }
  }
}
