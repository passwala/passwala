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

/// SCREEN 45 – ORDER HANDOVER
/// Interface for pickup or delivery partner dispatch handover.
/// All actions remain preview-only; no real OTP or payment settlement is triggered.
class VendorOrderHandoverScreen extends StatefulWidget {
  final VendorRegistrationDraft? draft;
  final VendorOrder? order;

  const VendorOrderHandoverScreen({super.key, this.draft, this.order});

  @override
  State<VendorOrderHandoverScreen> createState() =>
      _VendorOrderHandoverScreenState();
}

class _VendorOrderHandoverScreenState extends State<VendorOrderHandoverScreen> {
  final TextEditingController _notesController = TextEditingController();
  final List<bool> _checklist = [false, false, false];

  static const List<String> _checklistItems = [
    'Order package sealed and verified against order ID',
    'Customer name and items matched with invoice summary',
    'Payment verified or marked for cash-on-delivery collection',
  ];

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _confirmHandoverPreview() {
    final o = widget.order;
    if (o == null) return;

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(
              Icons.handshake_outlined,
              color: VendorColors.primaryOrange,
              size: 24,
            ),
            const SizedBox(width: 8),
            Text(
              'Handover',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
          ],
        ),
        content: Text(
          'Mark this order as handed over to the customer.',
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
                () => VendorSync.instance.setOrderStatus(o.id, 'completed'),
              );
              if (!ok || !mounted) return;
              VendorOrderStore.instance.recordHandover(
                o.id,
                handoverNotes: _notesController.text.trim().isNotEmpty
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
                    'Order #${shortOrderId(o.id)} completed.',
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
              backgroundColor: VendorColors.primaryOrange,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              'Confirm handover',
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
          o != null ? 'Handover Order #${o.id}' : 'Order Handover',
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
          child: o == null ? _buildNoOrderAvailable() : _buildHandoverForm(o),
        ),
      ),
    );
  }

  Widget _buildNoOrderAvailable() {
    return Column(
      children: [
        const OrderPreviewBanner(
          message:
              'No active order selected for handover. Once genuine orders are prepared, handover verification will take place here.',
        ),
        const Spacer(),
        const OrderEmptyState(
          title: 'Handover Workflow Unavailable',
          message:
              'Order dispatch and pickup handovers require an active customer order. Once live backend synchronization is active, prepared packages will be handed over through this interface.',
          icon: Icons.front_hand_outlined,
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

  Widget _buildHandoverForm(VendorOrder o) {
    final allChecked = _checklist.every((checked) => checked);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner
          const OrderPreviewBanner(
            message:
                'OTP check and delivery tracking start once your shop is live.',
          ),
          const SizedBox(height: 14),

          // Order Reference Card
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
                  'Customer: ${o.customerName} • ${o.totalItemCount} items',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: VendorColors.secondaryText,
                  ),
                ),
                const SizedBox(height: 12),
                const Divider(height: 1, color: VendorColors.borderSubtle),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: VendorColors.lightOrange,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        o.fulfillmentMethod.icon,
                        size: 20,
                        color: VendorColors.primaryOrange,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Handover Method',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: VendorColors.secondaryText,
                            ),
                          ),
                          Text(
                            o.fulfillmentMethod.label,
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: VendorColors.primaryText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Order Items Summary
          Text(
            'Order Items Summary',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: VendorColors.primaryText,
            ),
          ),
          const SizedBox(height: 8),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: VendorColors.border),
            ),
            child: Column(
              children: o.items.map((item) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          '${item.quantity}x ${item.productName}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: VendorColors.primaryText,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '₹${item.totalPrice.toStringAsFixed(2)}',
                        style: GoogleFonts.poppins(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: VendorColors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 18),

          // Handover Verification Checklist
          Text(
            'Handover Verification Checklist',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: VendorColors.primaryText,
            ),
          ),
          const SizedBox(height: 8),

          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: VendorColors.border),
            ),
            child: Column(
              children: List.generate(_checklistItems.length, (index) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Checkbox(
                        value: _checklist[index],
                        activeColor: VendorColors.primaryOrange,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                        onChanged: (val) {
                          setState(() {
                            _checklist[index] = val ?? false;
                          });
                        },
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          _checklistItems[index],
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: VendorColors.primaryText,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 16),

          // Handover Notes
          Text(
            'Handover Notes (Optional)',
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
              hintText:
                  'e.g. Collected by customer directly, photo id verified...',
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

          // Confirm Handover Button
          PrimaryButton(
            text: allChecked
                ? 'Complete Handover'
                : 'Complete Checklist to Handover',
            onPressed: allChecked ? _confirmHandoverPreview : null,
          ),
          const SizedBox(height: 10),

          PrimaryButton(
            text: 'Back to Order Details',
            variant: ButtonVariant.secondary,
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
