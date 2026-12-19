import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import '../../../../core/widgets/app_text_scale.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../events/data/vendor_event_store.dart';
import '../../../vendor_registration/data/models/vendor_registration_draft.dart';
import '../../data/models/vendor_ticket_order.dart';
import '../../data/vendor_ticket_order_store.dart';
import '../widgets/ticket_order_card.dart';
import '../widgets/ticket_order_empty_state.dart';
import 'vendor_ticket_order_details_screen.dart';

/// SCREEN 61 – EVENT TICKET ORDERS LIST
/// Comprehensive pass and ticket booking management overview for event organizers.
class VendorTicketOrdersScreen extends StatefulWidget {
  final String? initialEventId;
  final VendorRegistrationDraft? draft;

  const VendorTicketOrdersScreen({super.key, this.initialEventId, this.draft});

  @override
  State<VendorTicketOrdersScreen> createState() =>
      _VendorTicketOrdersScreenState();
}

class _VendorTicketOrdersScreenState extends State<VendorTicketOrdersScreen> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedEventId;
  TicketOrderStatus? _selectedStatusFilter;

  @override
  void initState() {
    super.initState();
    _selectedEventId = widget.initialEventId;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<VendorTicketOrder> get _filteredOrders {
    final store = VendorTicketOrderStore.instance;
    return store.orders.where((o) {
      if (_selectedEventId != null && o.eventId != _selectedEventId) {
        return false;
      }

      if (_selectedStatusFilter != null && o.status != _selectedStatusFilter) {
        return false;
      }

      final query = _searchController.text.trim().toLowerCase();
      if (query.isNotEmpty) {
        final matchesRef = o.orderReference.toLowerCase().contains(query);
        final matchesCustomer = o.customerName.toLowerCase().contains(query);
        final matchesCategory = o.ticketCategoryName.toLowerCase().contains(
          query,
        );
        if (!matchesRef && !matchesCustomer && !matchesCategory) return false;
      }

      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final store = VendorTicketOrderStore.instance;
    final events = VendorEventStore.instance.events;
    final filtered = _filteredOrders;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Ticket Orders',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
      ),
      body: AppBackground(
        showAmbientGlow: false,
        child: ResponsiveLayout(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Preview Mode Disclaimer
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: VendorColors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: VendorColors.border),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      size: 16,
                      color: VendorColors.secondaryText,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Ticket orders go live once your account is approved.',
                        style: GoogleFonts.poppins(
                          fontSize: 11.5,
                          color: VendorColors.secondaryText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Summary Metrics Grid (from honest local records)
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                mainAxisExtent: tileHeight(context, 112),
                children: [
                  _buildSummaryTile(
                    title: 'Total Orders',
                    count: store.totalOrdersCount,
                    subtitle: 'Local order records',
                    icon: Icons.confirmation_number_outlined,
                    color: VendorColors.primaryOrange,
                  ),
                  _buildSummaryTile(
                    title: 'Confirmed',
                    count: store.confirmedOrdersCount,
                    subtitle: 'Valid ticket passes',
                    icon: Icons.check_circle_outline_rounded,
                    color: const Color(0xFF059669),
                  ),
                  _buildSummaryTile(
                    title: 'Pending',
                    count: store.pendingOrdersCount,
                    subtitle: 'Payment processing',
                    icon: Icons.hourglass_top_rounded,
                    color: const Color(0xFFD97706),
                  ),
                  _buildSummaryTile(
                    title: 'Cancelled / Refunded',
                    count:
                        store.cancelledOrdersCount + store.refundedOrdersCount,
                    subtitle: 'Voided ticket passes',
                    icon: Icons.cancel_outlined,
                    color: const Color(0xFF6B7280),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // Event Selector Dropdown
              if (events.isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: VendorColors.border),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String?>(
                      value: _selectedEventId,
                      isExpanded: true,
                      hint: Text(
                        'All Events (${events.length})',
                        style: GoogleFonts.poppins(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      items: [
                        DropdownMenuItem<String?>(
                          value: null,
                          child: Text(
                            'All Events',
                            style: GoogleFonts.poppins(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        ...events.map((e) {
                          return DropdownMenuItem<String?>(
                            value: e.id,
                            child: Text(
                              e.title,
                              style: GoogleFonts.poppins(fontSize: 12.5),
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }),
                      ],
                      onChanged: (val) {
                        setState(() => _selectedEventId = val);
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],

              // Search Bar
              TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Search order reference or customer...',
                  prefixIcon: const Icon(Icons.search_rounded, size: 20),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: VendorColors.border),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                ),
                style: GoogleFonts.poppins(fontSize: 13),
              ),

              const SizedBox(height: 10),

              // Status Filter Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        label: const Text('All Orders'),
                        selected: _selectedStatusFilter == null,
                        selectedColor: VendorColors.lightOrange,
                        backgroundColor: Colors.white,
                        side: BorderSide(
                          color: _selectedStatusFilter == null
                              ? VendorColors.primaryOrange
                              : VendorColors.border,
                        ),
                        labelStyle: GoogleFonts.poppins(
                          fontSize: 11.5,
                          fontWeight: _selectedStatusFilter == null
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: _selectedStatusFilter == null
                              ? VendorColors.primaryOrange
                              : VendorColors.secondaryText,
                        ),
                        onSelected: (val) {
                          if (val) setState(() => _selectedStatusFilter = null);
                        },
                      ),
                    ),
                    ...TicketOrderStatus.values.map((status) {
                      final isSelected = _selectedStatusFilter == status;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text(status.label),
                          selected: isSelected,
                          selectedColor: status.color.withValues(alpha: 0.15),
                          backgroundColor: Colors.white,
                          side: BorderSide(
                            color: isSelected
                                ? status.color
                                : VendorColors.border,
                          ),
                          labelStyle: GoogleFonts.poppins(
                            fontSize: 11.5,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isSelected
                                ? status.color
                                : VendorColors.secondaryText,
                          ),
                          onSelected: (val) {
                            setState(() {
                              _selectedStatusFilter = val ? status : null;
                            });
                          },
                        ),
                      );
                    }),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Orders List or Empty State
              Expanded(
                child: filtered.isEmpty
                    ? const SingleChildScrollView(
                        child: TicketOrderEmptyState(),
                      )
                    : ListView.separated(
                        itemCount: filtered.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final order = filtered[index];
                          return TicketOrderCard(
                            order: order,
                            onTap: () {
                              Navigator.of(context)
                                  .push(
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          VendorTicketOrderDetailsScreen(
                                            orderId: order.id,
                                          ),
                                    ),
                                  )
                                  .then((_) => setState(() {}));
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryTile({
    required String title,
    required int count,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: VendorColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: VendorColors.secondaryText,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 14, color: color),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            count.toString(),
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: VendorColors.primaryText,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 10.5,
              color: VendorColors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }
}
