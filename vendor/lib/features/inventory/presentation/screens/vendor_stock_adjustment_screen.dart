import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/api/vendor_api.dart';
import '../../../../core/state/vendor_account.dart';
import '../../../../core/state/vendor_sync.dart';
import '../../../../core/widgets/empty_illustration.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/form_section.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../product_catalog/data/models/vendor_product_draft.dart';
import '../../../product_catalog/data/vendor_catalog_store.dart';
import '../../../vendor_registration/data/models/vendor_registration_draft.dart';
import '../widgets/stock_adjustment_preview_card.dart';
import '../widgets/stock_status_badge.dart';

/// SCREEN 37 – STOCK ADJUSTMENT
/// Allows retail vendors to perform stock adjustments (Add, Reduce, Set) with impact validation and history records.
class VendorStockAdjustmentScreen extends StatefulWidget {
  final VendorRegistrationDraft? draft;
  final VendorProductDraft? product;
  final String? productId;

  const VendorStockAdjustmentScreen({
    super.key,
    this.draft,
    this.product,
    this.productId,
  });

  @override
  State<VendorStockAdjustmentScreen> createState() =>
      _VendorStockAdjustmentScreenState();
}

class _VendorStockAdjustmentScreenState
    extends State<VendorStockAdjustmentScreen> {
  final _formKey = GlobalKey<FormState>();

  late VendorProductDraft _product;
  bool _hasProduct = true;
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  final TextEditingController _thresholdController = TextEditingController();

  StockAdjustmentType _adjustmentType = StockAdjustmentType.add;
  String _selectedReason = 'Initial Inventory Setup';

  static const List<String> _reasons = [
    'Initial Inventory Setup',
    'New Purchase',
    'Damaged',
    'Expired',
    'Returned',
    'Manual Correction',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    final store = VendorCatalogStore.instance;
    final found =
        widget.product ??
        (widget.productId != null
            ? store.findProductById(widget.productId!)
            : null) ??
        (store.products.isNotEmpty ? store.products.first : null);
    _hasProduct = found != null;
    // Placeholder only so the fields have a value; the screen shows
    // "add a product first" instead of using it.
    _product =
        found ??
        VendorProductDraft(
          id: 'none',
          productName: '',
          description: '',
          categoryName: '',
          sellingPrice: 0,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
    if (!_product.isStockConfigured) {
      _adjustmentType = StockAdjustmentType.set;
      _selectedReason = 'Initial Inventory Setup';
    } else {
      _selectedReason = 'New Purchase';
    }

    if (_product.reorderThreshold != null) {
      _thresholdController.text = _product.reorderThreshold.toString();
    }
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _notesController.dispose();
    _thresholdController.dispose();
    super.dispose();
  }

  int? get _enteredQty => int.tryParse(_quantityController.text.trim());

  int? get _calculatedTargetQuantity {
    final qty = _enteredQty;
    if (qty == null) return null;

    if (!_product.isStockConfigured) {
      if (_adjustmentType == StockAdjustmentType.set && qty >= 0) {
        return qty;
      }
      return null;
    }

    final current = _product.stockQuantity!;
    switch (_adjustmentType) {
      case StockAdjustmentType.add:
        return current + qty;
      case StockAdjustmentType.reduce:
        final res = current - qty;
        return res < 0 ? 0 : res;
      case StockAdjustmentType.set:
        return qty >= 0 ? qty : 0;
    }
  }

  void _confirmAndApplyAdjustment() {
    if (!_formKey.currentState!.validate()) return;

    final targetQty = _calculatedTargetQuantity;
    if (targetQty == null) return;
    final reason = _selectedReason;
    final isInitial = !_product.isStockConfigured;

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            isInitial
                ? 'Confirm Initial Stock Setup?'
                : 'Confirm Stock Adjustment?',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: VendorColors.primaryText,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isInitial
                    ? 'Set initial inventory level for "${_product.productName}". This will mark the product stock as configured.'
                    : 'Are you sure you want to adjust stock for "${_product.productName}"?',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: VendorColors.secondaryText,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: VendorColors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Previous Stock:',
                          style: TextStyle(
                            fontSize: 12,
                            color: VendorColors.secondaryText,
                          ),
                        ),
                        Text(
                          _product.isStockConfigured
                              ? '${_product.stockQuantity} ${_product.unit.label}'
                              : 'Not Configured',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Action:',
                          style: TextStyle(
                            fontSize: 12,
                            color: VendorColors.secondaryText,
                          ),
                        ),
                        Text(
                          isInitial
                              ? 'Set Initial Stock'
                              : _adjustmentType.label,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Reason:',
                          style: TextStyle(
                            fontSize: 12,
                            color: VendorColors.secondaryText,
                          ),
                        ),
                        Text(
                          reason,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'New Stock Level:',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: VendorColors.primaryText,
                          ),
                        ),
                        Text(
                          '$targetQty ${_product.unit.label}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: VendorColors.primaryOrange,
                          ),
                        ),
                      ],
                    ),
                  ],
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
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                _applyAdjustment(targetQty);
              },
              child: Text(
                isInitial ? 'Confirm & Initialize' : 'Apply Adjustment',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w800,
                  color: VendorColors.primaryOrange,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _applyAdjustment(int targetQty) async {
    final qty = _enteredQty!;
    final current = _product.stockQuantity;

    // Create adjustment draft record
    final adjustmentRecord = StockAdjustmentDraft(
      id: 'adj_${DateTime.now().millisecondsSinceEpoch}',
      productId: _product.id,
      adjustmentType: _adjustmentType,
      previousQuantity: current,
      newQuantity: targetQty,
      changeAmount: qty,
      reason: _selectedReason,
      notes: _notesController.text.trim().isNotEmpty
          ? _notesController.text.trim()
          : null,
      timestamp: DateTime.now(),
    );

    // Save adjustment in store (marks stock as configured with targetQty)
    VendorCatalogStore.instance.recordStockAdjustment(
      _product.id,
      adjustmentRecord,
    );

    // Update threshold if entered
    final thresholdText = _thresholdController.text.trim();
    final threshold = int.tryParse(thresholdText);
    VendorCatalogStore.instance.updateReorderThreshold(_product.id, threshold);

    // The stock count stays on this phone; customers see "in stock" or
    // "out of stock", which goes to the server.
    try {
      await VendorSync.instance.pushProduct(_product.id);
    } on VendorApiException catch (e) {
      if (mounted) showVendorMessage(context, e.message);
      return;
    }
    if (!mounted) return;

    final isInitial = current == null;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: VendorColors.primaryText,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        content: Text(
          isInitial
              ? 'Stock for "${_product.productName}" configured as $targetQty ${_product.unit.label}.'
              : 'Stock for "${_product.productName}" updated to $targetQty ${_product.unit.label}.',
          style: GoogleFonts.poppins(fontSize: 12.5, color: Colors.white),
        ),
      ),
    );

    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    if (!_hasProduct) {
      return Scaffold(
        appBar: AppBar(title: const Text('Stock Adjustment')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const EmptyIllustration(
                  icon: Icons.inventory_2_rounded,
                  accents: [Icons.add_rounded, Icons.sell_rounded],
                ),
                const SizedBox(height: 18),
                Text(
                  'Add a product first',
                  style: GoogleFonts.poppins(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: VendorColors.primaryText,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Stock can be changed once you have products.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: VendorColors.secondaryText,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    final p = _product;
    final isConfigured = p.isStockConfigured;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: formPageColor,
        title: Text(
          'Stock Adjustment',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
      ),
      body: AppBackground(
        showAmbientGlow: false,
        color: formPageColor,
        child: ResponsiveLayout(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Local Demo Notice
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF8F2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFFFE0C7)),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          size: 18,
                          color: Color(0xFFD97706),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Stock changes are saved on this phone until your shop is live.',
                            style: GoogleFonts.poppins(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF9A3412),
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Selected Product Overview Header
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: VendorColors.border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: VendorColors.lightOrange,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.inventory_2_outlined,
                            color: VendorColors.primaryOrange,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                p.productName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                  color: VendorColors.primaryText,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${p.categoryName} • Unit: ${p.unit.label}',
                                style: GoogleFonts.poppins(
                                  fontSize: 11.5,
                                  color: VendorColors.secondaryText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        StockStatusBadge(status: p.stockStatus),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Adjustment Type Selection
                  Text(
                    'Select Adjustment Type *',
                    style: GoogleFonts.poppins(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: VendorColors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 8),

                  Row(
                    children: StockAdjustmentType.values.map((type) {
                      final isSelected = _adjustmentType == type;
                      final isTypeDisabled =
                          !isConfigured && type != StockAdjustmentType.set;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            right: type != StockAdjustmentType.values.last
                                ? 8
                                : 0,
                          ),
                          child: ChoiceChip(
                            label: Text(type.label),
                            selected: isSelected,
                            selectedColor: VendorColors.lightOrange,
                            backgroundColor: isTypeDisabled
                                ? VendorColors.surfaceSubtle
                                : Colors.white,
                            side: BorderSide(
                              color: isTypeDisabled
                                  ? VendorColors.border
                                  : (isSelected
                                        ? VendorColors.primaryOrange
                                        : VendorColors.border),
                              width: isSelected ? 1.6 : 1.0,
                            ),
                            labelStyle: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: isTypeDisabled
                                  ? VendorColors.tertiaryText
                                  : (isSelected
                                        ? VendorColors.primaryOrange
                                        : VendorColors.primaryText),
                            ),
                            onSelected: isTypeDisabled
                                ? null
                                : (val) {
                                    if (val) {
                                      setState(() => _adjustmentType = type);
                                    }
                                  },
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  if (!isConfigured) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF1E6),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFFFD8BF)),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.info_outline_rounded,
                            size: 18,
                            color: Color(0xFFFF6B00),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Set an initial stock quantity before adding or reducing stock.',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFFC2410C),
                                height: 1.35,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 18),

                  // Quantity Input
                  Text(
                    !isConfigured
                        ? 'Initial Stock Quantity (${p.unit.label}) *'
                        : (_adjustmentType == StockAdjustmentType.set
                              ? 'New Stock Quantity (${p.unit.label}) *'
                              : 'Quantity to ${_adjustmentType == StockAdjustmentType.add ? "Add" : "Reduce"} (${p.unit.label}) *'),
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: VendorColors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _quantityController,
                    keyboardType: TextInputType.number,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: !isConfigured
                          ? 'e.g. 50 (0 or positive whole number)'
                          : (_adjustmentType == StockAdjustmentType.set
                                ? 'e.g. 50'
                                : 'e.g. 10'),
                      hintStyle: GoogleFonts.poppins(
                        fontSize: 14,
                        color: VendorColors.secondaryText,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: VendorColors.border,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: VendorColors.border,
                        ),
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
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Please enter a quantity';
                      }
                      final n = int.tryParse(val.trim());
                      if (n == null) {
                        return 'Must be a whole number';
                      }
                      if (!isConfigured) {
                        if (_adjustmentType != StockAdjustmentType.set) {
                          return 'Set an initial stock quantity before adding or reducing stock.';
                        }
                        if (n < 0) {
                          return 'Initial stock quantity cannot be negative';
                        }
                        return null;
                      }

                      if (_adjustmentType == StockAdjustmentType.set) {
                        if (n < 0) return 'Quantity cannot be negative';
                      } else if (_adjustmentType == StockAdjustmentType.add) {
                        if (n <= 0) {
                          return 'Quantity to add must be greater than zero';
                        }
                      } else if (_adjustmentType ==
                          StockAdjustmentType.reduce) {
                        if (n <= 0) {
                          return 'Quantity to reduce must be greater than zero';
                        }
                        final current = p.stockQuantity!;
                        if (n > current) {
                          return 'Cannot reduce stock below zero (Current stock: $current)';
                        }
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  // Stock Impact Preview Card
                  StockAdjustmentPreviewCard(
                    currentStock: p.stockQuantity,
                    targetQuantity: _calculatedTargetQuantity,
                    adjustmentType: _adjustmentType,
                    unitLabel: p.unit.label,
                  ),

                  const SizedBox(height: 18),

                  // Reason Dropdown
                  Text(
                    'Adjustment Reason',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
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
                      child: DropdownButton<String>(
                        value: _selectedReason,
                        isExpanded: true,
                        icon: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: VendorColors.secondaryText,
                        ),
                        style: GoogleFonts.poppins(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: VendorColors.primaryText,
                        ),
                        items: _reasons.map((r) {
                          return DropdownMenuItem<String>(
                            value: r,
                            child: Text(r),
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

                  const SizedBox(height: 16),

                  // Reorder Threshold Level Input
                  Text(
                    'Reorder Alert Level (${p.unit.label})',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: VendorColors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Passwala will flag this product as "Low Stock" when inventory falls to or below this quantity.',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: VendorColors.secondaryText,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _thresholdController,
                    keyboardType: TextInputType.number,
                    style: GoogleFonts.poppins(fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'e.g. 5 (Leave empty for no alert)',
                      hintStyle: GoogleFonts.poppins(
                        fontSize: 13,
                        color: VendorColors.secondaryText,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: VendorColors.border,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: VendorColors.border,
                        ),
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
                    validator: (val) {
                      if (val != null && val.trim().isNotEmpty) {
                        final t = int.tryParse(val.trim());
                        if (t == null || t < 0) {
                          return 'Enter a non-negative number';
                        }
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  // Optional Notes
                  Text(
                    'Internal Notes (Optional)',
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
                          'e.g. Received shipment invoice #482, supplier restock...',
                      hintStyle: GoogleFonts.poppins(
                        fontSize: 12.5,
                        color: VendorColors.secondaryText,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: VendorColors.border,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: VendorColors.border,
                        ),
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

                  const SizedBox(height: 28),

                  PrimaryButton(
                    text: isConfigured
                        ? 'Apply Stock Adjustment'
                        : 'Save Initial Stock Level',
                    onPressed: _confirmAndApplyAdjustment,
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
            ),
          ),
        ),
      ),
    );
  }
}
