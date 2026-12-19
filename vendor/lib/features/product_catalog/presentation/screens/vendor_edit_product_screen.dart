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
import '../../../vendor_registration/data/models/vendor_registration_draft.dart';
import '../../data/models/vendor_product_draft.dart';
import '../../data/vendor_catalog_store.dart';
import '../widgets/product_image_placeholder.dart';
import '../widgets/product_price_card.dart';

/// SCREEN 34 – EDIT PRODUCT
/// Edit an existing local product draft without creating duplicate entries.
class VendorEditProductScreen extends StatefulWidget {
  final VendorRegistrationDraft draft;
  final VendorProductDraft product;

  const VendorEditProductScreen({
    super.key,
    required this.draft,
    required this.product,
  });

  @override
  State<VendorEditProductScreen> createState() =>
      _VendorEditProductScreenState();
}

class _VendorEditProductScreenState extends State<VendorEditProductScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _descController;
  late TextEditingController _brandController;
  late TextEditingController _sellingPriceController;
  late TextEditingController _mrpController;
  late TextEditingController _variantsController;

  late String _selectedCategory;
  late ProductUnit _selectedUnit;
  late bool _isAvailable;
  late ProductDraftStatus _selectedStatus;
  String? _imagePath;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _nameController = TextEditingController(text: p.productName);
    _descController = TextEditingController(text: p.description);
    _brandController = TextEditingController(text: p.brandName ?? '');
    _sellingPriceController = TextEditingController(
      text: p.sellingPrice.truncateToDouble() == p.sellingPrice
          ? p.sellingPrice.toInt().toString()
          : p.sellingPrice.toString(),
    );
    _mrpController = TextEditingController(
      text: p.mrp != null
          ? (p.mrp!.truncateToDouble() == p.mrp!
                ? p.mrp!.toInt().toString()
                : p.mrp!.toString())
          : '',
    );
    _variantsController = TextEditingController(text: p.variants ?? '');

    _selectedCategory = p.categoryName;
    _selectedUnit = p.unit;
    _isAvailable = p.isAvailable;
    _selectedStatus = p.draftStatus;
    _imagePath = p.imagePath;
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
                      'Updated Draft',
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
                      _selectedStatus.label,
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
              const SizedBox(height: 24),
              PrimaryButton(
                text: 'Save changes',
                onPressed: () {
                  Navigator.pop(ctx);
                  _saveChanges();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  bool _saving = false;

  Future<void> _saveChanges() async {
    if (_saving) return;
    if (!_formKey.currentState!.validate()) return;

    final updated = widget.product.copyWith(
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
      draftStatus: _selectedStatus,
      updatedAt: DateTime.now(),
    );

    setState(() => _saving = true);
    try {
      await VendorSync.instance.saveProduct(updated);
      if (!mounted) return;
      showVendorMessage(
        context,
        '"${updated.productName}" updated.',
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
          'Edit product',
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
                      _buildFieldLabel('Product Name *'),
                      TextFormField(
                        controller: _nameController,
                        style: GoogleFonts.poppins(fontSize: 14),
                        decoration: _inputDecoration('Product Name'),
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
                            value:
                                categories.any(
                                  (c) => c.name == _selectedCategory,
                                )
                                ? _selectedCategory
                                : (categories.isNotEmpty
                                      ? categories.first.name
                                      : _selectedCategory),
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
                                    Text(cat.name),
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

                      _buildFieldLabel('Brand / Manufacturer (Optional)'),
                      TextFormField(
                        controller: _brandController,
                        style: GoogleFonts.poppins(fontSize: 14),
                        decoration: _inputDecoration('Brand Name'),
                      ),

                      const SizedBox(height: 14),

                      _buildFieldLabel('Product Description *'),
                      TextFormField(
                        controller: _descController,
                        maxLines: 3,
                        style: GoogleFonts.poppins(fontSize: 13.5),
                        decoration: _inputDecoration('Description...'),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Please enter description';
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
                                  decoration: _inputDecoration('Selling Price'),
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
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildFieldLabel('Standard MRP (₹)'),
                                TextFormField(
                                  controller: _mrpController,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  style: GoogleFonts.poppins(fontSize: 14),
                                  decoration: _inputDecoration(
                                    'MRP (Optional)',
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

                      const SizedBox(height: 14),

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
                    subtitle: 'Sizes, status and availability',
                    children: [
                      _buildFieldLabel('Variants (optional)'),
                      TextFormField(
                        controller: _variantsController,
                        style: GoogleFonts.poppins(fontSize: 13.5),
                        decoration: _inputDecoration(
                          'e.g. 500g, 1kg or Large, Medium',
                        ),
                      ),

                      const SizedBox(height: 14),

                      // Draft Status Selection
                      _buildFieldLabel('Status'),
                      Row(
                        children: [
                          ChoiceChip(
                            label: const Text('Draft'),
                            selected:
                                _selectedStatus == ProductDraftStatus.draft,
                            selectedColor: VendorColors.lightOrange,
                            backgroundColor: Colors.white,
                            side: BorderSide(
                              color: _selectedStatus == ProductDraftStatus.draft
                                  ? VendorColors.primaryOrange
                                  : VendorColors.border,
                            ),
                            labelStyle: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight:
                                  _selectedStatus == ProductDraftStatus.draft
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: _selectedStatus == ProductDraftStatus.draft
                                  ? VendorColors.primaryOrange
                                  : VendorColors.primaryText,
                            ),
                            onSelected: (val) {
                              if (val) {
                                setState(
                                  () => _selectedStatus =
                                      ProductDraftStatus.draft,
                                );
                              }
                            },
                          ),
                          const SizedBox(width: 8),
                          ChoiceChip(
                            label: const Text('Hidden'),
                            selected:
                                _selectedStatus == ProductDraftStatus.inactive,
                            selectedColor: VendorColors.surfaceSubtle,
                            backgroundColor: Colors.white,
                            side: BorderSide(
                              color:
                                  _selectedStatus == ProductDraftStatus.inactive
                                  ? VendorColors.secondaryText
                                  : VendorColors.border,
                            ),
                            labelStyle: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight:
                                  _selectedStatus == ProductDraftStatus.inactive
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color:
                                  _selectedStatus == ProductDraftStatus.inactive
                                  ? VendorColors.primaryText
                                  : VendorColors.secondaryText,
                            ),
                            onSelected: (val) {
                              if (val) {
                                setState(
                                  () => _selectedStatus =
                                      ProductDraftStatus.inactive,
                                );
                              }
                            },
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      // Availability Switch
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
        primaryLabel: _saving ? 'Saving...' : 'Save changes',
        loading: _saving,
        onPrimary: _saveChanges,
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
