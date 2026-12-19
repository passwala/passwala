import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/state/vendor_account.dart';
import '../../../../core/state/vendor_sync.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../data/models/vendor_ticket_order.dart';
import '../../data/vendor_ticket_order_store.dart';

/// SCREEN 63 – TICKET ORDER ACTION & REFUND PREVIEW
/// Order voiding, cancellation request staging, and refund preview workflow.
class VendorTicketOrderActionScreen extends StatefulWidget {
  final String orderId;
  final bool isRefund;

  const VendorTicketOrderActionScreen({
    super.key,
    required this.orderId,
    this.isRefund = false,
  });

  @override
  State<VendorTicketOrderActionScreen> createState() =>
      _VendorTicketOrderActionScreenState();
}

class _VendorTicketOrderActionScreenState
    extends State<VendorTicketOrderActionScreen> {
  final TextEditingController _remarksController = TextEditingController();
  String _selectedReason = 'Customer Cancellation Request';

  static const List<String> _cancellationReasons = [
    'Customer Cancellation Request',
    'Event Rescheduled / Postponed',
    'Duplicate Pass Booking',
    'Operational / Venue Capacity Limit',
    'Billing Dispute / Fraud Prevention',
    'Other Operational Reason',
  ];

  @override
  void dispose() {
    _remarksController.dispose();
    super.dispose();
  }

  void _showConfirmActionModal(VendorTicketOrder order) {
    showDialog(
      context: context,
      builder: (ctx) {
        final actionTitle = widget.isRefund
            ? 'Process Refund'
            : 'Confirm Order Cancellation';
        final actionNotice = widget.isRefund
            ? 'This action marks the order as Refunded. No financial gateway reversal or customer bank credit will be triggered.'
            : 'This action marks the order as Cancelled. No live cancellation alerts will be dispatched to the passholder.';

        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            '$actionTitle?',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: VendorColors.primaryText,
            ),
          ),
          content: Text(
            actionNotice,
            style: GoogleFonts.poppins(
              fontSize: 12.5,
              color: VendorColors.secondaryText,
              height: 1.4,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(
                'Dismiss',
                style: GoogleFonts.poppins(color: VendorColors.secondaryText),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                _applyOrderAction();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: widget.isRefund
                    ? VendorColors.primaryOrange
                    : const Color(0xFFDC2626),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(widget.isRefund ? 'Confirm Refund' : 'Cancel Order'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _applyOrderAction() async {
    final ok = await runOnServer(
      context,
      () => VendorSync.instance.setOrderStatus(
        widget.orderId,
        'cancelled',
        reason: _selectedReason,
      ),
    );
    if (!ok || !mounted) return;

    final remarks = _remarksController.text.trim().isNotEmpty
        ? _remarksController.text.trim()
        : null;

    if (widget.isRefund) {
      VendorTicketOrderStore.instance.refundOrderPreview(
        widget.orderId,
        reason: _selectedReason,
        notes: remarks,
      );
    } else {
      VendorTicketOrderStore.instance.cancelOrderPreview(
        widget.orderId,
        reason: _selectedReason,
        notes: remarks,
      );
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.isRefund
              ? 'Tickets cancelled. Wallet payment refunded to the customer.'
              : 'Tickets cancelled. The customer has been told.',
          style: GoogleFonts.poppins(color: Colors.white),
        ),
        backgroundColor: widget.isRefund
            ? VendorColors.primaryOrange
            : const Color(0xFFDC2626),
      ),
    );

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final order = VendorTicketOrderStore.instance.findOrderById(widget.orderId);

    if (order == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Order Action')),
        body: const Center(child: Text('Order Unavailable')),
      );
    }

    final isEligible =
        order.status == TicketOrderStatus.confirmed ||
        order.status == TicketOrderStatus.pending;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isRefund ? 'Refund' : 'Cancel Ticket Order',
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
                // Local Preview Banner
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
                        Icons.shield_outlined,
                        size: 18,
                        color: VendorColors.secondaryText,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'This change is saved on this phone. Refunds and customer messages start once your account is live.',
                          style: GoogleFonts.poppins(
                            fontSize: 11.5,
                            color: VendorColors.secondaryText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Order Summary Card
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
                      Text(
                        'Target Order',
                        style: GoogleFonts.poppins(
                          fontSize: 11.5,
                          color: VendorColors.secondaryText,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${order.orderReference} • ₹${order.totalAmount.toStringAsFixed(2)}',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: VendorColors.primaryText,
                        ),
                      ),
                      const Divider(
                        height: 18,
                        color: VendorColors.borderSubtle,
                      ),
                      Text(
                        order.eventTitle,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: VendorColors.primaryText,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${order.ticketCategoryName} • ${order.quantity} passes • ${order.customerName}',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: VendorColors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                if (!isEligible) ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: VendorColors.surfaceSubtle,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: VendorColors.border),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          size: 18,
                          color: VendorColors.secondaryText,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'This order is already marked as "${order.status.label}" and cannot be cancelled or refunded again.',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: VendorColors.secondaryText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  // Action Reason Selection
                  Text(
                    widget.isRefund
                        ? 'Reason for Refund *'
                        : 'Reason for Cancellation *',
                    style: GoogleFonts.poppins(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: VendorColors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: VendorColors.border),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedReason,
                        isExpanded: true,
                        items: _cancellationReasons.map((r) {
                          return DropdownMenuItem(
                            value: r,
                            child: Text(
                              r,
                              style: GoogleFonts.poppins(fontSize: 13),
                            ),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() => _selectedReason = val);
                          }
                        },
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Optional Remarks
                  Text(
                    'Optional Internal Remarks',
                    style: GoogleFonts.poppins(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: VendorColors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _remarksController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText:
                          'Add internal organizer notes regarding this resolution...',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: VendorColors.border,
                        ),
                      ),
                      contentPadding: const EdgeInsets.all(12),
                    ),
                    style: GoogleFonts.poppins(fontSize: 13),
                  ),

                  const SizedBox(height: 24),

                  PrimaryButton(
                    text: widget.isRefund
                        ? 'Confirm Refund'
                        : 'Confirm Order Cancellation',
                    onPressed: () => _showConfirmActionModal(order),
                    icon: widget.isRefund
                        ? Icons.replay_rounded
                        : Icons.cancel_outlined,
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
}
