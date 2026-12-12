import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../vendor_registration/data/models/vendor_registration_draft.dart';
import '../../data/models/vendor_product_draft.dart';
import '../../data/vendor_catalog_store.dart';
import '../widgets/product_image_placeholder.dart';
import '../widgets/product_price_card.dart';

/// SCREEN 33 – ADD NEW PRODUCT
/// Create and save a new retail product draft with simulated photo attachments and dynamic discount preview.
class VendorAddProductScreen extends StatefulWidget {
  final VendorRegistrationDraft draft;

  const VendorAddProductScreen({
    super.key,
    required this.draft,
  });

  @override
  State<VendorAddProductScreen> createState() => _VendorAddProductScreenState();
}

class _VendorAddProductScreenState extends State<VendorAddProductScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _brandController = TextEditingController();
  final TextEditingController _sellingPriceController = TextEditingController();
  final TextEditingController _mrpController = TextEditingController();
  final TextEditingController _variantsController = TextEditingController();

  late String _selectedCategory;
  ProductUnit _selectedUnit = ProductUnit.piece;
  bool _isAvailable = true;
  String? _mockImageName;

  @override
  void initState() {
    super.initState();
    final categories = VendorCatalogStore.instance.categories;
    _selectedCategory = categories.isNotEmpty ? categories.first.name : 'General Goods';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _brandController.dispose();
    _sellingPriceController.dispose();
    _mrpController.dispose();
    _variantsController.dispose();
    super.dispose();
  }

  double get _parsedSellingPrice =>
      double.tryParse(_sellingPriceController.text.trim()) ?? 0.0;
  double? get _parsedMrp {
    final text = _mrpController.text.trim();
    if (text.isEmpty) return null;
    return double.tryParse(text);
  }

  void _showProductPreviewSheet() {
    if (!_formKey.currentState!.validate()) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: VendorColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Product Draft Preview',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: VendorColors.primaryText,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: VendorColors.lightOrange,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'Draft Mode',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: VendorColors.primaryOrange,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                _nameController.text.trim(),
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: VendorColors.primaryText,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$_selectedCategory ${_brandController.text.isNotEmpty ? "• Brand: ${_brandController.text.trim()}" : ""}',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  color: VendorColors.secondaryText,
                ),
              ),
              const SizedBox(height: 14),
              ProductPriceCard(
                sellingPrice: _parsedSellingPrice,
                mrp: _parsedMrp,
                unitLabel: _selectedUnit.label,
              ),
              const SizedBox(height: 14),
              Text(
                _descController.text.trim(),
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  color: VendorColors.secondaryText,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                text: 'Save This Product Draft',
                onPressed: () {
                  Navigator.pop(ctx);
                  _saveProductDraft();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _saveProductDraft() {
    if (!_formKey.currentState!.validate()) return;

    final newProduct = VendorProductDraft(
      id: 'prod_${DateTime.now().millisecondsSinceEpoch}',
      productName: _nameController.text.trim(),
      description: _descController.text.trim(),
      categoryName: _selectedCategory,
      brandName: _brandController.text.trim().isNotEmpty ? _brandController.text.trim() : null,
      sellingPrice: _parsedSellingPrice,
      mrp: _parsedMrp,
      unit: _selectedUnit,
      variants: _variantsController.text.trim().isNotEmpty ? _variantsController.text.trim() : null,
      mockImageName: _mockImageName,
      isAvailable: _isAvailable,
      draftStatus: ProductDraftStatus.draft,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    VendorCatalogStore.instance.addProduct(newProduct);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: VendorColors.primaryText,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        content: Text(
          'Product "${newProduct.productName}" saved as local draft.',
          style: GoogleFonts.plusJakartaSans(fontSize: 12.5, color: Colors.white),
        ),
      ),
    );

    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final categories = VendorCatalogStore.instance.categories;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Add New Product',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        ),
        actions: [
          TextButton(
            onPressed: _showProductPreviewSheet,
            child: Text(
              'Preview',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w700,
                color: VendorColors.primaryOrange,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: AppBackground(
        showAmbientGlow: false,
        child: ResponsiveLayout(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Draft Status Banner
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFBEB),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFFDE68A)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline_rounded, size: 18, color: Color(0xFFD97706)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Draft Mode: Products created here remain local drafts. Publishing to live customers requires account approval.',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF92400E),
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Section 1: Product Photo (Mock Presets Only)
                  Text(
                    'Product Image (Mock Demo)',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: VendorColors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ProductImagePlaceholder(
                    imageName: _mockImageName,
                    onImageSelected: (img) => setState(() => _mockImageName = img),
                  ),

                  const SizedBox(height: 20),

                  // Section 2: Core Details
                  Text(
                    'Basic Information',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: VendorColors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Product Name
                  _buildFieldLabel('Product Name *'),
                  TextFormField(
                    controller: _nameController,
                    style: GoogleFonts.plusJakartaSans(fontSize: 14),
                    decoration: _inputDecoration('e.g. Premium Roasted Almonds 500g'),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Please enter product name';
                      }
                      if (val.trim().length < 3) {
                        return 'Product name must be at least 3 characters';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 14),

                  // Category Selector
                  _buildFieldLabel('Product Category *'),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: VendorColors.border),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedCategory,
                        isExpanded: true,
                        icon: const Icon(Icons.keyboard_arrow_down_rounded, color: VendorColors.secondaryText),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: VendorColors.primaryText,
                        ),
                        items: categories.map((cat) {
                          return DropdownMenuItem<String>(
                            value: cat.name,
                            child: Row(
                              children: [
                                Icon(cat.icon, size: 18, color: VendorColors.primaryOrange),
                                const SizedBox(width: 10),
                                Text(cat.name),
                              ],
                            ),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedCategory = val);
                        },
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Brand Name (Optional)
                  _buildFieldLabel('Brand / Manufacturer (Optional)'),
                  TextFormField(
                    controller: _brandController,
                    style: GoogleFonts.plusJakartaSans(fontSize: 14),
                    decoration: _inputDecoration('e.g. Organic Tattva, Amul, In-House'),
                  ),

                  const SizedBox(height: 14),

                  // Description
                  _buildFieldLabel('Product Description *'),
                  TextFormField(
                    controller: _descController,
                    maxLines: 3,
                    style: GoogleFonts.plusJakartaSans(fontSize: 13.5),
                    decoration: _inputDecoration('Mention ingredients, specifications, weight or usage instructions...'),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Please enter a description for this product';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 22),

                  // Section 3: Pricing
                  Text(
                    'Pricing & Unit',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: VendorColors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      // Selling Price
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildFieldLabel('Selling Price (₹) *'),
                            TextFormField(
                              controller: _sellingPriceController,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w700),
                              decoration: _inputDecoration('₹ 250'),
                              onChanged: (_) => setState(() {}),
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) {
                                  return 'Enter price';
                                }
                                final p = double.tryParse(val.trim());
                                if (p == null || p <= 0) {
                                  return 'Price > 0';
                                }
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),

                      // MRP
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildFieldLabel('Standard MRP (₹)'),
                            TextFormField(
                              controller: _mrpController,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              style: GoogleFonts.plusJakartaSans(fontSize: 14),
                              decoration: _inputDecoration('₹ 300 (Optional)'),
                              onChanged: (_) => setState(() {}),
                              validator: (val) {
                                if (val != null && val.trim().isNotEmpty) {
                                  final m = double.tryParse(val.trim());
                                  if (m == null || m <= 0) {
                                    return 'MRP > 0';
                                  }
                                  final sp = _parsedSellingPrice;
                                  if (sp > 0 && m < sp) {
                                    return 'MRP ≥ Selling';
                                  }
                                }
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  if (_parsedSellingPrice > 0 && _parsedMrp != null && _parsedMrp! > _parsedSellingPrice) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDCFCE7),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Customer Discount: ₹${(_parsedMrp! - _parsedSellingPrice).toStringAsFixed(0)} (${((_parsedMrp! - _parsedSellingPrice) / _parsedMrp! * 100).toStringAsFixed(0)}% OFF)',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF16A34A),
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 14),

                  // Unit Selector
                  _buildFieldLabel('Product Unit *'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: ProductUnit.values.map((u) {
                      final isSelected = _selectedUnit == u;
                      return ChoiceChip(
                        label: Text(u.label),
                        selected: isSelected,
                        selectedColor: VendorColors.lightOrange,
                        backgroundColor: Colors.white,
                        side: BorderSide(
                          color: isSelected ? VendorColors.primaryOrange : VendorColors.border,
                        ),
                        labelStyle: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected ? VendorColors.primaryOrange : VendorColors.primaryText,
                        ),
                        onSelected: (val) {
                          if (val) setState(() => _selectedUnit = u);
                        },
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 20),

                  // Section 4: Variants & Preferences
                  Text(
                    'Variants & Draft Availability',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: VendorColors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Variants Note
                  _buildFieldLabel('Available Variants (Optional text note)'),
                  TextFormField(
                    controller: _variantsController,
                    style: GoogleFonts.plusJakartaSans(fontSize: 13.5),
                    decoration: _inputDecoration('e.g. 250g, 500g, 1kg or Red, Blue, Black'),
                  ),

                  const SizedBox(height: 14),

                  // Availability Switch (Draft Preference Only)
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: VendorColors.border),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Mark as Available in Draft',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: VendorColors.primaryText,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Draft preference only. Live inventory controls activate in Batch 08.',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  color: VendorColors.secondaryText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: _isAvailable,
                          activeThumbColor: VendorColors.primaryOrange,
                          activeTrackColor: VendorColors.lightOrange,
                          onChanged: (val) => setState(() => _isAvailable = val),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Action Buttons
                  PrimaryButton(
                    text: 'Save as Draft',
                    onPressed: _saveProductDraft,
                  ),

                  const SizedBox(height: 10),

                  PrimaryButton(
                    text: 'Preview Product Draft',
                    variant: ButtonVariant.outline,
                    onPressed: _showProductPreviewSheet,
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

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        label,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: VendorColors.primaryText,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.plusJakartaSans(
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
        borderSide: const BorderSide(color: VendorColors.primaryOrange, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFDC2626)),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    );
  }
}
