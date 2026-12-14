import 'package:flutter/material.dart';
import '../../../../core/widgets/awning.dart';
import '../../../../core/widgets/shop_mark_glyph.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/state/vendor_session.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../events/presentation/screens/vendor_create_event_screen.dart';
import '../../../services/presentation/screens/vendor_add_service_screen.dart';
import '../../../../core/api/vendor_api.dart';
import '../../../../core/state/vendor_sync.dart';
import '../../../appointments/data/models/vendor_appointment_draft.dart';
import '../../../appointments/data/vendor_appointment_store.dart';
import '../../../appointments/presentation/screens/vendor_appointments_screen.dart';
import '../../../events/data/vendor_event_store.dart';
import '../../../inventory/presentation/screens/vendor_inventory_screen.dart';
import '../../../orders/data/models/vendor_order.dart';
import '../../../orders/data/vendor_order_store.dart';
import '../../../orders/presentation/screens/vendor_orders_screen.dart';
import '../../../product_catalog/data/vendor_catalog_store.dart';
import '../../../services/data/vendor_service_store.dart';
import '../../../services/presentation/screens/vendor_service_availability_screen.dart';
import '../../../shop_setup/vendor_shop_setup_screen.dart';
import '../../../ticket_orders/data/models/vendor_ticket_order.dart';
import '../../../ticket_orders/data/vendor_ticket_order_store.dart';
import '../../../ticket_orders/presentation/screens/vendor_ticket_orders_screen.dart';
import '../../../../core/widgets/passwala_mark.dart';
import '../../../../core/widgets/vendor_category_card.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../vendor_registration/data/models/vendor_registration_draft.dart';
import '../widgets/dashboard_empty_state.dart';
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

  const VendorMainDashboardScreen({super.key, required this.draft});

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
    // Account and other screens read the same details from the store.
    VendorAccountStore.instance.updateDraft(_draft);
    VendorSync.instance.addListener(_onSync);
    VendorSync.instance.loadAll();
  }

  @override
  void dispose() {
    VendorSync.instance.removeListener(_onSync);
    super.dispose();
  }

  void _onSync() {
    if (!mounted) return;
    final shop = VendorSync.instance.shop;
    final city = '${shop?['city'] ?? ''}';
    final cat = '${(shop?['category'] as Map?)?['name'] ?? ''}';
    setState(() {
      if (city.isNotEmpty && city != _draft.city) {
        _draft = _draft.copyWith(city: city);
      }
      if (cat.isNotEmpty && cat != _draft.businessCategory) {
        _draft = _draft.copyWith(businessCategory: cat);
      }
    });
  }

  Future<void> _refresh() => VendorSync.instance.loadAll();

  void _open(Widget page) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
    if (mounted) setState(() {});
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

    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => destination));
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
                'Notifications',
                style: GoogleFonts.poppins(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: VendorColors.primaryText,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'System alerts, customer order pings, and verification updates will appear here once live operations are activated.',
                style: GoogleFonts.poppins(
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
                    const Icon(
                      Icons.shield_outlined,
                      size: 20,
                      color: VendorColors.primaryOrange,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Verification Application: ${_draft.verificationStatus.label}',
                        style: GoogleFonts.poppins(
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
              const Icon(
                Icons.analytics_outlined,
                size: 36,
                color: VendorColors.primaryOrange,
              ),
              const SizedBox(height: 12),
              Text(
                'Business Activity Log',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: VendorColors.primaryText,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Order transactions, appointment milestones, and attendee check-ins will be logged here in real time after admin verification.',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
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
      backgroundColor: VendorColors.background,
      body: ResponsiveLayout(
        padding: EdgeInsets.zero,
        scrollable: false,
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.zero,
                      child: _DashboardHeader(
                        businessTitle: businessTitle,
                        subtitle: categoryLabel.isNotEmpty
                            ? [
                                categoryLabel,
                                _draft.city,
                              ].where((s) => s.isNotEmpty).join(' • ')
                            : [
                                _draft.vendorType.title,
                                _draft.city,
                              ].where((s) => s.isNotEmpty).join(' • '),
                        statusLabel: _statusLabel,
                        vendorIcon: _draft.vendorType.icon,
                        itemsLabel: _itemsLabel,
                        ordersToday:
                            '${VendorSync.instance.stats['ordersToday'] ?? 0}',
                        earnedToday: _rupees(
                          VendorSync.instance.stats['earnedToday'],
                        ),
                        itemsCount: '$_itemsCount',
                        onBell: _showNotificationModal,
                        onAvatar: _navigateToAccountScreen,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                      child: _SetupCard(
                        completion: completion,
                        onTap: _navigateToBusinessOverview,
                      ),
                    ),
                  ],
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                sliver: SliverList.list(
                  children: [
                    if (VendorSync.instance.lastError != null) ...[
                      _SyncProblem(
                        message: VendorSync.instance.lastError!,
                        onRetry: _refresh,
                      ),
                      const SizedBox(height: 14),
                    ],
                    _AddMainCard(
                      type: _draft.vendorType,
                      onTap: _openMainAdd,
                      done:
                          _draft.vendorType == VendorCategoryType.retailShop &&
                          VendorSync.instance.hasShop,
                    ),
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        Text(
                          'Manage',
                          style: GoogleFonts.poppins(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: VendorColors.primaryText,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Spacer(),
                        Flexible(
                          flex: 3,
                          child: TextButton.icon(
                            onPressed: _navigateToCategoryDashboard,
                            iconAlignment: IconAlignment.end,
                            icon: const Icon(
                              Icons.arrow_forward_rounded,
                              size: 16,
                            ),
                            label: Text(
                              '${_draft.vendorType.title} hub',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    _buildCategoryModules(),
                    const SizedBox(height: 24),
                    Text(
                      'Recent activity',
                      style: GoogleFonts.poppins(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: VendorColors.primaryText,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ..._recentActivity(),
                  ],
                ),
              ),
            ],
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

  String get _statusLabel {
    final s = VendorApi.instance.profile?.status;
    if (s == 'suspended') return 'Suspended';
    if (VendorSync.instance.loading) return 'Syncing...';
    return 'Live';
  }

  int get _itemsCount {
    switch (_draft.vendorType) {
      case VendorCategoryType.retailShop:
        return VendorCatalogStore.instance.totalCount;
      case VendorCategoryType.localServices:
        return VendorServiceStore.instance.totalCount;
      case VendorCategoryType.eventOrganizer:
        return VendorEventStore.instance.totalEventsCount;
    }
  }

  static String _rupees(dynamic v) {
    final n = v is num ? v : num.tryParse('${v ?? 0}') ?? 0;
    return n == n.roundToDouble()
        ? '₹${n.toInt()}'
        : '₹${n.toStringAsFixed(2)}';
  }

  /// Latest customer orders and bookings (any kind), newest first.
  List<Widget> _recentActivity() {
    final rows =
        <({DateTime at, String title, String sub, IconData icon, Widget page})>[
          for (final o in VendorOrderStore.instance.orders)
            (
              at: o.createdAt,
              title: '${o.customerName} • ${o.totalItemCount} item(s)',
              sub: '${o.status.label} • ${_rupees(o.totalAmount)}',
              icon: Icons.shopping_bag_rounded,
              page: VendorOrdersScreen(draft: _draft),
            ),
          for (final a in VendorAppointmentStore.instance.appointments)
            (
              at: a.createdAt,
              title:
                  '${a.customerDetails.customerName} • ${a.serviceDetails.serviceTitle}',
              sub: '${a.status.label} • ${a.timeSlot}',
              icon: Icons.event_available_rounded,
              page: VendorAppointmentsScreen(draft: _draft),
            ),
          for (final t in VendorTicketOrderStore.instance.orders)
            (
              at: t.createdAt,
              title: '${t.customerName} • ${t.quantity} ticket(s)',
              sub: '${t.eventTitle} • ${t.status.label}',
              icon: Icons.confirmation_number_rounded,
              page: VendorTicketOrdersScreen(draft: _draft),
            ),
        ]..sort((a, b) => b.at.compareTo(a.at));
    if (rows.isEmpty) {
      return const [
        DashboardEmptyState(
          icon: Icons.insights_rounded,
          title: 'No activity yet',
          message: 'New orders and bookings from customers will show up here.',
        ),
      ];
    }
    return [
      for (final r in rows.take(5))
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            child: ListTile(
              onTap: () => _open(r.page),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: VendorColors.border),
              ),
              leading: Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: VendorColors.lightOrange,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  r.icon,
                  color: VendorColors.primaryOrange,
                  size: 20,
                ),
              ),
              title: Text(
                r.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: Text(
                r.sub,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 11.5,
                  color: VendorColors.secondaryText,
                ),
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
            ),
          ),
        ),
    ];
  }

  void _openMainAdd() async {
    final Widget page;
    switch (_draft.vendorType) {
      case VendorCategoryType.retailShop:
        page = const VendorShopSetupScreen();
      case VendorCategoryType.localServices:
        page = VendorAddServiceScreen(draft: _draft);
      case VendorCategoryType.eventOrganizer:
        page = VendorCreateEventScreen(draft: _draft);
    }
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
    if (mounted) setState(() {});
  }

  String get _itemsLabel {
    switch (_draft.vendorType) {
      case VendorCategoryType.retailShop:
        return 'Products';
      case VendorCategoryType.localServices:
        return 'Services';
      case VendorCategoryType.eventOrganizer:
        return 'Events';
    }
  }

  void _openEarnings() => Navigator.of(
    context,
  ).push(MaterialPageRoute(builder: (context) => const VendorEarningsScreen()));

  Widget _buildCategoryModules() {
    final List<_Module> modules;
    switch (_draft.vendorType) {
      case VendorCategoryType.retailShop:
        modules = [
          _Module(
            'Products',
            'Catalog & prices',
            Icons.shopping_basket_rounded,
            _navigateToCategoryDashboard,
          ),
          _Module(
            'Stock',
            'What is in store',
            Icons.inventory_rounded,
            () => _open(VendorInventoryScreen(draft: _draft)),
          ),
          _Module(
            'Orders',
            'Pickup & delivery',
            Icons.receipt_long_rounded,
            () => _open(VendorOrdersScreen(draft: _draft)),
          ),
          _Module(
            'Earnings',
            'Payments & payouts',
            Icons.account_balance_wallet_rounded,
            _openEarnings,
          ),
        ];
      case VendorCategoryType.localServices:
        modules = [
          _Module(
            'Services',
            'Packages & rates',
            Icons.handyman_rounded,
            _navigateToCategoryDashboard,
          ),
          _Module(
            'Bookings',
            'Customer visits',
            Icons.event_available_rounded,
            () => _open(VendorAppointmentsScreen(draft: _draft)),
          ),
          _Module(
            'Time slots',
            'When you work',
            Icons.schedule_rounded,
            () => _open(VendorServiceAvailabilityScreen(draft: _draft)),
          ),
          _Module(
            'Earnings',
            'Payments & invoices',
            Icons.payments_rounded,
            _openEarnings,
          ),
        ];
      case VendorCategoryType.eventOrganizer:
        modules = [
          _Module(
            'Events',
            'Your listings',
            Icons.celebration_rounded,
            _navigateToCategoryDashboard,
          ),
          _Module(
            'Tickets',
            'Who booked',
            Icons.confirmation_number_rounded,
            () => _open(VendorTicketOrdersScreen(draft: _draft)),
          ),
          _Module(
            'Attendees',
            'Guest list & entry',
            Icons.qr_code_scanner_rounded,
            () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const VendorAttendeesScreen(),
              ),
            ),
          ),
          _Module(
            'Earnings',
            'Ticket revenue',
            Icons.payments_rounded,
            _openEarnings,
          ),
        ];
    }
    Widget pair(int a) => SizedBox(
      height: 132,
      child: Row(
        children: [
          Expanded(
            child: _ModuleTile(module: modules[a], highlight: a == 0),
          ),
          const SizedBox(width: 12),
          Expanded(child: _ModuleTile(module: modules[a + 1])),
        ],
      ),
    );
    return Column(children: [pair(0), const SizedBox(height: 12), pair(2)]);
  }
}

class _Module {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _Module(this.title, this.subtitle, this.icon, this.onTap);
}

class _ModuleTile extends StatelessWidget {
  final _Module module;
  final bool highlight;

  const _ModuleTile({required this.module, this.highlight = false});

  @override
  Widget build(BuildContext context) {
    final fg = highlight ? Colors.white : VendorColors.primaryText;
    return Material(
      color: highlight ? null : Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: Ink(
        decoration: BoxDecoration(
          gradient: highlight ? VendorColors.primaryGradient : null,
          borderRadius: BorderRadius.circular(20),
          border: highlight ? null : Border.all(color: VendorColors.border),
        ),
        child: InkWell(
          onTap: module.onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: highlight
                        ? Colors.white.withValues(alpha: 0.22)
                        : VendorColors.lightOrange,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(
                    module.icon,
                    size: 22,
                    color: highlight
                        ? Colors.white
                        : VendorColors.primaryOrange,
                  ),
                ),
                const Spacer(),
                Text(
                  module.title,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: fg,
                  ),
                ),
                Text(
                  module.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 11.5,
                    color: highlight
                        ? Colors.white.withValues(alpha: 0.85)
                        : VendorColors.secondaryText,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Orange header: brand, greeting, business, status and today's numbers.
class _DashboardHeader extends StatelessWidget {
  final String businessTitle;
  final String subtitle;
  final String statusLabel;
  final IconData vendorIcon;
  final String itemsLabel;
  final String ordersToday;
  final String earnedToday;
  final String itemsCount;
  final VoidCallback onBell;
  final VoidCallback onAvatar;

  const _DashboardHeader({
    required this.businessTitle,
    required this.subtitle,
    required this.statusLabel,
    required this.vendorIcon,
    required this.itemsLabel,
    required this.ordersToday,
    required this.earnedToday,
    required this.itemsCount,
    required this.onBell,
    required this.onAvatar,
  });

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return ClipPath(
      clipper: const ScallopClipper(scallop: 40, depth: 14),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFF7A1A), Color(0xFFFF5A00)],
          ),
        ),
        child: Stack(
          children: [
            // Big faint "P" mark for a branded, unique look.
            Positioned(
              right: -40,
              top: top + 10,
              child: Opacity(opacity: 0.10, child: ShopMarkGlyph(size: 210)),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(20, top + 12, 12, 34),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const PasswalaMark(
                        size: 38,
                        inverted: true,
                        shadow: false,
                      ),
                      const SizedBox(width: 10),
                      const PasswalaWordmark(
                        fontSize: 17,
                        onOrange: true,
                        stacked: false,
                      ),
                      const Spacer(),
                      _HeaderButton(
                        icon: Icons.notifications_none_rounded,
                        onTap: onBell,
                      ),
                      _HeaderButton(
                        icon: Icons.person_outline_rounded,
                        onTap: onAvatar,
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  Text(
                    'Namaste,',
                    style: GoogleFonts.poppins(
                      fontSize: 13.5,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Text(
                      businessTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(vendorIcon, size: 14, color: Colors.white),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          statusLabel,
                          style: GoogleFonts.poppins(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: VendorColors.primaryOrange,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Row(
                      children: [
                        _Stat(
                          icon: Icons.shopping_bag_outlined,
                          value: ordersToday,
                          label: 'Orders today',
                        ),
                        const SizedBox(width: 10),
                        _Stat(
                          icon: Icons.currency_rupee_rounded,
                          value: earnedToday,
                          label: 'Earned today',
                        ),
                        const SizedBox(width: 10),
                        _Stat(
                          icon: Icons.grid_view_rounded,
                          value: itemsCount,
                          label: itemsLabel,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _HeaderButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 6),
      child: Material(
        color: Colors.white.withValues(alpha: 0.18),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Icon(icon, color: Colors.white, size: 21),
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _Stat({required this.icon, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 16, color: Colors.white),
            const SizedBox(height: 6),
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 10.5,
                color: Colors.white.withValues(alpha: 0.85),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// White card over the header edge: how much of the setup is done.
class _SetupCard extends StatelessWidget {
  final double completion;
  final VoidCallback onTap;

  const _SetupCard({required this.completion, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final percent = (completion * 100).round();
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.07),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              SizedBox(
                width: 54,
                height: 54,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox.expand(
                      child: CircularProgressIndicator(
                        value: completion,
                        strokeWidth: 5,
                        strokeCap: StrokeCap.round,
                        backgroundColor: VendorColors.lightOrange,
                        color: VendorColors.primaryOrange,
                      ),
                    ),
                    Text(
                      '$percent%',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: VendorColors.primaryText,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      percent >= 100 ? 'Setup complete' : 'Finish your setup',
                      style: GoogleFonts.poppins(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: VendorColors.primaryText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Add details and documents to go live faster.',
                      style: GoogleFonts.poppins(
                        fontSize: 11.5,
                        color: VendorColors.secondaryText,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: VendorColors.primaryOrange,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Big "Add your shop / Add a service / Create an event" card.
class _AddMainCard extends StatelessWidget {
  final VendorCategoryType type;
  final VoidCallback onTap;

  /// The shop is already added: the card edits it instead.
  final bool done;

  const _AddMainCard({
    required this.type,
    required this.onTap,
    this.done = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: VendorColors.primaryText,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          children: [
            Positioned(
              right: -18,
              bottom: -24,
              child: Icon(
                type.icon,
                size: 120,
                color: Colors.white.withValues(alpha: 0.06),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      gradient: VendorColors.primaryGradient,
                      borderRadius: BorderRadius.circular(17),
                    ),
                    child: Icon(
                      done ? Icons.storefront_rounded : Icons.add_rounded,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          done ? 'Your shop' : type.addLabel,
                          style: GoogleFonts.poppins(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          done
                              ? 'Edit details, timings and photo. Then add products.'
                              : type.addHint,
                          style: GoogleFonts.poppins(
                            fontSize: 11.5,
                            height: 1.35,
                            color: Colors.white.withValues(alpha: 0.75),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 34,
                    height: 34,
                    decoration: const BoxDecoration(
                      color: VendorColors.primaryOrange,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.arrow_forward_rounded,
                      size: 18,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shown when the server could not be reached.
class _SyncProblem extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _SyncProblem({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFECACA)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.cloud_off_rounded,
            color: Color(0xFFB91C1C),
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: const Color(0xFF7F1D1D),
              ),
            ),
          ),
          TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}
