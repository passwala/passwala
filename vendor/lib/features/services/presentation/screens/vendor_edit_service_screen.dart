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
import '../widgets/service_empty_state.dart';

/// SCREEN 48 – EDIT SERVICE
/// Edit an existing service draft preserving its unique ID and history.
class VendorEditServiceScreen extends StatefulWidget {
  final VendorRegistrationDraft? draft;
  final VendorServiceDraft? service;
  final String? serviceId;

  const VendorEditServiceScreen({
    super.key,
    this.draft,
    this.service,
    this.serviceId,
  });

  @override
  State<VendorEditServiceScreen> createState() =>
      _VendorEditServiceScreenState();
}

class _VendorEditServiceScreenState extends State<VendorEditServiceScreen> {
  final _formKey = GlobalKey<FormState>();

  VendorServiceDraft? _service;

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
  late ServiceLocationType _locationType;
  late ServicePricingType _pricingType;
  late bool _isActive;

  @override
  void initState() {
    super.initState();
    _loadService();
  }

  void _loadService() {
    if (widget.service != null) {
      _service = widget.service;
    } else if (widget.serviceId != null) {
      _service = VendorServiceStore.instance.findServiceById(widget.serviceId!);
    }

    if (_service != null) {
      final s = _service!;
      _nameController.text = s.serviceName;
      _selectedCategory = s.categoryName;
      _shortDescController.text = s.shortDescription;
      _detailedDescController.text = s.detailedDescription ?? '';
      _durationController.text = s.serviceDurationMinutes != null
          ? s.serviceDurationMinutes.toString()
          : '';
      _locationType = s.serviceLocationType;
      _pricingType = s.pricingType;
      if (s.priceAmount != null) {
        _priceController.text =
            s.priceAmount!.truncateToDouble() == s.priceAmount!
            ? s.priceAmount!.toInt().toString()
            : s.priceAmount!.toString();
      }
      _pricingNotesController.text = s.pricingNotes ?? '';
      _prepReqController.text = s.preparationRequirements ?? '';
      _inclusionsController.text = s.inclusions ?? '';
      _exclusionsController.text = s.exclusions ?? '';
      _isActive = s.isActiveDraft;
      _photo = s.imagePath;
      _cityController.text = VendorSync.instance.cityForService(s.id);
    }
    VendorSync.instance
        .categoryNames('service', VendorServiceStore.defaultServiceCategories)
        .then((names) {
          if (!mounted) return;
          setState(() {
            _categoryOptions = [
              ...names,
              if (_service != null && !names.contains(_selectedCategory))
                _selectedCategory,
            ];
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

  Future<void> _saveChanges() async {
    if (_saving) return;
    if (!_formKey.currentState!.validate() || _service == null) return;

    final priceVal = _pricingType.requiresPrice
        ? double.tryParse(_priceController.text.trim())
        : null;
    final durationVal = int.tryParse(_durationController.text.trim());

    final updated = _service!.copyWith(
      serviceName: _nameController.text.trim(),
      categoryName: _selectedCategory,
      shortDescription: _shortDescController.text.trim(),
      detailedDescription: _detailedDescController.text.trim().isNotEmpty
          ? _detailedDescController.text.trim()
          : null,
      serviceDurationMinutes: durationVal,
      setDurationNull: durationVal == null,
      serviceLocationType: _locationType,
      pricingType: _pricingType,
      priceAmount: priceVal,
      setPriceNull: priceVal == null,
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
      updatedAt: DateTime.now(),
    );

    setState(() => _saving = true);
    try {
      await VendorSync.instance.saveService(
        updated,
        city: _cityController.text.trim(),
      );
      if (!mounted) return;
      showVendorMessage(
        context,
        '"${updated.serviceName}" updated.',
        error: false,
      );
      Navigator.pop(context, true);
    } on VendorApiException catch (e) {
      if (mounted) showVendorMessage(context, e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final s = _service;
    if (s == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove this service?'),
        content: Text(
          '"${s.serviceName}" will be hidden from customers. Old bookings stay.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Remove',
              style: TextStyle(color: Color(0xFFDC2626)),
            ),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _saving = true);
    try {
      await VendorSync.instance.deleteService(s.id);
      if (!mounted) return;
      showVendorMessage(context, '"${s.serviceName}" removed.', error: false);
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
          _service != null ? 'Edit Service' : 'Service Not Found',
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
          child: _service == null ? _buildUnavailableState() : _buildEditForm(),
        ),
      ),
    );
  }

  Widget _buildUnavailableState() {
    return Column(
      children: [
        const Spacer(),
        ServiceEmptyState(
          title: 'Service Draft Not Found',
          message: 'This service was not found. It may have been removed.',
          onAddService: () => Navigator.pop(context),
        ),
        const Spacer(),
      ],
    );
  }

  Widget _buildEditForm() {
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Notice Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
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
                      'Editing Service Draft (ID: ${_service!.id}). Changes update the local draft record.',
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

            // Service Name
            _buildFieldLabel('Service Name *'),
            TextFormField(
              controller: _nameController,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
              decoration: _inputDecoration('e.g. Master Bathroom Leak Repair'),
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
                    if (val != null) setState(() => _selectedCategory = val);
                  },
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Photo
            _buildFieldLabel('Photo'),
            InkWell(
              onTap: () async {
                final path = await pickVendorPhoto(
                  context,
                  title: 'Service photo',
                );
                if (path != null) setState(() => _photo = path);
              },
              borderRadius: BorderRadius.circular(14),
              child: Container(
                height: (_photo ?? '').isNotEmpty ? 150 : 86,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: VendorColors.border),
                ),
                clipBehavior: Clip.antiAlias,
                child: (_photo ?? '').isNotEmpty
                    ? LocalPhoto(path: _photo!)
                    : Center(
                        child: Text(
                          '+ Add a photo of your work',
                          style: GoogleFonts.poppins(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: VendorColors.primaryOrange,
                          ),
                        ),
                      ),
              ),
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
                'Brief summary of what the service covers...',
              ),
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return 'Please enter a short description';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),

            // Detailed Description
            _buildFieldLabel('Detailed Description (Optional)'),
            TextFormField(
              controller: _detailedDescController,
              maxLines: 3,
              style: GoogleFonts.poppins(fontSize: 13),
              decoration: _inputDecoration(
                'Full procedural scope and details...',
              ),
            ),
            const SizedBox(height: 18),

            // Delivery Location Type
            _buildFieldLabel('Service Delivery Location *'),
            Row(
              children: ServiceLocationType.values.map((loc) {
                final isSelected = _locationType == loc;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: loc != ServiceLocationType.values.last ? 8 : 0,
                    ),
                    child: ChoiceChip(
                      label: Text(
                        loc == ServiceLocationType.atCustomerLocation
                            ? 'Doorstep'
                            : (loc == ServiceLocationType.atBusinessLocation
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

            // Duration
            _buildFieldLabel('Estimated Duration in Minutes (Optional)'),
            TextFormField(
              controller: _durationController,
              keyboardType: TextInputType.number,
              style: GoogleFonts.poppins(fontSize: 14),
              decoration: _inputDecoration('e.g. 60'),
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
            const SizedBox(height: 18),

            // Pricing Model
            _buildFieldLabel('Pricing Model *'),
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
            const SizedBox(height: 8),

            if (_pricingType.requiresPrice) ...[
              _buildFieldLabel('Price (₹) *'),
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
            ],

            // Inclusions & Exclusions
            _buildFieldLabel('Materials & Inclusions (Optional)'),
            TextFormField(
              controller: _inclusionsController,
              maxLines: 2,
              style: GoogleFonts.poppins(fontSize: 13),
              decoration: _inputDecoration('Included items or materials...'),
            ),
            const SizedBox(height: 14),

            _buildFieldLabel('Exclusions (Optional)'),
            TextFormField(
              controller: _exclusionsController,
              maxLines: 2,
              style: GoogleFonts.poppins(fontSize: 13),
              decoration: _inputDecoration('Items charged extra...'),
            ),
            const SizedBox(height: 14),

            // Active Draft Toggle
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                'Customers can book it',
                style: GoogleFonts.poppins(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: VendorColors.primaryText,
                ),
              ),
              activeThumbColor: VendorColors.primaryOrange,
              activeTrackColor: VendorColors.lightOrange,
              value: _isActive,
              onChanged: (val) => setState(() => _isActive = val),
            ),
            const SizedBox(height: 24),

            // Save Actions
            PrimaryButton(
              text: _saving ? 'Saving...' : 'Save changes',
              isLoading: _saving,
              onPressed: _saving ? null : _saveChanges,
            ),
            const SizedBox(height: 10),
            TextButton.icon(
              onPressed: _saving ? null : _delete,
              icon: const Icon(
                Icons.delete_outline_rounded,
                color: Color(0xFFDC2626),
              ),
              label: Text(
                'Remove service',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFFDC2626),
                ),
              ),
            ),
            const SizedBox(height: 6),

            PrimaryButton(
              text: 'Cancel',
              variant: ButtonVariant.secondary,
              onPressed: () => Navigator.pop(context),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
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
