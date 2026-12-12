import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/vendor_category_card.dart';
import '../../../vendor_registration/data/models/vendor_registration_draft.dart';
import '../../data/vendor_account_store.dart';
import '../widgets/account_menu_card.dart';
import 'vendor_business_profile_preview_screen.dart';
import 'vendor_edit_profile_screen.dart';
import '../../../team/presentation/screens/vendor_team_members_screen.dart';
import '../../../support/presentation/screens/vendor_help_center_screen.dart';
import '../../../settings/presentation/screens/vendor_security_privacy_screen.dart';
import '../../../settings/presentation/screens/vendor_app_settings_screen.dart';

/// SCREEN 91 – VENDOR ACCOUNT OVERVIEW
/// Comprehensive vendor profile overview with identity details, verification badge,
/// business information links, team management, support and app preferences.
class VendorAccountScreen extends StatefulWidget {
  final VendorRegistrationDraft? draft;

  const VendorAccountScreen({
    super.key,
    this.draft,
  });

  @override
  State<VendorAccountScreen> createState() => _VendorAccountScreenState();
}

class _VendorAccountScreenState extends State<VendorAccountScreen> {
  final VendorAccountStore _accountStore = VendorAccountStore.instance;
  late VendorRegistrationDraft _draft;

  @override
  void initState() {
    super.initState();
    if (widget.draft != null) {
      _accountStore.updateDraft(widget.draft!);
    }
    _draft = _accountStore.activeDraft;
  }

  void _refreshDraft() {
    setState(() {
      _draft = _accountStore.activeDraft;
    });
  }

  @override
  Widget build(BuildContext context) {
    final status = _draft.verificationStatus;
    final ownerName = _draft.ownerDisplayName?.isNotEmpty == true
        ? _draft.ownerDisplayName!
        : (_draft.ownerLegalName.isNotEmpty
            ? _draft.ownerLegalName
            : 'Vendor Partner');

    final businessName = _draft.businessDisplayName?.isNotEmpty == true
        ? _draft.businessDisplayName!
        : (_draft.businessName.isNotEmpty
            ? _draft.businessName
            : 'Registered Business');

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Vendor Account',
          style: GoogleFonts.plusJakartaSans(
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
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Session Preview Banner
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFBFDBFE)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        size: 18,
                        color: Color(0xFF2563EB),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Account changes in this preview session are kept in-memory and will not alter live platform records.',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF1E40AF),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Profile Header Card
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: VendorColors.border),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: VendorColors.lightOrange,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: VendorColors.primaryOrange.withValues(alpha: 0.3),
                                width: 2,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                ownerName.isNotEmpty ? ownerName[0].toUpperCase() : 'V',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                  color: VendorColors.primaryOrange,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  ownerName,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    color: VendorColors.primaryText,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  _draft.ownerRole.label,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12.5,
                                    color: VendorColors.secondaryText,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: status.backgroundColor,
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(
                                      color: status.color.withValues(alpha: 0.3),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        status.icon,
                                        size: 13,
                                        color: status.color,
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        status.label,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: status.color,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Divider(height: 1, color: VendorColors.border),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Business Entity',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11,
                                    color: VendorColors.secondaryText,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  businessName,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: VendorColors.primaryText,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 30,
                            color: VendorColors.border,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Category Type',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11,
                                    color: VendorColors.secondaryText,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _draft.vendorType.title,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: VendorColors.primaryOrange,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Section 1: Profile & Storefront
                _buildSectionHeader('PROFILE & STOREFRONT'),
                AccountMenuCard(
                  icon: Icons.person_outline_rounded,
                  title: 'Personal Profile',
                  subtitle: 'Owner name, role, email and contact number',
                  onTap: () async {
                    final updated = await Navigator.of(context).push<VendorRegistrationDraft>(
                      MaterialPageRoute(
                        builder: (context) => VendorEditProfileScreen(draft: _draft),
                      ),
                    );
                    if (updated != null && mounted) {
                      _refreshDraft();
                    }
                  },
                ),
                AccountMenuCard(
                  icon: Icons.storefront_outlined,
                  title: 'Business Profile & Listing Preview',
                  subtitle: 'Public catalog listing as seen by Passwala customers',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => VendorBusinessProfilePreviewScreen(draft: _draft),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 16),

                // Section 2: Team & Operations
                _buildSectionHeader('TEAM & OPERATIONS'),
                AccountMenuCard(
                  icon: Icons.badge_outlined,
                  title: 'Team Management',
                  subtitle: 'Staff members, role permissions and access controls',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const VendorTeamMembersScreen(),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 16),

                // Section 3: Security & App Settings
                _buildSectionHeader('SECURITY & PREFERENCES'),
                AccountMenuCard(
                  icon: Icons.security_rounded,
                  title: 'Security & Privacy Settings',
                  subtitle: 'Password placeholder, biometrics & account protection',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const VendorSecurityPrivacyScreen(),
                      ),
                    );
                  },
                ),
                AccountMenuCard(
                  icon: Icons.settings_outlined,
                  title: 'App Settings & About',
                  subtitle: 'Preferences, language, legal terms and version',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const VendorAppSettingsScreen(),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 16),

                // Section 4: Support
                _buildSectionHeader('SUPPORT & ASSISTANCE'),
                AccountMenuCard(
                  icon: Icons.help_outline_rounded,
                  title: 'Help Center & FAQs',
                  subtitle: 'Search questions, view guidelines, or submit request',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const VendorHelpCenterScreen(),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 28),

                // Footnote
                Center(
                  child: Text(
                    'Passwala Vendor Portal • Version 1.0.0+1',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: VendorColors.secondaryText.withValues(alpha: 0.7),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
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
        style: GoogleFonts.plusJakartaSans(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: VendorColors.secondaryText,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}
