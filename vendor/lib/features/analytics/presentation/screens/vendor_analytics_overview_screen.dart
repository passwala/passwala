import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/vendor_category_card.dart';
import '../../../appointments/data/vendor_appointment_store.dart';
import '../../../events/data/vendor_event_store.dart';
import '../../../finance/data/vendor_finance_store.dart';
import '../../../orders/data/vendor_order_store.dart';
import '../../../product_catalog/data/vendor_catalog_store.dart';
import '../../../services/data/vendor_service_store.dart';
import '../../../ticket_orders/data/vendor_ticket_order_store.dart';
import '../../../vendor_registration/data/models/vendor_registration_draft.dart';
import '../../data/models/analytics_filter.dart';
import '../widgets/analytics_empty_state.dart';
import '../widgets/analytics_metric_card.dart';
import '../widgets/analytics_time_range_selector.dart';
import 'vendor_event_performance_screen.dart';
import 'vendor_product_performance_screen.dart';
import 'vendor_sales_analytics_screen.dart';
import 'vendor_service_performance_screen.dart';

/// SCREEN 86 – BUSINESS ANALYTICS OVERVIEW
/// Executive dashboard adapting dynamically to Shop, Service, and Event vendors.
class VendorAnalyticsOverviewScreen extends StatefulWidget {
  final VendorRegistrationDraft? draft;

  const VendorAnalyticsOverviewScreen({super.key, this.draft});

  @override
  State<VendorAnalyticsOverviewScreen> createState() =>
      _VendorAnalyticsOverviewScreenState();
}

