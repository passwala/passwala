import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/form_section.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/vendor_category_card.dart';
import '../../data/models/vendor_registration_draft.dart';
import '../widgets/vendor_registration_progress.dart';
import 'vendor_business_setup_review_screen.dart';

/// SCREEN 19 – SERVICE AREA DEFINITION SCREEN
/// Define geographic delivery zones, service radius, or event operating territory.
class VendorServiceAreaScreen extends StatefulWidget {
  final VendorRegistrationDraft draft;

  const VendorServiceAreaScreen({super.key, required this.draft});

  @override
  State<VendorServiceAreaScreen> createState() =>
      _VendorServiceAreaScreenState();
}

class _VendorServiceAreaScreenState extends State<VendorServiceAreaScreen> {
  // Shop fields
  late bool _deliveryAvailable;
  late bool _storePickupAvailable;
  late int _deliveryRadiusKm;

  // Service fields
  late int _serviceRadiusKm;
  late List<String> _localities;
  late int _maxTravelDistanceKm;
  final TextEditingController _newLocalityController = TextEditingController();

  // Event fields
  late EventCoverageType _eventCoverageType;
  late String _primaryCity;
  late List<String> _coveredCities;
  final TextEditingController _newCityController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _deliveryAvailable = widget.draft.localDeliveryAvailable;
    _storePickupAvailable = widget.draft.storePickupAvailable;
    _deliveryRadiusKm = widget.draft.deliveryRadiusKm;

    _serviceRadiusKm = widget.draft.serviceRadiusKm;
    _localities = List.from(widget.draft.serviceLocalities);
    _maxTravelDistanceKm = widget.draft.maxTravelDistanceKm;

