import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../models/service_appointment_model.dart';
import 'service_appointment_management_screen.dart';
import 'service_booking_screen.dart';
import 'service_categories_screen.dart';
import 'service_review_screen.dart';

/// Passwala – Screen 29: Service Booking Status Screen
///
/// Features:
/// 1. Header: "Service Booking" with back navigation
/// 2. Booking Reference Section (when genuine booking reference exists)
/// 3. Provider Information Summary
/// 4. Requested Service & Schedule Details
/// 5. Service Address Section
/// 6. Booking Progress Timeline (5 Stages):
///    - Request Submitted, Provider Review, Accepted, Service in Progress, Completed
///    - Labeled with transparent pending indicators without fabricated completed timestamps
/// 7. Contact Provider Section (Call Pro & Chat)
/// 8. Help and Support Section
/// 9. Polished Empty State:
///    - "No Confirmed Service Bookings Yet."
///    - Explains that real booking confirmation requires backend booking services
/// 10. Responsive Desktop Wrapper (> 600px)
class ServiceBookingStatusScreen extends StatelessWidget {
  final ServiceBookingFormData? bookingData;
  final String? bookingReference;
  final VoidCallback? onHomeTap;
  final VoidCallback? onExploreTap;
  final VoidCallback? onBookingsTap;
  final VoidCallback? onProfileTap;

  const ServiceBookingStatusScreen({
    super.key,
    this.bookingData,
    this.bookingReference,
    this.onHomeTap,
    this.onExploreTap,
    this.onBookingsTap,
    this.onProfileTap,
  });