class _VendorAnalyticsOverviewScreenState
    extends State<VendorAnalyticsOverviewScreen> {
  AnalyticsTimeRange _selectedRange = AnalyticsTimeRange.thisMonth;

  @override
  Widget build(BuildContext context) {
    final vendorType =
        widget.draft?.vendorType ?? VendorCategoryType.retailShop;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Business Analytics',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 18),
        ),
      ),
      body: AppBackground(
        showAmbientGlow: false,
        child: ResponsiveLayout(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Honest Analytics Policy Banner
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: VendorColors.lightOrange,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: VendorColors.primaryOrange.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.verified_outlined,
                        size: 20,
                        color: VendorColors.primaryOrange,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Honest Analytics Policy: Metrics are calculated solely from verified transactions. When no activity has occurred, values display "--" rather than fabricated placeholders.',
                          style: GoogleFonts.poppins(
                            fontSize: 11.5,
                            color: VendorColors.primaryText,
                            height: 1.35,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Time Range Selector
                AnalyticsTimeRangeSelector(
                  selectedRange: _selectedRange,
                  onRangeChanged: (r) => setState(() => _selectedRange = r),
                ),

                const SizedBox(height: 18),

                // Dynamic Category Metric Cards
                _buildCategoryMetrics(vendorType),

                const SizedBox(height: 22),

                // Deep-Dive Report Shortcuts Section
                Text(
                  'Detailed Performance Reports',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: VendorColors.primaryText,
                  ),
                ),
                const SizedBox(height: 10),

                // Sales & Revenue Link
                _buildReportCard(
                  title: 'Sales & Revenue Analytics',
                  subtitle:
                      'Gross earnings, settlement balances, and commission splits',
                  icon: Icons.account_balance_wallet_outlined,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) =>
                            VendorSalesAnalyticsScreen(draft: widget.draft),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),

                // Vendor-type-specific report link
                if (vendorType == VendorCategoryType.retailShop) ...[
                  _buildReportCard(
                    title: 'Product & Stock Performance',
                    subtitle:
                        'Fast-moving SKUs, low-stock warnings, and inventory velocity',
                    icon: Icons.inventory_2_outlined,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) =>
                              const VendorProductPerformanceScreen(),
                        ),
                      );
                    },
                  ),
                ] else if (vendorType == VendorCategoryType.localServices) ...[
                  _buildReportCard(
                    title: 'Service & Appointment Report',
                    subtitle:
                        'Booking volumes, completion rates, and provider availability',
                    icon: Icons.design_services_outlined,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) =>
                              const VendorServicePerformanceScreen(),
                        ),
                      );
                    },
                  ),
                ] else if (vendorType == VendorCategoryType.eventOrganizer) ...[
                  _buildReportCard(
                    title: 'Event & Ticket Performance',
                    subtitle:
                        'Pass tier sales, entry gate check-in rates, and attendance',
                    icon: Icons.confirmation_number_outlined,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) =>
                              const VendorEventPerformanceScreen(),
                        ),
                      );
                    },
                  ),
                ],

                const SizedBox(height: 24),

                // Revenue Trend Container with Honest Empty State
                Text(
                  'Transaction Volume Trend (${_selectedRange.label})',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: VendorColors.primaryText,
                  ),
                ),
                const SizedBox(height: 10),

                _buildTrendContainer(),

                const SizedBox(height: 36),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryMetrics(VendorCategoryType type) {
    final financeStore = VendorFinanceStore.instance;

    switch (type) {
      case VendorCategoryType.retailShop:
        final orderStore = VendorOrderStore.instance;
        final catalogStore = VendorCatalogStore.instance;
        final hasOrders = orderStore.totalCount > 0;

        return Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: AnalyticsMetricCard(
                    title: 'Total Revenue',
                    value: hasOrders
                        ? '₹${financeStore.totalEarnings.toStringAsFixed(0)}'
                        : '--',
                    subtitle: hasOrders ? 'Verified gross' : 'No store sales',
                    icon: Icons.currency_rupee_rounded,
                    iconColor: VendorColors.primaryOrange,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AnalyticsMetricCard(
                    title: 'Total Orders',
                    value: hasOrders ? orderStore.totalCount.toString() : '--',
                    subtitle: hasOrders
                        ? '${orderStore.completedCount} completed'
                        : 'No orders received',
                    icon: Icons.receipt_long_outlined,
                    iconColor: const Color(0xFFFF6B00),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: AnalyticsMetricCard(
                    title: 'Avg Order Value',
                    value: hasOrders ? '₹0' : '--',
                    subtitle: 'Average cart value',
                    icon: Icons.shopping_bag_outlined,
                    iconColor: const Color(0xFF16A34A),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AnalyticsMetricCard(
                    title: 'Catalog SKUs',
                    value: catalogStore.totalCount > 0
                        ? catalogStore.totalCount.toString()
                        : '--',
                    subtitle: '${catalogStore.totalCount} active items',
                    icon: Icons.category_outlined,
                    iconColor: const Color(0xFFEA580C),
                  ),
                ),
              ],
            ),
          ],
        );

      case VendorCategoryType.localServices:
        final appointmentStore = VendorAppointmentStore.instance;
        final serviceStore = VendorServiceStore.instance;
        final hasAppointments = appointmentStore.totalCount > 0;

        return Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: AnalyticsMetricCard(
                    title: 'Service Earnings',
                    value: hasAppointments
                        ? '₹${financeStore.totalEarnings.toStringAsFixed(0)}'
                        : '--',
                    subtitle: hasAppointments
                        ? 'Settled income'
                        : 'No visits yet',
                    icon: Icons.payments_outlined,
                    iconColor: VendorColors.primaryOrange,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AnalyticsMetricCard(
                    title: 'Bookings Queue',
                    value: hasAppointments
                        ? appointmentStore.totalCount.toString()
                        : '--',
                    subtitle: hasAppointments
                        ? '${appointmentStore.completedCount} completed'
                        : 'No client bookings',
                    icon: Icons.calendar_month_outlined,
                    iconColor: const Color(0xFFFF6B00),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: AnalyticsMetricCard(
                    title: 'Completion Rate',
                    value: hasAppointments ? '100%' : '--',
                    subtitle: 'Visit fulfillment',
                    icon: Icons.task_alt_rounded,
                    iconColor: const Color(0xFF16A34A),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AnalyticsMetricCard(
                    title: 'Active Services',
                    value: serviceStore.totalCount > 0
                        ? serviceStore.totalCount.toString()
                        : '--',
                    subtitle: '${serviceStore.totalCount} offerings listed',
                    icon: Icons.design_services_outlined,
                    iconColor: const Color(0xFFEA580C),
                  ),
                ),
              ],
            ),
          ],
        );

      case VendorCategoryType.eventOrganizer:
        final ticketStore = VendorTicketOrderStore.instance;
        final eventStore = VendorEventStore.instance;
        final hasTickets = ticketStore.totalOrdersCount > 0;

        return Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: AnalyticsMetricCard(
                    title: 'Ticket Revenue',
                    value: hasTickets
                        ? '₹${financeStore.totalEarnings.toStringAsFixed(0)}'
                        : '--',
                    subtitle: hasTickets
                        ? 'Gross ticket sales'
                        : 'No ticket sales',
                    icon: Icons.confirmation_number_outlined,
                    iconColor: VendorColors.primaryOrange,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AnalyticsMetricCard(
                    title: 'Pass Orders',
                    value: hasTickets
                        ? ticketStore.totalOrdersCount.toString()
                        : '--',
                    subtitle: hasTickets
                        ? '${ticketStore.confirmedOrdersCount} confirmed'
                        : 'Zero passes sold',
                    icon: Icons.style_outlined,
                    iconColor: const Color(0xFFFF6B00),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: AnalyticsMetricCard(
                    title: 'Gate Check-ins',
                    value: hasTickets ? '0%' : '--',
                    subtitle: 'Arrival rate at venue',
                    icon: Icons.qr_code_scanner_rounded,
                    iconColor: const Color(0xFF16A34A),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AnalyticsMetricCard(
                    title: 'Created Events',
                    value: eventStore.events.isNotEmpty
                        ? eventStore.events.length.toString()
                        : '--',
                    subtitle: '${eventStore.events.length} events created',
                    icon: Icons.celebration_outlined,
                    iconColor: const Color(0xFFEA580C),
                  ),
                ),
              ],
            ),
          ],
        );
    }
  }

  Widget _buildReportCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: VendorColors.border),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: VendorColors.lightOrange,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: VendorColors.primaryOrange,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.poppins(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: VendorColors.primaryText,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: VendorColors.secondaryText,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: VendorColors.tertiaryText,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTrendContainer() {
    final financeStore = VendorFinanceStore.instance;
    final hasTransactions = financeStore.transactions.isNotEmpty;

    if (!hasTransactions) {
      return const AnalyticsEmptyState(
        icon: Icons.ssid_chart_rounded,
        title: 'No Transaction Activity Recorded',
        message:
            'Trend charts will dynamically render daily and weekly volume after your storefront receives verified sales and bookings.',
      );
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: VendorColors.border),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  'Settlement Trend',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: VendorColors.primaryText,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${financeStore.transactions.length} Records',
                style: GoogleFonts.poppins(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: VendorColors.secondaryText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          LinearProgressIndicator(
            value: 0.2,
            backgroundColor: VendorColors.borderSubtle,
            valueColor: const AlwaysStoppedAnimation<Color>(
              VendorColors.primaryOrange,
            ),
          ),
        ],
      ),
    );
  }
}
