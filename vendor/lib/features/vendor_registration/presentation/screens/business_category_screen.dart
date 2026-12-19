import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/vendor_category_card.dart';
import '../../data/models/vendor_registration_draft.dart';
import '../widgets/business_category_card.dart';
import '../widgets/vendor_registration_progress.dart';
import 'vendor_owner_details_screen.dart';

/// SCREEN 12 – BUSINESS CATEGORY SCREEN
/// Dynamic category selection specifically filtered to the chosen vendor archetype.
class BusinessCategoryScreen extends StatefulWidget {
  final VendorRegistrationDraft draft;

  const BusinessCategoryScreen({super.key, required this.draft});

  @override
  State<BusinessCategoryScreen> createState() => _BusinessCategoryScreenState();
}

class _BusinessCategoryScreenState extends State<BusinessCategoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _customCategoryController =
      TextEditingController();

  late String _selectedCategory;
  String? _customCategoryError;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.draft.businessCategory;
    if (widget.draft.customBusinessCategory != null) {
      _customCategoryController.text = widget.draft.customBusinessCategory!;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _customCategoryController.dispose();
    super.dispose();
  }

  List<BusinessCategoryItem> _getCategoriesForType(VendorCategoryType type) {
    switch (type) {
      case VendorCategoryType.retailShop:
        return const [
          BusinessCategoryItem(
            title: 'Grocery & Supermarket',
            icon: Icons.shopping_basket_rounded,
          ),
          BusinessCategoryItem(
            title: 'Fashion & Clothing',
            icon: Icons.checkroom_rounded,
          ),
          BusinessCategoryItem(
            title: 'Electronics',
            icon: Icons.devices_other_rounded,
          ),
          BusinessCategoryItem(
            title: 'Mobile & Accessories',
            icon: Icons.smartphone_rounded,
          ),
          BusinessCategoryItem(
            title: 'Beauty & Cosmetics',
            icon: Icons.spa_rounded,
          ),
          BusinessCategoryItem(
            title: 'Pharmacy & Wellness',
            icon: Icons.local_pharmacy_rounded,
          ),
          BusinessCategoryItem(
            title: 'Home & Furniture',
            icon: Icons.chair_rounded,
          ),
          BusinessCategoryItem(
            title: 'Food & Bakery',
            icon: Icons.bakery_dining_rounded,
          ),
          BusinessCategoryItem(
            title: 'Sports & Fitness',
            icon: Icons.fitness_center_rounded,
          ),
          BusinessCategoryItem(
            title: 'Other Retail',
            icon: Icons.store_rounded,
          ),
        ];

      case VendorCategoryType.localServices:
        return const [
          BusinessCategoryItem(
            title: 'Plumbing Services',
            icon: Icons.plumbing_rounded,
          ),
          BusinessCategoryItem(
            title: 'Electrician & Wiring',
            icon: Icons.electrical_services_rounded,
          ),
          BusinessCategoryItem(
            title: 'Cleaning Services',
            icon: Icons.cleaning_services_rounded,
          ),
          BusinessCategoryItem(
            title: 'AC Repair & Service',
            icon: Icons.ac_unit_rounded,
          ),
          BusinessCategoryItem(
            title: 'Painting & Polishing',
            icon: Icons.format_paint_rounded,
          ),
          BusinessCategoryItem(
            title: 'Carpentry & Woodwork',
            icon: Icons.handyman_rounded,
          ),
          BusinessCategoryItem(
            title: 'Home Appliance Repair',
            icon: Icons.home_repair_service_rounded,
          ),
          BusinessCategoryItem(
            title: 'Pest Control',
            icon: Icons.pest_control_rounded,
          ),
          BusinessCategoryItem(
            title: 'Salon & Personal Care',
            icon: Icons.face_retouching_natural_rounded,
          ),
          BusinessCategoryItem(
            title: 'Other Local Services',
            icon: Icons.build_rounded,
          ),
        ];

      case VendorCategoryType.eventOrganizer:
        return const [
          BusinessCategoryItem(
            title: 'Concerts & Live Music',
            icon: Icons.music_note_rounded,
          ),
          BusinessCategoryItem(
            title: 'Cultural & Folk Events',
            icon: Icons.theater_comedy_rounded,
          ),
          BusinessCategoryItem(
            title: 'Workshops & Seminars',
            icon: Icons.psychology_rounded,
          ),
          BusinessCategoryItem(
            title: 'Sports Events & Tournaments',
            icon: Icons.sports_soccer_rounded,
          ),
          BusinessCategoryItem(
            title: 'Exhibitions & Expos',
            icon: Icons.museum_rounded,
          ),
          BusinessCategoryItem(
            title: 'Educational Meets',
            icon: Icons.school_rounded,
          ),
          BusinessCategoryItem(
            title: 'Stand-up & Comedy Shows',
            icon: Icons.sentiment_very_satisfied_rounded,
          ),
          BusinessCategoryItem(
            title: 'Festivals & Carnivals',
            icon: Icons.celebration_rounded,
          ),
          BusinessCategoryItem(
            title: 'Community Gatherings',
            icon: Icons.groups_rounded,
          ),
          BusinessCategoryItem(
            title: 'Other Events',
            icon: Icons.event_available_rounded,
          ),
        ];
    }
  }

  bool _isOtherCategory(String cat) {
    return cat == 'Other Retail' ||
        cat == 'Other Local Services' ||
        cat == 'Other Events';
  }

  void _handleContinue() {
    if (_selectedCategory.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: VendorColors.primaryText,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          content: Text(
            'Please select a category for your business',
            style: GoogleFonts.poppins(fontSize: 13, color: Colors.white),
          ),
        ),
      );
      return;
    }

    if (_isOtherCategory(_selectedCategory)) {
      final custom = _customCategoryController.text.trim();
      if (custom.isEmpty) {
        setState(
          () => _customCategoryError = 'Please specify your custom category',
        );
        return;
      }
    }

    final updatedDraft = widget.draft.copyWith(
      businessCategory: _selectedCategory,
      customBusinessCategory: _isOtherCategory(_selectedCategory)
          ? _customCategoryController.text.trim()
          : null,
    );

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => VendorOwnerDetailsScreen(draft: updatedDraft),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final allCategories = _getCategoriesForType(widget.draft.vendorType);
    final filteredCategories = allCategories
        .where(
          (cat) => cat.title.toLowerCase().contains(_searchQuery.toLowerCase()),
        )
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Business Category'),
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
              // Progress (Step 2 of 5)
              const VendorRegistrationProgress(currentStep: 2),

              const SizedBox(height: 20),

              Text(
                'Choose Your Business Category',
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: VendorColors.primaryText,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Select the primary category that best matches your customer offerings.',
                style: GoogleFonts.poppins(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w400,
                  color: VendorColors.secondaryText,
                ),
              ),

              const SizedBox(height: 18),

              // Search Bar
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: VendorColors.border, width: 1.2),
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() => _searchQuery = val),
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: VendorColors.primaryText,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    border: InputBorder.none,
                    hintText: 'Search categories...',
                    hintStyle: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: VendorColors.tertiaryText,
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      size: 20,
                      color: VendorColors.secondaryText,
                    ),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Category List
              Expanded(
                child: filteredCategories.isEmpty
                    ? Center(
                        child: Text(
                          'No categories found matching "$_searchQuery"',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: VendorColors.secondaryText,
                          ),
                        ),
                      )
                    : ListView.separated(
                        itemCount: filteredCategories.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final item = filteredCategories[index];
                          final isSelected = _selectedCategory == item.title;
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              BusinessCategoryCard(
                                item: item,
                                isSelected: isSelected,
                                onTap: () {
                                  setState(() {
                                    _selectedCategory = item.title;
                                    _customCategoryError = null;
                                  });
                                },
                              ),
                              // If "Other" selected, show custom category input right below
                              if (isSelected &&
                                  _isOtherCategory(item.title)) ...[
                                const SizedBox(height: 10),
                                Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: _customCategoryError != null
                                          ? const Color(0xFFDC2626)
                                          : VendorColors.primaryOrange
                                                .withValues(alpha: 0.5),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Specify Custom Category Name *',
                                        style: GoogleFonts.poppins(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: VendorColors.primaryText,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      TextField(
                                        controller: _customCategoryController,
                                        onChanged: (_) {
                                          if (_customCategoryError != null) {
                                            setState(
                                              () => _customCategoryError = null,
                                            );
                                          }
                                        },
                                        style: GoogleFonts.poppins(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                        ),
                                        decoration: InputDecoration(
                                          isDense: true,
                                          hintText:
                                              'e.g. Handmade Crafts, Solar Repair',
                                          hintStyle: GoogleFonts.poppins(
                                            fontSize: 13,
                                            color: VendorColors.tertiaryText,
                                          ),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                            borderSide: const BorderSide(
                                              color: VendorColors.border,
                                            ),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                            borderSide: const BorderSide(
                                              color: VendorColors.primaryOrange,
                                              width: 1.6,
                                            ),
                                          ),
                                        ),
                                      ),
                                      if (_customCategoryError != null) ...[
                                        const SizedBox(height: 4),
                                        Text(
                                          _customCategoryError!,
                                          style: GoogleFonts.poppins(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w500,
                                            color: const Color(0xFFDC2626),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          );
                        },
                      ),
              ),

              const SizedBox(height: 16),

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
