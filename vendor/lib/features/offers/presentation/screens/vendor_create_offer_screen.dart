import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/form_section.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/vendor_category_card.dart';
import '../../data/models/vendor_offer.dart';
import '../../data/vendor_offer_store.dart';

/// SCREEN 72 – CREATE NEW OFFER
/// Form for configuring custom promotional discount structures and draft coupons.
class VendorCreateOfferScreen extends StatefulWidget {
  final VendorCategoryType? applicableCategory;

  const VendorCreateOfferScreen({super.key, this.applicableCategory});

  @override
  State<VendorCreateOfferScreen> createState() =>
      _VendorCreateOfferScreenState();
}

class _VendorCreateOfferScreenState extends State<VendorCreateOfferScreen> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _discountController = TextEditingController();
  final _minOrderController = TextEditingController();
  final _maxCapController = TextEditingController();
  final _usageLimitController = TextEditingController();
  final _termsController = TextEditingController(
    text:
        '• Offer valid during specified promotion window only.\n'
        '• Cannot be combined with other promotional codes.\n'
        '• Subject to vendor availability and inventory limits.',
  );
  final _couponCodeController = TextEditingController();

  OfferType _selectedType = OfferType.percentageDiscount;
  VendorCategoryType? _selectedCategory;
  late DateTime _startDate;
  late DateTime _endDate;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.applicableCategory;
    final now = DateTime.now();
    _startDate = DateTime(now.year, now.month, now.day, 10, 0);
    _endDate = _startDate.add(const Duration(days: 7));
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _discountController.dispose();
    _minOrderController.dispose();
    _maxCapController.dispose();
    _usageLimitController.dispose();
    _termsController.dispose();
    _couponCodeController.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime({required bool isStart}) async {
    final initialDate = isStart ? _startDate : _endDate;
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (pickedDate == null || !mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initialDate),
    );

    if (pickedTime == null || !mounted) return;

    final combined = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );

    setState(() {
      if (isStart) {
        _startDate = combined;
        if (_endDate.isBefore(_startDate)) {
          _endDate = _startDate.add(const Duration(days: 1));
        }
      } else {
        _endDate = combined;
      }
    });
  }

  void _saveDraft() {
    if (!_formKey.currentState!.validate()) return;

    // Validate dates
    if (!_endDate.isAfter(_startDate)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Offer end date and time must be later than start date.',
          ),
          backgroundColor: VendorColors.warning,
        ),
      );
      return;
    }

    final discountVal = double.tryParse(_discountController.text.trim());
    final minOrderVal = double.tryParse(_minOrderController.text.trim());
    final maxCapVal = double.tryParse(_maxCapController.text.trim());
    final usageVal = int.tryParse(_usageLimitController.text.trim());
    final couponText = _couponCodeController.text.trim().toUpperCase();

    // Validate coupon uniqueness if provided
    if (couponText.isNotEmpty) {
      final isUnique = VendorOfferStore.instance.isCouponCodeUnique(couponText);
      if (!isUnique) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Coupon code "$couponText" is already used by another offer draft.',
            ),
            backgroundColor: VendorColors.warning,
          ),
        );
        return;
      }
    }

    final newOffer = VendorOffer(
      id: 'OFF-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      title: _titleController.text.trim(),
      description: _descController.text.trim(),
      offerType: _selectedType,
      discountValue: discountVal,
      minimumOrderValue: minOrderVal,
      maximumDiscountCap: maxCapVal,
      applicableCategory: _selectedCategory,
      startDate: _startDate,
      endDate: _endDate,
      usageLimit: usageVal,
      usedCount: 0,
      termsAndConditions: _termsController.text.trim(),
      couponCode: couponText.isNotEmpty ? couponText : null,
      status: OfferStatus.draft,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    VendorOfferStore.instance.createOffer(newOffer);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Promotional offer saved as a local draft.'),
        backgroundColor: VendorColors.success,
      ),
    );

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: formPageColor,
        title: Text(
          'Create offer',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 18),
        ),
      ),
      body: AppBackground(
        showAmbientGlow: false,
        color: formPageColor,
        child: ResponsiveLayout(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Draft banner
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: VendorColors.lightOrange,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: VendorColors.primaryOrange.withValues(
                          alpha: 0.25,
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          size: 20,
                          color: VendorColors.primaryOrange,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Offers are saved as drafts until your shop is approved.',
                            style: GoogleFonts.poppins(
                              fontSize: 11.5,
                              color: VendorColors.primaryText,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Offer Type Selector
                  _buildSectionLabel('Offer Type *'),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: VendorColors.border),
                    ),
                    child: Column(
                      children: OfferType.values.asMap().entries.map((entry) {
                        final type = entry.value;
                        final isSelected = _selectedType == type;
                        final isLast = entry.key == OfferType.values.length - 1;

                        return Column(
                          children: [
                            InkWell(
                              onTap: () => setState(() => _selectedType = type),
                              borderRadius: BorderRadius.circular(14),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      isSelected
                                          ? Icons.radio_button_checked
                                          : Icons.radio_button_off,
                                      size: 20,
                                      color: isSelected
                                          ? VendorColors.primaryOrange
                                          : VendorColors.secondaryText,
                                    ),
                                    const SizedBox(width: 12),
                                    Icon(
                                      type.icon,
                                      size: 18,
                                      color: isSelected
                                          ? VendorColors.primaryOrange
                                          : VendorColors.secondaryText,
                                    ),
                                    const SizedBox(width: 10),
                                    Flexible(
                                      child: Text(
                                        type.label,
                                        style: GoogleFonts.poppins(
                                          fontSize: 13.5,
                                          fontWeight: isSelected
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                          color: isSelected
                                              ? VendorColors.primaryText
                                              : VendorColors.secondaryText,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (!isLast)
                              const Divider(
                                height: 1,
                                color: VendorColors.borderSubtle,
                              ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Offer Title
                  _buildSectionLabel('Offer Title *'),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _titleController,
                    style: GoogleFonts.poppins(fontSize: 13.5),
                    decoration: _inputDecoration(
                      hint: 'e.g., Summer Weekend Flash Sale 20% Off',
                      prefixIcon: Icons.title_rounded,
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Offer title is required.';
                      }
                      if (v.trim().length < 4) {
                        return 'Title must be at least 4 characters long.';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  // Short Description
                  _buildSectionLabel('Short Description *'),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _descController,
                    maxLines: 2,
                    style: GoogleFonts.poppins(fontSize: 13.5),
                    decoration: _inputDecoration(
                      hint:
                          'Describe what customers get and any key highlights...',
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Short description is required.';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  // Discount Value (conditional on type)
                  if (_selectedType == OfferType.percentageDiscount ||
                      _selectedType == OfferType.fixedDiscount) ...[
                    _buildSectionLabel(
                      _selectedType == OfferType.percentageDiscount
                          ? 'Discount Percentage (%) *'
                          : 'Flat Discount Amount (₹) *',
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _discountController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      style: GoogleFonts.poppins(fontSize: 13.5),
                      decoration: _inputDecoration(
                        hint: _selectedType == OfferType.percentageDiscount
                            ? 'e.g., 20 (for 20% off)'
                            : 'e.g., 150 (for ₹150 off)',
                        prefixIcon:
                            _selectedType == OfferType.percentageDiscount
                            ? Icons.percent_rounded
                            : Icons.currency_rupee_rounded,
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Discount value is required.';
                        }
                        final num = double.tryParse(v.trim());
                        if (num == null || num <= 0) {
                          return 'Enter a valid positive number.';
                        }
                        if (_selectedType == OfferType.percentageDiscount &&
                            num > 100) {
                          return 'Percentage discount cannot exceed 100%.';
                        }
                        final minOrder = double.tryParse(
                          _minOrderController.text.trim(),
                        );
                        if (_selectedType == OfferType.fixedDiscount &&
                            minOrder != null &&
                            num > minOrder) {
                          return 'Flat discount cannot exceed minimum order value.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Minimum Order & Maximum Cap (Row)
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildSectionLabel('Min Order Value (₹)'),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _minOrderController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              style: GoogleFonts.poppins(fontSize: 13.5),
                              decoration: _inputDecoration(
                                hint: 'e.g., 500',
                                prefixIcon: Icons.shopping_cart_outlined,
                              ),
                              validator: (v) {
                                if (v != null && v.trim().isNotEmpty) {
                                  final num = double.tryParse(v.trim());
                                  if (num == null || num < 0) {
                                    return 'Invalid amount.';
                                  }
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
                            _buildSectionLabel('Max Discount Cap (₹)'),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _maxCapController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              style: GoogleFonts.poppins(fontSize: 13.5),
                              decoration: _inputDecoration(
                                hint: 'e.g., 200',
                                prefixIcon: Icons.lock_outline_rounded,
                              ),
                              validator: (v) {
                                if (v != null && v.trim().isNotEmpty) {
                                  final num = double.tryParse(v.trim());
                                  if (num == null || num < 0) {
                                    return 'Invalid amount.';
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

                  const SizedBox(height: 16),

                  // Applicable Category
                  _buildSectionLabel('Applicable Category'),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<VendorCategoryType?>(
                    initialValue: _selectedCategory,
                    isExpanded: true,
                    decoration: _inputDecoration(
                      hint: 'All Categories',
                      prefixIcon: Icons.category_outlined,
                    ),
                    items: [
                      const DropdownMenuItem<VendorCategoryType?>(
                        value: null,
                        child: Text('All Vendor Categories'),
                      ),
                      ...VendorCategoryType.values.map(
                        (cat) => DropdownMenuItem<VendorCategoryType?>(
                          value: cat,
                          child: Text(cat.title),
                        ),
                      ),
                    ],
                    onChanged: (val) => setState(() => _selectedCategory = val),
                  ),

                  const SizedBox(height: 16),

                  // Start and End Dates
                  _buildSectionLabel('Promotion Window *'),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () => _pickDateTime(isStart: true),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: VendorColors.border),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Start Date & Time',
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    color: VendorColors.secondaryText,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.calendar_today_outlined,
                                      size: 14,
                                      color: VendorColors.primaryOrange,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        _formatDateTime(_startDate),
                                        style: GoogleFonts.poppins(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          color: VendorColors.primaryText,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: InkWell(
                          onTap: () => _pickDateTime(isStart: false),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: VendorColors.border),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'End Date & Time',
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    color: VendorColors.secondaryText,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.event_busy_outlined,
                                      size: 14,
                                      color: VendorColors.primaryOrange,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        _formatDateTime(_endDate),
                                        style: GoogleFonts.poppins(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          color: VendorColors.primaryText,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Coupon Code & Usage Limit
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildSectionLabel('Coupon Code (Optional)'),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _couponCodeController,
                              textCapitalization: TextCapitalization.characters,
                              style: GoogleFonts.poppins(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.0,
                              ),
                              decoration: _inputDecoration(
                                hint: 'e.g., FESTIVE20',
                                prefixIcon: Icons.confirmation_number_outlined,
                              ),
                              validator: (v) {
                                if (v != null && v.trim().isNotEmpty) {
                                  final code = v.trim();
                                  if (code.length < 3) {
                                    return 'Min 3 chars.';
                                  }
                                  final reg = RegExp(r'^[A-Za-z0-9_-]+$');
                                  if (!reg.hasMatch(code)) {
                                    return 'Alphanumeric only.';
                                  }
                                }
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildSectionLabel('Usage Limit'),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _usageLimitController,
                              keyboardType: TextInputType.number,
                              style: GoogleFonts.poppins(fontSize: 13.5),
                              decoration: _inputDecoration(
                                hint: 'e.g., 100',
                                prefixIcon: Icons.people_outline_rounded,
                              ),
                              validator: (v) {
                                if (v != null && v.trim().isNotEmpty) {
                                  final num = int.tryParse(v.trim());
                                  if (num == null || num <= 0) {
                                    return 'Positive int.';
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

                  const SizedBox(height: 16),

                  // Terms & Conditions
                  _buildSectionLabel('Terms & Conditions *'),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _termsController,
                    maxLines: 4,
                    style: GoogleFonts.poppins(fontSize: 12.5),
                    decoration: _inputDecoration(
                      hint:
                          'Specify conditions, exclusions, or refund terms...',
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Terms and conditions are required.';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 28),

                  // Submit CTA
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _saveDraft,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: VendorColors.primaryOrange,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        'Save as Local Draft',
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 36),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.poppins(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: VendorColors.primaryText,
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    IconData? prefixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.poppins(
        fontSize: 13,
        color: VendorColors.tertiaryText,
      ),
      filled: true,
      fillColor: Colors.white,
      prefixIcon: prefixIcon != null
          ? Icon(prefixIcon, size: 18, color: VendorColors.secondaryText)
          : null,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: VendorColors.warning),
      ),
    );
  }

  String _formatDateTime(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final hr = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    final min = dt.minute.toString().padLeft(2, '0');
    return '${dt.day} ${months[dt.month - 1]}, $hr:$min $ampm';
  }
}
