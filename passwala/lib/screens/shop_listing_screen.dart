import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../widgets/passwala_nav_tab.dart';
import 'bookings_screen.dart';
import 'explore_screen.dart';
import 'home_screen.dart';
import 'nearby_shops_screen.dart';
import 'profile_screen.dart';
import 'shop_categories_screen.dart';
import 'shop_details_screen.dart';

/// Passwala – Screen 15: Shop Listing Screen
///
/// Features:
/// 1. Header Section:
///    - Back navigation button
///    - Passwala branding (P logo)
///    - Dynamic title (e.g. "Grocery Shops", "Restaurants", "Fashion Shops", or "Shops")
///    - Subtitle: "Find the right shop near you."
///    - Location selector & Notification icon
/// 2. Search Bar:
///    - Placeholder: "Search shops..."
///    - Search icon, text input & dynamic clear-text button
///    - Frontend search-ready structure without fabricated results
/// 3. Category Filter Chips:
///    - Horizontally scrollable chips: All, Grocery, Restaurants, Fashion,
///      Electronics, Pharmacy, Bakery, Beauty, Stationery, Hardware, Other Shops
///    - Selected category highlighted in Passwala orange (#FF6B00)
///    - Preserves category navigation from Screen 14
/// 4. Sort and Filter Toolbar:
///    - Filter button (opens filter bottom sheet)
///    - Sort By button (opens sorting bottom sheet)
///    - Open Now & Nearest selectable UI filter chips
/// 5. Results Header:
///    - Title: "Available Shops"
///    - Dynamic count only displayed when real data exists (no fabricated counts)
/// 6. Reusable Shop Cards:
///    - Reuses ShopCard from Screen 13
///    - Displays image, name, category, address, distance, rating, open status, favourite icon
/// 7. Shop Filter Bottom Sheet:
///    - Category selection, Distance preference, Rating preference, Open Now toggle,
///      Reset & Apply Filters buttons
/// 8. Sort Bottom Sheet:
///    - Options: Recommended, Nearest First, Top Rated, Name: A to Z
/// 9. Premium Empty State:
///    - Heading: "No Shops Found Yet"
///    - Description: "We're preparing local shops for your neighbourhood. Please check again soon."
///    - Custom vector storefront illustration
///    - "Clear Filters" & "Explore Categories" (routes to Screen 14) buttons
/// 10. Bottom Navigation:
///    - 4 tabs: Home, Explore (active), Bookings, Profile
/// 11. Responsive Layout:
///    - Mobile edge-to-edge + desktop mockup wrapper (> 600px)

class ShopListingScreen extends StatefulWidget {
  final String? initialCategory;
  final String? initialLocation;
  final VoidCallback? onHomeTap;
  final VoidCallback? onExploreTap;
  final VoidCallback? onBookingsTap;
  final VoidCallback? onProfileTap;

  const ShopListingScreen({
    super.key,
    this.initialCategory,
    this.initialLocation,
    this.onHomeTap,
    this.onExploreTap,
    this.onBookingsTap,
    this.onProfileTap,
  });

  @override
  State<ShopListingScreen> createState() => _ShopListingScreenState();
}

