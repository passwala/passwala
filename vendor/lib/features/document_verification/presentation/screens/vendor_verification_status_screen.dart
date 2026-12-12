import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../vendor_registration/data/models/vendor_registration_draft.dart';
import '../../../dashboard/presentation/screens/vendor_main_dashboard_screen.dart';
import '../widgets/verification_status_timeline.dart';

/// SCREEN 25 – VENDOR VERIFICATION STATUS SCREEN
/// Real-time status hub displaying manual Admin compliance progress, document health, and locked operations.
class VendorVerificationStatusScreen extends StatefulWidget {
  final VendorRegistrationDraft draft;

  const VendorVerificationStatusScreen({
    super.key,
    required this.draft,
  });

  @override
  State<VendorVerificationStatusScreen> createState() =>
      _VendorVerificationStatusScreenState();
}

class _VendorVerificationStatusScreenState
    extends State<VendorVerificationStatusScreen> {
  late VendorVerificationStatus _currentStatus;

  @override
  void initState() {
    super.initState();
    // Default initial status upon completing verification submission
    _currentStatus = widget.draft.verificationStatus != VendorVerificationStatus.draft
        ? widget.draft.verificationStatus
        : VendorVerificationStatus.submitted;
  }

  void _showSupportModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: VendorColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Partner Verification Support',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: VendorColors.primaryText,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Compliance helpdesk assistance will be accessible through the central support portal after backend integration.',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: VendorColors.secondaryText,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: VendorColors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: VendorColors.borderSubtle),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.support_agent_rounded,
                      size: 26,
                      color: VendorColors.primaryOrange,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Support Inquiry Desk',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: VendorColors.primaryText,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Generic contact support placeholder action',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w400,
                              color: VendorColors.secondaryText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                text: 'Contact Support (Placeholder)',
                onPressed: () {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      behavior: SnackBarBehavior.floating,
                      backgroundColor: VendorColors.primaryText,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      content: Text(
                        'Support inquiry logged (Demo Placeholder Action).',
                        style: GoogleFonts.plusJakartaSans(fontSize: 12.5, color: Colors.white),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showDashboardPreviewModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: VendorColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _currentStatus.backgroundColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _currentStatus.icon,
                  size: 34,
                  color: _currentStatus.color,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Dashboard Preview (Read-Only Demo)',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: VendorColors.primaryText,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: _currentStatus.backgroundColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Demo State: ${_currentStatus.label}',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: _currentStatus.color,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'DEMO PREVIEW RESTRICTION: Your business profile for "${widget.draft.businessName}" is restricted to this demonstration preview. Even when Approved is selected in the demo switcher, real vendor operations (customer orders, store catalog publishing, booking appointments, and revenue payouts) remain strictly locked. Actual approval must be granted by the future secure Passwala Admin system.',
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: VendorColors.secondaryText,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                text: 'Open Dashboard (Preview Mode)',
                onPressed: () {
                  Navigator.pop(ctx);
                  final updatedDraft = widget.draft.copyWith(
                    verificationStatus: _currentStatus,
                  );
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => VendorMainDashboardScreen(
                        draft: updatedDraft,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
              PrimaryButton(
                text: 'Dismiss',
                variant: ButtonVariant.secondary,
                onPressed: () => Navigator.pop(ctx),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final businessTitle = widget.draft.businessName.isNotEmpty
        ? widget.draft.businessName
        : 'Your Business';
    final categoryLabel =
        widget.draft.customBusinessCategory ?? widget.draft.businessCategory;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Verification Status'),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline_rounded, size: 22),
            tooltip: 'Contact Support',
            onPressed: _showSupportModal,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: AppBackground(
        showAmbientGlow: false,
        child: ResponsiveLayout(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Main Status Banner Card
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: _currentStatus.backgroundColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _currentStatus.color.withValues(alpha: 0.35),
                    width: 1.4,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(color: _currentStatus.color.withValues(alpha: 0.3)),
                          ),
                          child: Icon(
                            _currentStatus.icon,
                            color: _currentStatus.color,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _currentStatus.label,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: _currentStatus.color,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '$businessTitle • $categoryLabel',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: VendorColors.primaryText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: _currentStatus.color.withValues(alpha: 0.35)),
                          ),
                          child: Text(
                            'DEMO ONLY',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              color: _currentStatus.color,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      _getStatusDescription(_currentStatus),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w400,
                        color: VendorColors.primaryText,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // Interactive Status State Switcher (Demo Feature)
              Row(
                children: [
                  Text(
                    'DEMO PREVIEW: Switch State',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: VendorColors.primaryOrange,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '(Simulation Only)',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: VendorColors.secondaryText,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: VendorVerificationStatus.values.map((status) {
                    final isSelected = _currentStatus == status;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(status.name),
                        selected: isSelected,
                        selectedColor: VendorColors.lightOrange,
                        backgroundColor: Colors.white,
                        side: BorderSide(
                          color: isSelected ? VendorColors.primaryOrange : VendorColors.border,
                        ),
                        labelStyle: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected ? VendorColors.primaryOrange : VendorColors.secondaryText,
                        ),
                        onSelected: (val) {
                          if (val) setState(() => _currentStatus = status);
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 20),

              // Checklist Summary Card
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
                      'Document Health Summary',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: VendorColors.primaryText,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildChecklistItem(
                      'Business Proof',
                      widget.draft.businessProofType,
                      widget.draft.isBusinessProofUploaded,
                    ),
                    const Divider(height: 16, color: VendorColors.borderSubtle),
                    _buildChecklistItem(
                      'Owner Identity Proof',
                      widget.draft.identityProofType,
                      widget.draft.isIdentityProofUploaded,
                    ),
                    const Divider(height: 16, color: VendorColors.borderSubtle),
                    _buildChecklistItem(
                      'Settlement Payout',
                      'Later Setup / Pending Integration',
                      false,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // Verification Stage Timeline
              VerificationStatusTimeline(status: _currentStatus),

              const SizedBox(height: 18),

              // Review Guidance Note
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: VendorColors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: VendorColors.borderSubtle),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.info_outline_rounded, size: 16, color: VendorColors.secondaryText),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Review Guidance: Verification is reviewed after backend integration. Turnaround times depend on document validity. No automated immediate approval is provided.',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w400,
                          color: VendorColors.secondaryText,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),
              const SizedBox(height: 20),

              // Primary CTA: Dashboard Preview
              PrimaryButton(
                text: 'View Dashboard Preview (Locked)',
                onPressed: _showDashboardPreviewModal,
              ),

              const SizedBox(height: 10),

              // Secondary CTA: Contact Compliance
              PrimaryButton(
                text: 'Contact Compliance Desk',
                variant: ButtonVariant.outline,
                onPressed: _showSupportModal,
              ),

              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  String _getStatusDescription(VendorVerificationStatus status) {
    switch (status) {
      case VendorVerificationStatus.draft:
        return 'DEMO ONLY: Document checklist is incomplete. Please attach sample business and identity proofs.';
      case VendorVerificationStatus.submitted:
        return 'DEMO ONLY: Verification package simulated as submitted. Real review will be processed after backend integration.';
      case VendorVerificationStatus.underReview:
        return 'DEMO ONLY: Status simulated as under administrative review.';
      case VendorVerificationStatus.changesRequired:
        return 'DEMO ONLY: Action simulated as requiring document revision or re-attachment.';
      case VendorVerificationStatus.approved:
        return 'DEMO PREVIEW ONLY: Simulated Approved state. Live operations, customer orders, and payouts remain strictly locked until real Admin activation.';
      case VendorVerificationStatus.rejected:
        return 'DEMO ONLY: Status simulated as rejected for demonstration of compliance feedback.';
      case VendorVerificationStatus.suspended:
        return 'DEMO ONLY: Status simulated as suspended for demonstration purposes.';
    }
  }

  Widget _buildChecklistItem(String title, String detail, bool isDone) {
    return Row(
      children: [
        Icon(
          isDone ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
          size: 16,
          color: isDone ? VendorColors.success : VendorColors.secondaryText,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: VendorColors.primaryText,
            ),
          ),
        ),
        Text(
          detail,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: isDone ? VendorColors.success : VendorColors.secondaryText,
          ),
        ),
      ],
    );
  }
}
