import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:passwala/models/partner_application_model.dart';
import 'package:passwala/models/partner_catalog_item_model.dart';
import 'package:passwala/screens/partner_catalog_screen.dart';
import 'package:passwala/screens/partner_add_item_screen.dart';
import 'package:passwala/screens/partner_orders_screen.dart';
import 'package:passwala/screens/partner_store_profile_screen.dart';
import 'package:passwala/screens/help_support_screen.dart';

/// Screen 80 – Partner Dashboard Hub
///
/// Frontend-only partner management preview hub.
/// Preserves strict zero-fake-data policy (no fake earnings, sales, or customer data).
class PartnerDashboardScreen extends StatefulWidget {
  final PartnerApplicationModel? application;

  const PartnerDashboardScreen({super.key, this.application});

  @override
  State<PartnerDashboardScreen> createState() => _PartnerDashboardScreenState();
}

class _PartnerDashboardScreenState extends State<PartnerDashboardScreen> {
  late PartnerApplicationModel? _currentApp;
  bool _isStoreAvailable = false;

  @override
  void initState() {
    super.initState();
    _currentApp = widget.application;
  }

  int _calculateProfileCompletion() {
    if (_currentApp == null) return 15;
    final app = _currentApp!;
    int score = 0;
    if (app.partnerType.isNotEmpty) score += 15;
    if (app.businessName.isNotEmpty) score += 15;
    if (app.ownerName.isNotEmpty) score += 10;
    if (app.businessCategory.isNotEmpty) score += 10;
    if (app.businessDescription.isNotEmpty) score += 10;
    if (app.businessEmail.isNotEmpty) score += 10;
    if (app.contactMobile.isNotEmpty) score += 10;
    if (app.addressLine1.isNotEmpty) score += 10;
    if (app.city.isNotEmpty) score += 5;
    if (app.pinCode.isNotEmpty) score += 5;
    return score.clamp(0, 100);
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 600;
    final completion = _calculateProfileCompletion();

    final businessName = _currentApp?.businessName.trim().isNotEmpty == true
        ? _currentApp!.businessName.trim()
        : 'Partner Business (Preview)';

    final partnerType = _currentApp?.partnerType.isNotEmpty == true
        ? _currentApp!.partnerType
        : 'Local Partner';

    final catalogCount = PartnerCatalogSession.items.length;

    final Widget content = Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Color(0xFF171717),
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Partner Dashboard',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF171717),
              ),
            ),
            Text(
              'Preview Mode',
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: const Color(0xFFFF6B00),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Partner Support',
            icon: const Icon(
              Icons.help_outline_rounded,
              color: Color(0xFF525252),
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HelpSupportScreen()),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFFEDEDED), height: 1),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Business Header Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFEDEDED)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF1E6),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.storefront_rounded,
                          color: Color(0xFFFF6B00),
                          size: 30,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              businessName,
                              style: GoogleFonts.poppins(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF171717),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              partnerType,
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                color: const Color(0xFF6B6B6B),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Status Badges
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFFDE68A)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.pending_actions_rounded,
                              size: 14,
                              color: Color(0xFFD97706),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Application Preview',
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF92400E),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F5F5),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFEDEDED)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.link_off_rounded,
                              size: 14,
                              color: Color(0xFF6B6B6B),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Not Yet Connected',
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF525252),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),
                  const Divider(height: 1, color: Color(0xFFEDEDED)),
                  const SizedBox(height: 16),

                  // Profile Completion Bar
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Profile Completion',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF333333),
                        ),
                      ),
                      Text(
                        '$completion%',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: completion >= 80
                              ? const Color(0xFF16A34A)
                              : const Color(0xFFFF6B00),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: completion / 100.0,
                      minHeight: 8,
                      backgroundColor: const Color(0xFFF5F5F5),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        completion >= 80
                            ? const Color(0xFF16A34A)
                            : const Color(0xFFFF6B00),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    completion < 100
                        ? 'Complete your profile details to expedite backend review'
                        : 'Profile details completed for initial onboarding',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: const Color(0xFF9E9E9E),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Store Availability Toggle (Preview Only)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFEDEDED)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _isStoreAvailable
                          ? const Color(0xFFDCFCE7)
                          : const Color(0xFFF5F5F5),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      _isStoreAvailable
                          ? Icons.door_sliding_outlined
                          : Icons.door_front_door_outlined,
                      color: _isStoreAvailable
                          ? const Color(0xFF16A34A)
                          : const Color(0xFF6B6B6B),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Store Availability',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF171717),
                          ),
                        ),
                        Text(
                          _isStoreAvailable
                              ? 'Open (Preview Only • Not Live)'
                              : 'Closed (Preview Only • Not Live)',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: _isStoreAvailable
                                ? const Color(0xFF16A34A)
                                : const Color(0xFF9E9E9E),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch.adaptive(
                    value: _isStoreAvailable,
                    activeTrackColor: const Color(0xFFFF6B00),
                    activeThumbColor: Colors.white,
                    onChanged: (val) {
                      setState(() {
                        _isStoreAvailable = val;
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Preview toggle: Store set to ${val ? "Open" : "Closed"}. Live availability is active after account activation.',
                            style: GoogleFonts.poppins(fontSize: 12),
                          ),
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Activation Notice Banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF1E6),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFFFD8BF)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    color: Color(0xFFFF6B00),
                    size: 22,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Partner Verification Required',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF9A3412),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Live customer orders, in-app messaging, and automated payouts are enabled once your business documents are reviewed. You can preview catalog and schedule settings below.',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: const Color(0xFFC2410C),
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Management Modules Section Header
            Text(
              'Store Management',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF171717),
              ),
            ),
            const SizedBox(height: 12),

            // Summary Card 1: Products / Services
            _buildManagementCard(
              icon: Icons.inventory_2_outlined,
              iconBg: const Color(0xFFFFF1E6),
              iconColor: const Color(0xFFFF6B00),
              title: 'Products & Offerings',
              subtitle: 'Catalog items, inventory status & pricing',
              badgeText: '$catalogCount items',
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PartnerCatalogScreen(
                      partnerType:
                          _currentApp?.partnerType ?? 'Shop / Retail Business',
                    ),
                  ),
                );
                if (mounted) setState(() {});
              },
            ),

            const SizedBox(height: 12),

            // Summary Card 2: Orders / Requests
            _buildManagementCard(
              icon: Icons.receipt_long_outlined,
              iconBg: const Color(0xFFFFF1E6),
              iconColor: const Color(0xFFFF6B00),
              title: 'Orders & Requests',
              subtitle: 'Incoming, active & completed requests',
              badgeText: '0 Active',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PartnerOrdersScreen(
                      partnerType:
                          _currentApp?.partnerType ?? 'Shop / Retail Business',
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 12),

            // Summary Card 3: Business Profile & Timings
            _buildManagementCard(
              icon: Icons.schedule_outlined,
              iconBg: const Color(0xFFECFDF5),
              iconColor: const Color(0xFF059669),
              title: 'Business Profile & Timings',
              subtitle: 'Operating schedule, address & contact details',
              badgeText: 'Preview',
              onTap: () async {
                final updated = await Navigator.push<PartnerApplicationModel>(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        PartnerStoreProfileScreen(application: _currentApp),
                  ),
                );
                if (updated != null && mounted) {
                  setState(() {
                    _currentApp = updated;
                  });
                }
              },
            ),

            const SizedBox(height: 24),

            // Quick Actions Section
            Text(
              'Quick Actions',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF171717),
              ),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PartnerAddItemScreen(
                            partnerType:
                                _currentApp?.partnerType ??
                                'Shop / Retail Business',
                          ),
                        ),
                      );
                      if (mounted) setState(() {});
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 16,
                        horizontal: 14,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFEDEDED)),
                      ),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF1E6),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.add_circle_outline_rounded,
                              color: Color(0xFFFF6B00),
                              size: 24,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Add Item',
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF171717),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Preview',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: const Color(0xFF9E9E9E),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PartnerCatalogScreen(
                            partnerType:
                                _currentApp?.partnerType ??
                                'Shop / Retail Business',
                          ),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 16,
                        horizontal: 14,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFEDEDED)),
                      ),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF1E6),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.tune_rounded,
                              color: Color(0xFFFF6B00),
                              size: 24,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Manage Stock',
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF171717),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Preview',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: const Color(0xFF9E9E9E),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const HelpSupportScreen(),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 16,
                        horizontal: 14,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFEDEDED)),
                      ),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF5F5F5),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.support_agent_rounded,
                              color: Color(0xFF525252),
                              size: 24,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Get Help',
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF171717),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Partner Desk',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: const Color(0xFF9E9E9E),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Metrics Notice (Zero-Fake-Data Integrity Guarantee)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFAFAFA),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFEDEDED)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.analytics_outlined,
                    color: Color(0xFF6B6B6B),
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Real-time earnings, customer traffic and sales reports will be populated after verified orders begin processing.',
                      style: GoogleFonts.poppins(
                        fontSize: 11.5,
                        color: const Color(0xFF6B6B6B),
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );

    if (isDesktop) {
      return Scaffold(
        backgroundColor: const Color(0xFFF5F5F5),
        body: Center(
          child: Container(
            width: 410,
            height: 870,
            margin: const EdgeInsets.symmetric(vertical: 24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(38),
              border: Border.all(color: const Color(0xFFEDEDED), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: content,
          ),
        ),
      );
    }

    return content;
  }

  Widget _buildManagementCard({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String subtitle,
    required String badgeText,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFEDEDED)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF171717),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F5F5),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          badgeText,
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF525252),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: const Color(0xFF6B6B6B),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              color: Color(0xFFD4D4D4),
              size: 16,
            ),
          ],
        ),
      ),
    );
  }
}
