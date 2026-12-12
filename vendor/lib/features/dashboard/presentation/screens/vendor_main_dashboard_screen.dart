import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/vendor_category_card.dart';
import '../../../vendor_registration/data/models/vendor_registration_draft.dart';
import '../widgets/dashboard_empty_state.dart';
import '../widgets/dashboard_preview_banner.dart';
import '../widgets/dashboard_quick_action_card.dart';
import '../widgets/vendor_bottom_navigation.dart';
import 'vendor_business_overview_screen.dart';
import 'vendor_event_dashboard_screen.dart';
import 'vendor_service_dashboard_screen.dart';
import 'vendor_shop_dashboard_screen.dart';
import '../../../attendees/presentation/screens/vendor_attendees_screen.dart';
import '../../../finance/presentation/screens/vendor_earnings_screen.dart';
import '../../../account/presentation/screens/vendor_account_screen.dart';
import '../../../account/data/vendor_account_store.dart';

/// SCREEN 26 – MAIN VENDOR DASHBOARD
/// Central landing hub adapting dynamically to Shop, Service, and Event vendors in Read-Only Preview mode.
class VendorMainDashboardScreen extends StatefulWidget {
  final VendorRegistrationDraft draft;

  const VendorMainDashboardScreen({
    super.key,
    required this.draft,
  });

  @override
  State<VendorMainDashboardScreen> createState() =>
      _VendorMainDashboardScreenState();
}

class _VendorMainDashboardScreenState extends State<VendorMainDashboardScreen> {
  late VendorRegistrationDraft _draft;
  int _currentNavIndex = 0;

  @override
  void initState() {
    super.initState();
    _draft = widget.draft;
  }

