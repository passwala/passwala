import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/location_service.dart';
import '../widgets/location_picker_sheet.dart';
import '../constants/app_colors.dart';
import '../constants/category_style.dart';
import '../widgets/passwala_nav_tab.dart';
import '../controllers/saved_items_controller.dart';
import 'bookings_screen.dart';
import 'explore_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import '../services/api_service.dart';

/// Passwala – Screen 13: Near Shops Screen
///
/// Features:
/// 1. Header Section:
///    - Title: "Near Shops"
///    - Subtitle: "Discover shops around your neighbourhood."
///    - Passwala branding (P logo) & back navigation
///    - Location selector with location pin, dropdown indicator & "Select your location"
/// 2. Search Shops Bar:
///    - "Search shops, products or categories..."
///    - Search icon, interactive text input, clear-text action
///    - Prepared for future search API integration without fabricated results
/// 3. Shop Categories:
///    - Horizontal scrollable category section with title "Shop Categories"
///    - 10 categories: Grocery, Fashion, Electronics, Pharmacy,
///      Bakery, Beauty, Stationery, Hardware, Other Shops
///    - Tinted background, interactive selection, selected state in Passwala orange (#FF6B00)
/// 4. Filter and Sort:
///    - Interactive filter chips: All Shops, Open Now, Nearest, Top Rated
///    - Active filter highlighted in #FF6B00
///    - UI state only, transparently displays data status notice without fake ratings
/// 5. Featured Shop Banner:
///    - Title: "Your Neighbourhood, Your Market"
///    - Subtitle: "Discover local shops and everything they offer."
///    - Button: "Explore Shops"
///    - Elegant orange gradient + custom vector shopping illustration
/// 6. Shop Listing Section:
///    - Title: "Shops Near You" & "Explore local businesses around your area."
///    - Reusable `ShopCard` widget and `ShopItem` data model
///    - Real API data only: when backend data is unavailable, renders premium empty state
/// 7. Shop Details Preview:
///    - Modal bottom sheet displaying verified metadata (name, image, category, address,
///      distance, opening hours, open/closed status, contact info, description)
/// 8. Location & Filter Bottom Sheet:
///    - Location section: Select Location, Search Area, Use Current Location (with permission explanation)
///    - Filter section: Shop Category, Open Now, Distance Range, Sorting Preference
///    - Clear All & Apply Filters actions
/// 9. Premium Empty State:
///    - Vector illustration (storefront & shopping bag in orange and white theme)
///    - "No Shops Available Yet" / "Select Your Location"
///    - Context-aware action buttons: "Select Location" / "Explore Other Categories"
/// 10. Bottom Navigation:
///    - Exactly 4 tabs: Home, Explore, Bookings, Profile
///    - Explore highlighted (index 1) as Near Shops is part of Discovery & Explore
///    - Navigates cleanly to HomeScreen, ExploreScreen, BookingsScreen, ProfileScreen
/// 11. Responsive Design:
///    - SafeArea, smooth scrolling, desktop mockup frame (> 600px)

// ==========================================
// DATA MODELS (API-READY)
// ==========================================

class ShopCategory {
  final String id;
  final String name;
  final IconData icon;

  const ShopCategory({
    required this.id,
    required this.name,
    required this.icon,
  });
}

class ShopItem {
  final String id;
  final String name;
  final String category;
  final String? imageUrl;
  final String? distance;
  final bool? isOpen;
  final double? rating;
  final int? reviewCount;
  final String? shortDescription;
  final String? address;
  final String? openingHours;
  final String? contactPhone;
  final String? contactEmail;
  final List<String>? availableServices;
  final bool isFavourite;
  final double? deliveryFee; // from the server, per order
  final double? latitude;
  final double? longitude;
  final double? serverDistanceKm; // worked out by the server for ?lat=&lng=

  /// Km from the selected location (null when either place is unknown).
  double? get distanceKm =>
      LocationService.instance.distanceKmTo(latitude, longitude) ??
      serverDistanceKm;

  /// "250 m" / "1.4 km" for small cards.
  String? get distanceShort {
    if (distance != null) return distance;
    final km = distanceKm;
    return km == null ? null : LocationService.formatKm(km);
  }

  String? get distanceText {
    if (distance != null) return distance;
    final km = distanceKm;
    return km == null ? null : '${LocationService.formatKm(km)} away';
  }

