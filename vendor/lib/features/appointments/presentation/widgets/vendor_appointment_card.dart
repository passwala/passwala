import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../data/models/vendor_appointment_draft.dart';
import 'appointment_status_badge.dart';

class VendorAppointmentCard extends StatelessWidget {
  final VendorAppointmentDraft appointment;
  final VoidCallback onTap;

  const VendorAppointmentCard({
    super.key,
    required this.appointment,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final d = appointment.appointmentDate;
    final dateStr =
        '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: VendorColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Reference & Status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.tag_rounded,
                      size: 16,
                      color: VendorColors.primaryOrange,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      appointment.appointmentReference,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: VendorColors.primaryText,
                      ),
                    ),
                  ],
                ),
                AppointmentStatusBadge(status: appointment.status),
              ],
            ),
            const Divider(height: 20, color: VendorColors.borderSubtle),

            // Service Title & Category
            Text(
              appointment.serviceDetails.serviceTitle,
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: VendorColors.primaryText,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              appointment.serviceDetails.categoryName,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: VendorColors.secondaryText,
              ),
            ),
            const SizedBox(height: 12),

            // Customer Name & Location
            Row(
              children: [
                const Icon(
                  Icons.person_outline_rounded,
                  size: 15,
                  color: VendorColors.secondaryText,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    appointment.customerDetails.customerName,
                    style: GoogleFonts.poppins(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: VendorColors.primaryText,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(
                  Icons.place_outlined,
                  size: 15,
                  color: VendorColors.secondaryText,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    appointment.customerDetails.serviceAddress,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: VendorColors.secondaryText,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Date & Slot Pill
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: VendorColors.surfaceSubtle,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: VendorColors.border),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.access_time_rounded,
                    size: 14,
                    color: VendorColors.primaryOrange,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '$dateStr • ${appointment.timeSlot}',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: VendorColors.primaryText,
                    ),
                  ),
                  const Spacer(),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 16,
                    color: VendorColors.secondaryText,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
