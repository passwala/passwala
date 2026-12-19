import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/form_section.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../authentication/presentation/widgets/vendor_text_field.dart';
import '../../data/models/vendor_registration_draft.dart';
import '../widgets/vendor_registration_progress.dart';
import 'vendor_map_location_screen.dart';

/// SCREEN 16 – BUSINESS ADDRESS SCREEN
/// Official commercial operating address and facility archetype selection.
class VendorBusinessAddressScreen extends StatefulWidget {
  final VendorRegistrationDraft draft;

  const VendorBusinessAddressScreen({super.key, required this.draft});

  @override
  State<VendorBusinessAddressScreen> createState() =>
      _VendorBusinessAddressScreenState();
}

class _VendorBusinessAddressScreenState
    extends State<VendorBusinessAddressScreen> {
  late final TextEditingController _buildingController;
  late final TextEditingController _unitController;
  late final TextEditingController _streetController;
  late final TextEditingController _areaController;
  late final TextEditingController _landmarkController;
  late final TextEditingController _cityController;
  late final TextEditingController _stateController;
  late final TextEditingController _pinController;
  late final TextEditingController _countryController;

  late AddressType _selectedAddressType;
  late bool _useSameAsOwner;

  String? _buildingError;
  String? _streetError;
  String? _areaError;
  String? _cityError;
  String? _stateError;
  String? _pinError;

  @override
  void initState() {
    super.initState();
    _buildingController = TextEditingController(
      text: widget.draft.buildingName,
    );
    _unitController = TextEditingController(
      text: widget.draft.unitNumber ?? '',
    );
    _streetController = TextEditingController(text: widget.draft.streetRoad);
    _areaController = TextEditingController(text: widget.draft.areaLocality);
    _landmarkController = TextEditingController(
      text: widget.draft.landmark ?? '',
    );
    _cityController = TextEditingController(text: widget.draft.city);
    _stateController = TextEditingController(text: widget.draft.state);
    _pinController = TextEditingController(text: widget.draft.pinCode);
    _countryController = TextEditingController(text: widget.draft.country);

    _selectedAddressType = widget.draft.addressType;
    _useSameAsOwner = widget.draft.useSameAsOwnerAddress;
  }

  @override
  void dispose() {
    _buildingController.dispose();
    _unitController.dispose();
    _streetController.dispose();
    _areaController.dispose();
    _landmarkController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pinController.dispose();
    _countryController.dispose();
    super.dispose();
  }

  bool _validateForm() {
    bool isValid = true;
    final building = _buildingController.text.trim();
    final street = _streetController.text.trim();
    final area = _areaController.text.trim();
    final city = _cityController.text.trim();
    final state = _stateController.text.trim();
    final pin = _pinController.text.trim();

    setState(() {
      if (building.isEmpty) {
        _buildingError = 'Building name or premise is required';
        isValid = false;
      } else {
        _buildingError = null;
      }

      if (street.isEmpty) {
        _streetError = 'Street or road name is required';
        isValid = false;
      } else {
        _streetError = null;
      }

      if (area.isEmpty) {
        _areaError = 'Area or locality is required';
        isValid = false;
      } else {
        _areaError = null;
      }

      if (city.isEmpty) {
        _cityError = 'City is required';
        isValid = false;
      } else {
        _cityError = null;
      }

      if (state.isEmpty) {
        _stateError = 'State is required';
        isValid = false;
      } else {
        _stateError = null;
      }

      if (pin.isEmpty) {
        _pinError = 'PIN code is required';
        isValid = false;
      } else if (pin.length != 6) {
        _pinError = 'Indian PIN code must be exactly 6 digits';
        isValid = false;
      } else {
        _pinError = null;
      }
    });

    return isValid;
  }

  void _handleContinue() {
    if (!_validateForm()) return;

    final updatedDraft = widget.draft.copyWith(
      addressType: _selectedAddressType,
      buildingName: _buildingController.text.trim(),
      unitNumber: _unitController.text.trim().isNotEmpty
          ? _unitController.text.trim()
          : null,
      streetRoad: _streetController.text.trim(),
      areaLocality: _areaController.text.trim(),
      landmark: _landmarkController.text.trim().isNotEmpty
          ? _landmarkController.text.trim()
          : null,
      city: _cityController.text.trim(),
      // A new city needs its own pin; keep the old one only for the same city.
      mapLocationConfirmed:
          _cityController.text.trim().toLowerCase() ==
              widget.draft.city.trim().toLowerCase()
          ? widget.draft.mapLocationConfirmed
          : false,
      state: _stateController.text.trim(),
      pinCode: _pinController.text.trim(),
      country: _countryController.text.trim().isNotEmpty
          ? _countryController.text.trim()
          : 'India',
      useSameAsOwnerAddress: _useSameAsOwner,
    );

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => VendorMapLocationScreen(draft: updatedDraft),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: formPageColor,
        title: const Text('Business Address'),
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
              // Progress (Step 6 of 10)
              const VendorRegistrationProgress(currentStep: 6),

              const SizedBox(height: 20),

              Text(
                'Where Is Your Business Located?',
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: VendorColors.primaryText,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Add your business address so customers can understand where you operate.',
                style: GoogleFonts.poppins(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w400,
                  color: VendorColors.secondaryText,
                ),
              ),

              const SizedBox(height: 20),

              // Address Type Selector
              Text(
                'Premises Type *',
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
                children: AddressType.values.map((type) {
                  final isSelected = _selectedAddressType == type;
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
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: isSelected
                          ? VendorColors.primaryOrange
                          : VendorColors.primaryText,
                    ),
                    onSelected: (val) {
                      if (val) setState(() => _selectedAddressType = type);
                    },
                  );
                }).toList(),
              ),

              const SizedBox(height: 20),

              // Building / Business Complex Name
              VendorTextField(
                label: 'Business Premise / Building Name',
                hintText: 'e.g. Shivalik Business Centre',
                controller: _buildingController,
                textCapitalization: TextCapitalization.words,
                isRequired: true,
                errorText: _buildingError,
                onChanged: (_) {
                  if (_buildingError != null) {
                    setState(() => _buildingError = null);
                  }
                },
              ),

              const SizedBox(height: 16),

              // Unit / Shop / Office Number (Optional)
              VendorTextField(
                label: 'Shop / Unit / Office No. (Optional)',
                hintText: 'e.g. Shop G-14, Ground Floor',
                controller: _unitController,
                textCapitalization: TextCapitalization.words,
              ),

              const SizedBox(height: 16),

              // Street / Road
              VendorTextField(
                label: 'Street / Road Name',
                hintText: 'e.g. SG Highway, Bodakdev Road',
                controller: _streetController,
                textCapitalization: TextCapitalization.words,
                isRequired: true,
                errorText: _streetError,
                onChanged: (_) {
                  if (_streetError != null) setState(() => _streetError = null);
                },
              ),

              const SizedBox(height: 16),

              // Area / Locality
              VendorTextField(
                label: 'Area / Locality',
                hintText: 'e.g. Satellite / Vastrapur',
                controller: _areaController,
                textCapitalization: TextCapitalization.words,
                isRequired: true,
                errorText: _areaError,
                onChanged: (_) {
                  if (_areaError != null) setState(() => _areaError = null);
                },
              ),

              const SizedBox(height: 16),

              // Landmark (Optional)
              VendorTextField(
                label: 'Nearby Landmark (Optional)',
                hintText: 'e.g. Opposite ISKCON Temple',
                controller: _landmarkController,
                textCapitalization: TextCapitalization.words,
              ),

              const SizedBox(height: 16),

              // City and State in 2 columns
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: VendorTextField(
                      label: 'City',
                      hintText: 'e.g. Ahmedabad',
                      controller: _cityController,
                      textCapitalization: TextCapitalization.words,
                      isRequired: true,
                      errorText: _cityError,
                      onChanged: (_) {
                        if (_cityError != null) {
                          setState(() => _cityError = null);
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: VendorTextField(
                      label: 'State',
                      hintText: 'e.g. Gujarat',
                      controller: _stateController,
                      textCapitalization: TextCapitalization.words,
                      isRequired: true,
                      errorText: _stateError,
                      onChanged: (_) {
                        if (_stateError != null) {
                          setState(() => _stateError = null);
                        }
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // PIN Code and Country
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'PIN Code',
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
                        const SizedBox(height: 7),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: _pinError != null
                                  ? const Color(0xFFDC2626)
                                  : VendorColors.border,
                              width: 1.2,
                            ),
                          ),
                          child: TextField(
                            controller: _pinController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(6),
                            ],
                            onChanged: (_) {
                              if (_pinError != null) {
                                setState(() => _pinError = null);
                              }
                            },
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                            decoration: InputDecoration(
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 14,
                              ),
                              border: InputBorder.none,
                              hintText: '6-digit PIN',
                              hintStyle: GoogleFonts.poppins(
                                fontSize: 13,
                                color: VendorColors.tertiaryText,
                              ),
                            ),
                          ),
                        ),
                        if (_pinError != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            _pinError!,
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFFDC2626),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: VendorTextField(
                      label: 'Country',
                      controller: _countryController,
                      readOnly: true,
                      isRequired: true,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // Use same as owner's address checkbox
              Row(
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: Checkbox(
                      value: _useSameAsOwner,
                      activeColor: VendorColors.primaryOrange,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                      side: const BorderSide(
                        color: VendorColors.border,
                        width: 1.4,
                      ),
                      onChanged: (val) {
                        setState(() => _useSameAsOwner = val ?? false);
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () {
                      setState(() => _useSameAsOwner = !_useSameAsOwner);
                    },
                    child: Text(
                      'Use same operating premise as primary owner base',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: VendorColors.secondaryText,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // Location Privacy Notice
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: VendorColors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: VendorColors.borderSubtle),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.place_outlined,
                      size: 16,
                      color: VendorColors.secondaryText,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Location Security: Operating address is displayed on your merchant profile to help customers find you or gauge delivery distance. In the next step, you will visually confirm your map pin position.',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w400,
                          color: VendorColors.secondaryText,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),
              const SizedBox(height: 24),

              // Continue CTA
              PrimaryButton(
                text: 'Continue to Map Pin',
                onPressed: _handleContinue,
              ),

              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
