import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/state/vendor_account.dart';
import '../../../../core/state/vendor_sync.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../data/models/vendor_appointment_draft.dart';
import '../../data/vendor_appointment_store.dart';

/// SCREEN 53 – ACCEPT / REJECT APPOINTMENT
/// Local preview of vendor appointment acceptance and rejection decision flows.
class VendorAppointmentActionScreen extends StatefulWidget {
  final String appointmentId;

  const VendorAppointmentActionScreen({super.key, required this.appointmentId});

  @override
  State<VendorAppointmentActionScreen> createState() =>
      _VendorAppointmentActionScreenState();
}

class _VendorAppointmentActionScreenState
    extends State<VendorAppointmentActionScreen> {
  AppointmentRejectionReason _selectedReason =
      AppointmentRejectionReason.timeNotAvailable;
  final TextEditingController _notesController = TextEditingController();

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _showConfirmDecisionModal({required bool isAccept}) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(
                isAccept
                    ? Icons.check_circle_outline_rounded
                    : Icons.highlight_off_rounded,
                color: isAccept
                    ? VendorColors.success
                    : const Color(0xFFDC2626),
                size: 22,
              ),
              const SizedBox(width: 8),
              Text(
                isAccept ? 'Accept Booking?' : 'Reject Booking?',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: VendorColors.primaryText,
                ),
              ),
            ],
          ),
          content: Text(
            isAccept
                ? 'This action will mark the appointment as Confirmed. No real SMS or customer push notifications will be sent.'
                : 'This action will mark the appointment as Rejected with reason "${_selectedReason.label}". No customer notifications will be sent.',
            style: GoogleFonts.poppins(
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
                style: GoogleFonts.poppins(color: VendorColors.secondaryText),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                _applyDecision(isAccept: isAccept);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: isAccept
                    ? VendorColors.primaryOrange
                    : const Color(0xFFDC2626),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                isAccept ? 'Confirm Acceptance' : 'Confirm Rejection',
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _applyDecision({required bool isAccept}) async {
    final status = isAccept
        ? AppointmentStatus.confirmed
        : AppointmentStatus.rejected;
    final notes = _notesController.text.trim().isNotEmpty
        ? _notesController.text.trim()
        : null;
    final reason = !isAccept ? _selectedReason.label : null;

    final ok = await runOnServer(
      context,
      () => VendorSync.instance.setOrderStatus(
        widget.appointmentId,
        isAccept ? 'confirmed' : 'cancelled',
        reason: reason,
      ),
    );
    if (!ok || !mounted) return;

    VendorAppointmentStore.instance.updateAppointmentStatus(
      widget.appointmentId,
      status,
      notes: notes,
      reason: reason,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isAccept ? 'Appointment confirmed.' : 'Appointment rejected.',
          style: GoogleFonts.poppins(color: Colors.white),
        ),
        backgroundColor: isAccept
            ? VendorColors.success
            : const Color(0xFFDC2626),
      ),
    );

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final apt = VendorAppointmentStore.instance.findAppointmentById(
      widget.appointmentId,
    );

    if (apt == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Appointment Decision')),
        body: const Center(child: Text('Appointment Unavailable')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Appointment Decision',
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
                        Icons.info_outline_rounded,
                        size: 18,
                        color: VendorColors.secondaryText,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Customers are notified once your business is verified.',
                          style: GoogleFonts.poppins(
                            fontSize: 11.5,
                            color: VendorColors.secondaryText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Appointment Summary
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
                        'Appointment Request',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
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
                      const Divider(
                        height: 18,
                        color: VendorColors.borderSubtle,
                      ),
                      Text(
                        apt.serviceDetails.serviceTitle,
                        style: GoogleFonts.poppins(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: VendorColors.primaryText,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Customer: ${apt.customerDetails.customerName} • ${apt.timeSlot}',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: VendorColors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Accept Action Option Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: VendorColors.success.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.check_circle_outline_rounded,
                            color: VendorColors.success,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Accept Appointment',
                            style: GoogleFonts.poppins(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: VendorColors.primaryText,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Confirm that your technician or service team is available for this booking slot.',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: VendorColors.secondaryText,
                        ),
                      ),
                      const SizedBox(height: 12),
                      PrimaryButton(
                        text: 'Accept Request',
                        onPressed: () =>
                            _showConfirmDecisionModal(isAccept: true),
                        icon: Icons.check_rounded,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Reject Action Option Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFFDC2626).withValues(alpha: 0.3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.highlight_off_rounded,
                            color: Color(0xFFDC2626),
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Decline Appointment',
                            style: GoogleFonts.poppins(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: VendorColors.primaryText,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Select a valid operational reason if you cannot service this client request.',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: VendorColors.secondaryText,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Reason for Declining',
                        style: GoogleFonts.poppins(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: VendorColors.primaryText,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: VendorColors.surfaceSubtle,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: VendorColors.border),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<AppointmentRejectionReason>(
                            value: _selectedReason,
                            isExpanded: true,
                            items: AppointmentRejectionReason.values.map((r) {
                              return DropdownMenuItem(
                                value: r,
                                child: Text(
                                  r.label,
                                  style: GoogleFonts.poppins(fontSize: 12.5),
                                ),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => _selectedReason = val);
                              }
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Optional Vendor Notes',
                        style: GoogleFonts.poppins(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: VendorColors.primaryText,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _notesController,
                        maxLines: 2,
                        decoration: InputDecoration(
                          hintText:
                              'Add internal comments or specific details...',
                          filled: true,
                          fillColor: VendorColors.surfaceSubtle,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: VendorColors.border,
                            ),
                          ),
                          contentPadding: const EdgeInsets.all(12),
                        ),
                        style: GoogleFonts.poppins(fontSize: 12.5),
                      ),
                      const SizedBox(height: 14),
                      OutlinedButton.icon(
                        onPressed: () =>
                            _showConfirmDecisionModal(isAccept: false),
                        icon: const Icon(Icons.close_rounded, size: 16),
                        label: Text(
                          'Decline Request',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFDC2626),
                          side: const BorderSide(color: Color(0xFFDC2626)),
                          minimumSize: const Size.fromHeight(48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ),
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
