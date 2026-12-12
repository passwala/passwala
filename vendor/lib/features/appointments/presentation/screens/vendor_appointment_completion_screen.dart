import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../data/vendor_appointment_store.dart';

/// SCREEN 55 – APPOINTMENT COMPLETION
/// Preview workflow for closing out and signing off a completed local service visit.
class VendorAppointmentCompletionScreen extends StatefulWidget {
  final String appointmentId;

  const VendorAppointmentCompletionScreen({
    super.key,
    required this.appointmentId,
  });

  @override
  State<VendorAppointmentCompletionScreen> createState() =>
      _VendorAppointmentCompletionScreenState();
}

class _VendorAppointmentCompletionScreenState
    extends State<VendorAppointmentCompletionScreen> {
  bool _taskScopeCompleted = true;
  bool _worksiteCleaned = true;
  bool _clientInspected = false;

  final TextEditingController _notesController = TextEditingController();
  final TextEditingController _remarksController = TextEditingController();

  @override
  void dispose() {
    _notesController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  void _showConfirmModal() {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            'Mark Completed (Preview)?',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: VendorColors.primaryText,
            ),
          ),
          content: Text(
            'This action closes out the appointment in local preview mode. No customer receipt or live bank payout settlements will be generated.',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12.5,
              color: VendorColors.secondaryText,
              height: 1.4,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(
                'Cancel',
                style: GoogleFonts.plusJakartaSans(color: VendorColors.secondaryText),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                _applyCompletion();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: VendorColors.success,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Confirm Completion'),
            ),
          ],
        );
      },
    );
  }

  void _applyCompletion() {
    VendorAppointmentStore.instance.completeAppointment(
      widget.appointmentId,
      completionNotes: _notesController.text.trim().isNotEmpty
          ? _notesController.text.trim()
          : 'Service marked complete in local draft mode.',
      vendorRemarks: _remarksController.text.trim().isNotEmpty
          ? _remarksController.text.trim()
          : null,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Appointment marked completed in local preview mode.',
          style: GoogleFonts.plusJakartaSans(color: Colors.white),
        ),
        backgroundColor: VendorColors.success,
      ),
    );

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final apt = VendorAppointmentStore.instance.findAppointmentById(widget.appointmentId);

    if (apt == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Complete Appointment')),
        body: const Center(child: Text('Appointment Unavailable')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Complete Appointment',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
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
                // Local Preview Banner
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: VendorColors.surfaceSubtle,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: VendorColors.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.check_circle_outline_rounded,
                        size: 18,
                        color: VendorColors.secondaryText,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Local Completion Preview • No customer notifications, rating prompts, or payment settlements will be triggered.',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11.5,
                            color: VendorColors.secondaryText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Appointment & Service Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: VendorColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Appointment Reference',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          color: VendorColors.secondaryText,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        apt.appointmentReference,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: VendorColors.primaryText,
                        ),
                      ),
                      const Divider(height: 18, color: VendorColors.borderSubtle),
                      Text(
                        apt.serviceDetails.serviceTitle,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: VendorColors.primaryText,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Customer: ${apt.customerDetails.customerName} • ${apt.customerDetails.serviceAddress}',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          color: VendorColors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // Procedural Completion Checklist
                Text(
                  'Service Completion Checklist',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: VendorColors.primaryText,
                  ),
                ),
                const SizedBox(height: 8),

                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: VendorColors.border),
                  ),
                  child: Column(
                    children: [
                      CheckboxListTile(
                        value: _taskScopeCompleted,
                        onChanged: (val) => setState(() => _taskScopeCompleted = val ?? false),
                        activeColor: VendorColors.primaryOrange,
                        title: Text(
                          'Agreed scope of service work completed',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: VendorColors.primaryText,
                          ),
                        ),
                        subtitle: Text(
                          'All tasks described in the booking have been finished.',
                          style: GoogleFonts.plusJakartaSans(fontSize: 11, color: VendorColors.secondaryText),
                        ),
                      ),
                      const Divider(height: 1, color: VendorColors.borderSubtle),
                      CheckboxListTile(
                        value: _worksiteCleaned,
                        onChanged: (val) => setState(() => _worksiteCleaned = val ?? false),
                        activeColor: VendorColors.primaryOrange,
                        title: Text(
                          'Work area cleaned and tools cleared',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: VendorColors.primaryText,
                          ),
                        ),
                        subtitle: Text(
                          'Customer premises left orderly and safe.',
                          style: GoogleFonts.plusJakartaSans(fontSize: 11, color: VendorColors.secondaryText),
                        ),
                      ),
                      const Divider(height: 1, color: VendorColors.borderSubtle),
                      CheckboxListTile(
                        value: _clientInspected,
                        onChanged: (val) => setState(() => _clientInspected = val ?? false),
                        activeColor: VendorColors.primaryOrange,
                        title: Text(
                          'Client inspected the delivered service',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: VendorColors.primaryText,
                          ),
                        ),
                        subtitle: Text(
                          'Client verified the quality of service provided.',
                          style: GoogleFonts.plusJakartaSans(fontSize: 11, color: VendorColors.secondaryText),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // Work Completion Notes
                Text(
                  'Work Completion Notes',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: VendorColors.primaryText,
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _notesController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    hintText: 'e.g. Completed AC cleaning and replaced standard filter...',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: VendorColors.border),
                    ),
                    contentPadding: const EdgeInsets.all(12),
                  ),
                  style: GoogleFonts.plusJakartaSans(fontSize: 13),
                ),

                const SizedBox(height: 18),

                // Optional Vendor Remarks
                Text(
                  'Optional Vendor Remarks',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: VendorColors.primaryText,
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _remarksController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    hintText: 'Internal technician sign-off or follow-up recommendation...',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: VendorColors.border),
                    ),
                    contentPadding: const EdgeInsets.all(12),
                  ),
                  style: GoogleFonts.plusJakartaSans(fontSize: 13),
                ),

                const SizedBox(height: 24),

                // Complete Appointment CTA
                PrimaryButton(
                  text: 'Mark as Completed (Preview)',
                  onPressed: _showConfirmModal,
                  icon: Icons.verified_outlined,
                ),

                const SizedBox(height: 28),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
