import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/state/vendor_sync.dart';
import '../../../events/data/vendor_event_store.dart';
import '../../../ticket_orders/data/models/vendor_ticket_order.dart';
import '../../../ticket_orders/data/vendor_ticket_order_store.dart';
import '../widgets/dashboard_record_list.dart';
import '../../../events/presentation/screens/vendor_create_event_screen.dart';
import '../../../events/presentation/screens/vendor_event_schedule_screen.dart';
import '../../../events/presentation/screens/vendor_events_screen.dart';
import '../../../events/presentation/screens/vendor_ticket_categories_screen.dart';
import '../../../tours/presentation/screens/vendor_tours_screen.dart';
import '../../../attendees/presentation/screens/vendor_attendees_screen.dart';
import '../../../finance/presentation/screens/vendor_earnings_screen.dart';
import '../../../ticket_orders/presentation/screens/vendor_ticket_orders_screen.dart';
import '../../../offers/presentation/screens/vendor_offers_screen.dart';
import '../../../reviews/presentation/screens/vendor_reviews_screen.dart';
import '../../../communications/presentation/screens/vendor_inbox_screen.dart';
import '../../../analytics/presentation/screens/vendor_analytics_overview_screen.dart';
import '../../../vendor_registration/data/models/vendor_registration_draft.dart';
import '../widgets/dashboard_empty_state.dart';
import '../widgets/dashboard_preview_banner.dart';
import '../widgets/dashboard_quick_action_card.dart';
import '../widgets/dashboard_summary_card.dart';
import 'vendor_business_overview_screen.dart';
import '../widgets/vendor_bottom_navigation.dart';
import '../widgets/vendor_tab_router.dart';

/// SCREEN 29 – EVENT ORGANIZER DASHBOARD
/// Dedicated operational hub preview for festival producers, event coordinators, and ticketed gatherings.
class VendorEventDashboardScreen extends StatefulWidget {
  final VendorRegistrationDraft draft;

  const VendorEventDashboardScreen({super.key, required this.draft});

  @override
  State<VendorEventDashboardScreen> createState() =>
      _VendorEventDashboardScreenState();
}

