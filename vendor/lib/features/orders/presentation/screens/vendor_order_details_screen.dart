import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../vendor_registration/data/models/vendor_registration_draft.dart';
import '../../data/models/vendor_order.dart';
import '../../data/vendor_order_store.dart';
import '../widgets/order_empty_state.dart';
import '../widgets/order_item_tile.dart';
import '../widgets/order_preview_banner.dart';
import '../widgets/order_status_badge.dart';
import '../widgets/order_timeline_widget.dart';
import 'vendor_order_action_screen.dart';
import 'vendor_order_handover_screen.dart';
import 'vendor_order_preparation_screen.dart';

/// SCREEN 42 – ORDER DETAILS
/// Displays complete overview for a genuine order record.
/// Shows an unavailable state if no order is provided.
class VendorOrderDetailsScreen extends StatefulWidget {
  final VendorRegistrationDraft? draft;
  final VendorOrder? order;
  final String? orderId;

  const VendorOrderDetailsScreen({
    super.key,
    this.draft,
    this.order,
    this.orderId,
  });

  @override
  State<VendorOrderDetailsScreen> createState() =>
      _VendorOrderDetailsScreenState();
}

class _VendorOrderDetailsScreenState extends State<VendorOrderDetailsScreen> {
  VendorOrder? _currentOrder;

  @override
  void initState() {
    super.initState();
    _loadOrder();
  }

  void _loadOrder() {
    if (widget.order != null) {
      _currentOrder = widget.order;
    } else if (widget.orderId != null) {
      _currentOrder = VendorOrderStore.instance.getOrderById(widget.orderId!);
    }
  }

