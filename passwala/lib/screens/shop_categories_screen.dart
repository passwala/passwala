import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../widgets/passwala_nav_tab.dart';
import 'bookings_screen.dart';
import 'explore_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'shop_listing_screen.dart';

/// Passwala – Screen 14: Shop Categories Screen
///
/// Features:
/// 1. Screen Header:
///    - Back navigation button
///    - Passwala branding (P logo)
///    - Title: "Shop Categories"
///    - Subtitle: "Explore shops around your neighbourhood."
///    - Location indicator consistent with Screen 13
/// 2. Search Category Field:
///    - Placeholder: "Search categories..."
///    - Search icon and reactive clear-text button
///    - Live filtering of categories by name and description
///    - Empty search state when no match is found
/// 3. Featured Banner:
///    - Heading: "Explore Your Neighbourhood"
///    - Description: "Discover the shops and essentials around you."
///    - Lightweight custom vector illustration
/// 4. Category Grid:
///    - Responsive 2-column grid
///    - 10 categories with authentic icons, names, and short descriptions:
///      1. Grocery – Daily essentials
///      2. Restaurants – Food and dining
///      3. Fashion – Clothing and accessories
///      4. Electronics – Gadgets and devices
///      5. Pharmacy – Health essentials
///      6. Bakery – Fresh bakery items
///      7. Beauty – Beauty and personal care
///      8. Stationery – Books and office supplies
///      9. Hardware – Tools and home supplies
///      10. Other Shops – Explore more local shops
///    - Subtle borders, clean rounded corners, interactive ripple/tap effect
///    - No fabricated shop counts
/// 5. Category Interaction:
///    - Tapping opens Screen 13 (NearbyShopsScreen) with the selected category preserved
/// 6. Empty Search State:
///    - Vector illustration, "No Categories Found", reset button
/// 7. Bottom Navigation:
///    - 4 tabs: Home, Explore (selected), Bookings, Profile
/// 8. Responsive support for mobile screens and desktop framing (> 600px)

class CategoryItemData {
  final String id;
  final String name;
  final String description;
  final IconData icon;

  const CategoryItemData({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
  });
}

class ShopCategoriesScreen extends StatefulWidget {
  final String? initialLocation;
  final VoidCallback? onHomeTap;
  final VoidCallback? onExploreTap;
  final VoidCallback? onBookingsTap;
  final VoidCallback? onProfileTap;

  const ShopCategoriesScreen({
    super.key,
    this.initialLocation,
    this.onHomeTap,
    this.onExploreTap,
    this.onBookingsTap,
    this.onProfileTap,
  });

  @override
  State<ShopCategoriesScreen> createState() => _ShopCategoriesScreenState();
}

