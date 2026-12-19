import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/form_section.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/vendor_category_card.dart';
import '../../../authentication/presentation/widgets/vendor_text_field.dart';
import '../../data/models/vendor_registration_draft.dart';
import '../widgets/business_logo_placeholder.dart';
import '../widgets/vendor_registration_progress.dart';
import 'vendor_contact_information_screen.dart';

/// SCREEN 14 – BUSINESS INFORMATION SCREEN
/// Essential storefront identity, operational format, and category-tailored profile details.
class VendorBusinessInformationScreen extends StatefulWidget {
  final VendorRegistrationDraft draft;

  const VendorBusinessInformationScreen({super.key, required this.draft});

  @override
  State<VendorBusinessInformationScreen> createState() =>
      _VendorBusinessInformationScreenState();
}

class _VendorBusinessInformationScreenState
    extends State<VendorBusinessInformationScreen> {
  late final TextEditingController _businessNameController;
  late final TextEditingController _displayNameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _yearController;
  late final TextEditingController _specializationController;

  String? _logoPreview;

  // Type specific selections
  ShopType _shopType = ShopType.physicalStore;
  ServiceBusinessType _serviceBusinessType =
      ServiceBusinessType.individualProfessional;
  OrganizerType _organizerType = OrganizerType.individualOrganizer;

  String? _businessNameError;
  String? _descriptionError;
  String? _specializationError;

  @override
  void initState() {
    super.initState();
    _businessNameController = TextEditingController(
      text: widget.draft.businessName,
    );
    _displayNameController = TextEditingController(
      text: widget.draft.businessDisplayName ?? '',
    );
    _descriptionController = TextEditingController(
      text: widget.draft.businessDescription,
    );
    _yearController = TextEditingController(
      text: widget.draft.establishmentYear ?? '',
    );
    _logoPreview = widget.draft.businessLogoPreview;

    if (widget.draft.shopType != null) _shopType = widget.draft.shopType!;
    if (widget.draft.serviceBusinessType != null) {
      _serviceBusinessType = widget.draft.serviceBusinessType!;
    }
    if (widget.draft.organizerType != null) {
      _organizerType = widget.draft.organizerType!;
    }

    final existingSpec =
        widget.draft.productSpecialization ??
        widget.draft.primaryServiceDescription ??
        widget.draft.eventSpecialization;
    _specializationController = TextEditingController(text: existingSpec ?? '');
  }

  @override
  void dispose() {
    _businessNameController.dispose();
    _displayNameController.dispose();
    _descriptionController.dispose();
    _yearController.dispose();
    _specializationController.dispose();
    super.dispose();
  }

  bool _validateForm() {
    bool isValid = true;
    final name = _businessNameController.text.trim();
    final description = _descriptionController.text.trim();
    final spec = _specializationController.text.trim();

    setState(() {
      if (name.isEmpty) {
        _businessNameError = 'Business or brand name is required';
        isValid = false;
      } else {
        _businessNameError = null;
      }

      if (description.isEmpty) {
        _descriptionError = 'Business overview description is required';
        isValid = false;
      } else if (description.length < 20) {
        _descriptionError = 'Please write at least 20 characters';
        isValid = false;
      } else {
        _descriptionError = null;
      }

      // Check type-specific specialization requirement
      if (widget.draft.vendorType != VendorCategoryType.retailShop &&
          spec.isEmpty) {
        _specializationError = 'This field is required for customer cataloging';
        isValid = false;
      } else {
        _specializationError = null;
      }
    });

    return isValid;
  }

  void _handleContinue() {
    if (!_validateForm()) return;

    final specText = _specializationController.text.trim();

    final updatedDraft = widget.draft.copyWith(
      businessName: _businessNameController.text.trim(),
      businessDisplayName: _displayNameController.text.trim().isNotEmpty
          ? _displayNameController.text.trim()
          : null,
      businessDescription: _descriptionController.text.trim(),
      businessLogoPreview: _logoPreview,
      establishmentYear: _yearController.text.trim().isNotEmpty
          ? _yearController.text.trim()
          : null,
      shopType: widget.draft.vendorType == VendorCategoryType.retailShop
          ? _shopType
          : null,
      productSpecialization:
          widget.draft.vendorType == VendorCategoryType.retailShop
          ? (specText.isNotEmpty ? specText : null)
          : null,
      serviceBusinessType:
          widget.draft.vendorType == VendorCategoryType.localServices
          ? _serviceBusinessType
          : null,
      primaryServiceDescription:
          widget.draft.vendorType == VendorCategoryType.localServices
          ? specText
          : null,
      organizerType:
          widget.draft.vendorType == VendorCategoryType.eventOrganizer
          ? _organizerType
          : null,
      eventSpecialization:
          widget.draft.vendorType == VendorCategoryType.eventOrganizer
          ? specText
          : null,
    );

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) =>
            VendorContactInformationScreen(draft: updatedDraft),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categoryLabel =
        widget.draft.customBusinessCategory ?? widget.draft.businessCategory;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: formPageColor,
        title: const Text('Business Profile'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: AppBackground(
        showAmbientGlow: false,
        color: formPageColor,
        child: ResponsiveLayout(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Progress (Step 4 of 5)
              const VendorRegistrationProgress(currentStep: 4),

              const SizedBox(height: 20),

              Text(
                'Business Profile Details',
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: VendorColors.primaryText,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Tell customers about your brand, specialty, and storefront.',
                style: GoogleFonts.poppins(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w400,
                  color: VendorColors.secondaryText,
                ),
              ),

              const SizedBox(height: 16),

              // Selected Category Indicator Chip
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: VendorColors.lightOrange,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.storefront_rounded,
                      size: 16,
                      color: VendorColors.primaryOrange,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Category: $categoryLabel',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: VendorColors.primaryOrange,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Business Logo Mock Placeholder
              BusinessLogoPlaceholder(
                logoPreview: _logoPreview,
                onLogoChanged: (val) => setState(() => _logoPreview = val),
              ),

              const SizedBox(height: 20),

              // Business / Brand Name
              VendorTextField(
                label: 'Business / Brand Name',
                hintText: 'e.g. Royal Sweets & Bakery',
                controller: _businessNameController,
                textCapitalization: TextCapitalization.words,
                isRequired: true,
                errorText: _businessNameError,
                onChanged: (_) {
                  if (_businessNameError != null) {
                    setState(() => _businessNameError = null);
                  }
                },
              ),

              const SizedBox(height: 16),

              // Business Display Name (Optional)
              VendorTextField(
                label: 'Business Display / Trading Name (Optional)',
                hintText: 'e.g. Royal Sweets - Satellite Branch',
                controller: _displayNameController,
                textCapitalization: TextCapitalization.words,
              ),

              const SizedBox(height: 16),

              // Description with Character Counter
              _buildDescriptionField(),

              const SizedBox(height: 16),

              // Establishment Year
              VendorTextField(
                label: 'Year Established (Optional)',
                hintText: 'e.g. 2018',
                controller: _yearController,
                keyboardType: TextInputType.number,
              ),

              const SizedBox(height: 20),

              // Dynamic Vendor Type Fields
              _buildDynamicTypeSection(),

              const Spacer(),
              const SizedBox(height: 24),

              // Continue CTA
              PrimaryButton(text: 'Continue', onPressed: _handleContinue),

              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDescriptionField() {
    final currentLength = _descriptionController.text.length;
    final hasError = _descriptionError != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Text(
                  'Business Description',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: VendorColors.primaryText,
                  ),
                ),
                Text(
                  ' *',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFDC2626),
                  ),
                ),
              ],
            ),
            Text(
              '$currentLength/300',
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: currentLength > 300
                    ? const Color(0xFFDC2626)
                    : VendorColors.tertiaryText,
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: hasError ? const Color(0xFFDC2626) : VendorColors.border,
              width: 1.2,
            ),
          ),
          child: TextField(
            controller: _descriptionController,
            maxLines: 4,
            maxLength: 300,
            onChanged: (_) {
              setState(() {
                if (_descriptionError != null) _descriptionError = null;
              });
            },
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: VendorColors.primaryText,
              height: 1.45,
            ),
            decoration: InputDecoration(
              isDense: true,
              counterText: '',
              contentPadding: const EdgeInsets.all(14),
              border: InputBorder.none,
              hintText:
                  'Describe your products, services, store specialty, and what makes your business unique...',
              hintStyle: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: VendorColors.tertiaryText,
              ),
            ),
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: 5),
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Text(
              _descriptionError!,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: const Color(0xFFDC2626),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDynamicTypeSection() {
    switch (widget.draft.vendorType) {
      case VendorCategoryType.retailShop:
        return _buildShopSection();
      case VendorCategoryType.localServices:
        return _buildServiceSection();
      case VendorCategoryType.eventOrganizer:
        return _buildEventSection();
    }
  }

  Widget _buildShopSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Shop Operational Format *',
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: VendorColors.primaryText,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: ShopType.values.map((type) {
            final isSelected = _shopType == type;
            return ChoiceChip(
              label: Text(type.label),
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
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected
                    ? VendorColors.primaryOrange
                    : VendorColors.primaryText,
              ),
              onSelected: (val) {
                if (val) setState(() => _shopType = type);
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        VendorTextField(
          label: 'Product Specialization (Optional)',
          hintText: 'e.g. Organic Dairy, Gujarati Snacks, Imported Chocolates',
          controller: _specializationController,
        ),
      ],
    );
  }

  Widget _buildServiceSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Service Business Type *',
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: VendorColors.primaryText,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: ServiceBusinessType.values.map((type) {
            final isSelected = _serviceBusinessType == type;
            return ChoiceChip(
              label: Text(type.label),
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
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected
                    ? VendorColors.primaryOrange
                    : VendorColors.primaryText,
              ),
              onSelected: (val) {
                if (val) setState(() => _serviceBusinessType = type);
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        VendorTextField(
          label: 'Primary Service Specialty *',
          hintText: 'e.g. Emergency pipe repair, Kitchen deep cleaning',
          controller: _specializationController,
          isRequired: true,
          errorText: _specializationError,
          onChanged: (_) {
            if (_specializationError != null) {
              setState(() => _specializationError = null);
            }
          },
        ),
      ],
    );
  }

  Widget _buildEventSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Organizer Entity Type *',
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: VendorColors.primaryText,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: OrganizerType.values.map((type) {
            final isSelected = _organizerType == type;
            return ChoiceChip(
              label: Text(type.label),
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
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected
                    ? VendorColors.primaryOrange
                    : VendorColors.primaryText,
              ),
              onSelected: (val) {
                if (val) setState(() => _organizerType = type);
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        VendorTextField(
          label: 'Event Specialization *',
          hintText:
              'e.g. Live concerts, Tech conferences, Navratri garba passes',
          controller: _specializationController,
          isRequired: true,
          errorText: _specializationError,
          onChanged: (_) {
            if (_specializationError != null) {
              setState(() => _specializationError = null);
            }
          },
        ),
      ],
    );
  }
}
