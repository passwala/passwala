import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import '../../../../core/api/vendor_api.dart';
import '../../../../core/widgets/awning.dart';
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
import '../../../dashboard/presentation/widgets/vendor_bottom_navigation.dart';
import '../../../dashboard/presentation/widgets/vendor_tab_router.dart';

/// SCREEN 91 – VENDOR ACCOUNT OVERVIEW
/// Comprehensive vendor profile overview with identity details, verification badge,
/// business information links, team management, support and app preferences.
class VendorAccountScreen extends StatefulWidget {
  final VendorRegistrationDraft? draft;

  const VendorAccountScreen({super.key, this.draft});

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
      bottomNavigationBar: VendorBottomNavigation(
        currentIndex: 3,
        onTabSelected: (i) => openVendorTab(context, i, _draft),
      ),
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'My Account',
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
                // Profile Header Card
                ClipPath(
                  clipper: const ScallopClipper(scallop: 34, depth: 11),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 30),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFFFF8A24), Color(0xFFFF5A00)],
                      ),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(24),
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 62,
                              height: 62,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.5),
                                  width: 3,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  ownerName.isNotEmpty
                                      ? ownerName[0].toUpperCase()
                                      : 'V',
                                  style: GoogleFonts.poppins(
                                    fontSize: 25,
                                    fontWeight: FontWeight.w800,
                                    color: VendorColors.primaryOrange,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    ownerName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.poppins(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                  Text(
                                    _draft.ownerRole.label,
                                    style: GoogleFonts.poppins(
                                      fontSize: 12.5,
                                      color: Colors.white.withValues(
                                        alpha: 0.88,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          status.icon,
                                          size: 12,
                                          color: status.color,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          status.label,
                                          style: GoogleFonts.poppins(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w700,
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
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: _HeaderFact(
                                  icon: Icons.storefront_rounded,
                                  label: 'Business',
                                  value: businessName,
                                ),
                              ),
                              Container(
                                width: 1,
                                height: 32,
                                color: Colors.white.withValues(alpha: 0.35),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _HeaderFact(
                                  icon: _draft.vendorType.icon,
                                  label: 'Type',
                                  value: _draft.vendorType.title,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _AddressTile(
                  onTap: () async {
                    final updated = await Navigator.of(context)
                        .push<VendorRegistrationDraft>(
                          MaterialPageRoute(
                            builder: (context) =>
                                VendorEditProfileScreen(draft: _draft),
                          ),
                        );
                    if (updated != null && mounted) _refreshDraft();
                  },
                ),
                const SizedBox(height: 24),

                // Section 1: Profile & Storefront
                _buildSectionHeader('PROFILE & STOREFRONT'),
                AccountMenuCard(
                  icon: Icons.person_outline_rounded,
                  title: 'Personal Profile',
                  subtitle: 'Owner name, role, email and contact number',
                  onTap: () async {
                    final updated = await Navigator.of(context)
                        .push<VendorRegistrationDraft>(
                          MaterialPageRoute(
                            builder: (context) =>
                                VendorEditProfileScreen(draft: _draft),
                          ),
                        );
                    if (updated != null && mounted) {
                      _refreshDraft();
                    }
                  },
                ),
                AccountMenuCard(
                  icon: Icons.storefront_outlined,
                  title: 'Business Profile & Listing',
                  subtitle:
                      'Public catalog listing as seen by Passwala customers',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) =>
                            VendorBusinessProfilePreviewScreen(draft: _draft),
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
                  subtitle:
                      'Staff members, role permissions and access controls',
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
                  subtitle: 'Password, fingerprint lock & account protection',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) =>
                            const VendorSecurityPrivacyScreen(),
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
                  subtitle:
                      'Search questions, view guidelines, or submit request',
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
                    style: GoogleFonts.poppins(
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

class _HeaderFact extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _HeaderFact({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.white),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 10.5,
                  color: Colors.white.withValues(alpha: 0.85),
                ),
              ),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The business address from the account, or a prompt to add one.
class _AddressTile extends StatelessWidget {
  final VoidCallback onTap;

  const _AddressTile({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final me = VendorApi.instance.profile;
    final line = me?.addressLine;
    final has = line != null && line.isNotEmpty;
    final text = has
        ? [
            line,
            [me!.city, me.pincode].whereType<String>().join(' - '),
          ].where((s) => s.isNotEmpty).join(', ')
        : 'Add your business address so customers can find you.';
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: has ? VendorColors.border : VendorColors.primaryOrange,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: VendorColors.lightOrange,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.location_on_rounded,
                  color: VendorColors.primaryOrange,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Business address',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: VendorColors.primaryText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      text,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: VendorColors.secondaryText,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                has ? Icons.edit_rounded : Icons.add_circle_rounded,
                size: 20,
                color: VendorColors.primaryOrange,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
