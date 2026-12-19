import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../vendor_registration/data/models/vendor_registration_draft.dart';
import '../../data/models/vendor_appointment_draft.dart';
import '../../data/vendor_appointment_store.dart';
import '../widgets/appointment_status_badge.dart';
import 'vendor_appointment_action_screen.dart';
import 'vendor_appointment_completion_screen.dart';
import 'vendor_appointment_reschedule_screen.dart';

/// SCREEN 52 – APPOINTMENT DETAILS
/// Full diagnostic view of an individual appointment draft.
class VendorAppointmentDetailsScreen extends StatefulWidget {
  final String appointmentId;
  final VendorRegistrationDraft? draft;

  const VendorAppointmentDetailsScreen({
    super.key,
    required this.appointmentId,
    this.draft,
  });

  @override
  State<VendorAppointmentDetailsScreen> createState() =>
      _VendorAppointmentDetailsScreenState();
}

class _VendorAppointmentDetailsScreenState
    extends State<VendorAppointmentDetailsScreen> {
  @override
  Widget build(BuildContext context) {
    final apt = VendorAppointmentStore.instance.findAppointmentById(
      widget.appointmentId,
    );

    if (apt == null) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            'Appointment Details',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
          ),
        ),
        body: AppBackground(
          showAmbientGlow: false,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.event_busy_rounded,
                    size: 48,
                    color: VendorColors.secondaryText,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Appointment Unavailable',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: VendorColors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'No local appointment record matches this identifier. Live bookings will sync after admin approval.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: VendorColors.secondaryText,
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: VendorColors.primaryOrange,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text('Back to Appointments'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final d = apt.appointmentDate;
    final dateStr =
        '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          apt.appointmentReference,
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
                // Reference & Status Bar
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
                            'Appointment ID',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: VendorColors.secondaryText,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            apt.appointmentReference,
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: VendorColors.primaryText,
                            ),
                          ),
                        ],
                      ),
                      AppointmentStatusBadge(status: apt.status),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // Selected Service Information
                _buildSectionContainer(
                  title: 'Service Information',
                  icon: Icons.handyman_outlined,
                  children: [
                    Text(
                      apt.serviceDetails.serviceTitle,
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: VendorColors.primaryText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Category: ${apt.serviceDetails.categoryName}',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: VendorColors.secondaryText,
                      ),
                    ),
                    if (apt.serviceDetails.durationMinutes != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Estimated Duration: ${apt.serviceDetails.durationMinutes} mins',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: VendorColors.secondaryText,
                        ),
                      ),
                    ],
                  ],
                ),

                const SizedBox(height: 14),

                // Appointment Date, Time & Location
                _buildSectionContainer(
                  title: 'Schedule & Location',
                  icon: Icons.calendar_today_outlined,
                  children: [
                    _buildRow(
                      icon: Icons.event_rounded,
                      label: 'Date',
                      value: dateStr,
                    ),
                    const Divider(height: 16, color: VendorColors.borderSubtle),
                    _buildRow(
                      icon: Icons.access_time_rounded,
                      label: 'Time Slot',
                      value: apt.timeSlot,
                    ),
                    const Divider(height: 16, color: VendorColors.borderSubtle),
                    _buildRow(
                      icon: Icons.place_outlined,
                      label: 'Service Address',
                      value: apt.customerDetails.serviceAddress,
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // Customer Information
                _buildSectionContainer(
                  title: 'Customer Details',
                  icon: Icons.person_outline_rounded,
                  children: [
                    _buildRow(
                      icon: Icons.badge_outlined,
                      label: 'Name',
                      value: apt.customerDetails.customerName,
                    ),
                    const Divider(height: 16, color: VendorColors.borderSubtle),
                    _buildRow(
                      icon: Icons.phone_outlined,
                      label: 'Phone Contact',
                      value: apt.customerDetails.customerPhone,
                    ),
                    if (apt.customerDetails.specialInstructions != null &&
                        apt
                            .customerDetails
                            .specialInstructions!
                            .isNotEmpty) ...[
                      const Divider(
                        height: 16,
                        color: VendorColors.borderSubtle,
                      ),
                      _buildRow(
                        icon: Icons.notes_rounded,
                        label: 'Instructions',
                        value: apt.customerDetails.specialInstructions!,
                      ),
                    ],
                  ],
                ),

                // Pricing & Payment (Only if genuine data is supplied)
                if (apt.totalPrice != null || apt.paymentStatus != null) ...[
                  const SizedBox(height: 14),
                  _buildSectionContainer(
                    title: 'Pricing & Settlement',
                    icon: Icons.receipt_long_outlined,
                    children: [
                      if (apt.totalPrice != null)
                        _buildRow(
                          icon: Icons.currency_rupee_rounded,
                          label: 'Service Estimate / Total',
                          value: '₹${apt.totalPrice!.toStringAsFixed(2)}',
                        ),
                      if (apt.paymentStatus != null) ...[
                        const Divider(
                          height: 16,
                          color: VendorColors.borderSubtle,
                        ),
                        _buildRow(
                          icon: Icons.payments_outlined,
                          label: 'Payment Method',
                          value: apt.paymentStatus!,
                        ),
                      ],
                    ],
                  ),
                ],

                // Appointment Timeline
                const SizedBox(height: 14),
                _buildSectionContainer(
                  title: 'Appointment Activity Timeline',
                  icon: Icons.history_rounded,
                  children: [
                    if (apt.timeline.isEmpty)
                      Text(
                        'Booking created on ${apt.createdAt.day}/${apt.createdAt.month}/${apt.createdAt.year}.',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: VendorColors.secondaryText,
                        ),
                      )
                    else
                      ...apt.timeline.map((event) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: VendorColors.surfaceSubtle,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: VendorColors.border,
                                  ),
                                ),
                                child: Icon(
                                  event.icon,
                                  size: 14,
                                  color: VendorColors.primaryOrange,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      event.title,
                                      style: GoogleFonts.poppins(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: VendorColors.primaryText,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      event.description,
                                      style: GoogleFonts.poppins(
                                        fontSize: 11.5,
                                        color: VendorColors.secondaryText,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${event.timestamp.day}/${event.timestamp.month}/${event.timestamp.year} • ${event.timestamp.hour.toString().padLeft(2, '0')}:${event.timestamp.minute.toString().padLeft(2, '0')}',
                                      style: GoogleFonts.poppins(
                                        fontSize: 10,
                                        color: VendorColors.tertiaryText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                  ],
                ),

                const SizedBox(height: 20),

                // Action Buttons based on status
                if (apt.status == AppointmentStatus.pending) ...[
                  PrimaryButton(
                    text: 'Accept or Reject Request',
                    onPressed: () {
                      Navigator.of(context)
                          .push(
                            MaterialPageRoute(
                              builder: (context) =>
                                  VendorAppointmentActionScreen(
                                    appointmentId: apt.id,
                                  ),
                            ),
                          )
                          .then((_) => setState(() {}));
                    },
                    icon: Icons.rule_rounded,
                  ),
                  const SizedBox(height: 10),
                ],

                if (apt.status == AppointmentStatus.pending ||
                    apt.status == AppointmentStatus.confirmed) ...[
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(context)
                          .push(
                            MaterialPageRoute(
                              builder: (context) =>
                                  VendorAppointmentRescheduleScreen(
                                    appointmentId: apt.id,
                                  ),
                            ),
                          )
                          .then((_) => setState(() {}));
                    },
                    icon: const Icon(Icons.schedule_send_rounded, size: 16),
                    label: Text(
                      'Reschedule Appointment',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: VendorColors.primaryOrange,
                      side: const BorderSide(color: VendorColors.primaryOrange),
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],

                if (apt.status == AppointmentStatus.confirmed ||
                    apt.status == AppointmentStatus.inProgress) ...[
                  PrimaryButton(
                    text: 'Complete Appointment',
                    onPressed: () {
                      Navigator.of(context)
                          .push(
                            MaterialPageRoute(
                              builder: (context) =>
                                  VendorAppointmentCompletionScreen(
                                    appointmentId: apt.id,
                                  ),
                            ),
                          )
                          .then((_) => setState(() {}));
                    },
                    icon: Icons.verified_outlined,
                  ),
                  const SizedBox(height: 10),
                ],

                const SizedBox(height: 24),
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