    _eventCoverageType = widget.draft.eventCoverageType;
    _primaryCity = widget.draft.primaryCity.isNotEmpty
        ? widget.draft.primaryCity
        : widget.draft.city;
    _coveredCities = List.from(widget.draft.coveredCities);
  }

  @override
  void dispose() {
    _newLocalityController.dispose();
    _newCityController.dispose();
    super.dispose();
  }

  void _addLocality() {
    final text = _newLocalityController.text.trim();
    if (text.isNotEmpty && !_localities.contains(text)) {
      setState(() {
        _localities.add(text);
        _newLocalityController.clear();
      });
    }
  }

  void _addCity() {
    final text = _newCityController.text.trim();
    if (text.isNotEmpty && !_coveredCities.contains(text)) {
      setState(() {
        _coveredCities.add(text);
        _newCityController.clear();
      });
    }
  }

  void _handleContinue() {
    final updatedDraft = widget.draft.copyWith(
      localDeliveryAvailable: _deliveryAvailable,
      storePickupAvailable: _storePickupAvailable,
      deliveryRadiusKm: _deliveryRadiusKm,
      serviceRadiusKm: _serviceRadiusKm,
      serviceLocalities: _localities,
      maxTravelDistanceKm: _maxTravelDistanceKm,
      eventCoverageType: _eventCoverageType,
      primaryCity: _primaryCity,
      coveredCities: _coveredCities,
    );

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) =>
            VendorBusinessSetupReviewScreen(draft: updatedDraft),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: formPageColor,
        title: const Text('Service Area'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: AppBackground(
        showAmbientGlow: false,
        color: formPageColor,
        child: ResponsiveLayout(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Progress (Step 9 of 10)
              const VendorRegistrationProgress(currentStep: 9),

              const SizedBox(height: 20),

              Text(
                'Where Do You Serve Customers?',
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: VendorColors.primaryText,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Define your operational reach so nearby shoppers and clients can easily discover your business.',
                style: GoogleFonts.poppins(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w400,
                  color: VendorColors.secondaryText,
                ),
              ),

              const SizedBox(height: 20),

              // Dynamic section per vendor type
              if (widget.draft.vendorType == VendorCategoryType.retailShop)
                _buildShopAreaSection()
              else if (widget.draft.vendorType ==
                  VendorCategoryType.localServices)
                _buildServiceAreaSection()
              else
                _buildEventAreaSection(),

              const Spacer(),
              const SizedBox(height: 20),

              // Continue CTA
              PrimaryButton(
                text: 'Continue to Setup Review',
                onPressed: _handleContinue,
              ),

              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  /// Shop / Retail Area Configuration
  Widget _buildShopAreaSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Fulfillment Options
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: VendorColors.border),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.delivery_dining_rounded,
                        color: VendorColors.primaryOrange,
                        size: 22,
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Local Store Delivery',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'Dispatch products to nearby customer homes',
                            style: GoogleFonts.poppins(
                              fontSize: 11.5,
                              color: VendorColors.secondaryText,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Switch(
                    value: _deliveryAvailable,
                    activeThumbColor: VendorColors.primaryOrange,
                    onChanged: (val) =>
                        setState(() => _deliveryAvailable = val),
                  ),
                ],
              ),
              const Divider(height: 20, color: VendorColors.borderSubtle),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.storefront_rounded,
                        color: Color(0xFF059669),
                        size: 22,
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Customer In-Store Pickup',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'Customers collect ordered items at your shop',
                            style: GoogleFonts.poppins(
                              fontSize: 11.5,
                              color: VendorColors.secondaryText,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Switch(
                    value: _storePickupAvailable,
                    activeThumbColor: VendorColors.primaryOrange,
                    onChanged: (val) =>
                        setState(() => _storePickupAvailable = val),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        if (_deliveryAvailable) ...[
          Text(
            'Max Delivery Radius (from your store pin) *',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [2, 5, 10, 15, 20, 25].map((km) {
              final isSelected = _deliveryRadiusKm == km;
              return ChoiceChip(
                label: Text('$km km'),
                selected: isSelected,
                selectedColor: VendorColors.lightOrange,
                backgroundColor: Colors.white,
                side: BorderSide(
                  color: isSelected
                      ? VendorColors.primaryOrange
                      : VendorColors.border,
                  width: isSelected ? 1.6 : 1.0,
                ),
                labelStyle: GoogleFonts.poppins(
                  fontSize: 12.5,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected
                      ? VendorColors.primaryOrange
                      : VendorColors.primaryText,
                ),
                onSelected: (val) {
                  if (val) setState(() => _deliveryRadiusKm = km);
                },
              );
            }).toList(),
          ),
        ],

        const SizedBox(height: 16),

        _buildAreaPreviewCard(
          title: 'Retail Reach Summary',
          detail:
              'Serving customers within $_deliveryRadiusKm km of ${widget.draft.city}. Local delivery & store pickup active.',
        ),
      ],
    );
  }

  /// Home / Local Services Area Configuration
  Widget _buildServiceAreaSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Maximum Service Radius *',
          style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [2, 5, 10, 15, 20, 25, 50].map((km) {
            final isSelected = _serviceRadiusKm == km;
            return ChoiceChip(
              label: Text('$km km'),
              selected: isSelected,
              selectedColor: VendorColors.lightOrange,
              backgroundColor: Colors.white,
              side: BorderSide(
                color: isSelected
                    ? VendorColors.primaryOrange
                    : VendorColors.border,
                width: isSelected ? 1.6 : 1.0,
              ),
              labelStyle: GoogleFonts.poppins(
                fontSize: 12.5,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected
                    ? VendorColors.primaryOrange
                    : VendorColors.primaryText,
              ),
              onSelected: (val) {
                if (val) setState(() => _serviceRadiusKm = km);
              },
            );
          }).toList(),
        ),

        const SizedBox(height: 20),

        Text(
          'Primary Service Localities / Neighborhoods',
          style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),

        // Add locality row
        Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: VendorColors.border),
                ),
                child: TextField(
                  controller: _newLocalityController,
                  style: GoogleFonts.poppins(fontSize: 13.5),
                  decoration: const InputDecoration(
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 11,
                    ),
                    border: InputBorder.none,
                    hintText: 'Add another locality (e.g. Maninagar)',
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              style: IconButton.styleFrom(
                backgroundColor: VendorColors.primaryOrange,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.add, color: Colors.white),
              onPressed: _addLocality,
            ),
          ],
        ),

        const SizedBox(height: 12),

        // Locality chips
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _localities.map((loc) {
            return Chip(
              label: Text(loc),
              backgroundColor: VendorColors.surfaceSubtle,
              deleteIcon: const Icon(Icons.close_rounded, size: 16),
              onDeleted: () {
                setState(() => _localities.remove(loc));
              },
              side: const BorderSide(color: VendorColors.border),
              labelStyle: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            );
          }).toList(),
        ),

        const SizedBox(height: 16),

        _buildAreaPreviewCard(
          title: 'Service Area Summary',
          detail:
              'Available within $_serviceRadiusKm km across ${_localities.length} key localities in ${widget.draft.city}.',
        ),
      ],
    );
  }

  /// Event Organizer Coverage Configuration
  Widget _buildEventAreaSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Event Organizing Scope *',
          style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: EventCoverageType.values.map((type) {
            final isSelected = _eventCoverageType == type;
            return ChoiceChip(
              label: Text(type.label),
              selected: isSelected,
              selectedColor: VendorColors.lightOrange,
              backgroundColor: Colors.white,
              side: BorderSide(
                color: isSelected
                    ? VendorColors.primaryOrange
                    : VendorColors.border,
                width: isSelected ? 1.6 : 1.0,
              ),
              labelStyle: GoogleFonts.poppins(
                fontSize: 12.5,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected
                    ? VendorColors.primaryOrange
                    : VendorColors.primaryText,
              ),
              onSelected: (val) {
                if (val) setState(() => _eventCoverageType = type);
              },
            );
          }).toList(),
        ),

        const SizedBox(height: 20),

        Text(
          'Active Event Host Cities',
          style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),

        // Add city row
        Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: VendorColors.border),
                ),
                child: TextField(
                  controller: _newCityController,
                  style: GoogleFonts.poppins(fontSize: 13.5),
                  decoration: const InputDecoration(
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 11,
                    ),
                    border: InputBorder.none,
                    hintText: 'Add city name (e.g. Rajkot)',
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              style: IconButton.styleFrom(
                backgroundColor: VendorColors.primaryOrange,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.add, color: Colors.white),
              onPressed: _addCity,
            ),
          ],
        ),

        const SizedBox(height: 12),

        // City chips
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _coveredCities.map((city) {
            return Chip(
              label: Text(city),
              backgroundColor: VendorColors.surfaceSubtle,
              deleteIcon: const Icon(Icons.close_rounded, size: 16),
              onDeleted: () {
                setState(() => _coveredCities.remove(city));
              },
              side: const BorderSide(color: VendorColors.border),
              labelStyle: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            );
          }).toList(),
        ),

        const SizedBox(height: 16),

        _buildAreaPreviewCard(
          title: 'Event Operations Scope',
          detail:
              '${_eventCoverageType.label} coverage across ${_coveredCities.join(", ")}.',
        ),
      ],
    );
  }

  Widget _buildAreaPreviewCard({
    required String title,
    required String detail,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: VendorColors.lightOrange.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: VendorColors.primaryOrange.withValues(alpha: 0.25),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.map_rounded,
            color: VendorColors.primaryOrange,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: VendorColors.primaryOrange,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  detail,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: VendorColors.primaryText,
                    height: 1.35,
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
