import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/api/vendor_api.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/services/biometric_service.dart';
import '../../data/vendor_settings_store.dart';
import '../widgets/settings_group_card.dart';

/// SCREEN 99 – SECURITY & PRIVACY SETTINGS
/// Configuration for login security, credentials placeholders, biometric toggles,
/// session overview and merchant data privacy disclosures.
class VendorSecurityPrivacyScreen extends StatefulWidget {
  const VendorSecurityPrivacyScreen({super.key});

  @override
  State<VendorSecurityPrivacyScreen> createState() =>
      _VendorSecurityPrivacyScreenState();
}

class _VendorSecurityPrivacyScreenState
    extends State<VendorSecurityPrivacyScreen> {
  final VendorSettingsStore _settingsStore = VendorSettingsStore.instance;

  @override
  void initState() {
    super.initState();
    _settingsStore.addListener(_onSettingsChanged);
  }

  @override
  void dispose() {
    _settingsStore.removeListener(_onSettingsChanged);
    super.dispose();
  }

  void _onSettingsChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _setBiometric(bool on) async {
    final messenger = ScaffoldMessenger.of(context);
    if (on) {
      final bio = BiometricService.instance;
      if (!await bio.isAvailable()) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              tr('Set up a fingerprint, face or screen lock in your phone Settings first.'),
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }
      // Prove it works before turning it on, so nobody gets locked out.
      final ok = await bio.authenticate(tr('Confirm to turn on app lock'));
      if (!ok) return;
    }
    _settingsStore.toggleBiometrics(on);
    messenger.showSnackBar(
      SnackBar(
        content: Text(tr(on ? 'App lock is on.' : 'App lock is off.')),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showChangePasswordModal() {
    final formKey = GlobalKey<FormState>();
    final currentPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();
    bool obscureCurrent = true;
    bool obscureNew = true;
    bool obscureConfirm = true;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 16,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: VendorColors.border,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'Change Password',
                        style: GoogleFonts.poppins(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: VendorColors.primaryText,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Passwala identity credentials are handled through secure authentication services. This form validates client-side constraints in preview mode.',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: VendorColors.secondaryText,
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Current Password
                      _buildModalLabel('Current Password *'),
                      TextFormField(
                        controller: currentPasswordController,
                        obscureText: obscureCurrent,
                        decoration: InputDecoration(
                          hintText: 'Enter current password',
                          prefixIcon: const Icon(
                            Icons.lock_outline_rounded,
                            size: 18,
                            color: VendorColors.secondaryText,
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                              obscureCurrent
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              size: 18,
                              color: VendorColors.secondaryText,
                            ),
                            onPressed: () => setModalState(
                              () => obscureCurrent = !obscureCurrent,
                            ),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: VendorColors.border,
                            ),
                          ),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Current password required'
                            : null,
                      ),
                      const SizedBox(height: 14),

                      // New Password
                      _buildModalLabel('New Password (min 8 characters) *'),
                      TextFormField(
                        controller: newPasswordController,
                        obscureText: obscureNew,
                        decoration: InputDecoration(
                          hintText: 'Enter new secure password',
                          prefixIcon: const Icon(
                            Icons.lock_reset_rounded,
                            size: 18,
                            color: VendorColors.secondaryText,
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                              obscureNew
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              size: 18,
                              color: VendorColors.secondaryText,
                            ),
                            onPressed: () =>
                                setModalState(() => obscureNew = !obscureNew),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: VendorColors.border,
                            ),
                          ),
                        ),
                        validator: (v) {
                          if (v == null || v.trim().length < 8) {
                            return 'Password must be at least 8 characters';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),

                      // Confirm New Password
                      _buildModalLabel('Confirm New Password *'),
                      TextFormField(
                        controller: confirmPasswordController,
                        obscureText: obscureConfirm,
                        decoration: InputDecoration(
                          hintText: 'Re-enter new password',
                          prefixIcon: const Icon(
                            Icons.check_circle_outline_rounded,
                            size: 18,
                            color: VendorColors.secondaryText,
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                              obscureConfirm
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              size: 18,
                              color: VendorColors.secondaryText,
                            ),
                            onPressed: () => setModalState(
                              () => obscureConfirm = !obscureConfirm,
                            ),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: VendorColors.border,
                            ),
                          ),
                        ),
                        validator: (v) {
                          if (v != newPasswordController.text) {
                            return 'Passwords do not match';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 24),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () async {
                            if (!formKey.currentState!.validate()) return;
                            final messenger = ScaffoldMessenger.of(context);
                            try {
                              await VendorApi.instance.setPassword(
                                newPasswordController.text,
                              );
                            } on VendorApiException catch (e) {
                              messenger.showSnackBar(
                                SnackBar(
                                  content: Text(
                                    e.message,
                                    style: GoogleFonts.poppins(fontSize: 13),
                                  ),
                                  backgroundColor: VendorColors.primaryOrange,
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                              return;
                            }
                            _settingsStore.recordPasswordChangePreview();
                            if (ctx.mounted) Navigator.of(ctx).pop();
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Password updated.',
                                  style: GoogleFonts.poppins(fontSize: 13),
                                ),
                                backgroundColor: VendorColors.primaryOrange,
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: VendorColors.primaryOrange,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          child: Text(
                            'Update Password',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildModalLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 2, bottom: 5),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: VendorColors.primaryText,
        ),
      ),
    );
  }

  void _showDeactivationModal() {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            'Request Account Deactivation?',
            style: GoogleFonts.poppins(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: VendorColors.primaryText,
            ),
          ),
          content: Text(
            'Deactivating your vendor merchant account suspends active listings, pending orders, and payout settlements. An administrative compliance officer will contact you within 2 business days.',
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: VendorColors.secondaryText,
              height: 1.4,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(
                'Keep Account',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  color: VendorColors.secondaryText,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Deactivation request noted. No live account was modified.',
                      style: GoogleFonts.poppins(fontSize: 13),
                    ),
                    backgroundColor: const Color(0xFFDC2626),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDC2626),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                'Request Deactivation',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final security = _settingsStore.security;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Security & Privacy',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: VendorColors.primaryText,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: VendorColors.primaryText),
      ),
      body: AppBackground(
        showAmbientGlow: false,
        child: ResponsiveLayout(
          padding: EdgeInsets.zero,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Session Banner
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF1E6),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFFFD8BF)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.shield_outlined,
                        size: 18,
                        color: Color(0xFFFF6B00),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'App lock uses your phone fingerprint, face or screen lock. It asks every time the app opens or returns after a while.',
                          style: GoogleFonts.poppins(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFFC2410C),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Section 1: Sign-in & Credentials
                _buildSectionHeader('LOGIN & CREDENTIALS'),
                SettingsGroupCard(
                  children: [
                    ListTile(
                      onTap: _showChangePasswordModal,
                      leading: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: VendorColors.lightOrange,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.lock_reset_rounded,
                          size: 18,
                          color: VendorColors.primaryOrange,
                        ),
                      ),
                      title: Text(
                        'Change Password',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: VendorColors.primaryText,
                        ),
                      ),
                      subtitle: Text(
                        'Last updated: ${security.lastPasswordChange}',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: VendorColors.secondaryText,
                        ),
                      ),
                      trailing: const Icon(
                        Icons.chevron_right_rounded,
                        size: 20,
                        color: VendorColors.secondaryText,
                      ),
                    ),
                    SwitchListTile.adaptive(
                      value: security.biometricLoginEnabled,
                      activeTrackColor: VendorColors.primaryOrange,
                      onChanged: _setBiometric,
                      secondary: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: VendorColors.lightOrange,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.fingerprint_rounded,
                          size: 20,
                          color: VendorColors.primaryOrange,
                        ),
                      ),
                      title: Text(
                        'Biometric Login',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: VendorColors.primaryText,
                        ),
                      ),
                      subtitle: Text(
                        'Ask for fingerprint, face or screen lock when the app opens',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: VendorColors.secondaryText,
                        ),
                      ),
                    ),
                    SwitchListTile.adaptive(
                      value: security.twoFactorAuthEnabled,
                      activeTrackColor: VendorColors.primaryOrange,
                      onChanged: (val) {
                        _settingsStore.toggleTwoFactor(val);
                      },
                      secondary: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: VendorColors.lightOrange,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.security_update_good_rounded,
                          size: 18,
                          color: VendorColors.primaryOrange,
                        ),
                      ),
                      title: Text(
                        'Two-Factor Verification (2FA)',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: VendorColors.primaryText,
                        ),
                      ),
                      subtitle: Text(
                        'Require SMS OTP code for sensitive actions',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: VendorColors.secondaryText,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Section 2: Active Sessions
                _buildSectionHeader('DEVICE SESSIONS'),
                SettingsGroupCard(
                  children: [
                    ListTile(
                      leading: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF1E6),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.devices_rounded,
                          size: 18,
                          color: Color(0xFFFF6B00),
                        ),
                      ),
                      title: Text(
                        'Current Device Session',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: VendorColors.primaryText,
                        ),
                      ),
                      subtitle: Text(
                        security.activeDeviceSession,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: VendorColors.secondaryText,
                        ),
                      ),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: VendorColors.successLight,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Active',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: VendorColors.success,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Section 3: Privacy & Data Protection
                _buildSectionHeader('PRIVACY & COMPLIANCE'),
                Container(
                  padding: const EdgeInsets.all(16),
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: VendorColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.privacy_tip_outlined,
                            size: 18,
                            color: VendorColors.primaryOrange,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Data Access & Security Principles',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: VendorColors.primaryText,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '1. Encrypted Storage: All financial and business registration proofs are encrypted in accordance with Indian IT standards.\n'
                        '2. Data Minimization: Customer contact details are disclosed solely for active fulfillment purposes.\n'
                        '3. Staff Permission Scopes: Only team members explicitly granted permissions can access sales reports or payout balances.',
                        style: GoogleFonts.poppins(
                          fontSize: 12.5,
                          color: VendorColors.secondaryText,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),

                // Section 4: Danger Zone
                _buildSectionHeader('DANGER ZONE'),
                SettingsGroupCard(
                  children: [
                    ListTile(
                      onTap: _showDeactivationModal,
                      leading: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF2F2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.no_accounts_outlined,
                          size: 18,
                          color: Color(0xFFDC2626),
                        ),
                      ),
                      title: Text(
                        'Request Account Deactivation',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFFDC2626),
                        ),
                      ),
                      subtitle: Text(
                        'Suspend catalog listings and merchant services',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: VendorColors.secondaryText,
                        ),
                      ),
                      trailing: const Icon(
                        Icons.chevron_right_rounded,
                        size: 20,
                        color: Color(0xFFDC2626),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: VendorColors.secondaryText,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}