  const ShopItem({
    required this.id,
    required this.name,
    required this.category,
    this.imageUrl,
    this.distance,
    this.isOpen,
    this.rating,
    this.reviewCount,
    this.shortDescription,
    this.address,
    this.openingHours,
    this.contactPhone,
    this.contactEmail,
    this.availableServices,
    this.isFavourite = false,
    this.deliveryFee,
    this.latitude,
    this.longitude,
    this.serverDistanceKm,
  });

  /// From GET /api/app/shops.
  factory ShopItem.fromServer(Map<String, dynamic> s) {
    // '08:00:00' -> '08:00'
    String? hm(Object? t) {
      final v = t?.toString() ?? '';
      return v.length >= 5 ? v.substring(0, 5) : null;
    }

    final opens = hm(s['opens_at']);
    final closes = hm(s['closes_at']);
    bool? isOpen;
    if (opens != null && closes != null) {
      final now = TimeOfDay.now();
      final n = now.hour * 60 + now.minute;
      int mins(String t) =>
          int.parse(t.substring(0, 2)) * 60 + int.parse(t.substring(3, 5));
      isOpen = n >= mins(opens) && n < mins(closes);
    }
    final category = s['category'] as Map<String, dynamic>?;
    return ShopItem(
      id: s['id'].toString(),
      name: s['name']?.toString() ?? '',
      category: category?['name']?.toString() ?? 'Shop',
      imageUrl: s['image_url']?.toString(),
      isOpen: isOpen,
      // A rating is shown only once someone has reviewed the shop.
      rating: ((s['rating_count'] as num?) ?? 0) > 0
          ? double.tryParse(s['rating']?.toString() ?? '')
          : null,
      reviewCount: s['rating_count'] as int?,
      serverDistanceKm: double.tryParse(s['distance_km']?.toString() ?? ''),
      latitude: double.tryParse(s['latitude']?.toString() ?? ''),
      longitude: double.tryParse(s['longitude']?.toString() ?? ''),
      shortDescription: s['description']?.toString(),
      address: [
        s['address'],
        s['city'],
      ].where((x) => x != null && x.toString().isNotEmpty).join(', '),
      openingHours: opens != null && closes != null ? '$opens - $closes' : null,
      contactPhone: s['phone']?.toString(),
      deliveryFee: double.tryParse(s['delivery_fee']?.toString() ?? ''),
    );
  }

