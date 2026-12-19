import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/state/vendor_account.dart';
import '../../../../core/state/vendor_sync.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../vendor_registration/data/models/vendor_registration_draft.dart';
import '../../data/models/vendor_order.dart';
import '../../data/vendor_order_store.dart';
import '../widgets/order_empty_state.dart';
import '../widgets/order_preview_banner.dart';

/// SCREEN 43 – ACCEPT / REJECT ORDER
/// Interface for reviewing an incoming order and previewing accept/reject actions.
/// All decision outcomes are local preview only without real backend or customer notification.
class VendorOrderActionScreen extends StatefulWidget {
  final VendorRegistrationDraft? draft;
  final VendorOrder? order;

  const VendorOrderActionScreen({super.key, this.draft, this.order});

  @override
  State<VendorOrderActionScreen> createState() =>
      _VendorOrderActionScreenState();
}

class _VendorOrderActionScreenState extends State<VendorOrderActionScreen> {
  OrderRejectionReason _selectedReason = OrderRejectionReason.itemUnavailable;
  final TextEditingController _notesController = TextEditingController();
  bool _isRejectMode = false;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _confirmAcceptOrder() {
    final o = widget.order;
    if (o == null) return;

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(
              Icons.check_circle_outline_rounded,
              color: VendorColors.success,
              size: 24,
            ),
            const SizedBox(width: 8),
            Text(
              'Accept Order',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
          ],
        ),
        content: Text(
          'The customer will get a notification that you accepted it.',
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: VendorColors.secondaryText,
            height: 1.45,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                color: VendorColors.secondaryText,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final ok = await runOnServer(
                context,
                () => VendorSync.instance.setOrderStatus(o.id, 'confirmed'),
              );
              if (!ok || !mounted) return;
              VendorOrderStore.instance.updateOrderStatus(
                o.id,
                OrderStatus.accepted,
                notes: _notesController.text.trim().isNotEmpty
                    ? _notesController.text.trim()
                    : null,
              );
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  behavior: SnackBarBehavior.floating,
                  backgroundColor: VendorColors.primaryText,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  content: Text(
                    'Order #${shortOrderId(o.id)} accepted.',
                    style: GoogleFonts.poppins(
                      fontSize: 12.5,
                      color: Colors.white,
                    ),
                  ),
                ),
              );
              Navigator.pop(context, true);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: VendorColors.success,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              'Confirm Acceptance',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmRejectOrder() {
    final o = widget.order;
    if (o == null) return;

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(
              Icons.cancel_outlined,
              color: Color(0xFFDC2626),
              size: 24,
            ),
            const SizedBox(width: 8),
            Text(
              'Reject Order',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'The customer will be told and any wallet payment is refunded.',
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: VendorColors.secondaryText,
                height: 1.45,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                color: VendorColors.secondaryText,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final ok = await runOnServer(
                context,
                () => VendorSync.instance.setOrderStatus(
                  o.id,
                  'cancelled',
                  reason: _selectedReason.label,
                ),
              );
              if (!ok || !mounted) return;
              VendorOrderStore.instance.updateOrderStatus(
                o.id,
                OrderStatus.cancelled,
                reason: _selectedReason.label,
                notes: _notesController.text.trim().isNotEmpty
                    ? _notesController.text.trim()
                    : null,
              );
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  behavior: SnackBarBehavior.floating,
                  backgroundColor: const Color(0xFFDC2626),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  content: Text(
                    'Order #${shortOrderId(o.id)} rejected.',
                    style: GoogleFonts.poppins(
                      fontSize: 12.5,
                      color: Colors.white,
                    ),
                  ),
                ),
              );
              Navigator.pop(context, true);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              'Confirm Rejection',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final o = widget.order;

    return Scaffold(
      backgroundColor: VendorColors.background,
      appBar: AppBar(
        title: Text(
          o != null ? 'Order #${shortOrderId(o.id)}' : 'Review Order',
          style: GoogleFonts.poppins(
            color: VendorColors.primaryText,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: AppBackground(
        showAmbientGlow: false,
        child: ResponsiveLayout(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: o == null ? _buildNoOrderAvailable() : _buildDecisionForm(o),
        ),
      ),
    );
  }

  Widget _buildNoOrderAvailable() {
    return Column(
      children: [
        const OrderPreviewBanner(
          message:
              'No genuine order is available to review. This decision interface will activate automatically when real customer orders are received.',
        ),
        const Spacer(),
        const OrderEmptyState(
          title: 'Order Decision Unavailable',
          message:
              'Accept and reject decision workflows require an incoming customer order. When orders are placed through the customer app, they will appear here for vendor review.',
          icon: Icons.assignment_outlined,
        ),
        const Spacer(),
        PrimaryButton(
          text: 'Return to Orders',
          variant: ButtonVariant.secondary,
          onPressed: () => Navigator.pop(context),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildDecisionForm(VendorOrder o) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner
          const OrderPreviewBanner(
            message: 'Customers are notified once your shop is live.',
          ),
          const SizedBox(height: 14),

          // Order Brief Card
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
                    Flexible(
                      child: Text(
                        'Order #${o.id}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: VendorColors.primaryText,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '₹${o.totalAmount.toStringAsFixed(2)}',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: VendorColors.primaryOrange,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${o.customerName} • ${o.totalItemCount} items • ${o.fulfillmentMethod.label}',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: VendorColors.secondaryText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Decision Mode Selector
          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: const Center(child: Text('Accept Order')),
                  selected: !_isRejectMode,
                  selectedColor: const Color(0xFFDCFCE7),
                  backgroundColor: Colors.white,
                  side: BorderSide(
                    color: !_isRejectMode
                        ? VendorColors.success
                        : VendorColors.border,
                    width: !_isRejectMode ? 1.6 : 1.0,
                  ),
                  labelStyle: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: !_isRejectMode
                        ? FontWeight.w700
                        : FontWeight.w500,
                    color: !_isRejectMode
                        ? VendorColors.success
                        : VendorColors.secondaryText,
                  ),
                  onSelected: (val) {
                    if (val) setState(() => _isRejectMode = false);
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ChoiceChip(
                  label: const Center(child: Text('Reject Order')),
                  selected: _isRejectMode,
                  selectedColor: const Color(0xFFFEE2E2),
                  backgroundColor: Colors.white,
                  side: BorderSide(
                    color: _isRejectMode
                        ? const Color(0xFFDC2626)
                        : VendorColors.border,
                    width: _isRejectMode ? 1.6 : 1.0,
                  ),
                  labelStyle: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: _isRejectMode
                        ? FontWeight.w700
                        : FontWeight.w500,
                    color: _isRejectMode
                        ? const Color(0xFFDC2626)
                        : VendorColors.secondaryText,
                  ),
                  onSelected: (val) {
                    if (val) setState(() => _isRejectMode = true);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // If Reject Mode: show rejection reason selector
          if (_isRejectMode) ...[
            Text(
              'Select Rejection Reason *',
              style: GoogleFonts.poppins(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: VendorColors.primaryText,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: VendorColors.border),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<OrderRejectionReason>(
                  value: _selectedReason,
                  isExpanded: true,
                  icon: const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: VendorColors.secondaryText,
                  ),
                  items: OrderRejectionReason.values.map((reason) {
                    return DropdownMenuItem<OrderRejectionReason>(
                      value: reason,
                      child: Text(
                        reason.label,
                        style: GoogleFonts.poppins(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: VendorColors.primaryText,
                        ),
                      ),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedReason = val);
                  },
                ),
              ),
            ),
            const SizedBox(height: 14),
          ],

          // Optional Notes
          Text(
            _isRejectMode
                ? 'Rejection Notes (Optional)'
                : 'Acceptance Notes / Prep Estimate (Optional)',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: VendorColors.primaryText,
            ),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: _notesController,
            maxLines: 2,
            style: GoogleFonts.poppins(fontSize: 13),
            decoration: InputDecoration(
              hintText: _isRejectMode
                  ? 'e.g. Stock replenishment scheduled for tomorrow...'
                  : 'e.g. Preparing order immediately, ready in 15 mins...',
              hintStyle: GoogleFonts.poppins(
                fontSize: 12.5,
                color: VendorColors.secondaryText,
              ),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: VendorColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: VendorColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: VendorColors.primaryOrange,
                  width: 1.6,
                ),
              ),
              contentPadding: const EdgeInsets.all(12),
            ),
          ),
          const SizedBox(height: 24),

          // Primary Decision Button
          if (!_isRejectMode)
            PrimaryButton(text: 'Accept Order', onPressed: _confirmAcceptOrder)
          else
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _confirmRejectOrder,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFDC2626),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Reject Order',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: Colors.white,
                  ),
                ),
              ),
            ),

          const SizedBox(height: 10),
          PrimaryButton(
            text: 'Cancel',
            variant: ButtonVariant.secondary,
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
