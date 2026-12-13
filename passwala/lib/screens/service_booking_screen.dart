import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import 'service_booking_review_screen.dart';
import 'service_listing_screen.dart';

/// Passwala – Service Booking Form Data Model
class ServiceBookingFormData {
  final ServiceProvider provider;
  final List<String> selectedServices;
  final DateTime preferredDate;
  final String preferredTimeSlot;
  final String contactName;
  final String contactPhone;
  final String houseDetails;
  final String areaDetails;
  final String city;
  final String state;
  final String pinCode;
  final String? additionalInstructions;
  final double? estimatedPrice;

  const ServiceBookingFormData({
    required this.provider,
    required this.selectedServices,
    required this.preferredDate,
    required this.preferredTimeSlot,
    required this.contactName,
    required this.contactPhone,
    required this.houseDetails,
    required this.areaDetails,
    required this.city,
    required this.state,
    required this.pinCode,
    this.additionalInstructions,
    this.estimatedPrice,
  });

  String get fullAddress =>
      '$houseDetails, $areaDetails, $city, $state - $pinCode';

  ServiceBookingFormData copyWith({
    ServiceProvider? provider,
    List<String>? selectedServices,
    DateTime? preferredDate,
    String? preferredTimeSlot,
    String? contactName,
    String? contactPhone,
    String? houseDetails,
    String? areaDetails,
    String? city,
    String? state,
    String? pinCode,
    String? additionalInstructions,
    double? estimatedPrice,
  }) {
    return ServiceBookingFormData(
      provider: provider ?? this.provider,
      selectedServices: selectedServices ?? this.selectedServices,
      preferredDate: preferredDate ?? this.preferredDate,
      preferredTimeSlot: preferredTimeSlot ?? this.preferredTimeSlot,
      contactName: contactName ?? this.contactName,
      contactPhone: contactPhone ?? this.contactPhone,
      houseDetails: houseDetails ?? this.houseDetails,
      areaDetails: areaDetails ?? this.areaDetails,
      city: city ?? this.city,
      state: state ?? this.state,
      pinCode: pinCode ?? this.pinCode,
      additionalInstructions:
          additionalInstructions ?? this.additionalInstructions,
      estimatedPrice: estimatedPrice ?? this.estimatedPrice,
    );
  }
}

/// Passwala – Screen 27: Service Booking Form
///
/// Features:
/// 1. Header: "Book a Service" with back button
/// 2. Provider Summary Card: Name, service category, thumbnail
/// 3. Service Selection: Multi-select chips from provider's offered services
/// 4. Preferred Date Selector: Clean calendar date picker
/// 5. Preferred Time Slot Selector: 4 convenient time window options
/// 6. Delivery / Service Address Form:
///    - House/Building, Area/Street, City, State, PIN Code with validation
/// 7. Contact Details: Name & Mobile number with validation
/// 8. Optional Instructions: Multiline text field for special requests
/// 9. Estimated Price Section: Displayed only when genuine provider pricing exists
/// 10. Continue Button: Navigates to Screen 28 with entered data in frontend memory
/// 11. Responsive Desktop Wrapper (> 600px)
class ServiceBookingScreen extends StatefulWidget {
  final ServiceProvider provider;
  final ServiceBookingFormData? existingData;
  final VoidCallback? onHomeTap;
  final VoidCallback? onExploreTap;
  final VoidCallback? onBookingsTap;
  final VoidCallback? onProfileTap;

  const ServiceBookingScreen({
    super.key,
    required this.provider,
    this.existingData,
    this.onHomeTap,
    this.onExploreTap,
    this.onBookingsTap,
    this.onProfileTap,
  });

  @override
  State<ServiceBookingScreen> createState() => _ServiceBookingScreenState();
}

class _ServiceBookingScreenState extends State<ServiceBookingScreen> {
  final _formKey = GlobalKey<FormState>();

  late List<String> _availableServices;
  late List<String> _selectedServices;

  late DateTime _selectedDate;
  late String _selectedTimeSlot;

  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _houseController;
  late TextEditingController _areaController;
  late TextEditingController _cityController;
  late TextEditingController _stateController;
  late TextEditingController _pinController;
  late TextEditingController _instructionsController;

