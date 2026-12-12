import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/vendor_category_card.dart';
import '../../data/models/vendor_offer.dart';
import '../../data/vendor_offer_store.dart';

/// SCREEN 73 – EDIT OFFER
/// Allows updating draft promotional configurations and managing draft lifecycle.
class VendorEditOfferScreen extends StatefulWidget {
  final String offerId;

  const VendorEditOfferScreen({
    super.key,
    required this.offerId,
  });

  @override
  State<VendorEditOfferScreen> createState() => _VendorEditOfferScreenState();
}

class _VendorEditOfferScreenState extends State<VendorEditOfferScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _titleController;
  late TextEditingController _descController;
  late TextEditingController _discountController;
  late TextEditingController _minOrderController;
  late TextEditingController _maxCapController;
  late TextEditingController _usageLimitController;
  late TextEditingController _termsController;
  late TextEditingController _couponCodeController;

  late OfferType _selectedType;
  VendorCategoryType? _selectedCategory;
  late DateTime _startDate;
  late DateTime _endDate;
  VendorOffer? _existingOffer;
  bool _isNotFound = false;

  @override
  void initState() {
    super.initState();
    _existingOffer = VendorOfferStore.instance.getOfferById(widget.offerId);

    if (_existingOffer == null) {
      _isNotFound = true;
      _titleController = TextEditingController();
      _descController = TextEditingController();
      _discountController = TextEditingController();
      _minOrderController = TextEditingController();
      _maxCapController = TextEditingController();
      _usageLimitController = TextEditingController();
      _termsController = TextEditingController();
      _couponCodeController = TextEditingController();
      _selectedType = OfferType.percentageDiscount;
      _startDate = DateTime.now();
      _endDate = DateTime.now();
      return;
    }

    final o = _existingOffer!;
    _titleController = TextEditingController(text: o.title);
    _descController = TextEditingController(text: o.description);
    _discountController = TextEditingController(
      text: o.discountValue != null
          ? (o.discountValue! % 1 == 0
              ? o.discountValue!.toInt().toString()
              : o.discountValue!.toString())
          : '',
    );
    _minOrderController = TextEditingController(
      text: o.minimumOrderValue != null
          ? (o.minimumOrderValue! % 1 == 0
              ? o.minimumOrderValue!.toInt().toString()
              : o.minimumOrderValue!.toString())
          : '',
    );
    _maxCapController = TextEditingController(
      text: o.maximumDiscountCap != null
          ? (o.maximumDiscountCap! % 1 == 0
              ? o.maximumDiscountCap!.toInt().toString()
              : o.maximumDiscountCap!.toString())
          : '',
    );
    _usageLimitController = TextEditingController(
      text: o.usageLimit != null ? o.usageLimit.toString() : '',
    );
    _termsController = TextEditingController(text: o.termsAndConditions);
    _couponCodeController = TextEditingController(text: o.couponCode ?? '');

    _selectedType = o.offerType;
    _selectedCategory = o.applicableCategory;
    _startDate = o.startDate;
    _endDate = o.endDate;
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
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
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

  void _saveChanges() {
    if (_isNotFound || _existingOffer == null) return;
    if (!_formKey.currentState!.validate()) return;

    if (!_endDate.isAfter(_startDate)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Offer end date and time must be later than start date.'),
          backgroundColor: VendorColors.warning,
        ),
      );
      return;
    }

    final couponText = _couponCodeController.text.trim().toUpperCase();

    // Check uniqueness excluding current offer ID
    if (couponText.isNotEmpty) {
      final isUnique = VendorOfferStore.instance.isCouponCodeUnique(
        couponText,
        excludeOfferId: _existingOffer!.id,
      );
      if (!isUnique) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Coupon code "$couponText" is already in use by another offer.',
            ),
            backgroundColor: VendorColors.warning,
          ),
        );
        return;
      }
    }

    final discountVal = double.tryParse(_discountController.text.trim());
    final minOrderVal = double.tryParse(_minOrderController.text.trim());
    final maxCapVal = double.tryParse(_maxCapController.text.trim());
    final usageVal = int.tryParse(_usageLimitController.text.trim());

    final updated = _existingOffer!.copyWith(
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
      termsAndConditions: _termsController.text.trim(),
      couponCode: couponText.isNotEmpty ? couponText : null,
      updatedAt: DateTime.now(),
    );

    VendorOfferStore.instance.updateOffer(updated);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Offer draft updated successfully.'),
        backgroundColor: VendorColors.success,
      ),
    );

    Navigator.of(context).pop();
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Delete Offer Draft?',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          'Are you sure you want to delete this promotional draft? Any associated coupon code will also be removed from your local draft registry.',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            color: VendorColors.secondaryText,
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              'Cancel',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w600,
                color: VendorColors.secondaryText,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              VendorOfferStore.instance.deleteOffer(widget.offerId);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Offer draft deleted.'),
                  backgroundColor: VendorColors.primaryOrange,
                ),
              );
              Navigator.of(context).pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              'Delete',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isNotFound) {
      return Scaffold(
        appBar: AppBar(title: const Text('Edit Offer')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  size: 48,
                  color: VendorColors.warning,
                ),
                const SizedBox(height: 16),
                Text(
                  'Offer Not Found',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: VendorColors.primaryText,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'The requested offer ID does not exist or was deleted.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    color: VendorColors.secondaryText,
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Back to Offers'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Edit Offer Draft',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded,
                color: Color(0xFFDC2626), size: 22),
            tooltip: 'Delete Draft',
            onPressed: _confirmDelete,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: AppBackground(
        showAmbientGlow: false,
        child: ResponsiveLayout(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ID Header
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: VendorColors.border),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.tag_rounded,
                          size: 18,
                          color: VendorColors.secondaryText,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Offer ID: ${_existingOffer!.id}',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: VendorColors.primaryText,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          _existingOffer!.status.label,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: _existingOffer!.status.color,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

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
                                    horizontal: 16, vertical: 12),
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
                                    Text(
                                      type.label,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 13.5,
                                        fontWeight: isSelected
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        color: isSelected
                                            ? VendorColors.primaryText
                                            : VendorColors.secondaryText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (!isLast)
                              const Divider(
                                  height: 1, color: VendorColors.borderSubtle),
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
                    style: GoogleFonts.plusJakartaSans(fontSize: 13.5),
                    decoration: _inputDecoration(
                      hint: 'Offer title',
                      prefixIcon: Icons.title_rounded,
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Offer title is required.';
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
                    style: GoogleFonts.plusJakartaSans(fontSize: 13.5),
                    decoration: _inputDecoration(
                      hint: 'Description',
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Short description is required.';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  // Discount Value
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
                          decimal: true),
                      style: GoogleFonts.plusJakartaSans(fontSize: 13.5),
                      decoration: _inputDecoration(
                        hint: 'Discount value',
                        prefixIcon: _selectedType == OfferType.percentageDiscount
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
                          return 'Percentage cannot exceed 100%.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Min Order & Max Cap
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
                                      decimal: true),
                              style:
                                  GoogleFonts.plusJakartaSans(fontSize: 13.5),
                              decoration: _inputDecoration(
                                hint: 'e.g., 500',
                                prefixIcon: Icons.shopping_cart_outlined,
                              ),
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
                                      decimal: true),
                              style:
                                  GoogleFonts.plusJakartaSans(fontSize: 13.5),
                              decoration: _inputDecoration(
                                hint: 'e.g., 200',
                                prefixIcon: Icons.lock_outline_rounded,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Dates
                  _buildSectionLabel('Promotion Validity Window *'),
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
                                  'Start Date',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11,
                                    color: VendorColors.secondaryText,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _formatDateTime(_startDate),
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: VendorColors.primaryText,
                                  ),
                                  overflow: TextOverflow.ellipsis,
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
                                  'End Date',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11,
                                    color: VendorColors.secondaryText,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _formatDateTime(_endDate),
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: VendorColors.primaryText,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Coupon & Limit
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildSectionLabel('Coupon Code'),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _couponCodeController,
                              textCapitalization: TextCapitalization.characters,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.0,
                              ),
                              decoration: _inputDecoration(
                                hint: 'Coupon code',
                                prefixIcon: Icons.confirmation_number_outlined,
                              ),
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
                              style:
                                  GoogleFonts.plusJakartaSans(fontSize: 13.5),
                              decoration: _inputDecoration(
                                hint: 'e.g., 100',
                                prefixIcon: Icons.people_outline_rounded,
                              ),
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
                    style: GoogleFonts.plusJakartaSans(fontSize: 12.5),
                    decoration: _inputDecoration(
                      hint: 'Terms and conditions',
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Terms are required.';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 28),

                  // Save Changes CTA
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _saveChanges,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: VendorColors.primaryOrange,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        'Save Changes (Local Draft)',
                        style: GoogleFonts.plusJakartaSans(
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
      style: GoogleFonts.plusJakartaSans(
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
      hintStyle: GoogleFonts.plusJakartaSans(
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
      'Dec'
    ];
    final hr = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    final min = dt.minute.toString().padLeft(2, '0');
    return '${dt.day} ${months[dt.month - 1]}, $hr:$min $ampm';
  }
}
