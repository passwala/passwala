import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../services/api_service.dart';
import 'service_booking_screen.dart';
import 'service_booking_status_screen.dart';

/// Passwala – Screen 28: Service Booking Review Screen
///
/// Features:
/// 1. Header: "Review Your Booking" with back navigation
/// 2. Provider Summary Card
/// 3. Selected Service Details Card
/// 4. Preferred Schedule Card with clear non-confirmed slot disclaimer
/// 5. Contact Information & Service Address
/// 6. Additional Instructions (if provided)
/// 7. Price Breakdown (only when genuine pricing exists)
/// 8. Edit Booking Button (returns to Screen 27 with preserved form data)
/// 9. Submit Booking Request Button:
///    - Displays transparent dialog explaining online service booking is awaiting server integration
///    - Includes optional shortcut to preview Screen 29 (Service Booking Status)
/// 10. Responsive Desktop Wrapper (> 600px)
class ServiceBookingReviewScreen extends StatelessWidget {
  final ServiceBookingFormData bookingData;
  final VoidCallback? onHomeTap;
  final VoidCallback? onExploreTap;
  final VoidCallback? onBookingsTap;
  final VoidCallback? onProfileTap;

  const ServiceBookingReviewScreen({
    super.key,
    required this.bookingData,
    this.onHomeTap,
    this.onExploreTap,
    this.onBookingsTap,
    this.onProfileTap,
  });

  void _editBooking(BuildContext context) {
    Navigator.of(context).pop();
  }

  /// Start of the chosen slot, e.g. 'Evening (3 PM - 6 PM)' -> 15:00.
  DateTime _slotStart() {
    final d = bookingData.preferredDate;
    final m = RegExp(
      r'\((\d{1,2}) (AM|PM)',
    ).firstMatch(bookingData.preferredTimeSlot);
    var hour = 10;
    if (m != null) {
      hour = int.parse(m.group(1)!) % 12 + (m.group(2) == 'PM' ? 12 : 0);
    }
    return DateTime(d.year, d.month, d.day, hour);
  }

  /// Saves the booking on the server. Returns the booking reference.
  Future<String> _bookOnServer() async {
    final api = ApiService();
    final full = [
      bookingData.houseDetails,
      bookingData.areaDetails,
    ].where((x) => x.trim().isNotEmpty).join(', ');

    final addressId = await api.ensureAddress(
      fullAddress: full,
      postalCode: bookingData.pinCode,
      fullName: bookingData.contactName,
      mobileNumber: bookingData.contactPhone,
      houseFlat: bookingData.houseDetails,
      streetArea: bookingData.areaDetails,
      city: bookingData.city,
      state: bookingData.state,
    );

    final r = await api.createBooking({
      'kind': 'service',
      'serviceId': bookingData.provider.id,
      'addressId': addressId,
      'scheduledAt': _slotStart().toUtc().toIso8601String(),
      'notes': [
        if (bookingData.selectedServices.isNotEmpty)
          bookingData.selectedServices.join(', '),
        bookingData.additionalInstructions,
        'Contact: ${bookingData.contactName} ${bookingData.contactPhone}',
      ].whereType<String>().where((x) => x.trim().isNotEmpty).join(' | '),
    });
    if (!r.ok) throw r.error ?? 'Could not book the service.';
    return r.data['booking']['reference'].toString();
  }

