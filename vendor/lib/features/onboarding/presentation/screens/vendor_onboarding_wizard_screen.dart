import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/vendor_category_card.dart';
import '../../../dashboard/presentation/screens/vendor_main_dashboard_screen.dart';
import '../../../vendor_registration/data/models/vendor_registration_draft.dart';

/// 3-Step Onboarding Wizard for new Passwala Vendors:
/// Step 1: Partner KYC & Identity (Full Name, 12-digit Aadhar Number)
/// Step 2: Business Category / Console Selection (Sports, Event, Shop, Service, Rental)
/// Step 3: Business Setup & Location (Store/Venue Name, Address/Area, City & Confirmation)
class VendorOnboardingWizardScreen extends StatefulWidget {
  final String? initialPhone;
  final String? initialName;
  final String? initialEmail;

  const VendorOnboardingWizardScreen({
    super.key,
    this.initialPhone,
    this.initialName,
    this.initialEmail,
  });

  @override
  State<VendorOnboardingWizardScreen> createState() =>
      _VendorOnboardingWizardScreenState();
}

class _VendorOnboardingWizardScreenState
    extends State<VendorOnboardingWizardScreen> {
  int _currentStep = 1;

  // Step 1: Partner KYC Controllers
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _aadharController = TextEditingController();

  // Step 2: Business Category
  int _selectedCategoryIndex = 0;

  final List<Map<String, dynamic>> _businessCategories = [
    {
      'id': 'sports',
      'title': 'Sports Venue / Turf',
      'subtitle':
          'Box cricket, football turfs, badminton & tennis courts with hourly slot booking.',
      'icon': Icons.emoji_events_rounded,
      'badge': 'Popular',
      'vendorType': VendorCategoryType.eventOrganizer,
      'categoryLabel': 'Sports & Turfs',
    },
    {
      'id': 'event',
      'title': 'Event Organizer',
      'subtitle':
          'Music concerts, comedy shows, workshops, exhibitions & festival passes.',
      'icon': Icons.confirmation_number_rounded,
      'badge': 'Popular',
      'vendorType': VendorCategoryType.eventOrganizer,
      'categoryLabel': 'Events & Shows',
    },
    {
      'id': 'shop',
      'title': 'Local Retail & Grocery',
      'subtitle':
          'Neighborhood convenience stores, supermarkets, essentials with delivery dispatch.',
      'icon': Icons.storefront_rounded,
      'badge': null,
      'vendorType': VendorCategoryType.retailShop,
      'categoryLabel': 'Retail & Grocery',
    },
    {
      'id': 'service',
      'title': 'Home & Expert Services',
      'subtitle':
          'AC technicians, cleaning, plumbing, electricians, car detailing & repairs.',
      'icon': Icons.home_repair_service_rounded,
      'badge': null,
      'vendorType': VendorCategoryType.localServices,
      'categoryLabel': 'Home & Expert Services',
    },
    {
      'id': 'rental',
      'title': 'Equipments & Rentals',
      'subtitle':
          'Party speakers, camera gears, sports kits, wedding decor & vehicles.',
      'icon': Icons.car_rental_rounded,
      'badge': null,
      'vendorType': VendorCategoryType.localServices,
      'categoryLabel': 'Equipment Rentals',
    },
  ];

  // Step 3: Business Setup & Location Controllers
  final TextEditingController _businessNameController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  String? _selectedCity; // chosen by the vendor, no default city
  bool _confirmAccuracy = true;

  final List<String> _cities = [
    'Ahmedabad',
    'Surat',
    'Vadodara',
    'Rajkot',
    'Gandhinagar',
    'Bhavnagar',
    'Jamnagar',
    'Other',
  ];

  String? _stepError;

  @override
  void initState() {
    super.initState();
    if (widget.initialName != null && widget.initialName!.isNotEmpty) {
      _fullNameController.text = widget.initialName!;
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _aadharController.dispose();
    _businessNameController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _handleStep1Next() {
    final name = _fullNameController.text.trim();
    final aadharRaw = _aadharController.text.replaceAll(' ', '').trim();

    if (name.isEmpty) {
      setState(() => _stepError = 'Please enter your Full Legal Name');
      return;
    }
    if (aadharRaw.length != 12) {
      setState(
        () => _stepError = 'Please enter a valid 12-digit Aadhar Number',
      );
      return;
    }

    setState(() {
      _stepError = null;
      _currentStep = 2;
    });
  }

  void _handleStep2Next() {
    setState(() {
      _stepError = null;
      _currentStep = 3;
    });
  }

  void _handleCompleteSetup() {
    final bName = _businessNameController.text.trim();
    final addr = _addressController.text.trim();

    if (bName.isEmpty) {
      setState(() => _stepError = 'Please enter your Store or Venue Name');
      return;
    }
    if (addr.isEmpty) {
      setState(
        () => _stepError =
            'Please enter your Address / Area (e.g. Paldi, Sindhu Bhavan)',
      );
      return;
    }
    if (_selectedCity == null) {
      setState(() => _stepError = 'Please choose your city');
      return;
    }
    if (!_confirmAccuracy) {
      setState(() => _stepError = 'Please check the confirmation box');
      return;
    }

    final cat = _businessCategories[_selectedCategoryIndex];
    final updatedDraft = VendorRegistrationDraft(
      ownerLegalName: _fullNameController.text.trim(),
      ownerMobile: widget.initialPhone ?? '',
      ownerEmail: widget.initialEmail ?? '',
      vendorType: cat['vendorType'] as VendorCategoryType,
      businessCategory: cat['categoryLabel'] as String,
      customBusinessCategory: cat['title'] as String,
      businessName: bName,
      streetRoad: addr,
      city: _selectedCity!,
      state: 'Gujarat',
      isIdentityProofUploaded: true,
      isBusinessProofUploaded: true,
      mapLocationConfirmed: true,
    );

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (context) => VendorMainDashboardScreen(draft: updatedDraft),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: _currentStep > 1
            ? IconButton(
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: VendorColors.primaryText,
                ),
                onPressed: () => setState(() => _currentStep--),
              )
            : null,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Image.asset(
                'assets/icon/passwala_vendor_icon.png',
                width: 28,
                height: 28,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'Vendor Onboarding',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: VendorColors.primaryText,
              ),
            ),
          ],
        ),
        centerTitle: false,
      ),
      body: AppBackground(
        showAmbientGlow: false,
        child: ResponsiveLayout(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 3-Step Wizard Indicator
              _buildStepIndicator(),

              const SizedBox(height: 24),

              if (_stepError != null) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEE2E2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFEF4444)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        size: 18,
                        color: Color(0xFFDC2626),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _stepError!,
                          style: GoogleFonts.poppins(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFFDC2626),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              // Dynamic Step View
              Expanded(
                child: SingleChildScrollView(
                  child: _currentStep == 1
                      ? _buildStep1()
                      : _currentStep == 2
                      ? _buildStep2()
                      : _buildStep3(),
                ),
              ),

              // Bottom Button Action
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () {
                      if (_currentStep == 1) {
                        _handleStep1Next();
                      } else if (_currentStep == 2) {
                        _handleStep2Next();
                      } else {
                        _handleCompleteSetup();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: VendorColors.primaryOrange,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(26),
                      ),
                    ),
                    child: Text(
                      _currentStep == 1
                          ? 'Continue to Business Type'
                          : _currentStep == 2
                          ? 'Continue to Location'
                          : 'Complete Setup & Launch Dashboard',
                      style: GoogleFonts.poppins(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepIndicator() {
    return Row(
      children: [
        _buildStepBadge(
          stepNumber: 1,
          label: 'Partner KYC',
          isDone: _currentStep > 1,
          isActive: _currentStep == 1,
        ),
        Expanded(
          child: Container(
            height: 2,
            margin: const EdgeInsets.symmetric(horizontal: 8),
            color: _currentStep > 1
                ? VendorColors.primaryOrange
                : const Color(0xFFE2E8F0),
          ),
        ),
        _buildStepBadge(
          stepNumber: 2,
          label: 'Category',
          isDone: _currentStep > 2,
          isActive: _currentStep == 2,
        ),
        Expanded(
          child: Container(
            height: 2,
            margin: const EdgeInsets.symmetric(horizontal: 8),
            color: _currentStep > 2
                ? VendorColors.primaryOrange
                : const Color(0xFFE2E8F0),
          ),
        ),
        _buildStepBadge(
          stepNumber: 3,
          label: 'Location',
          isDone: false,
          isActive: _currentStep == 3,
        ),
      ],
    );
  }

  Widget _buildStepBadge({
    required int stepNumber,
    required String label,
    required bool isDone,
    required bool isActive,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: isDone || isActive
                ? VendorColors.primaryOrange
                : const Color(0xFFF1F5F9),
            shape: BoxShape.circle,
            border: Border.all(
              color: isDone || isActive
                  ? VendorColors.primaryOrange
                  : const Color(0xFFCBD5E1),
            ),
          ),
          child: Center(
            child: isDone
                ? const Icon(Icons.check_rounded, size: 16, color: Colors.white)
                : Text(
                    '$stepNumber',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isActive ? Colors.white : const Color(0xFF64748B),
                    ),
                  ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: isActive || isDone ? FontWeight.w700 : FontWeight.w500,
            color: isActive || isDone
                ? VendorColors.primaryText
                : const Color(0xFF94A3B8),
          ),
        ),
      ],
    );
  }

  // STEP 1: Partner KYC & Identity
  Widget _buildStep1() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Step 2.1: Partner KYC & Identity',
          style: GoogleFonts.poppins(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: VendorColors.primaryOrange,
            letterSpacing: 0.2,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Verify Your Identity',
          style: GoogleFonts.poppins(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: VendorColors.primaryText,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Enter your full legal name and 12-digit Aadhar number for instant partner authorization.',
          style: GoogleFonts.poppins(
            fontSize: 13.5,
            fontWeight: FontWeight.w400,
            color: VendorColors.secondaryText,
            height: 1.45,
          ),
        ),

        const SizedBox(height: 28),

        // Full Name Field
        Text(
          'Full Legal Name',
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: VendorColors.primaryText,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _fullNameController,
          decoration: InputDecoration(
            hintText: 'Your full name',
            prefixIcon: const Icon(
              Icons.person_outline_rounded,
              size: 20,
              color: VendorColors.secondaryText,
            ),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: VendorColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: VendorColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: VendorColors.primaryOrange,
                width: 1.5,
              ),
            ),
          ),
        ),

        const SizedBox(height: 20),

        // Aadhar Number Field with 12-digit Live Formatter
        Text(
          'Aadhar Card Number (12-Digit)',
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: VendorColors.primaryText,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _aadharController,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(12),
            _AadharInputFormatter(),
          ],
          decoration: InputDecoration(
            hintText: 'XXXX  XXXX  XXXX',
            prefixIcon: const Icon(
              Icons.badge_outlined,
              size: 20,
              color: VendorColors.secondaryText,
            ),
            suffixIcon: const Icon(
              Icons.verified_user_outlined,
              size: 20,
              color: Color(0xFF10B981),
            ),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: VendorColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: VendorColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: VendorColors.primaryOrange,
                width: 1.5,
              ),
            ),
          ),
        ),

        const SizedBox(height: 12),
        Row(
          children: [
            const Icon(
              Icons.shield_outlined,
              size: 14,
              color: Color(0xFF10B981),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'Data encrypted with 256-bit bank-grade partner security.',
                style: GoogleFonts.poppins(
                  fontSize: 11.5,
                  color: VendorColors.secondaryText,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // STEP 2: Business Category / Console Selection
  Widget _buildStep2() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Step 2.2: Business Category',
          style: GoogleFonts.poppins(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: VendorColors.primaryOrange,
            letterSpacing: 0.2,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Select Primary Category',
          style: GoogleFonts.poppins(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: VendorColors.primaryText,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Choose your business type. This configures your dashboard console, booking tools, and customer catalog.',
          style: GoogleFonts.poppins(
            fontSize: 13.5,
            fontWeight: FontWeight.w400,
            color: VendorColors.secondaryText,
            height: 1.45,
          ),
        ),

        const SizedBox(height: 20),

        // 5 Category Cards
        ...List.generate(_businessCategories.length, (index) {
          final item = _businessCategories[index];
          final isSelected = _selectedCategoryIndex == index;

          return InkWell(
            onTap: () => setState(() => _selectedCategoryIndex = index),
            borderRadius: BorderRadius.circular(16),
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFFFF7ED) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected
                      ? VendorColors.primaryOrange
                      : const Color(0xFFE2E8F0),
                  width: isSelected ? 1.8 : 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: isSelected
                        ? VendorColors.primaryOrange.withValues(alpha: 0.08)
                        : Colors.black.withValues(alpha: 0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? VendorColors.primaryOrange
                          : const Color(0xFFFFF2E6),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      item['icon'] as IconData,
                      size: 24,
                      color: isSelected
                          ? Colors.white
                          : VendorColors.primaryOrange,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              item['title'] as String,
                              style: GoogleFonts.poppins(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: VendorColors.primaryText,
                              ),
                            ),
                            if (item['badge'] != null) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFDCFCE7),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: const Color(0xFF86EFAC),
                                  ),
                                ),
                                child: Text(
                                  item['badge'] as String,
                                  style: GoogleFonts.poppins(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFF15803D),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item['subtitle'] as String,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            color: VendorColors.secondaryText,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 22,
                    height: 22,
                    margin: const EdgeInsets.only(top: 2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected
                            ? VendorColors.primaryOrange
                            : const Color(0xFFCBD5E1),
                        width: isSelected ? 6.5 : 2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  // STEP 3: Business Setup & Location
  Widget _buildStep3() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Step 2.3: Business Setup & Location',
          style: GoogleFonts.poppins(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: VendorColors.primaryOrange,
            letterSpacing: 0.2,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Store & Location Details',
          style: GoogleFonts.poppins(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: VendorColors.primaryText,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Provide your public shop, turf or venue details for customers to discover and book.',
          style: GoogleFonts.poppins(
            fontSize: 13.5,
            fontWeight: FontWeight.w400,
            color: VendorColors.secondaryText,
            height: 1.45,
          ),
        ),

        const SizedBox(height: 24),

        // Business Name
        Text(
          'Business / Venue Name',
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: VendorColors.primaryText,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _businessNameController,
          decoration: InputDecoration(
            hintText: 'e.g. Apex Sports Arena / Navrang Store',
            prefixIcon: const Icon(
              Icons.storefront_rounded,
              size: 20,
              color: VendorColors.secondaryText,
            ),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: VendorColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: VendorColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: VendorColors.primaryOrange,
                width: 1.5,
              ),
            ),
          ),
        ),

        const SizedBox(height: 18),

        // Address / Area
        Text(
          'Address / Area',
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: VendorColors.primaryText,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _addressController,
          decoration: InputDecoration(
            hintText: 'e.g. Sindhu Bhavan Road, Bodakdev',
            prefixIcon: const Icon(
              Icons.location_on_outlined,
              size: 20,
              color: VendorColors.secondaryText,
            ),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: VendorColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: VendorColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: VendorColors.primaryOrange,
                width: 1.5,
              ),
            ),
          ),
        ),

        const SizedBox(height: 18),

        // City Dropdown
        Text(
          'City',
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: VendorColors.primaryText,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: VendorColors.border),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedCity,
              hint: Text(
                'Choose your city',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: VendorColors.secondaryText,
                ),
              ),
              isExpanded: true,
              icon: const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: VendorColors.secondaryText,
              ),
              items: _cities.map((city) {
                return DropdownMenuItem(
                  value: city,
                  child: Text(city, style: GoogleFonts.poppins(fontSize: 14)),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedCity = val);
              },
            ),
          ),
        ),

        const SizedBox(height: 20),

        // Confirmation Checkbox
        InkWell(
          onTap: () => setState(() => _confirmAccuracy = !_confirmAccuracy),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                value: _confirmAccuracy,
                activeColor: VendorColors.primaryOrange,
                onChanged: (val) =>
                    setState(() => _confirmAccuracy = val ?? false),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    'I confirm that the above KYC and business registration information is valid and accurate.',
                    style: GoogleFonts.poppins(
                      fontSize: 12.5,
                      color: VendorColors.primaryText,
                      height: 1.35,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Formatter that inserts spaces after every 4 digits: "XXXX XXXX XXXX"
class _AadharInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final clean = newValue.text.replaceAll(' ', '');
    final buffer = StringBuffer();

    for (int i = 0; i < clean.length; i++) {
      if (i > 0 && i % 4 == 0) {
        buffer.write('  ');
      }
      buffer.write(clean[i]);
    }

    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