  final List<String> _timeSlots = const [
    'Morning (9 AM - 12 PM)',
    'Afternoon (12 PM - 3 PM)',
    'Evening (3 PM - 6 PM)',
    'Night (6 PM - 9 PM)',
  ];

  @override
  void initState() {
    super.initState();
    final data = widget.existingData;

    // Available services from provider or fallback to category title
    final servicesOffered = widget.provider.servicesOffered;
    if (servicesOffered != null && servicesOffered.isNotEmpty) {
      _availableServices = List.from(servicesOffered);
    } else {
      _availableServices = [
        '${widget.provider.serviceCategory} Consultation',
        'Standard ${widget.provider.serviceCategory} Service',
      ];
    }

    _selectedServices = data?.selectedServices ?? [_availableServices.first];
    _selectedDate =
        data?.preferredDate ?? DateTime.now().add(const Duration(days: 1));
    _selectedTimeSlot = data?.preferredTimeSlot ?? _timeSlots.first;

    _nameController = TextEditingController(text: data?.contactName ?? '');
    _phoneController = TextEditingController(text: data?.contactPhone ?? '');
    _houseController = TextEditingController(text: data?.houseDetails ?? '');
    _areaController = TextEditingController(text: data?.areaDetails ?? '');
    _cityController = TextEditingController(text: data?.city ?? 'Ahmedabad');
    _stateController = TextEditingController(text: data?.state ?? 'Gujarat');
    _pinController = TextEditingController(text: data?.pinCode ?? '');
    _instructionsController = TextEditingController(
      text: data?.additionalInstructions ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _houseController.dispose();
    _areaController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pinController.dispose();
    _instructionsController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate.isBefore(now) ? now : _selectedDate,
      firstDate: now,
      lastDate: now.add(const Duration(days: 60)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              onSurface: Color(0xFF171717),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _onContinue() {
    if (_selectedServices.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please select at least one service.',
            style: GoogleFonts.poppins(fontSize: 13, color: Colors.white),
          ),
          backgroundColor: const Color(0xFFEF4444),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please complete all required fields.',
            style: GoogleFonts.poppins(fontSize: 13, color: Colors.white),
          ),
          backgroundColor: const Color(0xFFEF4444),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final bookingData = ServiceBookingFormData(
      provider: widget.provider,
      selectedServices: _selectedServices,
      preferredDate: _selectedDate,
      preferredTimeSlot: _selectedTimeSlot,
      contactName: _nameController.text.trim(),
      contactPhone: _phoneController.text.trim(),
      houseDetails: _houseController.text.trim(),
      areaDetails: _areaController.text.trim(),
      city: _cityController.text.trim(),
      state: _stateController.text.trim(),
      pinCode: _pinController.text.trim(),
      additionalInstructions: _instructionsController.text.trim().isNotEmpty
          ? _instructionsController.text.trim()
          : null,
      estimatedPrice: widget.provider.startingPrice,
    );

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ServiceBookingReviewScreen(
          bookingData: bookingData,
          onHomeTap: widget.onHomeTap,
          onExploreTap: widget.onExploreTap,
          onBookingsTap: widget.onBookingsTap,
          onProfileTap: widget.onProfileTap,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth > 600;

        Widget content = Scaffold(
          backgroundColor: const Color(0xFFFAFAFA),
          body: SafeArea(
            child: Column(
              children: [
                // 1. Header
                _buildHeader(),

                // Scrollable Form
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 2. Provider Summary Card
                          _buildProviderSummaryCard(),

                          const SizedBox(height: 16),

                          // 3. Service Selection
                          _buildServiceSelectionSection(),

                          const SizedBox(height: 16),

                          // 4 & 5. Date & Time Selection
                          _buildScheduleSection(),

                          const SizedBox(height: 16),

                          // 6. Address Section
                          _buildAddressSection(),

                          const SizedBox(height: 16),

                          // 7. Contact Details Section
                          _buildContactSection(),

                          const SizedBox(height: 16),

                          // 8. Optional Instructions
                          _buildInstructionsSection(),

                          const SizedBox(height: 16),

                          // 9. Estimated Price Section
                          if (widget.provider.startingPrice != null)
                            _buildEstimatedPriceCard(),

                          const SizedBox(height: 24),

                          // 10. Continue Button
                          _buildContinueButton(),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );

        if (isDesktop) {
          return Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 480),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: const Color(0xFFEDEDED)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: content,
            ),
          );
        }

        return content;
      },
    );
  }

  // ==========================================
  // 1. HEADER SECTION
  // ==========================================

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFEDEDED), width: 1)),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: () => Navigator.of(context).maybePop(),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFFFAFAFA),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFEDEDED)),
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 16,
                color: Color(0xFF171717),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Book a Service',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF171717),
                ),
              ),
              Text(
                'Enter details for your service request',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF6B6B6B),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==========================================
  // 2. PROVIDER SUMMARY CARD
  // ==========================================

  Widget _buildProviderSummaryCard() {
    final hasImage =
        widget.provider.imageUrl != null &&
        widget.provider.imageUrl!.trim().isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEDEDED)),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 60,
              height: 60,
              color: const Color(0xFFFAFAFA),
              child: hasImage
                  ? Image.network(
                      widget.provider.imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (ctx, err, st) =>
                          _buildProviderThumbPlaceholder(),
                    )
                  : _buildProviderThumbPlaceholder(),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.provider.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF171717),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  widget.provider.serviceCategory,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProviderThumbPlaceholder() {
    return Container(
      color: AppColors.lightOrange.withValues(alpha: 0.6),
      child: const Center(
        child: Icon(
          Icons.handyman_outlined,
          size: 26,
          color: AppColors.primary,
        ),
      ),
    );
  }

  // ==========================================
  // 3. SERVICE SELECTION SECTION
  // ==========================================

  Widget _buildServiceSelectionSection() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEDEDED)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Select Services Required *',
            style: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF171717),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Choose one or more services you need assistance with',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF6B6B6B),
            ),
          ),
          const SizedBox(height: 12),
          ..._availableServices.map((service) {
            final isSelected = _selectedServices.contains(service);
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: InkWell(
                onTap: () {
                  setState(() {
                    if (isSelected) {
                      if (_selectedServices.length > 1) {
                        _selectedServices.remove(service);
                      }
                    } else {
                      _selectedServices.add(service);
                    }
                  });
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.lightOrange.withValues(alpha: 0.5)
                        : const Color(0xFFFAFAFA),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : const Color(0xFFEDEDED),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isSelected
                            ? Icons.check_box_rounded
                            : Icons.check_box_outline_blank_rounded,
                        size: 20,
                        color: isSelected
                            ? AppColors.primary
                            : const Color(0xFF9E9E9E),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          service,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isSelected
                                ? const Color(0xFF171717)
                                : const Color(0xFF333333),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  // ==========================================
  // 4 & 5. PREFERRED SCHEDULE SECTION
  // ==========================================

  Widget _buildScheduleSection() {
    final dateFormatted =
        '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}';

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEDEDED)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Preferred Schedule',
            style: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF171717),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Your preferred time is a request, not a confirmed appointment.',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF6B6B6B),
            ),
          ),
          const SizedBox(height: 14),

          // Date Picker Tile
          InkWell(
            onTap: _pickDate,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFFAFAFA),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFEDEDED)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.calendar_today_rounded,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Preferred Date',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF6B6B6B),
                          ),
                        ),
                        Text(
                          dateFormatted,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF171717),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.keyboard_arrow_right_rounded,
                    size: 18,
                    color: Color(0xFF6B6B6B),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),

          // Time Slots Dropdown / Chips
          Text(
            'Preferred Time Slot',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF171717),
            ),
          ),
          const SizedBox(height: 8),
          ..._timeSlots.map((slot) {
            final isSelected = _selectedTimeSlot == slot;
            return Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: InkWell(
                onTap: () {
                  setState(() {
                    _selectedTimeSlot = slot;
                  });
                },
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.lightOrange.withValues(alpha: 0.5)
                        : const Color(0xFFFAFAFA),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : const Color(0xFFEDEDED),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isSelected
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_off_rounded,
                        size: 16,
                        color: isSelected
                            ? AppColors.primary
                            : const Color(0xFF6B6B6B),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        slot,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.w400,
                          color: isSelected
                              ? const Color(0xFF171717)
                              : const Color(0xFF333333),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  // ==========================================
  // 6. ADDRESS FORM SECTION
  // ==========================================

  Widget _buildAddressSection() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEDEDED)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 18,
                color: AppColors.primary,
              ),
              const SizedBox(width: 8),
              Text(
                'Service Address *',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF171717),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _buildTextField(
            controller: _houseController,
            label: 'Flat / House / Building No. *',
            hint: 'e.g. 302, Sunrise Heights',
            validator: (v) =>
                v == null || v.trim().isEmpty ? 'Enter house details' : null,
          ),
          const SizedBox(height: 10),
          _buildTextField(
            controller: _areaController,
            label: 'Area / Street / Sector *',
            hint: 'e.g. Near University Road',
            validator: (v) =>
                v == null || v.trim().isEmpty ? 'Enter area details' : null,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  controller: _cityController,
                  label: 'City *',
                  hint: 'Ahmedabad',
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Enter city' : null,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildTextField(
                  controller: _stateController,
                  label: 'State *',
                  hint: 'Gujarat',
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Enter state' : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _buildTextField(
            controller: _pinController,
            label: 'PIN Code *',
            hint: '6-digit PIN code',
            keyboardType: TextInputType.number,
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Enter PIN code';
              if (v.trim().length < 6) return 'Enter valid 6 digits';
              return null;
            },
          ),
        ],
      ),
    );
  }

  // ==========================================
  // 7. CONTACT DETAILS SECTION
  // ==========================================

  Widget _buildContactSection() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEDEDED)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.person_outline_rounded,
                size: 18,
                color: AppColors.primary,
              ),
              const SizedBox(width: 8),
              Text(
                'Contact Information *',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF171717),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _buildTextField(
            controller: _nameController,
            label: 'Full Name *',
            hint: 'Enter your name',
            validator: (v) =>
                v == null || v.trim().isEmpty ? 'Enter your name' : null,
          ),
          const SizedBox(height: 10),
          _buildTextField(
            controller: _phoneController,
            label: 'Mobile Number *',
            hint: '10-digit mobile number',
            keyboardType: TextInputType.phone,
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Enter mobile number';
              if (v.trim().length < 10) return 'Enter valid 10 digits';
              return null;
            },
          ),
        ],
      ),
    );
  }

  // ==========================================
  // 8. OPTIONAL INSTRUCTIONS
  // ==========================================

  Widget _buildInstructionsSection() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEDEDED)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Special Instructions (Optional)',
            style: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF171717),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Provide any landmark or specific instructions for the technician.',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF6B6B6B),
            ),
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _instructionsController,
            maxLines: 3,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF171717),
            ),
            decoration: InputDecoration(
              hintText: 'e.g. Please ring doorbell twice, gate code is 1234...',
              hintStyle: GoogleFonts.poppins(
                fontSize: 13,
                color: const Color(0xFF9E9E9E),
              ),
              filled: true,
              fillColor: const Color(0xFFFAFAFA),
              contentPadding: const EdgeInsets.all(12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFEDEDED)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFEDEDED)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.primary),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // 9. ESTIMATED PRICE SECTION
  // ==========================================

  Widget _buildEstimatedPriceCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEDEDED)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Estimated Starting Price',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF6B6B6B),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Final price confirmed after pro inspection',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF9E9E9E),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '₹${widget.provider.startingPrice!.toStringAsFixed(0)}',
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF171717),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // 10. CONTINUE BUTTON
  // ==========================================

  Widget _buildContinueButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: _onContinue,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: Text(
          'Continue to Review',
          style: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.2,
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF171717),
          ),
        ),
        const SizedBox(height: 4),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          validator: validator,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF171717),
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.poppins(
              fontSize: 12,
              color: const Color(0xFF9E9E9E),
            ),
            filled: true,
            fillColor: const Color(0xFFFAFAFA),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFFEDEDED)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFFEDEDED)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.primary),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFFEF4444)),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFFEF4444)),
            ),
          ),
        ),
      ],
    );
  }
}
