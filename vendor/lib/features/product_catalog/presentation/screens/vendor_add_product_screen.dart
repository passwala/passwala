import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/api/vendor_api.dart';
import '../../../../core/state/vendor_account.dart';
import '../../../../core/state/vendor_sync.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/form_section.dart';
import '../../../../core/widgets/vendor_notice.dart';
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

  const VendorAddProductScreen({super.key, required this.draft});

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
  String? _imagePath;

  @override
  void initState() {
    super.initState();
    final categories = VendorCatalogStore.instance.categories;
    _selectedCategory = categories.isNotEmpty
        ? categories.first.name
        : 'General Goods';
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
                  Flexible(
                    child: Text(
                      'Product Draft',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: VendorColors.primaryText,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: VendorColors.lightOrange,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'Draft Mode',
                      style: GoogleFonts.poppins(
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
                style: GoogleFonts.poppins(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: VendorColors.primaryText,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$_selectedCategory ${_brandController.text.isNotEmpty ? "• Brand: ${_brandController.text.trim()}" : ""}',
                style: GoogleFonts.poppins(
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
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  color: VendorColors.secondaryText,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                text: 'Save product',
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

  bool _saving = false;

  Future<void> _saveProductDraft() async {
    if (_saving) return;
    if (!_formKey.currentState!.validate()) return;

    final newProduct = VendorProductDraft(
      id: 'prod_${DateTime.now().millisecondsSinceEpoch}',
      productName: _nameController.text.trim(),
      description: _descController.text.trim(),
      categoryName: _selectedCategory,
      brandName: _brandController.text.trim().isNotEmpty
          ? _brandController.text.trim()
          : null,
      sellingPrice: _parsedSellingPrice,
      mrp: _parsedMrp,
      unit: _selectedUnit,
      variants: _variantsController.text.trim().isNotEmpty
          ? _variantsController.text.trim()
          : null,
      imagePath: _imagePath,
      isAvailable: _isAvailable,
      draftStatus: ProductDraftStatus.draft,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    setState(() => _saving = true);
    try {
      final saved = await VendorSync.instance.saveProduct(
        newProduct,
        isNew: true,
      );
      if (!mounted) return;
      showVendorMessage(
        context,
        saved.isAvailable
            ? '"${saved.productName}" added. Customers can see it in your shop.'
            : '"${saved.productName}" added (out of stock for now).',
        error: false,
      );
      Navigator.of(context).pop(true);
    } on VendorApiException catch (e) {
      if (mounted) showVendorMessage(context, e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = VendorCatalogStore.instance.categories;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: formPageColor,
        title: Text(
          'Add product',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
      ),
      backgroundColor: formPageColor,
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
                  const VendorNotice(
                    message:
                        'Products are saved as drafts until your shop is approved.',
                    icon: Icons.edit_note_rounded,
                    margin: EdgeInsets.only(bottom: 14),
                  ),
                  FormSectionCard(
                    step: 1,
                    icon: Icons.photo_camera_rounded,
                    title: 'Product photo',
                    subtitle: 'A clear photo sells faster',
                    children: [
                      ProductImagePlaceholder(
                        imageName: _imagePath,
                        onImageSelected: (img) =>
                            setState(() => _imagePath = img),
                      ),
                    ],
                  ),
                  FormSectionCard(
                    step: 2,
                    icon: Icons.edit_note_rounded,
                    title: 'Basic details',
                    subtitle: 'Name, category and description',
                    children: [
                      // Product Name
                      _buildFieldLabel('Product Name *'),
                      TextFormField(
                        controller: _nameController,
                        style: GoogleFonts.poppins(fontSize: 14),
                        decoration: _inputDecoration(
                          'e.g. Premium Roasted Almonds 500g',
                        ),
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
                            icon: const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: VendorColors.secondaryText,
                            ),
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: VendorColors.primaryText,
                            ),
                            items: categories.map((cat) {
                              return DropdownMenuItem<String>(
                                value: cat.name,
                                child: Row(
                                  children: [
                                    Icon(
                                      cat.icon,
                                      size: 18,
                                      color: VendorColors.primaryOrange,
                                    ),
                                    const SizedBox(width: 10),
                                    Flexible(
                                      child: Text(
                                        cat.name,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => _selectedCategory = val);
                              }
                            },
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      // Brand Name (Optional)
                      _buildFieldLabel('Brand / Manufacturer (Optional)'),
                      TextFormField(
                        controller: _brandController,
                        style: GoogleFonts.poppins(fontSize: 14),
                        decoration: _inputDecoration(
                          'e.g. Organic Tattva, Amul, In-House',
                        ),
                      ),

                      const SizedBox(height: 14),

                      // Description
                      _buildFieldLabel('Product Description *'),
                      TextFormField(
                        controller: _descController,
                        maxLines: 3,
                        style: GoogleFonts.poppins(fontSize: 13.5),
                        decoration: _inputDecoration(
                          'Mention ingredients, specifications, weight or usage instructions...',
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Please enter a description for this product';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                  FormSectionCard(
                    step: 3,
                    icon: Icons.currency_rupee_rounded,
                    title: 'Price & unit',
                    subtitle: 'What customers pay',
                    children: [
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
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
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
                                _buildFieldLabel('MRP (₹)'),
                                TextFormField(
                                  controller: _mrpController,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  style: GoogleFonts.poppins(fontSize: 14),
                                  decoration: _inputDecoration(
                                    '₹ 300 (Optional)',
                                  ),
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

                      if (_parsedSellingPrice > 0 &&
                          _parsedMrp != null &&
                          _parsedMrp! > _parsedSellingPrice) ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDCFCE7),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Customer Discount: ₹${(_parsedMrp! - _parsedSellingPrice).toStringAsFixed(0)} (${((_parsedMrp! - _parsedSellingPrice) / _parsedMrp! * 100).toStringAsFixed(0)}% OFF)',
                            style: GoogleFonts.poppins(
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
                              color: isSelected
                                  ? VendorColors.primaryOrange
                                  : VendorColors.border,
                            ),
                            labelStyle: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: isSelected
                                  ? VendorColors.primaryOrange
                                  : VendorColors.primaryText,
                            ),
                            onSelected: (val) {
                              if (val) setState(() => _selectedUnit = u);
                            },
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                  FormSectionCard(
                    step: 4,
                    icon: Icons.tune_rounded,
                    title: 'Variants & stock',
                    subtitle: 'Sizes, colours and availability',
                    children: [
                      // Variants Note
                      _buildFieldLabel('Variants (optional)'),
                      TextFormField(
                        controller: _variantsController,
                        style: GoogleFonts.poppins(fontSize: 13.5),
                        decoration: _inputDecoration(
                          'e.g. 250g, 500g, 1kg or Red, Blue, Black',
                        ),
                      ),

                      const SizedBox(height: 14),

                      // Availability Switch (Draft Preference Only)
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: formPageColor,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'In stock',
                                    style: GoogleFonts.poppins(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: VendorColors.primaryText,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Turn off when this item runs out.',
                                    style: GoogleFonts.poppins(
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
                              onChanged: (val) =>
                                  setState(() => _isAvailable = val),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: FormBottomBar(
        primaryLabel: _saving ? 'Saving...' : 'Save product',
        loading: _saving,
        onPrimary: _saveProductDraft,
        secondaryLabel: 'Preview',
        onSecondary: _showProductPreviewSheet,
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        label,
        style: GoogleFonts.poppins(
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
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFDC2626)),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    );
  }
}