class _ShopListingScreenState extends State<ShopListingScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();

  late String _selectedLocation;
  late String _selectedCategory;
  final int _selectedNavIndex = 1; // 1 = Explore tab active

  // Filter toolbar state
  bool _filterOpenNow = false;
  bool _filterNearest = false;
  String _selectedSort = 'Recommended';
  String _filterDistanceRange = 'Any Distance';
  String _filterRatingPref = 'Any Rating';

  // 11 Category filter options (Step 6)
  final List<String> _categoryFilters = const [
    'All',
    'Grocery',
    'Restaurants',
    'Fashion',
    'Electronics',
    'Pharmacy',
    'Bakery',
    'Beauty',
    'Stationery',
    'Hardware',
    'Other Shops',
  ];

  // Sorting options (Step 11)
  final List<String> _sortOptions = const [
    'Recommended',
    'Nearest First',
    'Top Rated',
    'Name: A to Z',
  ];

  /// Backend shop items list.
  /// Strictly empty until real backend/API data is connected.
  /// Per STEP 1 & 12: Do not display fabricated shops, ratings, or distances.
  final List<ShopItem> _shops = [];

  @override
  void initState() {
    super.initState();
    _selectedLocation = widget.initialLocation?.trim().isNotEmpty == true
        ? widget.initialLocation!
        : 'Select your location';

    // Normalize initial category
    if (widget.initialCategory != null &&
        widget.initialCategory!.trim().isNotEmpty) {
      final match = _categoryFilters.firstWhere(
        (c) => c.toLowerCase() == widget.initialCategory!.toLowerCase(),
        orElse: () => 'All',
      );
      _selectedCategory = match;
    } else {
      _selectedCategory = 'All';
    }

    _searchController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // ==========================================
  // DYNAMIC HEADER TITLE
  // ==========================================

  String _computeTitle() {
    if (_selectedCategory == 'All') {
      return 'Shops';
    }
    if (_selectedCategory == 'Restaurants' ||
        _selectedCategory == 'Other Shops') {
      return _selectedCategory;
    }
    return '$_selectedCategory Shops';
  }

  // ==========================================
  // NAVIGATION HANDLERS (BOTTOM NAV & POP)
  // ==========================================

  void _navigateToHome() {
    if (widget.onHomeTap != null) {
      widget.onHomeTap!();
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    } else {
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => const HomeScreen()));
    }
  }

  void _navigateToExplore() {
    if (widget.onExploreTap != null) {
      widget.onExploreTap!();
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => ExploreScreen(initialLocation: _selectedLocation),
        ),
      );
    }
  }

  void _navigateToBookings() {
    if (widget.onBookingsTap != null) {
      widget.onBookingsTap!();
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const BookingsScreen()),
      );
    }
  }

  void _navigateToProfile() {
    if (widget.onProfileTap != null) {
      widget.onProfileTap!();
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const ProfileScreen()),
      );
    }
  }

  void _handleNavTap(int index) {
    if (index == 0) {
      _navigateToHome();
      return;
    }
    if (index == 1) {
      _navigateToExplore();
      return;
    }
    if (index == 2) {
      _navigateToBookings();
      return;
    }
    if (index == 3) {
      _navigateToProfile();
      return;
    }
  }

  // ==========================================
  // BUILD METHOD (RESPONSIVE WRAPPER)
  // ==========================================

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final isDesktop = mediaQuery.size.width > 600;

    final content = Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          controller: _scrollController,
          physics: const ClampingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),

              // STEP 4: Header Section
              _buildHeader(),

              const SizedBox(height: 16),

              // STEP 5: Search Bar
              _buildSearchBar(),

              const SizedBox(height: 16),

              // STEP 6: Category Filter Chips
              _buildCategoryChips(),

              const SizedBox(height: 14),

              // STEP 7: Sort and Filter Toolbar
              _buildFilterToolbar(),

              const SizedBox(height: 22),

              // STEP 8: Results Header
              _buildResultsHeader(),

              const SizedBox(height: 16),

              // STEP 9 & 12: Shop Listing Area or Empty State
              _buildShopListingContent(),

              const SizedBox(height: 28),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );

    if (!isDesktop) {
      return content;
    }

    // Centered mobile mock frame on desktop screens (> 600px)
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Center(
        child: Container(
          width: 410,
          height: 870,
          margin: const EdgeInsets.symmetric(vertical: 24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(38),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 36,
                offset: const Offset(0, 16),
              ),
            ],
            border: Border.all(color: const Color(0xFFEDEDED), width: 8),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(30),
            child: content,
          ),
        ),
      ),
    );
  }

  // ==========================================
  // STEP 4: HEADER SECTION
  // ==========================================

  Widget _buildHeader() {
    final hasSelectedLocation = _selectedLocation != 'Select your location';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Navigation row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    if (Navigator.of(context).canPop()) {
                      Navigator.of(context).pop();
                    } else {
                      _navigateToHome();
                    }
                  },
                  child: Container(
                    width: 40,
                    height: 40,
                    margin: const EdgeInsets.only(right: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFAFAFA),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFEDEDED)),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.arrow_back_rounded,
                        color: AppColors.textPrimary,
                        size: 20,
                      ),
                    ),
                  ),
                ),

                // Passwala Brand Mark (P logo)
                Image.asset(
                  'assets/images/passwala_p_logo.png',
                  width: 36,
                  height: 38,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.primary, AppColors.secondary],
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Center(
                      child: Text(
                        'P',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 20,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'PASSWALA',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.8,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),

            // Notification icon
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFFFAFAFA),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFEDEDED)),
              ),
              child: const Center(
                child: Icon(
                  Icons.notifications_none_rounded,
                  color: AppColors.textPrimary,
                  size: 20,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // Dynamic Title & Subtitle
        Text(
          _computeTitle(),
          style: GoogleFonts.poppins(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Find the right shop near you.',
          style: GoogleFonts.poppins(
            fontSize: 13.5,
            color: AppColors.textSecondary,
          ),
        ),

        const SizedBox(height: 12),

        // Location Selector Badge
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _showLocationDialog,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFFAFAFA),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFEDEDED)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.location_on_rounded,
                  size: 16,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    _selectedLocation,
                    style: GoogleFonts.poppins(
                      fontSize: 12.5,
                      fontWeight: hasSelectedLocation
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: hasSelectedLocation
                          ? AppColors.textPrimary
                          : AppColors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 18,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // STEP 5: SEARCH BAR
  // ==========================================

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFA),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _searchFocusNode.hasFocus
              ? AppColors.primary
              : const Color(0xFFEDEDED),
          width: _searchFocusNode.hasFocus ? 1.5 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        focusNode: _searchFocusNode,
        style: GoogleFonts.poppins(
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
        decoration: InputDecoration(
          hintText: 'Search shops...',
          hintStyle: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w400,
            color: AppColors.textMuted,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: AppColors.primary,
            size: 21,
          ),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(
                    Icons.close_rounded,
                    color: AppColors.textMuted,
                    size: 18,
                  ),
                  onPressed: () {
                    _searchController.clear();
                    FocusScope.of(context).unfocus();
                  },
                )
              : null,
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 14,
          ),
        ),
      ),
    );
  }

  // ==========================================
  // STEP 6: CATEGORY FILTER CHIPS
  // ==========================================

  Widget _buildCategoryChips() {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _categoryFilters.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final cat = _categoryFilters[index];
          final isSelected = _selectedCategory == cat;

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              setState(() => _selectedCategory = cat);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : const Color(0xFFFAFAFA),
                borderRadius: BorderRadius.circular(19),
                border: Border.all(
                  color: isSelected
                      ? AppColors.primary
                      : const Color(0xFFEDEDED),
                  width: 1.0,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.2),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: Center(
                child: Text(
                  cat,
                  style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                    color: isSelected ? Colors.white : AppColors.textPrimary,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ==========================================
  // STEP 7: SORT AND FILTER TOOLBAR
  // ==========================================

  Widget _buildFilterToolbar() {
    final hasActiveFilter =
        _filterOpenNow ||
        _filterNearest ||
        _selectedSort != 'Recommended' ||
        _filterDistanceRange != 'Any Distance' ||
        _filterRatingPref != 'Any Rating';

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: [
          // Filter Button
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _showFilterBottomSheet,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: hasActiveFilter ? AppColors.lightOrange : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: hasActiveFilter
                      ? AppColors.primary
                      : const Color(0xFFEDEDED),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.tune_rounded,
                    size: 16,
                    color: hasActiveFilter
                        ? AppColors.primary
                        : AppColors.textPrimary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Filter',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: hasActiveFilter
                          ? AppColors.primary
                          : AppColors.textPrimary,
                    ),
                  ),
                  if (hasActiveFilter) ...[
                    const SizedBox(width: 5),
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),

          // Sort By Button
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _showSortBottomSheet,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: _selectedSort != 'Recommended'
                    ? AppColors.lightOrange
                    : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: _selectedSort != 'Recommended'
                      ? AppColors.primary
                      : const Color(0xFFEDEDED),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.swap_vert_rounded,
                    size: 16,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    _selectedSort == 'Recommended' ? 'Sort By' : _selectedSort,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: _selectedSort != 'Recommended'
                          ? AppColors.primary
                          : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 3),
                  const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 16,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),

          // Open Now Toggle Pill
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              setState(() => _filterOpenNow = !_filterOpenNow);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: _filterOpenNow ? const Color(0xFFECFDF5) : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: _filterOpenNow
                      ? const Color(0xFF10B981)
                      : const Color(0xFFEDEDED),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    margin: const EdgeInsets.only(right: 6),
                    decoration: BoxDecoration(
                      color: _filterOpenNow
                          ? const Color(0xFF10B981)
                          : const Color(0xFF9E9E9E),
                      shape: BoxShape.circle,
                    ),
                  ),
                  Text(
                    'Open Now',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: _filterOpenNow
                          ? const Color(0xFF065F46)
                          : AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),

          // Nearest Toggle Pill
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              setState(() => _filterNearest = !_filterNearest);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: _filterNearest ? AppColors.lightOrange : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: _filterNearest
                      ? AppColors.primary
                      : const Color(0xFFEDEDED),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.near_me_rounded,
                    size: 13,
                    color: _filterNearest
                        ? AppColors.primary
                        : AppColors.textSecondary,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    'Nearest',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: _filterNearest
                          ? AppColors.primary
                          : AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // STEP 8: RESULTS HEADER
  // ==========================================

  Widget _buildResultsHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Available Shops',
          style: GoogleFonts.poppins(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        // Real shop count only when actual data exists (Step 8)
        if (_shops.isNotEmpty)
          Text(
            '${_shops.length} Shops',
            style: GoogleFonts.poppins(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
          ),
      ],
    );
  }

  // ==========================================
  // STEP 9 & 12: SHOP LISTING & EMPTY STATE
  // ==========================================

  Widget _buildShopListingContent() {
    if (_shops.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _shops.length,
      separatorBuilder: (context, index) => const SizedBox(height: 14),
      itemBuilder: (context, index) {
        final shop = _shops[index];
        return ShopCard(
          shop: shop,
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ShopDetailsScreen(
                  shop: shop,
                  onHomeTap: widget.onHomeTap,
                  onExploreTap: widget.onExploreTap,
                  onBookingsTap: widget.onBookingsTap,
                  onProfileTap: widget.onProfileTap,
                ),
              ),
            );
          },
        );
      },
    );
  }

  // ==========================================
  // STEP 12: PREMIUM EMPTY STATE
  // ==========================================

  Widget _buildEmptyState() {
    final hasActiveFilter =
        _filterOpenNow ||
        _filterNearest ||
        _selectedSort != 'Recommended' ||
        _selectedCategory != 'All' ||
        _searchController.text.isNotEmpty;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 34),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFA),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFEDEDED)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Storefront vector illustration
          SizedBox(
            width: 140,
            height: 120,
            child: CustomPaint(
              painter: _StorefrontListingIllustrationPainter(),
            ),
          ),
          const SizedBox(height: 20),

          // Heading
          Text(
            'No Shops Found Yet',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),

          // Description
          Text(
            "We're preparing local shops for your neighbourhood. Please check again soon.",
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: AppColors.textSecondary,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 22),

          // Action Buttons
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: [
              if (hasActiveFilter)
                OutlinedButton.icon(
                  onPressed: () {
                    setState(() {
                      _selectedCategory = 'All';
                      _filterOpenNow = false;
                      _filterNearest = false;
                      _selectedSort = 'Recommended';
                      _filterDistanceRange = 'Any Distance';
                      _filterRatingPref = 'Any Rating';
                      _searchController.clear();
                    });
                  },
                  icon: const Icon(Icons.refresh_rounded, size: 16),
                  label: Text(
                    'Clear Filters',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textPrimary,
                    side: const BorderSide(color: Color(0xFFEDEDED)),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ShopCategoriesScreen(
                        initialLocation: _selectedLocation,
                        onHomeTap: widget.onHomeTap,
                        onExploreTap: widget.onExploreTap,
                        onBookingsTap: widget.onBookingsTap,
                        onProfileTap: widget.onProfileTap,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.grid_view_rounded, size: 16),
                label: Text(
                  'Explore Categories',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==========================================
  // STEP 10: SHOP FILTER BOTTOM SHEET
  // ==========================================

  void _showFilterBottomSheet() {
    String tempCategory = _selectedCategory;
    String tempDistance = _filterDistanceRange;
    String tempRating = _filterRatingPref;
    bool tempOpenNow = _filterOpenNow;

    final distanceOptions = [
      'Within 2 km',
      'Within 5 km',
      'Within 10 km',
      'Any Distance',
    ];
    final ratingOptions = [
      '4.5+ Stars',
      '4.0+ Stars',
      '3.5+ Stars',
      'Any Rating',
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.85,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 12),
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEDEDED),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Header with Reset
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Filter Shops',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            setSheetState(() {
                              tempCategory = 'All';
                              tempDistance = 'Any Distance';
                              tempRating = 'Any Rating';
                              tempOpenNow = false;
                            });
                          },
                          child: Text(
                            'Reset',
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),
                  const Divider(height: 1, color: Color(0xFFEDEDED)),

                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Category Selection
                          Text(
                            'Category',
                            style: GoogleFonts.poppins(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _categoryFilters.map((cat) {
                              final isSelected = tempCategory == cat;
                              return ChoiceChip(
                                label: Text(cat),
                                selected: isSelected,
                                selectedColor: AppColors.primary,
                                backgroundColor: const Color(0xFFFAFAFA),
                                labelStyle: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w600,
                                  color: isSelected
                                      ? Colors.white
                                      : AppColors.textPrimary,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  side: BorderSide(
                                    color: isSelected
                                        ? AppColors.primary
                                        : const Color(0xFFEDEDED),
                                  ),
                                ),
                                showCheckmark: false,
                                onSelected: (val) {
                                  if (val) {
                                    setSheetState(() => tempCategory = cat);
                                  }
                                },
                              );
                            }).toList(),
                          ),

                          const SizedBox(height: 20),

                          // Open Now Toggle
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFAFAFA),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: const Color(0xFFEDEDED),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.access_time_filled_rounded,
                                      size: 18,
                                      color: Color(0xFF10B981),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Open Now Only',
                                      style: GoogleFonts.poppins(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                                Switch(
                                  value: tempOpenNow,
                                  activeThumbColor: Colors.white,
                    activeTrackColor: AppColors.primary,
                                  onChanged: (val) {
                                    setSheetState(() => tempOpenNow = val);
                                  },
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 20),

                          // Distance Preference
                          Text(
                            'Distance Preference',
                            style: GoogleFonts.poppins(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: distanceOptions.map((opt) {
                              final isSelected = tempDistance == opt;
                              return ChoiceChip(
                                label: Text(opt),
                                selected: isSelected,
                                selectedColor: AppColors.primary,
                                backgroundColor: const Color(0xFFFAFAFA),
                                labelStyle: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w600,
                                  color: isSelected
                                      ? Colors.white
                                      : AppColors.textPrimary,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  side: BorderSide(
                                    color: isSelected
                                        ? AppColors.primary
                                        : const Color(0xFFEDEDED),
                                  ),
                                ),
                                showCheckmark: false,
                                onSelected: (val) {
                                  if (val) {
                                    setSheetState(() => tempDistance = opt);
                                  }
                                },
                              );
                            }).toList(),
                          ),

                          const SizedBox(height: 20),

                          // Rating Preference
                          Text(
                            'Rating Preference',
                            style: GoogleFonts.poppins(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: ratingOptions.map((opt) {
                              final isSelected = tempRating == opt;
                              return ChoiceChip(
                                label: Text(opt),
                                selected: isSelected,
                                selectedColor: AppColors.primary,
                                backgroundColor: const Color(0xFFFAFAFA),
                                labelStyle: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w600,
                                  color: isSelected
                                      ? Colors.white
                                      : AppColors.textPrimary,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  side: BorderSide(
                                    color: isSelected
                                        ? AppColors.primary
                                        : const Color(0xFFEDEDED),
                                  ),
                                ),
                                showCheckmark: false,
                                onSelected: (val) {
                                  if (val) {
                                    setSheetState(() => tempRating = opt);
                                  }
                                },
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),

                  // Apply Button
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _selectedCategory = tempCategory;
                            _filterDistanceRange = tempDistance;
                            _filterRatingPref = tempRating;
                            _filterOpenNow = tempOpenNow;
                          });
                          Navigator.of(ctx).pop();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          'Apply Filters',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // ==========================================
  // STEP 11: SORT BOTTOM SHEET
  // ==========================================

  void _showSortBottomSheet() {
    String tempSort = _selectedSort;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              padding: const EdgeInsets.symmetric(vertical: 20),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEDEDED),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      'Sort By',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Divider(height: 1, color: Color(0xFFEDEDED)),
                  ..._sortOptions.map((opt) {
                    final isSelected = tempSort == opt;
                    return InkWell(
                      onTap: () {
                        setSheetState(() => tempSort = opt);
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 14,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              opt,
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: isSelected
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.textPrimary,
                              ),
                            ),
                            if (isSelected)
                              const Icon(
                                Icons.check_circle_rounded,
                                color: AppColors.primary,
                                size: 20,
                              )
                            else
                              const Icon(
                                Icons.circle_outlined,
                                color: Color(0xFFD4D4D4),
                                size: 20,
                              ),
                          ],
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() => _selectedSort = tempSort);
                          Navigator.of(ctx).pop();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          'Apply Sorting',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showLocationDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(
              Icons.location_on_rounded,
              color: AppColors.primary,
              size: 22,
            ),
            const SizedBox(width: 8),
            Text(
              'Select Location',
              style: GoogleFonts.poppins(
                fontSize: 16.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        content: Text(
          'Location detection will be available once live location services are integrated.',
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: AppColors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              'OK',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // BOTTOM NAVIGATION BAR
  // ==========================================

  Widget _buildBottomNavigationBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(
          top: BorderSide(color: Color(0xFFEDEDED), width: 1.0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(Icons.home_rounded, 'Home', 0),
              _buildNavItem(Icons.explore_rounded, 'Explore', 1),
              _buildNavItem(Icons.calendar_today_rounded, 'Bookings', 2),
              _buildNavItem(Icons.person_rounded, 'Profile', 3),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    final isSelected = _selectedNavIndex == index;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _handleNavTap(index),
      child: PasswalaNavTab(icon: icon, label: label, isSelected: isSelected),
    );
  }
}

// ==========================================
// CUSTOM VECTOR PAINTER FOR EMPTY STATE
// ==========================================

class _StorefrontListingIllustrationPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.48, size.height * 0.5);

    // 1. Soft circular halo background
    final haloPaint = Paint()
      ..color = AppColors.lightOrange.withValues(alpha: 0.8)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 54, haloPaint);

    // 2. Store Building Base
    final storeBasePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    final storeBorderPaint = Paint()
      ..color = const Color(0xFFD4D4D4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final storeRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(center.dx - 8, center.dy + 8),
        width: 72,
        height: 60,
      ),
      const Radius.circular(8),
    );
    canvas.drawRRect(storeRect, storeBasePaint);
    canvas.drawRRect(storeRect, storeBorderPaint);

    // 3. Storefront Awning (Striped roof in Orange & Light Orange)
    final awningWidth = 80.0;
    final awningHeight = 18.0;
    final awningLeft = (center.dx - 8) - awningWidth / 2;
    final awningTop = (center.dy + 8) - 30.0 - awningHeight / 2;

    final orangePaint = Paint()..color = AppColors.primary;
    final lightOrangePaint = Paint()..color = const Color(0xFFFF8A24);

    final stripeWidth = awningWidth / 5;
    for (int i = 0; i < 5; i++) {
      final stripeRect = RRect.fromRectAndCorners(
        Rect.fromLTWH(
          awningLeft + (i * stripeWidth),
          awningTop,
          stripeWidth,
          awningHeight,
        ),
        bottomLeft: const Radius.circular(5),
        bottomRight: const Radius.circular(5),
        topLeft: i == 0 ? const Radius.circular(6) : Radius.zero,
        topRight: i == 4 ? const Radius.circular(6) : Radius.zero,
      );
      canvas.drawRRect(stripeRect, i.isEven ? orangePaint : lightOrangePaint);
    }

    // 4. Store Door & Window
    final doorPaint = Paint()..color = const Color(0xFFF5F5F5);
    final doorStroke = Paint()
      ..color = const Color(0xFF9E9E9E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    // Door
    final doorRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(center.dx - 22, center.dy + 8, 18, 30),
      const Radius.circular(4),
    );
    canvas.drawRRect(doorRect, doorPaint);
    canvas.drawRRect(doorRect, doorStroke);

    // Window
    final windowRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(center.dx + 2, center.dy + 8, 20, 20),
      const Radius.circular(4),
    );
    canvas.drawRRect(windowRect, doorPaint);
    canvas.drawRRect(windowRect, doorStroke);

    // 5. Stylized Shopping Bag in foreground (right)
    final bagCenter = Offset(center.dx + 30, center.dy + 22);

    final bagPaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.fill;
    final bagBorder = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final bagRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: bagCenter, width: 28, height: 32),
      const Radius.circular(6),
    );
    canvas.drawRRect(bagRect, bagPaint);
    canvas.drawRRect(bagRect, bagBorder);

    // Bag Handle
    final bagHandlePaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(bagCenter.dx, bagCenter.dy - 16),
        width: 14,
        height: 16,
      ),
      3.14159,
      3.14159,
      false,
      bagHandlePaint,
    );

    // Circle detail on bag
    final bagIconPaint = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(bagCenter.dx, bagCenter.dy), 3, bagIconPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
