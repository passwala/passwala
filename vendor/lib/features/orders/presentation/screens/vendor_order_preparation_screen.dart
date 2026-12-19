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
import '../widgets/order_item_tile.dart';
import '../widgets/order_preview_banner.dart';

/// SCREEN 44 – ORDER PREPARATION
/// Interactive packing and preparation workflow based strictly on genuine order line items.
/// Shows unavailable state if no order is provided.
class VendorOrderPreparationScreen extends StatefulWidget {
  final VendorRegistrationDraft? draft;
  final VendorOrder? order;

  const VendorOrderPreparationScreen({super.key, this.draft, this.order});

  @override
  State<VendorOrderPreparationScreen> createState() =>
      _VendorOrderPreparationScreenState();
}

class _VendorOrderPreparationScreenState
    extends State<VendorOrderPreparationScreen> {
  late List<VendorOrderItem> _items;
  late OrderPreparationStatus _prepStatus;
  final TextEditingController _notesController = TextEditingController();
  final TextEditingController _prepTimeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.order != null) {
      _items = List.from(widget.order!.items);
      _prepStatus = widget.order!.preparationStatus;
      if (widget.order!.preparationNotes != null) {
        _notesController.text = widget.order!.preparationNotes!;
      }
      if (widget.order!.estimatedPrepMinutes != null) {
        _prepTimeController.text = widget.order!.estimatedPrepMinutes
            .toString();
      }
    } else {
      _items = [];
      _prepStatus = OrderPreparationStatus.notStarted;
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    _prepTimeController.dispose();
    super.dispose();
  }

  void _toggleItemPrepared(int index, bool? val) {
    setState(() {
      _items[index] = _items[index].copyWith(isPrepared: val ?? false);
      final allDone = _items.every((item) => item.isPrepared);
      if (allDone && _items.isNotEmpty) {
        _prepStatus = OrderPreparationStatus.ready;
      } else if (_items.any((item) => item.isPrepared)) {
        _prepStatus = OrderPreparationStatus.inProgress;
      }
    });
  }

  Future<void> _savePreparationProgress() async {
    final o = widget.order;
    if (o == null) return;

    // Started packing: tell the customer it is being prepared.
    if (_prepStatus != OrderPreparationStatus.notStarted &&
        (o.status == OrderStatus.newOrder ||
            o.status == OrderStatus.accepted)) {
      final ok = await runOnServer(
        context,
        () => VendorSync.instance.setOrderStatus(o.id, 'in_progress'),
      );
      if (!ok || !mounted) return;
    }
    final minutes = int.tryParse(_prepTimeController.text.trim());
    VendorOrderStore.instance.updatePreparationDetails(
      o.id,
      prepStatus: _prepStatus,
      prepNotes: _notesController.text.trim().isNotEmpty
          ? _notesController.text.trim()
          : null,
      estimatedMinutes: minutes,
      updatedItems: _items,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: VendorColors.primaryText,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        content: Text(
          'Order #${shortOrderId(o.id)}: ${_prepStatus.label}.',
          style: GoogleFonts.poppins(fontSize: 12.5, color: Colors.white),
        ),
      ),
    );

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final o = widget.order;

    return Scaffold(
      backgroundColor: VendorColors.background,
      appBar: AppBar(
        title: Text(
          o != null ? 'Prepare Order #${o.id}' : 'Order Preparation',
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
          child: o == null
              ? _buildNoOrderAvailable()
              : _buildPreparationForm(o),
        ),
      ),
    );
  }

  Widget _buildNoOrderAvailable() {
    return Column(
      children: [
        const OrderPreviewBanner(
          message:
              'No active order selected for preparation. Once real customer orders are accepted, their packaging checklist will be managed here.',
        ),
        const Spacer(),
        const OrderEmptyState(
          title: 'Preparation Workflow Unavailable',
          message: 'Tick each item as you pack it.',
          icon: Icons.checklist_rounded,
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

  Widget _buildPreparationForm(VendorOrder o) {
    final preparedCount = _items.where((i) => i.isPrepared).length;
    final totalCount = _items.length;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner
          const OrderPreviewBanner(
            message: 'Packing progress is saved on this phone.',
          ),
          const SizedBox(height: 14),

          // Order Header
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
                      'Order #${o.id}',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: VendorColors.primaryText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${o.customerName} • ${o.fulfillmentMethod.label}',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: VendorColors.secondaryText,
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
                    color: _prepStatus.color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: _prepStatus.color.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    _prepStatus.label,
                    style: GoogleFonts.poppins(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: _prepStatus.color,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Items Preparation Checklist
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  'Preparation Checklist',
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
                '$preparedCount / $totalCount Items Packed',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: VendorColors.primaryOrange,
                ),
              ),
            ],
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
              children: List.generate(_items.length, (index) {
                final item = _items[index];
                return Column(
                  children: [
                    OrderItemTile(
                      item: item,
                      showCheckbox: true,
                      onCheckboxChanged: (val) =>
                          _toggleItemPrepared(index, val),
                    ),
                    if (index != _items.length - 1)
                      const Divider(
                        height: 1,
                        color: VendorColors.borderSubtle,
                      ),
                  ],
                );
              }),
            ),
          ),
          const SizedBox(height: 18),

          // Preparation Status Selector
          Text(
            'Preparation Status',
            style: GoogleFonts.poppins(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: VendorColors.primaryText,
            ),
          ),
          const SizedBox(height: 8),

          Row(
            children: OrderPreparationStatus.values.map((status) {
              final isSelected = _prepStatus == status;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: status != OrderPreparationStatus.values.last ? 8 : 0,
                  ),
                  child: ChoiceChip(
                    label: Text(status.label),
                    selected: isSelected,
                    selectedColor: VendorColors.lightOrange,
                    backgroundColor: Colors.white,
                    side: BorderSide(
                      color: isSelected
                          ? VendorColors.primaryOrange
                          : VendorColors.border,
                      width: isSelected ? 1.6 : 1.0,
                    ),
                    labelStyle: GoogleFonts.poppins(
                      fontSize: 11.5,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: isSelected
                          ? VendorColors.primaryOrange
                          : VendorColors.primaryText,
                    ),
                    onSelected: (val) {
                      if (val) setState(() => _prepStatus = status);
                    },
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),

          // Estimated Preparation Time
          Text(
            'Estimated Prep Time (Minutes - Future Feature)',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: VendorColors.primaryText,
            ),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: _prepTimeController,
            keyboardType: TextInputType.number,
            style: GoogleFonts.poppins(fontSize: 14),
            decoration: InputDecoration(
              hintText: 'e.g. 15 (Minutes to complete packing)',
              hintStyle: GoogleFonts.poppins(
                fontSize: 13,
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
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Preparation Notes
          Text(
            'Kitchen / Store Packing Notes (Optional)',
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
                  'e.g. Double bag fragile items, pack cold drinks separately...',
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

          // Action Buttons
          PrimaryButton(
            text: 'Save Preparation Progress',
            onPressed: _savePreparationProgress,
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
