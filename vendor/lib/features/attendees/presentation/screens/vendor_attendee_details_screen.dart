import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../data/models/vendor_attendee.dart';
import '../../data/vendor_attendee_store.dart';
import '../widgets/attendee_status_badge.dart';
import 'vendor_attendee_checkin_screen.dart';

/// SCREEN 65 – ATTENDEE DETAILS
/// Full pass verification and diagnostic detail view for registered event attendees.
class VendorAttendeeDetailsScreen extends StatefulWidget {
  final String attendeeId;

  const VendorAttendeeDetailsScreen({super.key, required this.attendeeId});

  @override
  State<VendorAttendeeDetailsScreen> createState() =>
      _VendorAttendeeDetailsScreenState();
}

class _VendorAttendeeDetailsScreenState
    extends State<VendorAttendeeDetailsScreen> {
  @override
  Widget build(BuildContext context) {
    final attendee = VendorAttendeeStore.instance.findAttendeeById(
      widget.attendeeId,
    );

    if (attendee == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Attendee Details')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.person_off_outlined,
                  size: 48,
                  color: VendorColors.secondaryText,
                ),
                const SizedBox(height: 14),
                Text(
                  'Attendee Record Unavailable',
                  style: GoogleFonts.poppins(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'No local attendee record matches this identifier.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    color: VendorColors.secondaryText,
                  ),
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Back to Attendees'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final isEligibleForCheckin =
        attendee.checkInStatus == AttendeeCheckInStatus.notCheckedIn;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          attendee.passNumber,
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
      ),
      body: AppBackground(
        showAmbientGlow: false,
        child: ResponsiveLayout(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Pass Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: VendorColors.border),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Entry Pass Identifier',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: VendorColors.secondaryText,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            attendee.passNumber,
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: VendorColors.primaryText,
                            ),
                          ),
                        ],
                      ),
                      AttendeeStatusBadge(status: attendee.checkInStatus),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // Attendee Information
                _buildSectionContainer(
                  title: 'Attendee Particulars',
                  icon: Icons.person_outline_rounded,
                  children: [
                    _buildRow(
                      icon: Icons.badge_outlined,
                      label: 'Full Name',
                      value: attendee.attendeeName,
                    ),
                    if (attendee.attendeePhone != null &&
                        attendee.attendeePhone!.isNotEmpty) ...[
                      const Divider(
                        height: 16,
                        color: VendorColors.borderSubtle,
                      ),
                      _buildRow(
                        icon: Icons.phone_outlined,
                        label: 'Contact Phone',
                        value: attendee.attendeePhone!,
                      ),
                    ],
                    if (attendee.attendeeEmail != null &&
                        attendee.attendeeEmail!.isNotEmpty) ...[
                      const Divider(
                        height: 16,
                        color: VendorColors.borderSubtle,
                      ),
                      _buildRow(
                        icon: Icons.email_outlined,
                        label: 'Email Address',
                        value: attendee.attendeeEmail!,
                      ),
                    ],
                  ],
                ),

                const SizedBox(height: 14),

                // Event & Ticket Allocation
                _buildSectionContainer(
                  title: 'Pass Tier & Event Allocation',
                  icon: Icons.celebration_outlined,
                  children: [
                    _buildRow(
                      icon: Icons.festival_outlined,
                      label: 'Event',
                      value: attendee.eventTitle,
                    ),
                    const Divider(height: 16, color: VendorColors.borderSubtle),
                    _buildRow(
                      icon: Icons.style_outlined,
                      label: 'Pass Tier',
                      value: attendee.ticketCategoryName,
                    ),
                    const Divider(height: 16, color: VendorColors.borderSubtle),
                    _buildRow(
                      icon: Icons.receipt_long_outlined,
                      label: 'Order Reference',
                      value: attendee.orderReference,
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // Gate & Check-in Audit
                _buildSectionContainer(
                  title: 'Gate Entry & Verification Audit',
                  icon: Icons.door_sliding_outlined,
                  children: [
                    _buildRow(
                      icon: Icons.how_to_reg_rounded,
                      label: 'Admission Status',
                      value: attendee.checkInStatus.label,
                    ),
                    if (attendee.checkInTimestamp != null) ...[
                      const Divider(
                        height: 16,
                        color: VendorColors.borderSubtle,
                      ),
                      _buildRow(
                        icon: Icons.access_time_rounded,
                        label: 'Check-in Time',
                        value:
                            '${attendee.checkInTimestamp!.day}/${attendee.checkInTimestamp!.month}/${attendee.checkInTimestamp!.year} at ${attendee.checkInTimestamp!.hour.toString().padLeft(2, '0')}:${attendee.checkInTimestamp!.minute.toString().padLeft(2, '0')}',
                      ),
                      const Divider(
                        height: 16,
                        color: VendorColors.borderSubtle,
                      ),
                      _buildRow(
                        icon: Icons.meeting_room_outlined,
                        label: 'Designated Entry Gate',
                        value: attendee.gateOrEntryName ?? 'Main Gate A',
                      ),
                    ],
                    if (attendee.internalNotes != null &&
                        attendee.internalNotes!.isNotEmpty) ...[
                      const Divider(
                        height: 16,
                        color: VendorColors.borderSubtle,
                      ),
                      _buildRow(
                        icon: Icons.notes_rounded,
                        label: 'Internal Notes',
                        value: attendee.internalNotes!,
                      ),
                    ],
                  ],
                ),

                const SizedBox(height: 20),

                // Action: Manual Check-in Preview
                if (isEligibleForCheckin) ...[
                  PrimaryButton(
                    text: 'Proceed to Gate Check-in',
                    onPressed: () {
                      Navigator.of(context)
                          .push(
                            MaterialPageRoute(
                              builder: (context) => VendorAttendeeCheckinScreen(
                                initialEventId: attendee.eventId,
                                preselectedAttendeeId: attendee.id,
                              ),
                            ),
                          )
                          .then((_) => setState(() {}));
                    },
                    icon: Icons.check_circle_outline_rounded,
                  ),
                ],

                const SizedBox(height: 28),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionContainer({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: VendorColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: VendorColors.primaryOrange),
              const SizedBox(width: 8),
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: VendorColors.primaryText,
                ),
              ),
            ],
          ),
          const Divider(height: 18, color: VendorColors.borderSubtle),
          ...children,
        ],
      ),
    );
  }

  Widget _buildRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 15, color: VendorColors.secondaryText),
        const SizedBox(width: 8),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
            color: VendorColors.secondaryText,
          ),
        ),
        const Spacer(),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: GoogleFonts.poppins(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: VendorColors.primaryText,
            ),
          ),
        ),
      ],
    );
  }
}