class _ShopCategoriesScreenState extends State<ShopCategoriesScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();

  late String _selectedLocation;
  final int _selectedNavIndex = 1; // 1 = Explore tab active

  // 10 Specified Categories (Step 6)
  final List<CategoryItemData> _allCategories = const [
    CategoryItemData(
      id: 'grocery',
      name: 'Grocery',
      description: 'Daily essentials',
      icon: Icons.local_grocery_store_rounded,
    ),
    CategoryItemData(
      id: 'restaurants',
      name: 'Restaurants',
      description: 'Food and dining',
      icon: Icons.restaurant_rounded,
    ),
    CategoryItemData(
      id: 'fashion',
      name: 'Fashion',
      description: 'Clothing and accessories',
      icon: Icons.checkroom_rounded,
    ),
    CategoryItemData(
      id: 'electronics',
      name: 'Electronics',
      description: 'Gadgets and devices',
      icon: Icons.devices_rounded,
    ),
    CategoryItemData(
      id: 'pharmacy',
      name: 'Pharmacy',
      description: 'Health essentials',
      icon: Icons.local_pharmacy_rounded,
    ),
    CategoryItemData(
      id: 'bakery',
      name: 'Bakery',
      description: 'Fresh bakery items',
      icon: Icons.bakery_dining_rounded,
    ),
    CategoryItemData(
      id: 'beauty',
      name: 'Beauty',
      description: 'Beauty and personal care',
      icon: Icons.face_retouching_natural_rounded,
    ),
    CategoryItemData(
      id: 'stationery',
      name: 'Stationery',
      description: 'Books and office supplies',
      icon: Icons.edit_note_rounded,
    ),
    CategoryItemData(
      id: 'hardware',
      name: 'Hardware',
      description: 'Tools and home supplies',
      icon: Icons.home_repair_service_rounded,
    ),
    CategoryItemData(
      id: 'other',
      name: 'Other Shops',
      description: 'Explore more local shops',
      icon: Icons.storefront_rounded,
    ),
  ];

  List<CategoryItemData> _filteredCategories = [];

  @override
  void initState() {
    super.initState();
    _selectedLocation = widget.initialLocation?.trim().isNotEmpty == true
        ? widget.initialLocation!
        : 'Select your location';
    _filteredCategories = List.from(_allCategories);

    _searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    final query = _searchController.text.trim().toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredCategories = List.from(_allCategories);
      } else {
        _filteredCategories = _allCategories.where((cat) {
          final nameMatch = cat.name.toLowerCase().contains(query);
          final descMatch = cat.description.toLowerCase().contains(query);
          return nameMatch || descMatch;
        }).toList();
      }
    });
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _searchFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // ==========================================
  // NAVIGATION HANDLERS (STEP 8 & BOTTOM NAV)
  // ==========================================

  void _handleCategoryTap(CategoryItemData category) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ShopListingScreen(
          initialLocation: _selectedLocation,
          initialCategory: category.name,
          onHomeTap: widget.onHomeTap,
          onExploreTap: widget.onExploreTap,
          onBookingsTap: widget.onBookingsTap,
          onProfileTap: widget.onProfileTap,
        ),
      ),
    );
  }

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

              // STEP 4: Header
              _buildHeader(),

              const SizedBox(height: 16),

              // STEP 5: Search Category Field
              _buildSearchBar(),

              const SizedBox(height: 18),

              // STEP 7: Featured Category Banner
              _buildFeaturedBanner(),

              const SizedBox(height: 22),

              // STEP 6 & 9: Category Grid or Empty Search State
              _buildCategoryContent(),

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
  // STEP 4: HEADER
  // ==========================================

  Widget _buildHeader() {
    final hasSelectedLocation = _selectedLocation != 'Select your location';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Top Navigation Bar Row: Back Button + Brand Logo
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

            // Location Indicator Badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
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
                    size: 15,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 5),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 84),
                    child: Text(
                      _selectedLocation,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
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
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // Screen Title & Subtitle
        Text(
          'Shop Categories',
          style: GoogleFonts.poppins(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Explore shops around your neighbourhood.',
          style: GoogleFonts.poppins(
            fontSize: 13.5,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  // ==========================================
  // STEP 5: SEARCH CATEGORY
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
          hintText: 'Search categories...',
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
  // STEP 7: FEATURED CATEGORY BANNER
  // ==========================================

  Widget _buildFeaturedBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFF7A00), Color(0xFFFF5200)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.22),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Background subtle vector composition
          Positioned(
            right: -8,
            bottom: -14,
            child: Opacity(
              opacity: 0.16,
              child: SizedBox(
                width: 110,
                height: 110,
                child: CustomPaint(
                  painter: _CategoryBannerIllustrationPainter(),
                ),
              ),
            ),
          ),

          // Banner Text
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.category_rounded,
                      color: Colors.white,
                      size: 13,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Browse by Needs',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Explore Your Neighbourhood',
                style: GoogleFonts.poppins(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Discover the shops and essentials around you.',
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: Colors.white.withValues(alpha: 0.92),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==========================================
  // STEP 6 & 9: CATEGORY CONTENT / GRID / EMPTY
  // ==========================================

  Widget _buildCategoryContent() {
    if (_filteredCategories.isEmpty) {
      return _buildEmptySearchState();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'All Categories',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              '${_filteredCategories.length} Categories',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // 2-Column Responsive Grid
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _filteredCategories.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.15,
          ),
          itemBuilder: (context, index) {
            final category = _filteredCategories[index];
            return _buildCategoryCard(category);
          },
        ),
      ],
    );
  }

  Widget _buildCategoryCard(CategoryItemData category) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _handleCategoryTap(category),
        borderRadius: BorderRadius.circular(18),
        splashColor: AppColors.primary.withValues(alpha: 0.08),
        highlightColor: AppColors.primary.withValues(alpha: 0.04),
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFFAFAFA),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFEDEDED)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Icon Badge
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.lightOrange,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.15),
                  ),
                ),
                child: Center(
                  child: Icon(
                    category.icon,
                    size: 22,
                    color: AppColors.primary,
                  ),
                ),
              ),

              // Title and Description
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category.name,
                    style: GoogleFonts.poppins(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    category.description,
                    style: GoogleFonts.poppins(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // STEP 9: EMPTY SEARCH STATE
  // ==========================================

  Widget _buildEmptySearchState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFA),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFEDEDED)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.lightOrange,
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.2),
              ),
            ),
            child: const Center(
              child: Icon(
                Icons.search_off_rounded,
                size: 34,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'No Categories Found',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Try searching with a different keyword.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              _searchController.clear();
              FocusScope.of(context).unfocus();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: Text(
              'Reset Search',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w700,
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
// CUSTOM VECTOR PAINTER FOR FEATURED BANNER
// ==========================================

class _CategoryBannerIllustrationPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    // Grid of small rounded category tiles
    final tileSize = size.width * 0.38;
    for (int r = 0; r < 2; r++) {
      for (int c = 0; c < 2; c++) {
        final rect = RRect.fromRectAndRadius(
          Rect.fromLTWH(
            c * (tileSize + 8),
            r * (tileSize + 8),
            tileSize,
            tileSize,
          ),
          const Radius.circular(8),
        );
        canvas.drawRRect(rect, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
