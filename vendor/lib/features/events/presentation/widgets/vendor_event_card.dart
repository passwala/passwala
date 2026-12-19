import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../data/models/vendor_event_draft.dart';
import 'event_status_badge.dart';

class VendorEventCard extends StatelessWidget {
  final VendorEventDraft event;
  final VoidCallback onEdit;
  final VoidCallback onView;
  final VoidCallback onTickets;
  final VoidCallback onSchedule;

  const VendorEventCard({
    super.key,
    required this.event,
    required this.onEdit,
    required this.onView,
    required this.onTickets,
    required this.onSchedule,
  });

  @override
  Widget build(BuildContext context) {
    final start = event.startDate;
    final end = event.endDate;
    final dateStr = start.isAtSameMomentAs(end)
        ? '${start.day}/${start.month}/${start.year}'
        : '${start.day}/${start.month}/${start.year} - ${end.day}/${end.month}/${end.year}';

    final venueDisplay = event.venueType == EventVenueType.online
        ? 'Online Virtual Stream'
        : (event.venueName != null && event.venueName!.isNotEmpty
              ? '${event.venueName}${event.city != null ? ", ${event.city}" : ""}'
              : (event.city ?? 'Venue to be confirmed'));

    return Container(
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
          // Title & Status
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.title,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: VendorColors.primaryText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      event.category,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: VendorColors.primaryOrange,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              EventStatusBadge(status: event.status),
            ],
          ),

          const SizedBox(height: 12),

          // Date & Time
          Row(
            children: [
              const Icon(
                Icons.calendar_month_outlined,
                size: 15,
                color: VendorColors.secondaryText,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '$dateStr • ${event.startTime} - ${event.endTime}',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: VendorColors.primaryText,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 6),

          // Venue & Type
          Row(
            children: [
              Icon(
                event.venueType.icon,
                size: 15,
                color: VendorColors.secondaryText,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '$venueDisplay (${event.venueType.label})',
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

          const Divider(height: 20, color: VendorColors.borderSubtle),

          // Action Shortcuts
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 13),
                  label: Text(
                    'Edit',
                    style: GoogleFonts.poppins(fontSize: 11.5),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: VendorColors.primaryText,
                    side: const BorderSide(color: VendorColors.border),
                    padding: const EdgeInsets.symmetric(
                      vertical: 6,
                      horizontal: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onTickets,
                  icon: const Icon(Icons.style_outlined, size: 13),
                  label: Text(
                    'Tickets',
                    style: GoogleFonts.poppins(fontSize: 11.5),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: VendorColors.primaryOrange,
                    side: const BorderSide(color: VendorColors.primaryOrange),
                    padding: const EdgeInsets.symmetric(
                      vertical: 6,
                      horizontal: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onSchedule,
                  icon: const Icon(Icons.schedule_rounded, size: 13),
                  label: Text(
                    'Agenda',
                    style: GoogleFonts.poppins(fontSize: 11.5),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: VendorColors.secondaryText,
                    side: const BorderSide(color: VendorColors.border),
                    padding: const EdgeInsets.symmetric(
                      vertical: 6,
                      horizontal: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              InkWell(
                onTap: onView,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: VendorColors.surfaceSubtle,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: VendorColors.border),
                  ),
                  child: const Icon(
                    Icons.visibility_outlined,
                    size: 16,
                    color: VendorColors.primaryText,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