  void _showSupportFeedback(BuildContext context, String action) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '$action will be enabled once customer support integration is active.',
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF171717),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _exploreServices(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => ServiceCategoriesScreen(
          onHomeTap: onHomeTap,
          onExploreTap: onExploreTap,
          onBookingsTap: onBookingsTap,
          onProfileTap: onProfileTap,
        ),
      ),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasGenuineBooking =
        bookingReference != null &&
        bookingReference!.isNotEmpty &&
        bookingData != null;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth > 600;

        Widget content = Scaffold(
          backgroundColor: const Color(0xFFFAFAFA),
          body: SafeArea(
            child: Column(
              children: [
                // 1. Header Section
                _buildHeader(context),

                // Content
                Expanded(
                  child: hasGenuineBooking
                      ? _buildBookingDetailsContent(context)
                      : _buildEmptyState(context),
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
                'Service Booking',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF171717),
                ),
              ),
              Text(
                bookingReference != null
                    ? 'Reference #$bookingReference'
                    : 'Service request tracking',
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
  // 9. POLISHED EMPTY STATE
  // ==========================================

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.lightOrange,
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Icon(
                  Icons.event_busy_outlined,
                  size: 38,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'No Confirmed Service Bookings Yet.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF171717),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Real booking status, appointment confirmations, and live technician updates will become available after Passwala booking backend integration.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF6B6B6B),
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => _exploreServices(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                'Explore Services',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // GENUINE BOOKING DETAILS CONTENT
  // ==========================================

  Widget _buildBookingDetailsContent(BuildContext context) {
    final data = bookingData!;
    final dateFormatted =
        '${data.preferredDate.day}/${data.preferredDate.month}/${data.preferredDate.year}';

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 2. Booking Reference Banner
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFEDEDED)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Booking Reference',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: const Color(0xFF6B6B6B),
                      ),
                    ),
                    Text(
                      '#$bookingReference',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF171717),
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.lightOrange,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Under Review',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // 6. Booking Progress Timeline (5 Stages)
          _buildProgressTimeline(),

          const SizedBox(height: 16),

          // 3. Provider Information
          _buildProviderInfo(data),

          const SizedBox(height: 16),

          // 4, 5 & 6. Requested Service & Schedule
          _buildScheduleAndAddressInfo(data, dateFormatted),

          const SizedBox(height: 16),

          // 7. Contact Provider Section
          _buildContactProviderSection(context, data),

          const SizedBox(height: 16),

          // 8. Help and Support Section
          _buildHelpSection(context),
        ],
      ),
    );
  }

  // ==========================================
  // 6. BOOKING PROGRESS TIMELINE
  // ==========================================

  Widget _buildProgressTimeline() {
    final stages = [
      {'title': 'Request Submitted', 'subtitle': 'Sent to service provider'},
      {'title': 'Provider Review', 'subtitle': 'Checking slot availability'},
      {'title': 'Accepted', 'subtitle': 'Technician assigned to visit'},
      {'title': 'Service in Progress', 'subtitle': 'Work underway on-site'},
      {'title': 'Completed', 'subtitle': 'Service verified and finished'},
    ];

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
            'Booking Progress',
            style: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF171717),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Timeline will advance in real-time as the technician confirms.',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: const Color(0xFF6B6B6B),
            ),
          ),
          const SizedBox(height: 16),
          ...List.generate(stages.length, (index) {
            final stage = stages[index];
            final isLast = index == stages.length - 1;

            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFAFAFA),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFFD4D4D4),
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          '${index + 1}',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF6B6B6B),
                          ),
                        ),
                      ),
                    ),
                    if (!isLast)
                      Container(
                        width: 2,
                        height: 32,
                        color: const Color(0xFFEDEDED),
                      ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          stage['title']!,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF171717),
                          ),
                        ),
                        Text(
                          stage['subtitle']!,
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: const Color(0xFF6B6B6B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'Pending',
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF6B6B6B),
                    ),
                  ),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }

  // ==========================================
  // 3. PROVIDER INFO
  // ==========================================

  Widget _buildProviderInfo(ServiceBookingFormData data) {
    return Container(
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
            'Assigned Provider',
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: const Color(0xFF6B6B6B),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            data.provider.name,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF171717),
            ),
          ),
          Text(
            data.provider.serviceCategory,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // 4 & 5. SCHEDULE & ADDRESS INFO
  // ==========================================

  Widget _buildScheduleAndAddressInfo(
    ServiceBookingFormData data,
    String dateFormatted,
  ) {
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
            'Requested Service Details',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF171717),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Services: ${data.selectedServices.join(", ")}',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF333333),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Preferred Slot: $dateFormatted (${data.preferredTimeSlot})',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: const Color(0xFF555555),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Address: ${data.fullAddress}',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: const Color(0xFF555555),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // 7. CONTACT PROVIDER SECTION
  // ==========================================

  Widget _buildContactProviderSection(
    BuildContext context,
    ServiceBookingFormData data,
  ) {
    return Container(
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
            'Contact Technician',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF171717),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _showSupportFeedback(context, 'Call Pro'),
                  icon: const Icon(Icons.call_outlined, size: 16),
                  label: const Text('Call Pro'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () =>
                      _showSupportFeedback(context, 'Chat Support'),
                  icon: const Icon(Icons.chat_bubble_outline_rounded, size: 16),
                  label: const Text('Chat'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF171717),
                    side: const BorderSide(color: Color(0xFFEDEDED)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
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

  // ==========================================
  // 8. HELP & SUPPORT SECTION
  // ==========================================

  Widget _buildHelpSection(BuildContext context) {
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
            'Need Assistance?',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF171717),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Passwala resolution team is available to assist you with any service questions.',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: const Color(0xFF6B6B6B),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: OutlinedButton.icon(
              onPressed: () {
                final appt = (bookingReference != null && bookingData != null)
                    ? [
                        ServiceAppointmentModel(
                          id: bookingReference!,
                          serviceName: bookingData!.selectedServices.isNotEmpty
                              ? bookingData!.selectedServices.join(', ')
                              : bookingData!.provider.serviceCategory,
                          serviceCategory:
                              bookingData!.provider.serviceCategory,
                          providerName: bookingData!.provider.name,
                          appointmentDate: bookingData!.preferredDate,
                          appointmentTime: bookingData!.preferredTimeSlot,
                          location:
                              '${bookingData!.areaDetails}, ${bookingData!.city}',
                          status: 'Upcoming',
                        ),
                      ]
                    : null;
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ServiceAppointmentManagementScreen(
                      initialAppointments: appt,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.edit_calendar_outlined, size: 16),
              label: const Text('Manage Appointment & Reschedule'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
          if (bookingData != null) ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ServiceReviewScreen(
                        serviceName: bookingData!.selectedServices.isNotEmpty
                            ? bookingData!.selectedServices.join(', ')
                            : bookingData!.provider.serviceCategory,
                        providerName: bookingData!.provider.name,
                        providerCategory: bookingData!.provider.serviceCategory,
                        bookingReference: bookingReference,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.star_outline_rounded, size: 16),
                label: const Text('Rate Service Provider'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 0,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