  void _navigateToCategoryDashboard() {
    Widget destination;
    switch (_draft.vendorType) {
      case VendorCategoryType.retailShop:
        destination = VendorShopDashboardScreen(draft: _draft);
        break;
      case VendorCategoryType.localServices:
        destination = VendorServiceDashboardScreen(draft: _draft);
        break;
      case VendorCategoryType.eventOrganizer:
        destination = VendorEventDashboardScreen(draft: _draft);
        break;
    }

    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => destination),
    );
  }

  void _navigateToBusinessOverview() async {
    final updated = await Navigator.of(context).push<VendorRegistrationDraft>(
      MaterialPageRoute(
        builder: (context) => VendorBusinessOverviewScreen(draft: _draft),
      ),
    );
    if (updated != null && mounted) {
      setState(() => _draft = updated);
    }
  }

  void _navigateToAccountScreen() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => VendorAccountScreen(draft: _draft),
      ),
    );
    if (mounted) {
      setState(() {
        _draft = VendorAccountStore.instance.activeDraft;
      });
    }
  }

  void _showNotificationModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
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
                'Notifications (Preview Only)',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: VendorColors.primaryText,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'System alerts, customer order pings, and verification updates will appear here once live operations are activated.',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w400,
                  color: VendorColors.secondaryText,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: VendorColors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: VendorColors.borderSubtle),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.shield_outlined, size: 20, color: VendorColors.primaryOrange),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Verification Application: ${_draft.verificationStatus.label}',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: VendorColors.primaryText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showActivityPreviewModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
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
              const SizedBox(height: 20),
              const Icon(Icons.analytics_outlined, size: 36, color: VendorColors.primaryOrange),
              const SizedBox(height: 12),
              Text(
                'Business Activity Log',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: VendorColors.primaryText,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Order transactions, appointment milestones, and attendee check-ins will be logged here in real time after admin verification.',
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  color: VendorColors.secondaryText,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  void _showActionLockedModal(String actionName) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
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
              Row(
                children: [
                  const Icon(Icons.lock_outline_rounded, color: VendorColors.primaryOrange, size: 22),
                  const SizedBox(width: 8),
                  Text(
                    '$actionName (Preview Only)',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: VendorColors.primaryText,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Live business management for "$actionName" is currently locked. Business operations will become active once your registration documents receive Passwala Admin authorization.',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w400,
                  color: VendorColors.secondaryText,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  double _calculateProfileCompletion() {
    int total = 10;
    int filled = 0;
    if (_draft.businessName.isNotEmpty) filled++;
    if (_draft.ownerLegalName.isNotEmpty) filled++;
    if (_draft.businessContactMobile.isNotEmpty) filled++;
    if (_draft.streetRoad.isNotEmpty) filled++;
    if (_draft.mapLocationConfirmed) filled++;
    if (_draft.weeklySchedule.isNotEmpty) filled++;
    if (_draft.serviceRadiusKm > 0 || _draft.coveredCities.isNotEmpty) filled++;
    if (_draft.isBusinessProofUploaded) filled++;
    if (_draft.isIdentityProofUploaded) filled++;
    if (_draft.isPayoutConfigured) filled++;
    return (filled / total).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final businessTitle = _draft.businessName.isNotEmpty
        ? _draft.businessName
        : 'Your Business';
    final categoryLabel =
        _draft.customBusinessCategory ?? _draft.businessCategory;
    final completion = _calculateProfileCompletion();

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFF6B00).withValues(alpha: 0.12),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  'assets/icon/passwala_vendor_icon.png',
                  width: 34,
                  height: 34,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Passwala Vendor',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: VendorColors.primaryText,
                  ),
                ),
                Text(
                  'Partner Dashboard',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w500,
                    color: VendorColors.secondaryText,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded, size: 22),
            tooltip: 'Notifications',
            onPressed: _showNotificationModal,
          ),
          IconButton(
            icon: const Icon(Icons.account_circle_outlined, size: 24),
            tooltip: 'Account Overview',
            onPressed: _navigateToAccountScreen,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: AppBackground(
        showAmbientGlow: false,
        child: ResponsiveLayout(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Mandatory Read-Only Preview Banner
                DashboardPreviewBanner(status: _draft.verificationStatus),

                // Welcome Header
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome, $businessTitle',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: VendorColors.primaryText,
                              letterSpacing: -0.4,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Managing ${_draft.vendorType.title} • ${_draft.city}',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12.5,
                              color: VendorColors.secondaryText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Business Identity Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: VendorColors.border),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.02),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: VendorColors.lightOrange,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              _draft.vendorType.icon,
                              size: 22,
                              color: VendorColors.primaryOrange,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  businessTitle,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: VendorColors.primaryText,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  categoryLabel.isNotEmpty ? categoryLabel : _draft.vendorType.title,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    color: VendorColors.secondaryText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: _draft.verificationStatus.backgroundColor,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: _draft.verificationStatus.color.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Text(
                              _draft.verificationStatus.label,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: _draft.verificationStatus.color,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      const Divider(height: 1, color: VendorColors.borderSubtle),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.location_on_outlined, size: 14, color: VendorColors.secondaryText),
                              const SizedBox(width: 4),
                              Text(
                                '${_draft.city}, ${_draft.state}',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11.5,
                                  color: VendorColors.secondaryText,
                                ),
                              ),
                            ],
                          ),
                          InkWell(
                            onTap: _navigateToBusinessOverview,
                            child: Text(
                              'View Profile →',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: VendorColors.primaryOrange,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Category-Specific Management Module Card
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Management Modules',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: VendorColors.primaryText,
                      ),
                    ),
                    InkWell(
                      onTap: _navigateToCategoryDashboard,
                      child: Text(
                        'Open ${_draft.vendorType.title} Hub',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: VendorColors.primaryOrange,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                _buildCategoryModules(),

                const SizedBox(height: 22),

                // Setup & Completion Progress Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: VendorColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Business Setup Completion',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: VendorColors.primaryText,
                            ),
                          ),
                          Text(
                            '${(completion * 100).toInt()}% Completed',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: VendorColors.primaryOrange,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: completion,
                          minHeight: 6,
                          backgroundColor: VendorColors.borderSubtle,
                          valueColor: const AlwaysStoppedAnimation<Color>(VendorColors.primaryOrange),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Complete all profile attributes and document attachments to expedite partner compliance approval.',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11.5,
                          color: VendorColors.secondaryText,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: _navigateToBusinessOverview,
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: EdgeInsets.zero,
                          ),
                          child: Text(
                            'Review All Setup Attributes →',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: VendorColors.primaryOrange,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                // Empty State Section
                Text(
                  'Recent Business Activity',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: VendorColors.primaryText,
                  ),
                ),
                const SizedBox(height: 10),
                const DashboardEmptyState(
                  icon: Icons.storefront_outlined,
                  title: 'No Business Activity',
                  message: 'Your business activity will appear here once your account is activated.',
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: VendorBottomNavigation(
        currentIndex: _currentNavIndex,
        onTabSelected: (index) {
          setState(() => _currentNavIndex = index);
          if (index == 1) {
            _navigateToBusinessOverview();
          } else if (index == 2) {
            _showActivityPreviewModal();
          } else if (index == 3) {
            _navigateToAccountScreen();
          }
        },
      ),
    );
  }

  Widget _buildCategoryModules() {
    switch (_draft.vendorType) {
      case VendorCategoryType.retailShop:
        return Column(
          children: [
            DashboardQuickActionCard(
              title: 'Products & Catalog',
              subtitle: 'Preview catalog management & variants',
              icon: Icons.inventory_2_outlined,
              isHighlight: true,
              onTap: _navigateToCategoryDashboard,
            ),
            const SizedBox(height: 8),
            DashboardQuickActionCard(
              title: 'Inventory & Stock',
              subtitle: 'Track real-time SKU availability',
              icon: Icons.warehouse_outlined,
              onTap: () => _showActionLockedModal('Inventory Management'),
            ),
            const SizedBox(height: 8),
            DashboardQuickActionCard(
              title: 'Store Orders',
              subtitle: 'Customer pickup & delivery requests',
              icon: Icons.receipt_long_outlined,
              onTap: () => _showActionLockedModal('Order Management'),
            ),
            const SizedBox(height: 8),
            DashboardQuickActionCard(
              title: 'Revenue & Settlements',
              subtitle: 'Daily settlement reports & fees',
              icon: Icons.account_balance_wallet_outlined,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const VendorEarningsScreen(),
                  ),
                );
              },
            ),
          ],
        );
      case VendorCategoryType.localServices:
        return Column(
          children: [
            DashboardQuickActionCard(
              title: 'Service Offerings',
              subtitle: 'Configured service packages & rates',
              icon: Icons.design_services_outlined,
              isHighlight: true,
              onTap: _navigateToCategoryDashboard,
            ),
            const SizedBox(height: 8),
            DashboardQuickActionCard(
              title: 'Appointments & Bookings',
              subtitle: 'Client appointment queue & visits',
              icon: Icons.calendar_month_outlined,
              onTap: () => _showActionLockedModal('Appointment Calendar'),
            ),
            const SizedBox(height: 8),
            DashboardQuickActionCard(
              title: 'Availability & Working Slots',
              subtitle: 'Daily service visit schedule',
              icon: Icons.more_time_rounded,
              onTap: () => _showActionLockedModal('Slot Management'),
            ),
            const SizedBox(height: 8),
            DashboardQuickActionCard(
              title: 'Service Earnings',
              subtitle: 'Payment records & visit invoices',
              icon: Icons.payments_outlined,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const VendorEarningsScreen(),
                  ),
                );
              },
            ),
          ],
        );
      case VendorCategoryType.eventOrganizer:
        return Column(
          children: [
            DashboardQuickActionCard(
              title: 'Events & Experiences',
              subtitle: 'Created events & listing status',
              icon: Icons.celebration_outlined,
              isHighlight: true,
              onTap: _navigateToCategoryDashboard,
            ),
            const SizedBox(height: 8),
            DashboardQuickActionCard(
              title: 'Ticket Tiers & Pricing',
              subtitle: 'General, VIP, and pass inventory',
              icon: Icons.confirmation_number_outlined,
              onTap: () => _showActionLockedModal('Ticket Tier Config'),
            ),
            const SizedBox(height: 8),
            DashboardQuickActionCard(
              title: 'Attendees & Entry Gate',
              subtitle: 'Attendee registry & QR check-in preview',
              icon: Icons.groups_outlined,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const VendorAttendeesScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 8),
            DashboardQuickActionCard(
              title: 'Ticket Revenue & Payouts',
              subtitle: 'Event ticket gross & platform share',
              icon: Icons.receipt_outlined,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const VendorEarningsScreen(),
                  ),
                );
              },
            ),
          ],
        );
    }
  }
}
