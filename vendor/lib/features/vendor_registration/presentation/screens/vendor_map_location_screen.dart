import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../data/models/vendor_registration_draft.dart';
import '../widgets/map_preview_widget.dart';
import '../widgets/vendor_registration_progress.dart';
import 'vendor_working_hours_screen.dart';
import '../../data/city_centres.dart';

/// SCREEN 17 – MAP LOCATION PINPOINT SCREEN
/// Interactive visual map preview allowing precise storefront pin placement.
class VendorMapLocationScreen extends StatefulWidget {
  final VendorRegistrationDraft draft;

  const VendorMapLocationScreen({super.key, required this.draft});

  @override
  State<VendorMapLocationScreen> createState() =>
      _VendorMapLocationScreenState();
}

class _VendorMapLocationScreenState extends State<VendorMapLocationScreen> {
  final TextEditingController _searchLocationController =
      TextEditingController();
  late double _currentLat;
  late double _currentLng;
  late String _pinLocationLabel;
  // Where the pin starts: the saved pin, or the centre of the typed city.
  late double _baseLat;
  late double _baseLng;

  @override
  void initState() {
    super.initState();
    final centre = cityCentre(widget.draft.city);
    final useCentre = !widget.draft.mapLocationConfirmed && centre != null;
    _baseLat = useCentre ? centre.$1 : widget.draft.mapLatitude;
    _baseLng = useCentre ? centre.$2 : widget.draft.mapLongitude;
    _currentLat = _baseLat;
    _currentLng = _baseLng;
    _pinLocationLabel = useCentre
        ? widget.draft.city
        : widget.draft.mapLocationPreviewLabel;
  }

  @override
  void dispose() {
    _searchLocationController.dispose();
    super.dispose();
  }

  void _handlePinMoved(Offset offset) {
    setState(() {
      // Small simulated coordinate delta based on pin offset
      _currentLat = _baseLat + (offset.dy * -0.0001);
      _currentLng = _baseLng + (offset.dx * 0.0001);
      _pinLocationLabel =
          '${widget.draft.areaLocality.isNotEmpty ? widget.draft.areaLocality : "Custom Point"}, ${widget.draft.city}';
    });
  }

  void _handleConfirmLocation() {
    final updatedDraft = widget.draft.copyWith(
      mapLatitude: _currentLat,
      mapLongitude: _currentLng,
      mapLocationConfirmed: true,
      mapLocationPreviewLabel: _pinLocationLabel,
    );

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => VendorWorkingHoursScreen(draft: updatedDraft),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final addressSummary = widget.draft.buildingName.isNotEmpty
        ? '${widget.draft.buildingName}, ${widget.draft.areaLocality}'
        : 'Registered Business Address';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Map Pinpoint'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: AppBackground(
        showAmbientGlow: false,
        child: ResponsiveLayout(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Progress (Step 7 of 10)
              const VendorRegistrationProgress(currentStep: 7),

              const SizedBox(height: 20),

              Text(
                'Pinpoint Your Business Location',
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: VendorColors.primaryText,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Help customers identify your exact business location more easily on Passwala maps.',
                style: GoogleFonts.poppins(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w400,
                  color: VendorColors.secondaryText,
                ),
              ),

              const SizedBox(height: 18),

              // Search Location Field
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: VendorColors.border, width: 1.2),
                ),
                child: TextField(
                  controller: _searchLocationController,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    border: InputBorder.none,
                    hintText: 'Search landmark or street name...',
                    hintStyle: GoogleFonts.poppins(
                      fontSize: 13,
                      color: VendorColors.tertiaryText,
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      size: 20,
                      color: VendorColors.secondaryText,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Interactive Map Preview
              MapPreviewWidget(
                latitude: _currentLat,
                longitude: _currentLng,
                addressSummary: addressSummary,
                onPinMoved: _handlePinMoved,
              ),

              const SizedBox(height: 16),

              // Location Summary Card
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: VendorColors.border, width: 1.2),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(
                        color: VendorColors.lightOrange,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.pin_drop_rounded,
                        color: VendorColors.primaryOrange,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _pinLocationLabel,
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: VendorColors.primaryText,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            widget.draft.fullAddress.isNotEmpty
                                ? widget.draft.fullAddress
                                : '${widget.draft.city}, ${widget.draft.state} - ${widget.draft.pinCode}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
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

              const SizedBox(height: 12),

              // Accuracy Note
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    size: 14,
                    color: VendorColors.tertiaryText,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Drag the pin to your exact shop location.',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w400,
                        color: VendorColors.secondaryText,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),

              const Spacer(),
              const SizedBox(height: 20),

              // Confirm CTA
              PrimaryButton(
                text: 'Confirm Location',
                onPressed: _handleConfirmLocation,
              ),

              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