  factory ShopItem.fromJson(Map<String, dynamic> json) {
    return ShopItem(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      category: json['category'] as String? ?? '',
      imageUrl: json['image_url'] as String?,
      distance: json['distance'] as String?,
      isOpen: json['is_open'] as bool?,
      rating: (json['rating'] as num?)?.toDouble(),
      reviewCount: json['review_count'] as int?,
      shortDescription: json['short_description'] as String?,
      address: json['address'] as String?,
      openingHours: json['opening_hours'] as String?,
      contactPhone: json['contact_phone'] as String?,
      contactEmail: json['contact_email'] as String?,
      availableServices: (json['available_services'] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList(),
      isFavourite: json['is_favourite'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      if (imageUrl != null) 'image_url': imageUrl,
      if (distance != null) 'distance': distance,
      if (isOpen != null) 'is_open': isOpen,
      if (rating != null) 'rating': rating,
      if (reviewCount != null) 'review_count': reviewCount,
      if (shortDescription != null) 'short_description': shortDescription,
      if (address != null) 'address': address,
      if (openingHours != null) 'opening_hours': openingHours,
      if (contactPhone != null) 'contact_phone': contactPhone,
      if (contactEmail != null) 'contact_email': contactEmail,
      if (availableServices != null) 'available_services': availableServices,
      'is_favourite': isFavourite,
    };
  }
}

// ==========================================
// SCREEN IMPLEMENTATION
// ==========================================

class NearbyShopsScreen extends StatefulWidget {
  final String? initialLocation;
  final String? initialCategory;
  final VoidCallback? onHomeTap;
  final VoidCallback? onExploreTap;
  final VoidCallback? onBookingsTap;
  final VoidCallback? onProfileTap;

  const NearbyShopsScreen({
    super.key,
    this.initialLocation,
    this.initialCategory,
    this.onHomeTap,
    this.onExploreTap,
    this.onBookingsTap,
    this.onProfileTap,
  });

  @override
  State<NearbyShopsScreen> createState() => _NearbyShopsScreenState();
}

typedef NearShopsScreen = NearbyShopsScreen;

class _NearbyShopsScreenState extends State<NearbyShopsScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();

  late String _selectedLocation;
  int _selectedCategoryIndex = -1; // -1 represents all / no category filter
  int _selectedFilterIndex =
      0; // 0: All Shops, 1: Open Now, 2: Nearest, 3: Top Rated
  final int _selectedNavIndex = 1; // 1 = Explore tab active

  // Filter drawer/sheet temporary state
  bool _filterOpenNowOnly = false;
  String _filterDistanceRange = 'Any Distance';
  String _filterSortPreference = 'Nearest First';

  // 10 Specified Categories (Step 5)
  final List<ShopCategory> _categories = const [
    ShopCategory(
      id: 'grocery',
      name: 'Grocery',
      icon: Icons.local_grocery_store_rounded,
    ),
    ShopCategory(id: 'fashion', name: 'Fashion', icon: Icons.checkroom_rounded),
    ShopCategory(
      id: 'electronics',
      name: 'Electronics',
      icon: Icons.devices_rounded,
    ),
    ShopCategory(
      id: 'pharmacy',
      name: 'Pharmacy',
      icon: Icons.local_pharmacy_rounded,
    ),
    ShopCategory(
      id: 'bakery',
      name: 'Bakery',
      icon: Icons.bakery_dining_rounded,
    ),
    ShopCategory(
      id: 'beauty',
      name: 'Beauty',
      icon: Icons.face_retouching_natural_rounded,
    ),
    ShopCategory(
      id: 'stationery',
      name: 'Stationery',
      icon: Icons.edit_note_rounded,
    ),
    ShopCategory(
      id: 'hardware',
      name: 'Hardware',
      icon: Icons.home_repair_service_rounded,
    ),
    ShopCategory(
      id: 'other',
      name: 'Other Shops',
      icon: Icons.storefront_rounded,
    ),
  ];

  // 4 Filter chips (Step 6)
  final List<String> _filterChips = const [
    'All Shops',
    'Open Now',
    'Nearest',
    'Top Rated',
  ];

  /// Backend shop items list.
  /// Strictly initialized as empty because backend API is not yet connected.
  /// Per STEP 8: "Use real API data only when available. Do not invent shop names,
  /// addresses, ratings, reviews, distances or opening hours. When backend data is
  /// unavailable, show the empty state instead of fabricated shop cards."
  List<ShopItem> _shops = [];
  bool _isLoadingShops = true;

  /// Shops within this distance of the selected location are shown.
  static const double nearbyRadiusKm = 15;

  Future<void> _loadShops() async {
    final here = LocationService.instance.current;
    final near = here != null && here.hasCoordinates;
    setState(() => _isLoadingShops = true);
    final r = await ApiService().getShops(
      lat: near ? here.latitude : null,
      lng: near ? here.longitude : null,
      radiusKm: near ? nearbyRadiusKm : null,
    );
    if (!mounted) return;
    setState(() {
      _isLoadingShops = false;
      if (r.ok) {
        _shops = (r.data['shops'] as List? ?? [])
            .map((x) => ShopItem.fromServer(Map<String, dynamic>.from(x)))
            .toList();
      }
    });
  }

  /// Shops matching the search box and the selected category.
  void _onLocationChanged() {
    if (!mounted) return;
    final label = LocationService.instance.label;
    if (label == _selectedLocation) return;
    setState(() => _selectedLocation = label);
    _loadShops(); // new place: show the shops near it
  }

  Future<void> _pickLocation() => showLocationPicker(context);

  /// Shop distance limit from the filter sheet, in km (null = any).
  double? get _maxKm => double.tryParse(
    RegExp(r'(\d+)').firstMatch(_filterDistanceRange)?.group(1) ?? '',
  );

  List<ShopItem> get _visibleShops {
    final list = _matchingShops;
    final openOnly = _filterOpenNowOnly || _selectedFilterIndex == 1;
    final maxKm = _maxKm;
    final filtered = list.where((s) {
      if (openOnly && s.isOpen != true) return false;
      final km = s.distanceKm;
      if (maxKm != null && km != null && km > maxKm) return false;
      return true;
    }).toList();

    int byDistance(ShopItem a, ShopItem b) => (a.distanceKm ?? double.infinity)
        .compareTo(b.distanceKm ?? double.infinity);
    int byRating(ShopItem a, ShopItem b) =>
        (b.rating ?? 0).compareTo(a.rating ?? 0);

    if (_selectedFilterIndex == 3) {
      filtered.sort(byRating);
    } else if (_selectedFilterIndex == 2) {
      filtered.sort(byDistance);
    } else if (_filterSortPreference == 'Top Rated') {
      filtered.sort(byRating);
    } else if (_filterSortPreference == 'Alphabetical') {
      filtered.sort(
        (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      );
    } else {
      filtered.sort(byDistance);
    }
    return filtered;
  }

  List<ShopItem> get _matchingShops {
    final q = _searchController.text.trim().toLowerCase();
    final cat = _selectedCategoryIndex == -1
        ? null
        : _categories[_selectedCategoryIndex].name.toLowerCase();
    return _shops.where((s) {
      if (q.isNotEmpty &&
          !s.name.toLowerCase().contains(q) &&
          !(s.shortDescription ?? '').toLowerCase().contains(q)) {
        return false;
      }
      if (cat != null &&
          !s.category.toLowerCase().contains(cat) &&
          !cat.contains(s.category.toLowerCase())) {
        return false;
      }
      return true;
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _selectedLocation = LocationService.instance.label;
    LocationService.instance.addListener(_onLocationChanged);
    if (widget.initialCategory != null) {
      final idx = _categories.indexWhere(
        (c) => c.name.toLowerCase() == widget.initialCategory!.toLowerCase(),
      );
      if (idx != -1) {
        _selectedCategoryIndex = idx;
      }
    }
    _searchController.addListener(() {
      setState(() {});
    });
    _loadShops();
  }

  @override
  void dispose() {
    LocationService.instance.removeListener(_onLocationChanged);
    _searchController.dispose();
    _searchFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // ==========================================
  // NAVIGATION HANDLERS (STEP 12 & 16)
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

              // STEP 3: Header Section
              _buildHeader(),

              const SizedBox(height: 16),

              // STEP 4: Search Shops Bar
              _buildSearchBar(),

              const SizedBox(height: 22),

              // STEP 5: Shop Categories
              _buildCategoriesSection(),

              const SizedBox(height: 20),

              // STEP 6: Filter and Sort
              _buildFilterSection(),

              const SizedBox(height: 20),

              // STEP 7: Featured Shop Banner
              _buildFeaturedBanner(),

              const SizedBox(height: 24),

              // STEP 8 & 11: Shop Listing Section & Empty State
              _buildShopListingSection(),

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
  // STEP 3: HEADER SECTION
  // ==========================================

  Widget _buildHeader() {
    final hasSelectedLocation = _selectedLocation != 'Select your location';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Top Navigation Bar Row: Back Button + Brand Logo + Tune Action
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                if (Navigator.of(context).canPop())
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => Navigator.of(context).pop(),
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

            Row(
              children: [
                // Notification Icon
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
                const SizedBox(width: 8),

                // Filter button to open Bottom Sheet
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _showLocationAndFilterBottomSheet,
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.lightOrange,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.2),
                      ),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.tune_rounded,
                        color: AppColors.primary,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),

        const SizedBox(height: 16),

        // Screen Title & Subtitle
        Text(
          'Near Shops',
          style: GoogleFonts.poppins(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Discover shops around you.',
          style: GoogleFonts.poppins(
            fontSize: 13.5,
            color: AppColors.textSecondary,
          ),
        ),

        const SizedBox(height: 12),

        // Location Selector Bar
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _pickLocation,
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
  // STEP 4: SEARCH SHOPS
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
          hintText: 'Search shops or products...',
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
                    setState(() {});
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
  // STEP 5: SHOP CATEGORIES
  // ==========================================

  Widget _buildCategoriesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Shop Categories',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            if (_selectedCategoryIndex != -1)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _selectedCategoryIndex = -1),
                child: Text(
                  'Show All',
                  style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),

        // Horizontal Category Scroll
        SizedBox(
          height: 94,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _categories.length,
            separatorBuilder: (context, index) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final cat = _categories[index];
              final isSelected = _selectedCategoryIndex == index;

              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  setState(() {
                    if (_selectedCategoryIndex == index) {
                      _selectedCategoryIndex = -1; // toggle off
                    } else {
                      _selectedCategoryIndex = index;
                    }
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 82,
                  padding: const EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.lightOrange
                        : const Color(0xFFFAFAFA),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : const Color(0xFFEDEDED),
                      width: isSelected ? 1.6 : 1.0,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.15),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ]
                        : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Builder(
                        builder: (_) {
                          final style = CategoryStyle.of(cat.name);
                          return Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: isSelected ? style.color : style.tint,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              style.icon,
                              size: 20,
                              color: isSelected ? Colors.white : style.color,
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 8),
                      Text(
                        cat.name,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: isSelected
                              ? FontWeight.w800
                              : FontWeight.w600,
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // ==========================================
  // STEP 6: FILTER AND SORT
  // ==========================================

  Widget _buildFilterSection() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: List.generate(_filterChips.length, (index) {
          final isSelected = _selectedFilterIndex == index;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                setState(() => _selectedFilterIndex = index);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.primary
                        : const Color(0xFFEDEDED),
                    width: 1.0,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.25),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (index == 1) ...[
                      Container(
                        width: 7,
                        height: 7,
                        margin: const EdgeInsets.only(right: 6),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Colors.white
                              : const Color(0xFF10B981),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                    Text(
                      _filterChips[index],
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w600,
                        color: isSelected
                            ? Colors.white
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  // ==========================================
  // STEP 7: FEATURED SHOP BANNER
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
            color: AppColors.primary.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Background shopping vector elements
          Positioned(
            right: -10,
            bottom: -16,
            child: Opacity(
              opacity: 0.16,
              child: SizedBox(
                width: 120,
                height: 120,
                child: CustomPaint(painter: _ShopBannerIllustrationPainter()),
              ),
            ),
          ),

          // Banner Content
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Badge
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.store_mall_directory_rounded,
                      color: Colors.white,
                      size: 13,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Local Marketplaces',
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

              // Title
              Text(
                'Discover Local Shops',
                style: GoogleFonts.poppins(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 4),

              // Description
              Text(
                'Find what you need around your neighbourhood.',
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: Colors.white.withValues(alpha: 0.9),
                ),
              ),
              const SizedBox(height: 14),

              // Explore Shops Button
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  _searchFocusNode.requestFocus();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Explore Shops',
                        style: GoogleFonts.poppins(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        size: 14,
                        color: AppColors.primary,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==========================================
  // STEP 8 & 11: SHOP LISTING SECTION & EMPTY STATE
  // ==========================================

  Widget _buildShopListingSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Title & Subtitle
        Text(
          'Shops Near You',
          style: GoogleFonts.poppins(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'Explore local businesses around your area.',
          style: GoogleFonts.poppins(
            fontSize: 12.5,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 16),

        // If backend shop list is empty, show the premium Empty State (Step 11)
        if (_isLoadingShops)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          )
        else if (_visibleShops.isEmpty)
          _buildEmptyState()
        else
          // Reusable Shop Cards (Step 8)
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _visibleShops.length,
            separatorBuilder: (context, index) => const SizedBox(height: 14),
            itemBuilder: (context, index) {
              final shop = _visibleShops[index];
              return ShopCard(
                shop: shop,
                onTap: () => _showShopDetailsSheet(shop),
              );
            },
          ),
      ],
    );
  }

  // ==========================================
  // STEP 11: PREMIUM EMPTY STATE
  // ==========================================

  Widget _buildEmptyState() {
    final isLocationUnset = _selectedLocation == 'Select your location';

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
          // Storefront & Shopping Bag Vector Illustration
          SizedBox(
            width: 140,
            height: 120,
            child: CustomPaint(painter: _StorefrontIllustrationPainter()),
          ),
          const SizedBox(height: 20),

          // Heading
          Text(
            isLocationUnset ? 'Select Your Location' : 'No Shops Available Yet',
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
            isLocationUnset
                ? 'Choose your neighbourhood to discover nearby shops, grocery stores, pharmacies and more.'
                : 'No Passwala shops within ${nearbyRadiusKm.round()} km of $_selectedLocation yet. Try another location, or check again soon.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: AppColors.textSecondary,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 22),

          // Button
          SizedBox(
            height: 46,
            child: ElevatedButton.icon(
              onPressed: () {
                if (isLocationUnset) {
                  _pickLocation();
                } else {
                  // Reset filters and category selection
                  setState(() {
                    _selectedCategoryIndex = -1;
                    _selectedFilterIndex = 0;
                    _searchController.clear();
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Filters reset. You can browse categories above or select another location.',
                        style: GoogleFonts.poppins(fontSize: 12.5),
                      ),
                      backgroundColor: AppColors.textPrimary,
                      duration: const Duration(seconds: 2),
                    ),
                  );
                }
              },
              icon: Icon(
                isLocationUnset
                    ? Icons.location_on_rounded
                    : Icons.storefront_rounded,
                size: 17,
              ),
              label: Text(
                isLocationUnset
                    ? 'Select Location'
                    : 'Explore Other Categories',
                style: GoogleFonts.poppins(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 22),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // STEP 9: SHOP DETAILS PREVIEW BOTTOM SHEET
  // ==========================================

  void _showShopDetailsSheet(ShopItem shop) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.82,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag Handle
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

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Shop Image or Placeholder Vector
                      Container(
                        width: double.infinity,
                        height: 160,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: CategoryStyle.of(shop.category).gradient,
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child:
                            shop.imageUrl != null && shop.imageUrl!.isNotEmpty
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: Image.network(
                                  shop.imageUrl!,
                                  fit: BoxFit.cover,
                                  cacheWidth: 800,
                                  errorBuilder: (context, error, stackTrace) =>
                                      Center(
                                        child: Icon(
                                          CategoryStyle.of(shop.category).icon,
                                          size: 56,
                                          color: Colors.white,
                                        ),
                                      ),
                                ),
                              )
                            : Center(
                                child: Icon(
                                  CategoryStyle.of(shop.category).icon,
                                  size: 56,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                      const SizedBox(height: 16),

                      // Category Badge & Status
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.lightOrange,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              shop.category,
                              style: GoogleFonts.poppins(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                          if (shop.isOpen != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: shop.isOpen!
                                    ? const Color(
                                        0xFF10B981,
                                      ).withValues(alpha: 0.1)
                                    : const Color(
                                        0xFFEF4444,
                                      ).withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                shop.isOpen! ? 'Open Now' : 'Closed',
                                style: GoogleFonts.poppins(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: shop.isOpen!
                                      ? const Color(0xFF10B981)
                                      : const Color(0xFFEF4444),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Shop Name
                      Text(
                        shop.name,
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),

                      // Rating & Distance (if available)
                      Row(
                        children: [
                          if (shop.rating != null) ...[
                            const Icon(
                              Icons.star_rounded,
                              size: 18,
                              color: Color(0xFFFFB300),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              shop.rating!.toStringAsFixed(1),
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            if (shop.reviewCount != null) ...[
                              const SizedBox(width: 4),
                              Text(
                                '(${shop.reviewCount} reviews)',
                                style: GoogleFonts.poppins(
                                  fontSize: 12.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                            const SizedBox(width: 12),
                          ],
                          if (shop.distanceText != null) ...[
                            const Icon(
                              Icons.near_me_rounded,
                              size: 14,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              shop.distanceText!,
                              style: GoogleFonts.poppins(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Description
                      if (shop.shortDescription != null &&
                          shop.shortDescription!.isNotEmpty) ...[
                        Text(
                          'About this shop',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          shop.shortDescription!,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      // Address
                      if (shop.address != null && shop.address!.isNotEmpty) ...[
                        _buildDetailItem(
                          Icons.location_on_outlined,
                          'Address',
                          shop.address!,
                        ),
                        const SizedBox(height: 12),
                      ],

                      // Opening Hours
                      if (shop.openingHours != null &&
                          shop.openingHours!.isNotEmpty) ...[
                        _buildDetailItem(
                          Icons.access_time_rounded,
                          'Opening Hours',
                          shop.openingHours!,
                        ),
                        const SizedBox(height: 12),
                      ],

                      // Contact Info
                      if (shop.contactPhone != null &&
                          shop.contactPhone!.isNotEmpty) ...[
                        _buildDetailItem(
                          Icons.phone_outlined,
                          'Phone',
                          shop.contactPhone!,
                        ),
                        const SizedBox(height: 12),
                      ],

                      // Available Services (Step 10)
                      if (shop.availableServices != null &&
                          shop.availableServices!.isNotEmpty) ...[
                        Text(
                          'Available Services',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: shop.availableServices!.map((service) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF5F5F5),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                service,
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 16),
                      ],

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),

              // Close Button
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      'Close Details',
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
  }

  Widget _buildDetailItem(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ==========================================
  // STEP 10: LOCATION AND FILTER BOTTOM SHEET
  // ==========================================

  void _showLocationAndFilterBottomSheet() {
    final areaController = TextEditingController();
    int tempCategoryIndex = _selectedCategoryIndex;
    bool tempOpenNow = _filterOpenNowOnly;
    String tempDistance = _filterDistanceRange;
    String tempSort = _filterSortPreference;

    final distanceOptions = [
      'Within 2 km',
      'Within 5 km',
      'Within 10 km',
      'Any Distance',
    ];
    final sortOptions = ['Nearest First', 'Top Rated', 'Alphabetical'];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.88,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 12),
                  // Drag Handle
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

                  // Header with Title & Reset Action
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Location & Filters',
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
                              areaController.clear();
                              tempCategoryIndex = -1;
                              tempOpenNow = false;
                              tempDistance = 'Any Distance';
                              tempSort = 'Nearest First';
                            });
                          },
                          child: Text(
                            'Clear All',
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
                          // SECTION: LOCATION
                          Text(
                            'Select Location',
                            style: GoogleFonts.poppins(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 8),

                          // Area Search Field
                          TextField(
                            controller: areaController,
                            style: GoogleFonts.poppins(fontSize: 13),
                            decoration: InputDecoration(
                              hintText:
                                  'Search area, neighbourhood or landmark...',
                              hintStyle: GoogleFonts.poppins(
                                fontSize: 13,
                                color: AppColors.textMuted,
                              ),
                              prefixIcon: const Icon(
                                Icons.search_rounded,
                                color: AppColors.primary,
                                size: 20,
                              ),
                              filled: true,
                              fillColor: const Color(0xFFFAFAFA),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(
                                  color: Color(0xFFEDEDED),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(
                                  color: Color(0xFFEDEDED),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(
                                  color: AppColors.primary,
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Use Current Location Action (with permission notice)
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              Navigator.of(ctx).pop();
                              _pickLocation();
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.lightOrange,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: AppColors.primary.withValues(
                                    alpha: 0.3,
                                  ),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.my_location_rounded,
                                    size: 18,
                                    color: AppColors.primary,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Use Current Location',
                                          style: GoogleFonts.poppins(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                        Text(
                                          'Find shops near you with GPS',
                                          style: GoogleFonts.poppins(
                                            fontSize: 11,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(
                                    Icons.chevron_right_rounded,
                                    size: 20,
                                    color: AppColors.primary,
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 20),
                          const Divider(height: 1, color: Color(0xFFEDEDED)),
                          const SizedBox(height: 18),

                          // SECTION: CATEGORY FILTER
                          Text(
                            'Shop Category',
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
                            children: List.generate(_categories.length, (idx) {
                              final cat = _categories[idx];
                              final isSelected = tempCategoryIndex == idx;
                              return ChoiceChip(
                                label: Text(cat.name),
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
                                onSelected: (selected) {
                                  setSheetState(() {
                                    tempCategoryIndex = selected ? idx : -1;
                                  });
                                },
                              );
                            }),
                          ),

                          const SizedBox(height: 20),

                          // SECTION: OPEN NOW TOGGLE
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

                          // SECTION: DISTANCE RANGE
                          Text(
                            'Distance Range',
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
                                onSelected: (selected) {
                                  if (selected) {
                                    setSheetState(() => tempDistance = opt);
                                  }
                                },
                              );
                            }).toList(),
                          ),

                          const SizedBox(height: 20),

                          // SECTION: SORTING PREFERENCE
                          Text(
                            'Sorting Preference',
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
                            children: sortOptions.map((opt) {
                              final isSelected = tempSort == opt;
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
                                onSelected: (selected) {
                                  if (selected) {
                                    setSheetState(() => tempSort = opt);
                                  }
                                },
                              );
                            }).toList(),
                          ),

                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),

                  // Apply Filters Button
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
                          final typedArea = areaController.text.trim();
                          if (typedArea.isNotEmpty) _searchArea(typedArea);
                          setState(() {
                            _selectedCategoryIndex = tempCategoryIndex;
                            _filterOpenNowOnly = tempOpenNow;
                            _filterDistanceRange = tempDistance;
                            _filterSortPreference = tempSort;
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

  /// Looks up an area typed in the filter sheet and makes it the location.
  Future<void> _searchArea(String text) async {
    final messenger = ScaffoldMessenger.of(context);
    final found = await LocationService.instance.search(text);
    if (found != null) {
      await LocationService.instance.set(found);
    } else {
      messenger.showSnackBar(
        SnackBar(
          content: Text('Could not find "$text". Try a city or pincode.'),
        ),
      );
    }
  }

  // ==========================================
  // STEP 12: BOTTOM NAVIGATION BAR (4 TABS)
  // ==========================================

  Widget _buildBottomNavigationBar() {
    return Container(
      height: 68,
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(
          top: BorderSide(color: Color(0xFFEDEDED), width: 1.0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavTab(0, Icons.home_rounded, 'Home'),
          _buildNavTab(1, Icons.explore_rounded, 'Explore'),
          _buildNavTab(2, Icons.bookmark_border_rounded, 'Bookings'),
          _buildNavTab(3, Icons.person_outline_rounded, 'Profile'),
        ],
      ),
    );
  }

  Widget _buildNavTab(int index, IconData icon, String label) {
    final isSelected = _selectedNavIndex == index;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _handleNavTap(index),
      child: PasswalaNavTab(icon: icon, label: label, isSelected: isSelected),
    );
  }
}

// ==========================================
// REUSABLE SHOP CARD WIDGET (STEP 8)
// ==========================================

class ShopCard extends StatelessWidget {
  final ShopItem shop;
  final VoidCallback onTap;

  const ShopCard({super.key, required this.shop, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFEDEDED)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Shop Image or Placeholder
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: CategoryStyle.of(shop.category).tint,
                borderRadius: BorderRadius.circular(14),
              ),
              child: shop.imageUrl != null && shop.imageUrl!.isNotEmpty
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.network(
                        shop.imageUrl!,
                        fit: BoxFit.cover,
                        // Decode a small copy: keeps the list scrolling smooth.
                        cacheWidth: 240,
                        errorBuilder: (context, error, stackTrace) => Center(
                          child: Icon(
                            CategoryStyle.of(shop.category).icon,
                            size: 32,
                            color: CategoryStyle.of(shop.category).color,
                          ),
                        ),
                      ),
                    )
                  : Center(
                      child: Icon(
                        CategoryStyle.of(shop.category).icon,
                        size: 32,
                        color: CategoryStyle.of(shop.category).color,
                      ),
                    ),
            ),
            const SizedBox(width: 14),

            // Shop Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          shop.name,
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (shop.isOpen != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: shop.isOpen!
                                    ? const Color(
                                        0xFF10B981,
                                      ).withValues(alpha: 0.1)
                                    : const Color(
                                        0xFFEF4444,
                                      ).withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                shop.isOpen! ? 'Open' : 'Closed',
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: shop.isOpen!
                                      ? const Color(0xFF10B981)
                                      : const Color(0xFFEF4444),
                                ),
                              ),
                            ),
                          const SizedBox(width: 6),
                          ListenableBuilder(
                            listenable: SavedItemsController.instance,
                            builder: (context, _) {
                              final isSaved =
                                  SavedItemsController.instance.isShopSaved(
                                    shop.id,
                                  ) ||
                                  shop.isFavourite;
                              return GestureDetector(
                                onTap: () => SavedItemsController.instance
                                    .toggleShop(shop),
                                child: Icon(
                                  isSaved
                                      ? Icons.favorite_rounded
                                      : Icons.favorite_border_rounded,
                                  size: 18,
                                  color: isSaved
                                      ? const Color(0xFFEF4444)
                                      : AppColors.textMuted,
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),

                  // Category & Distance
                  Text(
                    '${shop.category}${shop.distance != null ? ' • ${shop.distance}' : ''}',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),

                  if (shop.address != null && shop.address!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      shop.address!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 11.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],

                  if (shop.shortDescription != null &&
                      shop.shortDescription!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      shop.shortDescription!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 11.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],

                  const SizedBox(height: 8),

                  // Rating & View Action
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (shop.rating != null) ...[
                              const Icon(
                                Icons.star_rounded,
                                size: 15,
                                color: Color(0xFFFFB300),
                              ),
                              const SizedBox(width: 3),
                              Text(
                                shop.rating!.toStringAsFixed(1),
                                style: GoogleFonts.poppins(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(width: 8),
                            ],
                            if (shop.distanceShort != null) ...[
                              const Icon(
                                Icons.near_me_rounded,
                                size: 13,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 2),
                              Flexible(
                                child: Text(
                                  shop.distanceShort!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.poppins(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      Row(
                        children: [
                          Text(
                            'View Shop',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 3),
                          const Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 11,
                            color: AppColors.primary,
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// CUSTOM VECTOR PAINTERS (STEP 7 & STEP 11)
// ==========================================

/// Custom Vector Painter for Featured Shop Banner (Step 7)
class _ShopBannerIllustrationPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    // Stylized shopping bag
    final bagRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.25,
        size.height * 0.35,
        size.width * 0.5,
        size.height * 0.55,
      ),
      const Radius.circular(8),
    );
    canvas.drawRRect(bagRect, paint);

    // Handle
    final handlePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(size.width * 0.5, size.height * 0.35),
        width: size.width * 0.26,
        height: size.height * 0.28,
      ),
      3.14159,
      3.14159,
      false,
      handlePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Custom Vector Painter for Storefront & Shopping Bag Empty State (Step 11)
class _StorefrontIllustrationPainter extends CustomPainter {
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

    // Heart or check icon on bag
    final bagIconPaint = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(bagCenter.dx, bagCenter.dy), 3, bagIconPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
