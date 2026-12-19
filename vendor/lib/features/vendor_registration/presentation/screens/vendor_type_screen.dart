import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/vendor_category_card.dart';
import '../../data/models/vendor_registration_draft.dart';
import '../widgets/vendor_registration_progress.dart';
import 'business_category_screen.dart';

/// SCREEN 11 – VENDOR TYPE CONFIRMATION SCREEN
/// Confirm or update the primary business archetype before catalog configuration.
class VendorTypeScreen extends StatefulWidget {
  final VendorRegistrationDraft draft;

  const VendorTypeScreen({super.key, required this.draft});

  @override
  State<VendorTypeScreen> createState() => _VendorTypeScreenState();
}

class _VendorTypeScreenState extends State<VendorTypeScreen> {
  late VendorCategoryType _selectedType;

  @override
  void initState() {
    super.initState();
    _selectedType = widget.draft.vendorType;
  }

  void _handleContinue() {
    // Preserve updated type and clear previous category if type changed
    final isTypeChanged = widget.draft.vendorType != _selectedType;
    final updatedDraft = widget.draft.copyWith(
      vendorType: _selectedType,
      businessCategory: isTypeChanged ? '' : widget.draft.businessCategory,
      customBusinessCategory: isTypeChanged
          ? null
          : widget.draft.customBusinessCategory,
    );

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => BusinessCategoryScreen(draft: updatedDraft),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vendor Setup'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: AppBackground(
        showAmbientGlow: true,
        child: ResponsiveLayout(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Registration Progress Bar (Step 1 of 5)
              const VendorRegistrationProgress(currentStep: 1),

              const SizedBox(height: 24),

              Text(
                'What Type of Business Do You Run?',
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: VendorColors.primaryText,
                  letterSpacing: -0.6,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Confirm your business operational model. This determines available store categories, order modes, and booking features.',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: VendorColors.secondaryText,
                  height: 1.45,
                ),
              ),

              const SizedBox(height: 24),

              // Category Selection Cards
              ...VendorCategoryData.allCategories.map(
                (cat) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: VendorCategoryCard(
                    data: cat,
                    isSelected: _selectedType == cat.type,
                    onTap: () {
                      setState(() => _selectedType = cat.type);
                    },
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Administrative Re-verification Notice
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: VendorColors.lightOrange.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: VendorColors.primaryOrange.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.notification_important_rounded,
                      size: 18,
                      color: VendorColors.primaryOrange,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Note: You can freely change your vendor type now. Modifying your core business model after account activation will require administrative re-verification by Passwala.',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: VendorColors.primaryText,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),
              const SizedBox(height: 20),

              // Continue CTA
              PrimaryButton(text: 'Continue', onPressed: _handleContinue),

              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
