import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/api/vendor_api.dart';
import '../../../../core/state/vendor_account.dart';
import '../../../../core/state/vendor_sync.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/form_section.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../product_catalog/data/models/vendor_product_draft.dart';
import '../../../product_catalog/data/vendor_catalog_store.dart';
import '../../../product_catalog/presentation/widgets/product_price_card.dart';
import '../../../vendor_registration/data/models/vendor_registration_draft.dart';

/// SCREEN 38 – INVENTORY PRICING
/// Dedicated screen to manage product selling prices, MRP, and optional private cost prices.
class VendorInventoryPricingScreen extends StatefulWidget {
  final VendorRegistrationDraft? draft;
  final String? initialProductId;

  const VendorInventoryPricingScreen({
    super.key,
    this.draft,
    this.initialProductId,
  });

  @override
  State<VendorInventoryPricingScreen> createState() =>
      _VendorInventoryPricingScreenState();
}

class _VendorInventoryPricingScreenState
    extends State<VendorInventoryPricingScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _sellingPriceController = TextEditingController();
  final TextEditingController _mrpController = TextEditingController();
  final TextEditingController _costPriceController = TextEditingController();

  VendorProductDraft? _selectedProduct;

  @override
  void initState() {
    super.initState();
    final products = VendorCatalogStore.instance.products;
    if (products.isNotEmpty) {
      if (widget.initialProductId != null) {
        _selectedProduct = products.firstWhere(
          (p) => p.id == widget.initialProductId,
          orElse: () => products.first,
        );
      } else {
        _selectedProduct = products.first;
      }
      _populateFields(_selectedProduct!);
    }
  }

  void _populateFields(VendorProductDraft p) {
    _sellingPriceController.text =
        p.sellingPrice.truncateToDouble() == p.sellingPrice
        ? p.sellingPrice.toInt().toString()
        : p.sellingPrice.toString();
    _mrpController.text = p.mrp != null
        ? (p.mrp!.truncateToDouble() == p.mrp!
              ? p.mrp!.toInt().toString()
              : p.mrp!.toString())
        : '';
    _costPriceController.text = p.costPrice != null
        ? (p.costPrice!.truncateToDouble() == p.costPrice!
              ? p.costPrice!.toInt().toString()
              : p.costPrice!.toString())
        : '';
  }

  @override
  void dispose() {
    _sellingPriceController.dispose();
    _mrpController.dispose();
    _costPriceController.dispose();
    super.dispose();
  }

  double get _parsedSellingPrice =>
      double.tryParse(_sellingPriceController.text.trim()) ?? 0.0;
  double? get _parsedMrp {
    final text = _mrpController.text.trim();
    if (text.isEmpty) return null;
    return double.tryParse(text);
  }

  double? get _parsedCostPrice {
    final text = _costPriceController.text.trim();
    if (text.isEmpty) return null;
    return double.tryParse(text);
  }

  Future<void> _savePricing() async {
    if (!_formKey.currentState!.validate() || _selectedProduct == null) return;

    final sp = _parsedSellingPrice;
    final mrp = _parsedMrp;
    final cost = _parsedCostPrice;

    VendorCatalogStore.instance.updateProductPricing(
      _selectedProduct!.id,
      sellingPrice: sp,
      mrp: mrp,
      costPrice: cost,
    );

    try {
      await VendorSync.instance.pushProduct(_selectedProduct!.id);
    } on VendorApiException catch (e) {
      if (mounted) showVendorMessage(context, e.message);
      return;
    }
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: VendorColors.primaryText,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        content: Text(
          'Pricing updated for "${_selectedProduct!.productName}".',
          style: GoogleFonts.poppins(fontSize: 12.5, color: Colors.white),
        ),
      ),
    );

    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final products = VendorCatalogStore.instance.products;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: formPageColor,
        title: Text(
          'Inventory Pricing',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
      ),
      body: AppBackground(
        showAmbientGlow: false,
        color: formPageColor,
        child: ResponsiveLayout(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: products.isEmpty
              ? _buildNoProductsState()
              : Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Local Draft Notice Banner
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
                                  'Price changes are stored in local draft state. Updated prices will become effective for customers once live sync is enabled.',
                                  style: GoogleFonts.poppins(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFFC2410C),
                                    height: 1.35,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 18),

                        // Product Selection Dropdown
                        Text(
                          'Select Product to Price *',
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
                            child: DropdownButton<String>(
                              value: _selectedProduct?.id,
                              isExpanded: true,
                              icon: const Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color: VendorColors.secondaryText,
                              ),
                              items: products.map((p) {
                                return DropdownMenuItem<String>(
                                  value: p.id,
                                  child: Text(
                                    '${p.productName} (${p.categoryName})',
                                    style: GoogleFonts.poppins(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                      color: VendorColors.primaryText,
                                    ),
                                  ),
                                );
                              }).toList(),
                              onChanged: (id) {
                                if (id != null) {
                                  final p = products.firstWhere(
                                    (item) => item.id == id,
                                  );
                                  setState(() {
                                    _selectedProduct = p;
                                    _populateFields(p);
                                  });
                                }
                              },
                            ),
                          ),
                        ),

                        const SizedBox(height: 18),

                        // Selling Price Input
                        Text(
                          'Selling Price (₹) *',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: VendorColors.primaryText,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _sellingPriceController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                          decoration: _inputDecoration('e.g. 250'),
                          onChanged: (_) => setState(() {}),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return 'Please enter a selling price';
                            }
                            final p = double.tryParse(val.trim());
                            if (p == null || p <= 0) {
                              return 'Selling price must be greater than zero';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 14),

                        // Standard MRP Input
                        Text(
                          'Standard MRP (₹) (Optional)',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: VendorColors.primaryText,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _mrpController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          style: GoogleFonts.poppins(fontSize: 14),
                          decoration: _inputDecoration(
                            'e.g. 300 (Optional standard MRP)',
                          ),
                          onChanged: (_) => setState(() {}),
                          validator: (val) {
                            if (val != null && val.trim().isNotEmpty) {
                              final m = double.tryParse(val.trim());
                              if (m == null || m <= 0) {
                                return 'MRP must be greater than zero';
                              }
                              final sp = _parsedSellingPrice;
                              if (sp > 0 && m < sp) {
                                return 'MRP cannot be less than selling price';
                              }
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 14),

                        // Private Cost Price Input
                        Text(
                          'Unit Cost Price (₹) (Private Draft)',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: VendorColors.primaryText,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Your internal procurement or manufacturing cost per unit. Strictly private; never displayed to shoppers.',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: VendorColors.secondaryText,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _costPriceController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          style: GoogleFonts.poppins(fontSize: 14),
                          decoration: _inputDecoration(
                            'e.g. 180 (Optional procurement cost)',
                          ),
                          onChanged: (_) => setState(() {}),
                          validator: (val) {
                            if (val != null && val.trim().isNotEmpty) {
                              final c = double.tryParse(val.trim());
                              if (c == null || c < 0) {
                                return 'Cost price cannot be negative';
                              }
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 18),

                        // Pricing Preview Card
                        if (_selectedProduct != null) ...[
                          ProductPriceCard(
                            sellingPrice: _parsedSellingPrice > 0
                                ? _parsedSellingPrice
                                : _selectedProduct!.sellingPrice,
                            mrp: _parsedMrp,
                            unitLabel: _selectedProduct!.unit.label,
                          ),
                          if (_parsedSellingPrice > 0 &&
                              _parsedCostPrice != null &&
                              _parsedCostPrice! >= 0) ...[
                            const SizedBox(height: 14),
                            _buildEstimatedMarginCard(
                              sellingPrice: _parsedSellingPrice,
                              costPrice: _parsedCostPrice!,
                              unitLabel: _selectedProduct!.unit.label,
                            ),
                          ],
                        ],

                        const SizedBox(height: 28),

                        PrimaryButton(
                          text: 'Save Pricing as Local Draft',
                          onPressed: _savePricing,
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

  Widget _buildNoProductsState() {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: VendorColors.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.price_change_outlined,
              size: 38,
              color: VendorColors.secondaryText,
            ),
            const SizedBox(height: 16),
            Text(
              'No Products in Catalog',
              style: GoogleFonts.poppins(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: VendorColors.primaryText,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Create products in your catalog before managing pricing and cost details.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                color: VendorColors.secondaryText,
              ),
            ),
            const SizedBox(height: 20),
            PrimaryButton(
              text: 'Back',
              variant: ButtonVariant.secondary,
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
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
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    );
  }

  Widget _buildEstimatedMarginCard({
    required double sellingPrice,
    required double costPrice,
    required String unitLabel,
  }) {
    final marginDiff = sellingPrice - costPrice;
    final marginPct = sellingPrice > 0
        ? (marginDiff / sellingPrice) * 100
        : 0.0;
    final isPositive = marginDiff >= 0;

    return Container(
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
              Row(
                children: [
                  Icon(
                    Icons.calculate_outlined,
                    size: 18,
                    color: isPositive
                        ? const Color(0xFF059669)
                        : const Color(0xFFDC2626),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Estimated Margin',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: VendorColors.primaryText,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isPositive
                      ? const Color(0xFFECFDF5)
                      : const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${isPositive ? "+" : ""}${marginPct.toStringAsFixed(1)}%',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: isPositive
                        ? const Color(0xFF059669)
                        : const Color(0xFFDC2626),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Selling Price',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: VendorColors.secondaryText,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '₹${sellingPrice.toStringAsFixed(sellingPrice.truncateToDouble() == sellingPrice ? 0 : 2)}',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: VendorColors.primaryText,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Cost Price (Private)',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: VendorColors.secondaryText,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '₹${costPrice.toStringAsFixed(costPrice.truncateToDouble() == costPrice ? 0 : 2)}',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: VendorColors.secondaryText,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Estimated Margin',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: VendorColors.secondaryText,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '₹${marginDiff.toStringAsFixed(marginDiff.truncateToDouble() == marginDiff ? 0 : 2)}',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: isPositive
                          ? const Color(0xFF059669)
                          : const Color(0xFFDC2626),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Internal calculation per $unitLabel based on entered cost price. This estimate does not represent actual profit, earnings, or realized revenue.',
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: VendorColors.secondaryText,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}
