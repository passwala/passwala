import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../attendees/data/vendor_attendee_store.dart';
import '../../../attendees/presentation/screens/vendor_attendees_screen.dart';
import '../../data/models/vendor_ticket_order.dart';
import '../../data/vendor_ticket_order_store.dart';
import '../widgets/ticket_order_status_badge.dart';
import 'vendor_ticket_order_action_screen.dart';

/// SCREEN 62 – TICKET ORDER DETAILS
/// Diagnostic overview of pass purchase details, attendee allocations, and status lifecycle.
class VendorTicketOrderDetailsScreen extends StatefulWidget {
  final String orderId;

  const VendorTicketOrderDetailsScreen({super.key, required this.orderId});

  @override
  State<VendorTicketOrderDetailsScreen> createState() =>
      _VendorTicketOrderDetailsScreenState();
}

class _VendorTicketOrderDetailsScreenState
    extends State<VendorTicketOrderDetailsScreen> {
  @override
  Widget build(BuildContext context) {
    final order = VendorTicketOrderStore.instance.findOrderById(widget.orderId);

    if (order == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Order Details')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.receipt_long_outlined,
                  size: 48,
                  color: VendorColors.secondaryText,
                ),
                const SizedBox(height: 14),
                Text(
                  'Order Record Unavailable',
                  style: GoogleFonts.poppins(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'No local ticket order record matches this identifier.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    color: VendorColors.secondaryText,
                  ),
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Back to Orders'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final d = order.createdAt;
    final dateStr =
        '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year} at ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
    final attendees = VendorAttendeeStore.instance.getAttendeesForOrder(
      order.id,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          order.orderReference,
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
      ),
      body: AppBackground(
        showAmbientGlow: false,
        child: ResponsiveLayout(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Order Reference & Status Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: VendorColors.border),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Order Reference',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: VendorColors.secondaryText,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            order.orderReference,
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: VendorColors.primaryText,
                            ),
                          ),
                        ],
                      ),
                      TicketOrderStatusBadge(status: order.status),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // Event & Ticket Details
                _buildSectionContainer(
                  title: 'Event & Pass Details',
                  icon: Icons.confirmation_number_outlined,
                  children: [
                    _buildRow(
                      icon: Icons.celebration_outlined,
                      label: 'Event',
                      value: order.eventTitle,
                    ),
                    const Divider(height: 16, color: VendorColors.borderSubtle),
                    _buildRow(
                      icon: Icons.style_outlined,
                      label: 'Ticket Tier',
                      value: order.ticketCategoryName,
                    ),
                    const Divider(height: 16, color: VendorColors.borderSubtle),
                    _buildRow(
                      icon: Icons.groups_outlined,
                      label: 'Quantity',
                      value: '${order.quantity} passes',
                    ),
                    const Divider(height: 16, color: VendorColors.borderSubtle),
                    _buildRow(
                      icon: Icons.calendar_today_outlined,
                      label: 'Booked On',
                      value: dateStr,
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // Customer Details
                _buildSectionContainer(
                  title: 'Purchaser Information',
                  icon: Icons.person_outline_rounded,
                  children: [
                    _buildRow(
                      icon: Icons.badge_outlined,
                      label: 'Name',
                      value: order.customerName,
                    ),
                    const Divider(height: 16, color: VendorColors.borderSubtle),
                    _buildRow(
                      icon: Icons.phone_outlined,
                      label: 'Mobile',
                      value: order.customerPhone,
                    ),
                    if (order.customerEmail != null &&
                        order.customerEmail!.isNotEmpty) ...[
                      const Divider(
                        height: 16,
                        color: VendorColors.borderSubtle,
                      ),
                      _buildRow(
                        icon: Icons.email_outlined,
                        label: 'Email',
                        value: order.customerEmail!,
                      ),
                    ],
                  ],
                ),

                const SizedBox(height: 14),

                // Price Breakdown & Settlement
                _buildSectionContainer(
                  title: 'Payment & Price Breakdown',
                  icon: Icons.receipt_long_outlined,
                  children: [
                    _buildRow(
                      icon: Icons.currency_rupee_rounded,
                      label: 'Unit Price (${order.ticketCategoryName})',
                      value: '₹${order.unitPrice.toStringAsFixed(2)}',
                    ),
                    const Divider(height: 16, color: VendorColors.borderSubtle),
                    _buildRow(
                      icon: Icons.calculate_outlined,
                      label:
                          'Subtotal (${order.quantity} × ₹${order.unitPrice.toStringAsFixed(0)})',
                      value:
                          '₹${(order.unitPrice * order.quantity).toStringAsFixed(2)}',
                    ),
                    const Divider(height: 16, color: VendorColors.borderSubtle),
                    _buildRow(
                      icon: Icons.account_balance_wallet_outlined,
                      label: 'Total Paid',
                      value: '₹${order.totalAmount.toStringAsFixed(2)}',
                    ),
                    const Divider(height: 16, color: VendorColors.borderSubtle),
                    _buildRow(
                      icon: Icons.payment_outlined,
                      label: 'Payment Status',
                      value: order.paymentStatus,
                    ),
                  ],
                ),

                // Timeline History
                if (order.timeline.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  _buildSectionContainer(
                    title: 'Order Activity Timeline',
                    icon: Icons.history_rounded,
                    children: order.timeline.map((event) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: VendorColors.surfaceSubtle,
                                shape: BoxShape.circle,
                                border: Border.all(color: VendorColors.border),
                              ),
                              child: Icon(
                                event.icon,
                                size: 14,
                                color: VendorColors.primaryOrange,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    event.title,
                                    style: GoogleFonts.poppins(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: VendorColors.primaryText,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    event.description,
                                    style: GoogleFonts.poppins(
                                      fontSize: 11.5,
                                      color: VendorColors.secondaryText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ],

                const SizedBox(height: 20),

                // Action: View Attendees
                PrimaryButton(
                  text: 'View Assigned Attendees (${attendees.length})',
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => VendorAttendeesScreen(
                          initialEventId: order.eventId,
                        ),
                      ),
                    );
                  },
                  icon: Icons.groups_outlined,
                ),

                const SizedBox(height: 10),

                // Action: Cancel / Refund Preview (Only when eligible)
                if (order.status == TicketOrderStatus.confirmed ||
                    order.status == TicketOrderStatus.pending) ...[
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.of(context)
                                .push(
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        VendorTicketOrderActionScreen(
                                          orderId: order.id,
                                          isRefund: false,
                                        ),
                                  ),
                                )
                                .then((_) => setState(() {}));
                          },
                          icon: const Icon(Icons.cancel_outlined, size: 15),
                          label: Text(
                            'Cancel Order',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFFDC2626),
                            side: const BorderSide(color: Color(0xFFDC2626)),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.of(context)
                                .push(
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        VendorTicketOrderActionScreen(
                                          orderId: order.id,
                                          isRefund: true,
                                        ),
                                  ),
                                )
                                .then((_) => setState(() {}));
                          },
                          icon: const Icon(Icons.replay_rounded, size: 15),
                          label: Text(
                            'Refund',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: VendorColors.primaryOrange,
                            side: const BorderSide(
                              color: VendorColors.primaryOrange,
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],

                const SizedBox(height: 28),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionContainer({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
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
            children: [
              Icon(icon, size: 18, color: VendorColors.primaryOrange),
              const SizedBox(width: 8),
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: VendorColors.primaryText,
                ),
              ),
            ],
          ),
          const Divider(height: 18, color: VendorColors.borderSubtle),
          ...children,
        ],
      ),
    );
  }

  Widget _buildRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 15, color: VendorColors.secondaryText),
        const SizedBox(width: 8),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
            color: VendorColors.secondaryText,
          ),
        ),
        const Spacer(),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: GoogleFonts.poppins(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: VendorColors.primaryText,
            ),
          ),
        ),
      ],
    );
  }
}