class _VendorEventDashboardScreenState
    extends State<VendorEventDashboardScreen> {
  int _selectedTicketTab = 0;

  // The queues are the real ticket order statuses (from the customer app).
  static const List<TicketOrderStatus> _tabStatuses = [
    TicketOrderStatus.confirmed, // customer bookings arrive confirmed
    TicketOrderStatus.pending,
    TicketOrderStatus.cancelled,
    TicketOrderStatus.refunded,
  ];

  List<VendorTicketOrder> _ordersIn(TicketOrderStatus s) =>
      VendorTicketOrderStore.instance.orders
          .where((o) => o.status == s)
          .toList();

  List<String> get _ticketTabs => [
    for (final s in _tabStatuses) '${s.label} (${_ordersIn(s).length})',
  ];

  /// Tickets sold = quantity of confirmed orders.
  int get _attendees => _ordersIn(
    TicketOrderStatus.confirmed,
  ).fold(0, (sum, o) => sum + o.quantity);

  @override
  void initState() {
    super.initState();
    VendorSync.instance.addListener(_changed);
    // Fresh orders every time the Business tab opens.
    VendorSync.instance.loadAll();
  }

  @override
  void dispose() {
    VendorSync.instance.removeListener(_changed);
    super.dispose();
  }

  // Until the vendor taps a queue, show the first one that has something.
  bool _pickedTab = false;

  void _changed() {
    if (!mounted) return;
    setState(() {
      if (_pickedTab) return;
      for (var i = 0; i < 4; i++) {
        if (_ordersIn(_tabStatuses[i]).isNotEmpty) {
          _selectedTicketTab = i;
          break;
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final draft = widget.draft;
    final businessTitle = draft.businessName.isNotEmpty
        ? draft.businessName
        : 'Your Event Agency';
    final categoryLabel =
        draft.customBusinessCategory ?? draft.businessCategory;

    return Scaffold(
      bottomNavigationBar: VendorBottomNavigation(
        currentIndex: 1,
        onTabSelected: (i) => openVendorTab(context, i, draft),
      ),
      appBar: AppBar(
        title: Text(
          'Events & Festivals Hub',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.celebration_outlined, size: 22),
            tooltip: 'Organizer Overview',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) =>
                      VendorBusinessOverviewScreen(draft: draft),
                ),
              );
            },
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
                DashboardPreviewBanner(status: draft.verificationStatus),

                // Organizer Profile Header
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: VendorColors.border),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: VendorColors.lightOrange,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.festival_outlined,
                          size: 24,
                          color: VendorColors.primaryOrange,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              businessTitle,
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: VendorColors.primaryText,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '$categoryLabel • ${draft.organizerType?.label ?? "Event Organization"}',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: VendorColors.secondaryText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // Summary Cards without fake numbers or sales figures
                Text(
                  'Event Operations Summary',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: VendorColors.primaryText,
                  ),
                ),
                const SizedBox(height: 10),

                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 1.35,
                  children: [
                    DashboardSummaryCard(
                      title: 'Total Events',
                      emptyValue: VendorEventStore.instance.totalEventsCount > 0
                          ? '${VendorEventStore.instance.totalEventsCount}'
                          : '--',
                      subtitle: VendorEventStore.instance.totalEventsCount > 0
                          ? '${VendorEventStore.instance.draftEventsCount} drafts, ${VendorEventStore.instance.scheduledEventsCount} scheduled'
                          : 'No events published yet',
                      icon: Icons.event_note_outlined,
                    ),
                    DashboardSummaryCard(
                      title: 'Ticket Orders',
                      emptyValue:
                          VendorTicketOrderStore.instance.totalOrdersCount > 0
                          ? '${VendorTicketOrderStore.instance.totalOrdersCount}'
                          : '--',
                      subtitle:
                          VendorTicketOrderStore.instance.totalOrdersCount > 0
                          ? '${VendorTicketOrderStore.instance.confirmedOrdersCount} confirmed, ${VendorTicketOrderStore.instance.pendingOrdersCount} pending'
                          : 'No ticket orders yet',
                      icon: Icons.confirmation_number_outlined,
                    ),
                    DashboardSummaryCard(
                      title: 'Ticket Tiers',
                      emptyValue:
                          VendorEventStore.instance.ticketCategories.isNotEmpty
                          ? '${VendorEventStore.instance.ticketCategories.length}'
                          : '--',
                      subtitle:
                          VendorEventStore.instance.ticketCategories.isNotEmpty
                          ? '${VendorEventStore.instance.ticketCategories.length} active tiers configured'
                          : 'Tiers not configured',
                      icon: Icons.local_activity_outlined,
                    ),
                    DashboardSummaryCard(
                      title: 'Total Attendees',
                      emptyValue: _attendees > 0 ? '$_attendees' : '--',
                      subtitle: _attendees > 0
                          ? 'Tickets sold (confirmed orders)'
                          : 'No tickets sold yet',
                      icon: Icons.group_outlined,
                      accentColor: Color(0xFF059669),
                    ),
                  ],
                ),

                const SizedBox(height: 22),

                // Event Management Preview Shortcuts
                Text(
                  'Event & Ticketing Management',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: VendorColors.primaryText,
                  ),
                ),
                const SizedBox(height: 10),

                DashboardQuickActionCard(
                  title: 'Create New Event',
                  subtitle: 'Publish schedule, venue, date & line-up',
                  icon: Icons.add_box_outlined,
                  isHighlight: true,
                  onTap: () {
                    Navigator.of(context)
                        .push(
                          MaterialPageRoute(
                            builder: (context) =>
                                VendorCreateEventScreen(draft: draft),
                          ),
                        )
                        .then((_) => setState(() {}));
                  },
                ),
                const SizedBox(height: 8),
                DashboardQuickActionCard(
                  title: 'Manage Created Events',
                  subtitle: 'Edit event details, banners & venue maps',
                  icon: Icons.event_available_outlined,
                  onTap: () {
                    Navigator.of(context)
                        .push(
                          MaterialPageRoute(
                            builder: (context) =>
                                VendorEventsScreen(draft: draft),
                          ),
                        )
                        .then((_) => setState(() {}));
                  },
                ),
                const SizedBox(height: 8),
                DashboardQuickActionCard(
                  title: 'Ticket Categories & Passes',
                  subtitle: 'General, VIP, Early Bird & Group passes',
                  icon: Icons.style_outlined,
                  onTap: () {
                    Navigator.of(context)
                        .push(
                          MaterialPageRoute(
                            builder: (context) =>
                                const VendorTicketCategoriesScreen(),
                          ),
                        )
                        .then((_) => setState(() {}));
                  },
                ),
                const SizedBox(height: 8),
                DashboardQuickActionCard(
                  title: 'Tours',
                  subtitle: 'Routes, per-person prices, seats & bookings',
                  icon: Icons.tour_rounded,
                  onTap: () {
                    Navigator.of(context)
                        .push(
                          MaterialPageRoute(
                            builder: (context) => const VendorToursScreen(),
                          ),
                        )
                        .then((_) => setState(() {}));
                  },
                ),
                const SizedBox(height: 8),
                DashboardQuickActionCard(
                  title: 'Event Schedule & Timings',
                  subtitle: 'Single or multi-day artist schedules',
                  icon: Icons.calendar_view_day_outlined,
                  onTap: () {
                    Navigator.of(context)
                        .push(
                          MaterialPageRoute(
                            builder: (context) =>
                                const VendorEventScheduleScreen(),
                          ),
                        )
                        .then((_) => setState(() {}));
                  },
                ),
                const SizedBox(height: 8),
                DashboardQuickActionCard(
                  title: 'Ticket Orders & Sales',
                  subtitle: 'View booking passes, buyer contact & status',
                  icon: Icons.receipt_long_outlined,
                  onTap: () {
                    Navigator.of(context)
                        .push(
                          MaterialPageRoute(
                            builder: (context) =>
                                const VendorTicketOrdersScreen(),
                          ),
                        )
                        .then((_) => setState(() {}));
                  },
                ),
                const SizedBox(height: 8),
                DashboardQuickActionCard(
                  title: 'Attendees & Check-in Desk',
                  subtitle: 'Guest directory & entry gate check-in station',
                  icon: Icons.groups_outlined,
                  onTap: () {
                    Navigator.of(context)
                        .push(
                          MaterialPageRoute(
                            builder: (context) => const VendorAttendeesScreen(),
                          ),
                        )
                        .then((_) => setState(() {}));
                  },
                ),
                const SizedBox(height: 8),
                DashboardQuickActionCard(
                  title: 'Ticket Revenue & Payouts',
                  subtitle: 'Gross ticket earnings, platform fee & settlements',
                  icon: Icons.account_balance_wallet_outlined,
                  onTap: () {
                    Navigator.of(context)
                        .push(
                          MaterialPageRoute(
                            builder: (context) => const VendorEarningsScreen(),
                          ),
                        )
                        .then((_) => setState(() {}));
                  },
                ),
                const SizedBox(height: 8),
                DashboardQuickActionCard(
                  title: 'Promotions & Promo Codes',
                  subtitle: 'Create special package discounts and pass coupons',
                  icon: Icons.local_offer_outlined,
                  onTap: () {
                    Navigator.of(context)
                        .push(
                          MaterialPageRoute(
                            builder: (context) =>
                                VendorOffersScreen(draft: draft),
                          ),
                        )
                        .then((_) => setState(() {}));
                  },
                ),
                const SizedBox(height: 8),
                DashboardQuickActionCard(
                  title: 'Attendee Reviews & Feedback',
                  subtitle: 'Guest ratings and public organizer responses',
                  icon: Icons.rate_review_outlined,
                  onTap: () {
                    Navigator.of(context)
                        .push(
                          MaterialPageRoute(
                            builder: (context) => const VendorReviewsScreen(),
                          ),
                        )
                        .then((_) => setState(() {}));
                  },
                ),
                const SizedBox(height: 8),
                DashboardQuickActionCard(
                  title: 'Attendee Communications & Inquiries',
                  subtitle: 'Pass-holder messages and gate access inquiries',
                  icon: Icons.chat_outlined,
                  onTap: () {
                    Navigator.of(context)
                        .push(
                          MaterialPageRoute(
                            builder: (context) => const VendorInboxScreen(),
                          ),
                        )
                        .then((_) => setState(() {}));
                  },
                ),
                const SizedBox(height: 8),
                DashboardQuickActionCard(
                  title: 'Event Ticketing & Gate Analytics',
                  subtitle:
                      'Pass conversions, revenue velocity, and attendee rates',
                  icon: Icons.analytics_outlined,
                  onTap: () {
                    Navigator.of(context)
                        .push(
                          MaterialPageRoute(
                            builder: (context) =>
                                VendorAnalyticsOverviewScreen(draft: draft),
                          ),
                        )
                        .then((_) => setState(() {}));
                  },
                ),

                const SizedBox(height: 22),

                // Ticket & Attendee Management Filter
                Text(
                  'Attendee Management',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: VendorColors.primaryText,
                  ),
                ),
                const SizedBox(height: 10),

                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _ticketTabs.asMap().entries.map((entry) {
                      final isSelected = _selectedTicketTab == entry.key;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(entry.value),
                          selected: isSelected,
                          selectedColor: VendorColors.lightOrange,
                          backgroundColor: Colors.white,
                          side: BorderSide(
                            color: isSelected
                                ? VendorColors.primaryOrange
                                : VendorColors.border,
                          ),
                          labelStyle: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isSelected
                                ? VendorColors.primaryOrange
                                : VendorColors.secondaryText,
                          ),
                          onSelected: (val) {
                            if (val) {
                              setState(() {
                                _pickedTab = true;
                                _selectedTicketTab = entry.key;
                              });
                            }
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),

                const SizedBox(height: 12),

                Builder(
                  builder: (context) {
                    final status = _tabStatuses[_selectedTicketTab];
                    final rows = _ordersIn(status)
                      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
                    if (rows.isEmpty) {
                      return DashboardEmptyState(
                        icon: Icons.confirmation_number_outlined,
                        title: 'No ${status.label} Orders',
                        message:
                            'Ticket orders from the Passwala customer app appear here.',
                      );
                    }
                    return DashboardRecordList(
                      records: [
                        for (final o in rows.take(5))
                          DashboardRecord(
                            title:
                                '${o.customerName.isEmpty ? 'Customer' : o.customerName} · ${o.quantity} × ${o.ticketCategoryName.isEmpty ? 'Ticket' : o.ticketCategoryName}',
                            subtitle:
                                '${o.eventTitle} · ${shortWhen(o.createdAt)}',
                            trailing: rupees(o.totalAmount),
                            status: o.status.label,
                            statusColor: o.status.color,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    const VendorTicketOrdersScreen(),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 22),

                // Organizer Coverage Scope & Cities
                Text(
                  'Event Geographic Coverage Scope',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: VendorColors.primaryText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Scope configured during onboarding registration.',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: VendorColors.secondaryText,
                  ),
                ),
                const SizedBox(height: 10),

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: VendorColors.border),
                  ),
                  child: Column(
                    children: [
                      _buildCoverageRow(
                        icon: Icons.public_outlined,
                        label: 'Coverage Scope',
                        value: draft.eventCoverageType.label,
                      ),
                      const Divider(
                        height: 16,
                        color: VendorColors.borderSubtle,
                      ),
                      _buildCoverageRow(
                        icon: Icons.location_city_rounded,
                        label: 'Primary City',
                        value: draft.primaryCity.isNotEmpty
                            ? draft.primaryCity
                            : draft.city,
                      ),
                      const Divider(
                        height: 16,
                        color: VendorColors.borderSubtle,
                      ),
                      _buildCoverageRow(
                        icon: Icons.map_outlined,
                        label: 'Additional Event Cities',
                        value: draft.coveredCities.isNotEmpty
                            ? draft.coveredCities.join(', ')
                            : 'None Selected',
                      ),
                      const Divider(
                        height: 16,
                        color: VendorColors.borderSubtle,
                      ),
                      _buildCoverageRow(
                        icon: Icons.mail_outline_rounded,
                        label: 'Organizer Email',
                        value: draft.businessContactEmail.isNotEmpty
                            ? draft.businessContactEmail
                            : 'Not Provided',
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCoverageRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 18, color: VendorColors.primaryOrange),
        const SizedBox(width: 10),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: VendorColors.secondaryText,
          ),
        ),
        const Spacer(),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: VendorColors.primaryText,
            ),
          ),
        ),
      ],
    );
  }
}
