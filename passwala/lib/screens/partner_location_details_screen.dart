import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/partner_application_model.dart';
import 'partner_application_review_screen.dart';

/// Passwala – Screen 78: Business Location & Details
///
/// Features:
/// 1. Header: "Business Location" with back navigation
/// 2. Step indicator (Step 3 of 4)
/// 3. Manual address form fields:
///    - Address Line 1 (Required)
///    - Address Line 2 (Optional)
///    - Area / Locality (Required)
///    - City (Required)
///    - State (Required)
///    - PIN Code (Required, 6 digits)
///    - Website (Optional)
///    - Alternate Email (Optional)
///    - Operating Hours (Optional, for shops/services)
/// 4. No location permissions requested
/// 5. No fake GPS, map markers, or coordinates
/// 6. Preserves data and navigates to Screen 79
/// 7. Responsive desktop container wrapper
class PartnerLocationDetailsScreen extends StatefulWidget {
  final PartnerApplicationModel application;

  const PartnerLocationDetailsScreen({super.key, required this.application});

  @override
  State<PartnerLocationDetailsScreen> createState() =>
      _PartnerLocationDetailsScreenState();
}

class _PartnerLocationDetailsScreenState
    extends State<PartnerLocationDetailsScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _addressLine1Controller;
  late TextEditingController _addressLine2Controller;
  late TextEditingController _areaController;
  late TextEditingController _cityController;
  late TextEditingController _stateController;
  late TextEditingController _pinCodeController;
  late TextEditingController _websiteController;
  late TextEditingController _altEmailController;
  late TextEditingController _openingHoursController;

  @override
  void initState() {
    super.initState();
    _addressLine1Controller = TextEditingController(
      text: widget.application.addressLine1,
    );
    _addressLine2Controller = TextEditingController(
      text: widget.application.addressLine2 ?? '',
    );
    _areaController = TextEditingController(
      text: widget.application.areaLocality,
    );
    _cityController = TextEditingController(text: widget.application.city);
    _stateController = TextEditingController(text: widget.application.state);
    _pinCodeController = TextEditingController(
      text: widget.application.pinCode,
    );
    _websiteController = TextEditingController(
      text: widget.application.website ?? '',
    );
    _altEmailController = TextEditingController(
      text: widget.application.alternateEmail ?? '',
    );
    _openingHoursController = TextEditingController(
      text: widget.application.openingHours ?? '',
    );
  }

  @override
  void dispose() {
    _addressLine1Controller.dispose();
    _addressLine2Controller.dispose();
    _areaController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pinCodeController.dispose();
    _websiteController.dispose();
    _altEmailController.dispose();
    _openingHoursController.dispose();
    super.dispose();
  }

  bool get _showsOpeningHours =>
      widget.application.partnerType != 'Event Organizer';

  void _onContinue() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final updated = widget.application.copyWith(
      addressLine1: _addressLine1Controller.text.trim(),
      addressLine2: _addressLine2Controller.text.trim().isNotEmpty
          ? _addressLine2Controller.text.trim()
          : null,
      areaLocality: _areaController.text.trim(),
      city: _cityController.text.trim(),
      state: _stateController.text.trim(),
      pinCode: _pinCodeController.text.trim(),
      website: _websiteController.text.trim().isNotEmpty
          ? _websiteController.text.trim()
          : null,
      alternateEmail: _altEmailController.text.trim().isNotEmpty
          ? _altEmailController.text.trim()
          : null,
      openingHours: _openingHoursController.text.trim().isNotEmpty
          ? _openingHoursController.text.trim()
          : null,
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PartnerApplicationReviewScreen(application: updated),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 600;

    final body = Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Color(0xFF171717),
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
          tooltip: 'Back',
        ),
        title: Text(
          'Location & Contact',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF171717),
          ),
        ),
        centerTitle: true,
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          border: const Border(top: BorderSide(color: Color(0xFFEDEDED))),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: SafeArea(
          child: SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: _onContinue,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF6B00),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Review Application',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward_rounded, size: 18),
                ],
              ),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Step indicator
              _buildStepIndicator(),

              const SizedBox(height: 20),

              // Manual Entry Notice
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFEDEDED)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      size: 20,
                      color: Color(0xFF525252),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Please enter your official business location address manually. GPS permissions are not required.',
                        style: GoogleFonts.poppins(
                          fontSize: 12.5,
                          color: const Color(0xFF525252),
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              // 1. Address Line 1
              _buildFieldLabel(
                'Address Line 1 (Building / Shop No. & Street) *',
              ),
              TextFormField(
                controller: _addressLine1Controller,
                textCapitalization: TextCapitalization.words,
                decoration: _inputDecoration(
                  'e.g. Shop #12, Ground Floor, Royal Complex',
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter address line 1';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 18),

              // 2. Address Line 2
              _buildFieldLabel('Address Line 2 (Landmark / Floor - Optional)'),
              TextFormField(
                controller: _addressLine2Controller,
                textCapitalization: TextCapitalization.words,
                decoration: _inputDecoration('e.g. Near City Bus Stand'),
              ),

              const SizedBox(height: 18),

              // 3. Area / Locality
              _buildFieldLabel('Area / Locality *'),
              TextFormField(
                controller: _areaController,
                textCapitalization: TextCapitalization.words,
                decoration: _inputDecoration('e.g. Navrangpura, Satellite'),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter area or locality';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 18),

              // 4. City and State in 2 columns
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildFieldLabel('City *'),
                        TextFormField(
                          controller: _cityController,
                          textCapitalization: TextCapitalization.words,
                          decoration: _inputDecoration('e.g. Ahmedabad'),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return 'Enter city';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildFieldLabel('State *'),
                        TextFormField(
                          controller: _stateController,
                          textCapitalization: TextCapitalization.words,
                          decoration: _inputDecoration('e.g. Gujarat'),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return 'Enter state';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // 5. PIN Code
              _buildFieldLabel('PIN Code *'),
              TextFormField(
                controller: _pinCodeController,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(6),
                ],
                decoration: _inputDecoration('6-digit PIN code'),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter 6-digit PIN code';
                  }
                  if (val.trim().length != 6) {
                    return 'PIN code must be exactly 6 digits';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 24),

              Text(
                'Additional Business Details',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF171717),
                ),
              ),
              const SizedBox(height: 12),

              // 6. Website (Optional)
              _buildFieldLabel('Business Website (Optional)'),
              TextFormField(
                controller: _websiteController,
                keyboardType: TextInputType.url,
                decoration: _inputDecoration(
                  'e.g. https://www.yourbusiness.com',
                ),
              ),

              const SizedBox(height: 18),

              // 7. Alternate Email (Optional)
              _buildFieldLabel('Alternate Contact Email (Optional)'),
              TextFormField(
                controller: _altEmailController,
                keyboardType: TextInputType.emailAddress,
                decoration: _inputDecoration('e.g. support@business.com'),
              ),

              if (_showsOpeningHours) ...[
                const SizedBox(height: 18),

                // 8. Opening Hours (Optional)
                _buildFieldLabel('Opening Hours / Timings (Optional)'),
                TextFormField(
                  controller: _openingHoursController,
                  decoration: _inputDecoration(
                    'e.g. Mon–Sat: 9:00 AM – 9:00 PM, Sun: 10:00 AM – 2:00 PM',
                  ),
                ),
              ],

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );

    if (isDesktop) {
      return Scaffold(
        backgroundColor: const Color(0xFFF5F5F5),
        body: Center(
          child: Container(
            width: 410,
            height: 870,
            margin: const EdgeInsets.symmetric(vertical: 24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(38),
              border: Border.all(color: const Color(0xFFEDEDED), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: body,
          ),
        ),
      );
    }

    return body;
  }

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF171717),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.poppins(
        fontSize: 13,
        color: const Color(0xFF999999),
        fontWeight: FontWeight.w500,
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFEDEDED)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFEDEDED)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFFF6B00), width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
      ),
    );
  }

  Widget _buildStepIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEDEDED)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: const BoxDecoration(
                  color: Color(0xFFFF6B00),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  '3',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Step 3 of 4',
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF171717),
                ),
              ),
            ],
          ),
          Text(
            'Location & Details',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: const Color(0xFFFF6B00),
            ),
          ),
        ],
      ),
    );
  }
}