  Future<void> _handleSubmitRequest(BuildContext context) async {
    final isServerService = RegExp(
      r'^[0-9a-f-]{36}$',
    ).hasMatch(bookingData.provider.id);
    final loggedIn = await ApiService().hasServerSession();
    if (isServerService && !loggedIn) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.error,
          content: Text(
            'Please log in with WhatsApp to book this service.',
            style: GoogleFonts.poppins(color: Colors.white),
          ),
        ),
      );
      return;
    }
    if (isServerService) {
      if (!context.mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      final navigator = Navigator.of(context);
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
      try {
        final reference = await _bookOnServer();
        navigator.pop();
        messenger.showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.textPrimary,
            content: Text(
              'Booking confirmed • $reference',
              style: GoogleFonts.poppins(color: Colors.white),
            ),
          ),
        );
        navigator.push(
          MaterialPageRoute(
            builder: (_) => ServiceBookingStatusScreen(
              bookingData: bookingData,
              bookingReference: reference,
              onHomeTap: onHomeTap,
              onExploreTap: onExploreTap,
              onBookingsTap: onBookingsTap,
              onProfileTap: onProfileTap,
            ),
          ),
        );
      } catch (e) {
        navigator.pop();
        messenger.showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.error,
            content: Text(
              e.toString(),
              style: GoogleFonts.poppins(color: Colors.white),
            ),
          ),
        );
      }
      return;
    }
    if (!context.mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.lightOrange,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.schedule_send_rounded,
                color: AppColors.primary,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Booking',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF171717),
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Not available online',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'This service is not listed on Passwala, so it cannot be booked here. No payment was taken and no appointment was scheduled.',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF555555),
                height: 1.45,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFAFAFA),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFEDEDED)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Booking summary',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF171717),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '• Pro: ${bookingData.provider.name}\n• Category: ${bookingData.provider.serviceCategory}\n• Date: ${bookingData.preferredDate.day}/${bookingData.preferredDate.month}/${bookingData.preferredDate.year}\n• Time: ${bookingData.preferredTimeSlot}',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF555555),
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ServiceBookingStatusScreen(
                          bookingData: bookingData,
                          onHomeTap: onHomeTap,
                          onExploreTap: onExploreTap,
                          onBookingsTap: onBookingsTap,
                          onProfileTap: onProfileTap,
                        ),
                      ),
                    );
                  },
                  child: Text(
                    'View Status Screen',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    'Understood',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateFormatted =
        '${bookingData.preferredDate.day}/${bookingData.preferredDate.month}/${bookingData.preferredDate.year}';

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth > 600;

        Widget content = Scaffold(
          backgroundColor: const Color(0xFFFAFAFA),
          body: SafeArea(
            child: Column(
              children: [
                // 1. Header
                _buildHeader(context),

                // Content
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 10. Clear Disclaimer Note
                        _buildDisclaimerBanner(),

                        const SizedBox(height: 16),

                        // 2. Provider Summary
                        _buildProviderSummary(),

                        const SizedBox(height: 14),

                        // 3. Selected Services
                        _buildSelectedServices(),

                        const SizedBox(height: 14),

                        // 4 & 5. Preferred Schedule
                        _buildScheduleSection(dateFormatted),

                        const SizedBox(height: 14),

                        // 6 & 7. Contact & Address
                        _buildAddressAndContactSection(),

                        // 8. Additional Instructions
                        if (bookingData.additionalInstructions != null &&
                            bookingData.additionalInstructions!.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          _buildInstructionsSection(),
                        ],

                        // 9. Price Breakdown
                        if (bookingData.estimatedPrice != null) ...[
                          const SizedBox(height: 14),
                          _buildPriceSection(),
                        ],

                        const SizedBox(height: 24),

                        // 11. Edit Booking Button
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: OutlinedButton.icon(
                            onPressed: () => _editBooking(context),
                            icon: const Icon(
                              Icons.edit_outlined,
                              size: 16,
                              color: Color(0xFF171717),
                            ),
                            label: Text(
                              'Edit Booking Information',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF171717),
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Color(0xFFEDEDED)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              backgroundColor: Colors.white,
                            ),
                          ),
                        ),

                        const SizedBox(height: 12),

                        // 12. Submit Booking Request Button
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: () => _handleSubmitRequest(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: Text(
                              'Submit Booking Request',
                              style: GoogleFonts.poppins(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.2,
                              ),
                            ),
                          ),
                        ),
                      ],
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

  Widget _buildHeader(BuildContext context) {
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
                'Review Your Booking',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF171717),
                ),
              ),
              Text(
                'Review details before submitting request',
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
  // 10. DISCLAIMER BANNER
  // ==========================================

  Widget _buildDisclaimerBanner() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.lightOrange,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: 18,
            color: AppColors.primary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Your preferred time is a request, not a confirmed appointment. Pro confirmation will follow upon acceptance.',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF171717),
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // 2. PROVIDER SUMMARY
  // ==========================================

  Widget _buildProviderSummary() {
    final provider = bookingData.provider;
    final hasImage =
        provider.imageUrl != null && provider.imageUrl!.trim().isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(16),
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
              width: 54,
              height: 54,
              color: const Color(0xFFFAFAFA),
              child: hasImage
                  ? Image.network(
                      provider.imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (ctx, err, st) => _buildThumbPlaceholder(),
                    )
                  : _buildThumbPlaceholder(),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  provider.name,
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
                  provider.serviceCategory,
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

  Widget _buildThumbPlaceholder() {
    return Container(
      color: AppColors.lightOrange.withValues(alpha: 0.6),
      child: const Center(
        child: Icon(
          Icons.handyman_outlined,
          size: 24,
          color: AppColors.primary,
        ),
      ),
    );
  }

  // ==========================================
  // 3. SELECTED SERVICES
  // ==========================================

  Widget _buildSelectedServices() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEDEDED)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Requested Services (${bookingData.selectedServices.length})',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF171717),
            ),
          ),
          const SizedBox(height: 10),
          ...bookingData.selectedServices.map((service) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    size: 16,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      service,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF333333),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // ==========================================
  // 4 & 5. PREFERRED SCHEDULE
  // ==========================================

  Widget _buildScheduleSection(String dateFormatted) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEDEDED)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Preferred Schedule',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF171717),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(
                Icons.calendar_today_rounded,
                size: 16,
                color: Color(0xFF6B6B6B),
              ),
              const SizedBox(width: 8),
              Text(
                'Date: $dateFormatted',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF333333),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(
                Icons.schedule_rounded,
                size: 16,
                color: Color(0xFF6B6B6B),
              ),
              const SizedBox(width: 8),
              Text(
                'Slot: ${bookingData.preferredTimeSlot}',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF333333),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==========================================
  // 6 & 7. CONTACT & ADDRESS SECTION
  // ==========================================

  Widget _buildAddressAndContactSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEDEDED)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Contact & Service Location',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF171717),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.person_outline_rounded,
                size: 16,
                color: Color(0xFF6B6B6B),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${bookingData.contactName} (${bookingData.contactPhone})',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF333333),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 16,
                color: Color(0xFF6B6B6B),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  bookingData.fullAddress,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF555555),
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==========================================
  // 8. ADDITIONAL INSTRUCTIONS
  // ==========================================

  Widget _buildInstructionsSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEDEDED)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Special Instructions',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF171717),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            bookingData.additionalInstructions!,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF555555),
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // 9. PRICE BREAKDOWN
  // ==========================================

  Widget _buildPriceSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEDEDED)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Rate Card Estimate',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF171717),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Starting Consultation Fee',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: const Color(0xFF555555),
                ),
              ),
              Text(
                '₹${bookingData.estimatedPrice!.toStringAsFixed(0)}',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF171717),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Additional spare parts or advanced labour will be quoted on-site by the technician.',
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF6B6B6B),
            ),
          ),
        ],
      ),
    );
  }
}