  void _navigateToDecisionAction() async {
    if (_currentOrder == null) return;
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) =>
            VendorOrderActionScreen(draft: widget.draft, order: _currentOrder),
      ),
    );
    if (result == true && mounted) {
      setState(() {
        _currentOrder =
            VendorOrderStore.instance.getOrderById(_currentOrder!.id) ??
            _currentOrder;
      });
    }
  }

  void _navigateToPreparation() async {
    if (_currentOrder == null) return;
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) => VendorOrderPreparationScreen(
          draft: widget.draft,
          order: _currentOrder,
        ),
      ),
    );
    if (result == true && mounted) {
      setState(() {
        _currentOrder =
            VendorOrderStore.instance.getOrderById(_currentOrder!.id) ??
            _currentOrder;
      });
    }
  }

  void _navigateToHandover() async {
    if (_currentOrder == null) return;
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) => VendorOrderHandoverScreen(
          draft: widget.draft,
          order: _currentOrder,
        ),
      ),
    );
    if (result == true && mounted) {
      setState(() {
        _currentOrder =
            VendorOrderStore.instance.getOrderById(_currentOrder!.id) ??
            _currentOrder;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final o = _currentOrder;

    return Scaffold(
      backgroundColor: VendorColors.background,
      appBar: AppBar(
        title: Text(
          o != null ? 'Order #${o.id}' : 'Order Details',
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
          child: o == null ? _buildNoOrderAvailable() : _buildOrderDetails(o),
        ),
      ),
    );
  }

  Widget _buildNoOrderAvailable() {
    return Column(
      children: [
        const OrderPreviewBanner(
          message:
              'No order selected. Order details will be displayed here when a customer order is selected from the orders list.',
        ),
        const Spacer(),
        const OrderEmptyState(
          title: 'No Order Available',
          message:
              'Order management workflows require an active customer order record. Once live backend synchronization is configured, incoming orders can be inspected here.',
          icon: Icons.receipt_outlined,
        ),
        const Spacer(),
        PrimaryButton(
          text: 'Return to Orders List',
          variant: ButtonVariant.secondary,
          onPressed: () => Navigator.pop(context),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildOrderDetails(VendorOrder o) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Preview Banner
          const OrderPreviewBanner(),
          const SizedBox(height: 14),

          // Order Reference & Status Card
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
                        'Order Reference',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: VendorColors.secondaryText,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OrderStatusBadge(status: o.status),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '#${o.id}',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: VendorColors.primaryText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Placed on ${o.createdAt.day}/${o.createdAt.month}/${o.createdAt.year} at ${o.createdAt.hour.toString().padLeft(2, '0')}:${o.createdAt.minute.toString().padLeft(2, '0')}',
                  style: GoogleFonts.poppins(
                    fontSize: 11.5,
                    color: VendorColors.secondaryText,
                  ),
                ),
                if (o.rejectionReason != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEE2E2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Rejection Reason: ${o.rejectionReason}',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFFDC2626),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Customer & Fulfillment Section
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
                  'Customer & Fulfillment',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: VendorColors.primaryText,
                  ),
                ),
                const SizedBox(height: 12),
                _buildInfoRow(
                  Icons.person_outline_rounded,
                  'Customer Name',
                  o.customerName,
                ),
                if (o.customerPhone != null) ...[
                  const Divider(height: 16, color: VendorColors.borderSubtle),
                  _buildInfoRow(
                    Icons.phone_outlined,
                    'Contact Phone',
                    o.customerPhone!,
                  ),
                ],
                const Divider(height: 16, color: VendorColors.borderSubtle),
                _buildInfoRow(
                  o.fulfillmentMethod.icon,
                  'Fulfillment Method',
                  o.fulfillmentMethod.label,
                ),
                if (o.deliveryAddress != null) ...[
                  const Divider(height: 16, color: VendorColors.borderSubtle),
                  _buildInfoRow(
                    Icons.location_on_outlined,
                    'Delivery Address',
                    o.deliveryAddress!,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Order Items Breakdown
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
                        'Order Items (${o.totalItemCount})',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: VendorColors.primaryText,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Price',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: VendorColors.secondaryText,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ...o.items.map((item) => OrderItemTile(item: item)),
                const Divider(height: 20, color: VendorColors.borderSubtle),
                _buildAmountRow('Subtotal', o.itemsSubtotal),
                if (o.taxAmount > 0) ...[
                  const SizedBox(height: 6),
                  _buildAmountRow('Tax', o.taxAmount),
                ],
                if (o.deliveryFee > 0) ...[
                  const SizedBox(height: 6),
                  _buildAmountRow('Delivery Fee', o.deliveryFee),
                ],
                const Divider(height: 16, color: VendorColors.borderSubtle),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        'Total Amount',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: VendorColors.primaryText,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '₹${o.totalAmount.toStringAsFixed(2)}',
                      style: GoogleFonts.poppins(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: VendorColors.primaryOrange,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Payment Status Card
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
                      'Payment Status',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: VendorColors.secondaryText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      o.paymentStatus.label,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: o.paymentStatus.color,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: VendorColors.surfaceSubtle,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: VendorColors.border),
                  ),
                  child: Text(
                    o.paymentMethod,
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
          const SizedBox(height: 14),

          // Order Timeline Section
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
                  'Order Lifecycle Timeline',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: VendorColors.primaryText,
                  ),
                ),
                const SizedBox(height: 14),
                OrderTimelineWidget(
                  currentStatus: o.status,
                  createdAt: o.createdAt,
                  updatedAt: o.updatedAt,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Workflow Action Buttons (Preview Actions)
          if (o.status == OrderStatus.newOrder) ...[
            PrimaryButton(
              text: 'Review & Accept / Reject Order',
              onPressed: _navigateToDecisionAction,
            ),
            const SizedBox(height: 10),
          ],
          if (o.status == OrderStatus.accepted ||
              o.status == OrderStatus.preparing) ...[
            PrimaryButton(
              text: 'Order Preparation Workflow',
              onPressed: _navigateToPreparation,
            ),
            const SizedBox(height: 10),
          ],
          if (o.status == OrderStatus.ready) ...[
            PrimaryButton(
              text: 'Proceed to Order Handover',
              onPressed: _navigateToHandover,
            ),
            const SizedBox(height: 10),
          ],

          PrimaryButton(
            text: 'Back to Orders List',
            variant: ButtonVariant.secondary,
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: VendorColors.secondaryText),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 11,
                color: VendorColors.secondaryText,
              ),
            ),
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: VendorColors.primaryText,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAmountRow(String label, double amount) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 12.5,
              color: VendorColors.secondaryText,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '₹${amount.toStringAsFixed(2)}',
          style: GoogleFonts.poppins(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: VendorColors.primaryText,
          ),
        ),
      ],
    );
  }
}
