import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/api/vendor_api.dart';
import '../../../../core/state/vendor_account.dart';
import '../../../../core/state/vendor_sync.dart';
import '../../../../core/widgets/photo_picker.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/form_section.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../vendor_registration/data/models/vendor_registration_draft.dart';
import '../../data/models/vendor_service_draft.dart';
import '../../data/vendor_service_store.dart';
import '../widgets/service_preview_card.dart';

/// SCREEN 47 – ADD SERVICE
/// Screen to prepare a new service listing draft for Home / Local Service providers.
class VendorAddServiceScreen extends StatefulWidget {
  final VendorRegistrationDraft? draft;

  const VendorAddServiceScreen({super.key, this.draft});

  @override
  State<VendorAddServiceScreen> createState() => _VendorAddServiceScreenState();
}

class _VendorAddServiceScreenState extends State<VendorAddServiceScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _shortDescController = TextEditingController();
  final TextEditingController _detailedDescController = TextEditingController();
  final TextEditingController _durationController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _prepReqController = TextEditingController();
  final TextEditingController _inclusionsController = TextEditingController();
  final TextEditingController _exclusionsController = TextEditingController();
  final TextEditingController _pricingNotesController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();

  List<String> _categoryOptions = VendorServiceStore.defaultServiceCategories;
  String? _photo;
  bool _saving = false;

  late String _selectedCategory;
  ServiceLocationType _locationType = ServiceLocationType.atCustomerLocation;
  ServicePricingType _pricingType = ServicePricingType.fixedPrice;
  bool _isActive = true;

  @override
  void initState() {
    super.initState();
    // Default category to registration business category if matching, or first default
    final regCat =
        widget.draft?.customBusinessCategory ?? widget.draft?.businessCategory;
    if (regCat != null && regCat.isNotEmpty) {
      _selectedCategory = regCat;
    } else {
      _selectedCategory = VendorServiceStore.defaultServiceCategories.first;
    }
    final city = VendorSync.instance.shopCity.isNotEmpty
        ? VendorSync.instance.shopCity
        : (widget.draft?.city ?? '');
    _cityController.text = city;
    VendorSync.instance
        .categoryNames('service', VendorServiceStore.defaultServiceCategories)
        .then((names) {
          if (!mounted) return;
          setState(() {
            _categoryOptions = names;
            if (!names.contains(_selectedCategory)) {
              _selectedCategory = names.first;
            }
          });
        });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _shortDescController.dispose();
    _detailedDescController.dispose();
    _durationController.dispose();
    _priceController.dispose();
    _prepReqController.dispose();
    _inclusionsController.dispose();
    _exclusionsController.dispose();
    _pricingNotesController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  VendorServiceDraft _buildDraftObject() {
    final priceVal = _pricingType.requiresPrice
        ? double.tryParse(_priceController.text.trim())
        : null;
    final durationVal = int.tryParse(_durationController.text.trim());

    return VendorServiceDraft(
      id: 'svc_${DateTime.now().millisecondsSinceEpoch}',
      serviceName: _nameController.text.trim(),
      categoryName: _selectedCategory,
      shortDescription: _shortDescController.text.trim(),
      detailedDescription: _detailedDescController.text.trim().isNotEmpty
          ? _detailedDescController.text.trim()
          : null,
      serviceDurationMinutes: durationVal,
      serviceLocationType: _locationType,
      pricingType: _pricingType,
      priceAmount: priceVal,
      pricingNotes: _pricingNotesController.text.trim().isNotEmpty
          ? _pricingNotesController.text.trim()
          : null,
      preparationRequirements: _prepReqController.text.trim().isNotEmpty
          ? _prepReqController.text.trim()
          : null,
      inclusions: _inclusionsController.text.trim().isNotEmpty
          ? _inclusionsController.text.trim()
          : null,
      exclusions: _exclusionsController.text.trim().isNotEmpty
          ? _exclusionsController.text.trim()
          : null,
      imagePath: _photo,
      isActiveDraft: _isActive,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  void _previewServiceDraft() {
    if (!_formKey.currentState!.validate()) return;

    final draftService = _buildDraftObject();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: VendorColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Service preview',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: VendorColors.primaryText,
                ),
              ),
              const SizedBox(height: 12),
              ServicePreviewCard(service: draftService),
              const SizedBox(height: 20),
              PrimaryButton(
                text: 'Save and Close',
                onPressed: () {
                  Navigator.pop(ctx);
                  _saveServiceDraft();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _saveServiceDraft() async {
    if (_saving) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    try {
      final saved = await VendorSync.instance.saveService(
        _buildDraftObject(),
        city: _cityController.text.trim(),
        isNew: true,
      );
      if (!mounted) return;
      showVendorMessage(
        context,
        saved.isActiveDraft
            ? '"${saved.serviceName}" added. Customers can now book it.'
            : '"${saved.serviceName}" saved (hidden from customers).',
        error: false,
      );
      Navigator.pop(context, true);
    } on VendorApiException catch (e) {
      if (mounted) showVendorMessage(context, e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: VendorColors.background,
      appBar: AppBar(
        backgroundColor: formPageColor,
        title: Text(
          'Add service',
          style: GoogleFonts.poppins(
            color: VendorColors.primaryText,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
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
                  // Notice Banner
                  Container(
                    width: double.infinity,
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
                            'Your service shows in the Passwala app as soon as you save it.',
                            style: GoogleFonts.poppins(
                              fontSize: 11.5,
                              color: const Color(0xFFC2410C),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Section 1: Basic Information
                  _buildSectionHeader(
                    '1. Basic Information',
                    'Service identity and classification',
                  ),
                  const SizedBox(height: 12),

                  // Service Name
                  _buildFieldLabel('Service Name *'),
                  TextFormField(
                    controller: _nameController,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    decoration: _inputDecoration(
                      'e.g. Master Bathroom Leak Repair',
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Please enter a service name';
                      }
                      if (val.trim().length < 3) {
                        return 'Service name must have at least 3 characters';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),

                  // Category Selector
                  _buildFieldLabel('Service Category *'),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: VendorColors.border),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _categoryOptions.contains(_selectedCategory)
                            ? _selectedCategory
                            : _categoryOptions.first,
                        isExpanded: true,
                        icon: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: VendorColors.secondaryText,
                        ),
                        items: _categoryOptions.map((cat) {
                          return DropdownMenuItem<String>(
                            value: cat,
                            child: Text(
                              cat,
                              style: GoogleFonts.poppins(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: VendorColors.primaryText,
                              ),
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

                  // Photo
                  _buildFieldLabel('Photo'),
                  _ServicePhoto(
                    path: _photo,
                    onPick: () async {
                      final path = await pickVendorPhoto(
                        context,
                        title: 'Service photo',
                      );
                      if (path != null) setState(() => _photo = path);
                    },
                  ),
                  const SizedBox(height: 14),

                  // City
                  _buildFieldLabel('City you serve *'),
                  TextFormField(
                    controller: _cityController,
                    textCapitalization: TextCapitalization.words,
                    style: GoogleFonts.poppins(fontSize: 14),
                    decoration: _inputDecoration('e.g. Ahmedabad'),
                    validator: (val) => (val ?? '').trim().length < 2
                        ? 'Enter the city where you work'
                        : null,
                  ),
                  const SizedBox(height: 14),

                  // Short Description
                  _buildFieldLabel('Short Description *'),
                  TextFormField(
                    controller: _shortDescController,
                    maxLines: 2,
                    style: GoogleFonts.poppins(fontSize: 13),
                    decoration: _inputDecoration(
                      'Brief summary of what the service covers (shown on cards)...',
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Please enter a short description';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),

                  // Detailed Description (Optional)
                  _buildFieldLabel('Detailed Description (Optional)'),
                  TextFormField(
                    controller: _detailedDescController,
                    maxLines: 3,
                    style: GoogleFonts.poppins(fontSize: 13),
                    decoration: _inputDecoration(
                      'Full service scope, tools used, and procedural details...',
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Service Image Placeholder Component (No real file picker)
                  _buildFieldLabel('Service Photo'),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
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
                            Icons.photo_outlined,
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
                                'Service photo',
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: VendorColors.primaryText,
                                ),
                              ),
                              Text(
                                'Photo upload comes with the live catalog.',
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  color: VendorColors.secondaryText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),

                  // Section 2: Service Details & Scope
                  _buildSectionHeader(
                    '2. Service Details & Scope',
                    'Duration, location, and inclusions',
                  ),
                  const SizedBox(height: 12),

                  // Service Delivery Type
                  _buildFieldLabel('Service Delivery Location *'),
                  Row(
                    children: ServiceLocationType.values.map((loc) {
                      final isSelected = _locationType == loc;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            right: loc != ServiceLocationType.values.last
                                ? 8
                                : 0,
                          ),
                          child: ChoiceChip(
                            label: Text(
                              loc == ServiceLocationType.atCustomerLocation
                                  ? 'Doorstep'
                                  : (loc ==
                                            ServiceLocationType
                                                .atBusinessLocation
                                        ? 'Workshop'
                                        : 'Both'),
                            ),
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
                              if (val) setState(() => _locationType = loc);
                            },
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),

                  // Estimated Duration (Optional)
                  _buildFieldLabel('Estimated Duration in Minutes (Optional)'),
                  TextFormField(
                    controller: _durationController,
                    keyboardType: TextInputType.number,
                    style: GoogleFonts.poppins(fontSize: 14),
                    decoration: _inputDecoration('e.g. 60 (for 1 hour)'),
                    validator: (val) {
                      if (val != null && val.trim().isNotEmpty) {
                        final n = int.tryParse(val.trim());
                        if (n == null || n <= 0) {
                          return 'Enter a positive number of minutes';
                        }
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),

                  // Inclusions (Optional)
                  _buildFieldLabel('Materials & Inclusions (Optional)'),
                  TextFormField(
                    controller: _inclusionsController,
                    maxLines: 2,
                    style: GoogleFonts.poppins(fontSize: 13),
                    decoration: _inputDecoration(
                      'e.g. Teflon tape, washer replacement, cleanup...',
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Exclusions (Optional)
                  _buildFieldLabel('Exclusions (Optional)'),
                  TextFormField(
                    controller: _exclusionsController,
                    maxLines: 2,
                    style: GoogleFonts.poppins(fontSize: 13),
                    decoration: _inputDecoration(
                      'e.g. New pipes, major wall drilling, tiling...',
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Preparation Requirements (Optional)
                  _buildFieldLabel(
                    'Preparation Requirements from Client (Optional)',
                  ),
                  TextFormField(
                    controller: _prepReqController,
                    maxLines: 2,
                    style: GoogleFonts.poppins(fontSize: 13),
                    decoration: _inputDecoration(
                      'e.g. Ensure main water valve is accessible...',
                    ),
                  ),
                  const SizedBox(height: 22),

                  // Section 3: Pricing
                  _buildSectionHeader(
                    '3. Pricing Model',
                    'Define your fee structure',
                  ),
                  const SizedBox(height: 12),

                  _buildFieldLabel('Pricing Type *'),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: ServicePricingType.values.map((pt) {
                        final isSelected = _pricingType == pt;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(pt.label),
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
                              if (val) setState(() => _pricingType = pt);
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _pricingType.description,
                    style: GoogleFonts.poppins(
                      fontSize: 11.5,
                      color: VendorColors.secondaryText,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Price Input (Only required if pricingType requires price)
                  if (_pricingType.requiresPrice) ...[
                    _buildFieldLabel(
                      _pricingType == ServicePricingType.fixedPrice
                          ? 'Fixed Fee (₹) *'
                          : (_pricingType == ServicePricingType.startingFrom
                                ? 'Starting Rate (₹) *'
                                : 'Hourly Rate (₹/hr) *'),
                    ),
                    TextFormField(
                      controller: _priceController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                      decoration: _inputDecoration('e.g. 350'),
                      validator: (val) {
                        if (_pricingType.requiresPrice) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Please enter a price';
                          }
                          final p = double.tryParse(val.trim());
                          if (p == null || p <= 0) {
                            return 'Price must be greater than zero';
                          }
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                  ] else ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: VendorColors.surfaceSubtle,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'Custom Quote selected: No upfront price required. The quote will be given to the customer based on job inspection.',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: VendorColors.secondaryText,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],

                  // Pricing Notes (Optional)
                  _buildFieldLabel('Pricing Conditions / Notes (Optional)'),
                  TextFormField(
                    controller: _pricingNotesController,
                    maxLines: 2,
                    style: GoogleFonts.poppins(fontSize: 13),
                    decoration: _inputDecoration(
                      'e.g. Spare parts charged separately at MRP...',
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Draft Status Toggle
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      'Mark Service as Active Draft',
                      style: GoogleFonts.poppins(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: VendorColors.primaryText,
                      ),
                    ),
                    subtitle: Text(
                      'On: customers can find and book it. Off: hidden for now.',
                      style: GoogleFonts.poppins(
                        fontSize: 11.5,
                        color: VendorColors.secondaryText,
                      ),
                    ),
                    activeThumbColor: VendorColors.primaryOrange,
                    activeTrackColor: VendorColors.lightOrange,
                    value: _isActive,
                    onChanged: (val) => setState(() => _isActive = val),
                  ),
                  const SizedBox(height: 24),

                  // Draft Actions
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _previewServiceDraft,
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(
                              color: VendorColors.primaryOrange,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: Text(
                            'Preview',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w700,
                              color: VendorColors.primaryOrange,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: PrimaryButton(
                          text: _saving ? 'Saving...' : 'Save service',
                          isLoading: _saving,
                          onPressed: _saving ? null : _saveServiceDraft,
                        ),
                      ),
                    ],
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

  Widget _buildSectionHeader(String title, String subtitle) {
    return FormSectionHeader(title: title, subtitle: subtitle);
  }

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 13,
          fontWeight: FontWeight.w700,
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
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    );
  }
}

class _ServicePhoto extends StatelessWidget {
  final String? path;
  final VoidCallback onPick;

  const _ServicePhoto({required this.path, required this.onPick});

  @override
  Widget build(BuildContext context) {
    final has = path != null && path!.isNotEmpty;
    return InkWell(
      onTap: onPick,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        height: has ? 150 : 86,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: VendorColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: has
            ? LocalPhoto(path: path!)
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.add_a_photo_outlined,
                    color: VendorColors.primaryOrange,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Add a photo of your work',
                    style: GoogleFonts.poppins(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: VendorColors.primaryOrange,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
