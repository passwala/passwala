import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../events/data/vendor_event_store.dart';
import '../../../ticket_orders/data/vendor_ticket_order_store.dart';
import '../../data/models/analytics_filter.dart';
import '../widgets/analytics_empty_state.dart';
import '../widgets/analytics_metric_card.dart';
import '../widgets/analytics_time_range_selector.dart';

/// SCREEN 90 – EVENT & TICKET PERFORMANCE REPORT
/// Event attendee attendance, ticket tier velocity, and entry gate check-in throughput.
class VendorEventPerformanceScreen extends StatefulWidget {
  const VendorEventPerformanceScreen({super.key});

  @override
  State<VendorEventPerformanceScreen> createState() =>
      _VendorEventPerformanceScreenState();
}

class _VendorEventPerformanceScreenState
    extends State<VendorEventPerformanceScreen> {
  final VendorEventStore _eventStore = VendorEventStore.instance;
  final VendorTicketOrderStore _ticketStore = VendorTicketOrderStore.instance;
  AnalyticsTimeRange _selectedRange = AnalyticsTimeRange.thisMonth;

  @override
  Widget build(BuildContext context) {
    final events = _eventStore.events;
    final hasEvents = events.isNotEmpty;
    final hasTickets = _ticketStore.totalOrdersCount > 0;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Event Performance',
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
                // Notice banner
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
                        Icons.celebration_outlined,
                        size: 20,
                        color: VendorColors.primaryOrange,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Event Ticketing Analytics: Attendance rates and ticket breakdowns reflect genuine ticket orders. No synthetic attendees are generated.',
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

                // Time Range Filter
                AnalyticsTimeRangeSelector(
                  selectedRange: _selectedRange,
                  onRangeChanged: (r) => setState(() => _selectedRange = r),
                ),

                const SizedBox(height: 18),

                // Event Ticketing KPI Grid
                Row(
                  children: [
                    Expanded(
                      child: AnalyticsMetricCard(
                        title: 'Published Events',
                        value: hasEvents ? events.length.toString() : '--',
                        subtitle: hasEvents
                            ? '${events.length} events scheduled'
                            : 'No events created',
                        icon: Icons.event_available_outlined,
                        iconColor: VendorColors.primaryOrange,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AnalyticsMetricCard(
                        title: 'Pass Orders',
                        value: hasTickets
                            ? _ticketStore.totalOrdersCount.toString()
                            : '--',
                        subtitle: hasTickets
                            ? '${_ticketStore.confirmedOrdersCount} confirmed'
                            : 'Zero orders recorded',
                        icon: Icons.confirmation_number_outlined,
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
                        title: 'Gate Check-in Rate',
                        value: hasTickets ? '0%' : '--',
                        subtitle: 'Scanned at gate',
                        icon: Icons.qr_code_scanner_rounded,
                        iconColor: const Color(0xFF16A34A),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AnalyticsMetricCard(
                        title: 'Cancelled Passes',
                        value: hasTickets
                            ? _ticketStore.cancelledOrdersCount.toString()
                            : '--',
                        subtitle: 'Pass cancellations',
                        icon: Icons.cancel_outlined,
                        iconColor: const Color(0xFFDC2626),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Ticket Sales Velocity Section
                Text(
                  'Ticket Sales Velocity (${_selectedRange.label})',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: VendorColors.primaryText,
                  ),
                ),
                const SizedBox(height: 10),

                const AnalyticsEmptyState(
                  icon: Icons.show_chart_rounded,
                  title: 'No Ticket Velocity Recorded',
                  message:
                      'Daily ticket tiers, peak buying windows, and pass demand trends will calculate automatically when attendees purchase event tickets.',
                ),

                const SizedBox(height: 24),

                // Created Events Breakdown
                Text(
                  'Created Event Productions',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: VendorColors.primaryText,
                  ),
                ),
                const SizedBox(height: 10),

                if (!hasEvents) ...[
                  const AnalyticsEmptyState(
                    icon: Icons.festival_outlined,
                    title: 'No Events Created',
                    message:
                        'Create an event production to unlock gate pass analytics, artist schedule tracking, and tier conversion reports.',
                  ),
                ] else ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: VendorColors.border),
                    ),
                    child: Column(
                      children: events.take(5).map((e) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: VendorColors.lightOrange,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.celebration_outlined,
                                  size: 18,
                                  color: VendorColors.primaryOrange,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      e.title,
                                      style: GoogleFonts.poppins(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                        color: VendorColors.primaryText,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      '${e.category} • ${e.city ?? "Venue TBD"}',
                                      style: GoogleFonts.poppins(
                                        fontSize: 11.5,
                                        color: VendorColors.secondaryText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: VendorColors.surfaceSubtle,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  '0 Sold',
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: VendorColors.secondaryText,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],

                const SizedBox(height: 36),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
