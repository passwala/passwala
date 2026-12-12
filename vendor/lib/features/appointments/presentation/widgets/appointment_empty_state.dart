import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';

class AppointmentEmptyState extends StatelessWidget {
  final String title;
  final String message;
  final IconData icon;

  const AppointmentEmptyState({
    super.key,
    this.title = 'No Appointments Found',
    this.message =
        'Real customer appointments and booking inquiries will appear here once your service provider profile is approved by Passwala Admin.',
    this.icon = Icons.event_busy_outlined,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: VendorColors.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: VendorColors.lightOrange,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 26,
              color: VendorColors.primaryOrange,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: VendorColors.primaryText,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12.5,
              fontWeight: FontWeight.w400,
              color: VendorColors.secondaryText,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: VendorColors.surfaceSubtle,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: VendorColors.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.lock_clock_outlined,
                  size: 13,
                  color: VendorColors.secondaryText,
                ),
                const SizedBox(width: 6),
                Text(
                  'Local Preview Mode • Zero Live Bookings',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: VendorColors.secondaryText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
