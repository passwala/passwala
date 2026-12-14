import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/location_service.dart';
import '../constants/app_colors.dart';
import '../services/api_service.dart';
import 'service_categories_screen.dart';
import 'service_details_screen.dart';
import '../widgets/app_bottom_nav.dart';

/// Passwala – Reusable Service Provider Model
class ServiceProvider {
  final String id;
  final String name;
  final String serviceCategory;
  final String? description;
  final String? imageUrl;
  final String? address;
  final String? distance;
  final double? rating;
  final int? reviewCount;
  final double? startingPrice;
  final String? priceUnit;
  final bool? isAvailable;
  final bool isVerified;
  final String? contactPhone;
  final String? workingHours;
  final List<String>? servicesOffered;
  final bool isFavourite;

  const ServiceProvider({
    required this.id,
    required this.name,
    required this.serviceCategory,
    this.description,
    this.imageUrl,
    this.address,
    this.distance,
    this.rating,
    this.reviewCount,
    this.startingPrice,
    this.priceUnit,
    this.isAvailable,
    this.isVerified = false,
    this.contactPhone,
    this.workingHours,
    this.servicesOffered,
    this.isFavourite = false,
  });

  /// From GET /api/app/services.
  factory ServiceProvider.fromServer(Map<String, dynamic> v) {
    final category = v['category'] as Map<String, dynamic>?;
    final minutes = v['duration_min'] as int?;
    return ServiceProvider(
      id: v['id'].toString(),
      name: v['name']?.toString() ?? '',
      serviceCategory: category?['name']?.toString() ?? 'Other Services',
      description: v['description']?.toString(),
      imageUrl: v['image_url']?.toString(),
      address: v['city']?.toString(),
      // A rating is shown only once someone has reviewed it.
      rating: ((v['rating_count'] as num?) ?? 0) > 0
          ? double.tryParse(v['rating']?.toString() ?? '')
          : null,
      reviewCount: v['rating_count'] as int?,
      startingPrice: double.tryParse(v['base_price']?.toString() ?? ''),
      priceUnit: minutes != null ? 'per visit (~$minutes min)' : 'per visit',
      isAvailable: v['is_active'] == true,
      contactPhone: v['provider_phone']?.toString(),
      servicesOffered: [
        if ((v['name']?.toString() ?? '').isNotEmpty) v['name'].toString(),
      ],
    );
  }

  ServiceProvider copyWith({
    String? id,
    String? name,
    String? serviceCategory,
    String? description,
    String? imageUrl,
    String? address,
    String? distance,
    double? rating,
    int? reviewCount,
    double? startingPrice,
    String? priceUnit,
    bool? isAvailable,
    bool? isVerified,
    String? contactPhone,
    String? workingHours,
    List<String>? servicesOffered,
    bool? isFavourite,
  }) {
    return ServiceProvider(
      id: id ?? this.id,
      name: name ?? this.name,
      serviceCategory: serviceCategory ?? this.serviceCategory,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      address: address ?? this.address,
      distance: distance ?? this.distance,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      startingPrice: startingPrice ?? this.startingPrice,
      priceUnit: priceUnit ?? this.priceUnit,
      isAvailable: isAvailable ?? this.isAvailable,
      isVerified: isVerified ?? this.isVerified,
      contactPhone: contactPhone ?? this.contactPhone,
      workingHours: workingHours ?? this.workingHours,
      servicesOffered: servicesOffered ?? this.servicesOffered,
      isFavourite: isFavourite ?? this.isFavourite,
    );
  }
}

/// Passwala – Screen 25: Service Listing Screen
///
/// Features:
/// 1. Dynamic Category Header:
///    - Reflects the active category filter (e.g. "Home Cleaning Services" or "All Local Services")
///    - Location indicator with neighbourhood selector
/// 2. Search Field:
///    - Client-side search filtering across provider name and services
/// 3. Horizontally Scrollable Category Filter Chips:
///    - Real-time category selection with Passwala orange active state
/// 4. Sort and Filter Toolbar:
///    - Sort options: Recommended, Nearest, Highest Rated, Price: Low to High
/// 5. Provider Listing Cards:
///    - Image thumbnail or vector icon placeholder
///    - Name, service type, and verified badge
///    - Address, distance, and verified rating (only when supplied)
///    - Starting price with unit and availability status
/// 6. Clean Empty State:
///    - "No Service Providers Yet" with custom illustration
///    - "Explore Other Categories" action routing back to Screen 24
/// 7. Responsive Desktop Wrapper (> 600px)
class ServiceListingScreen extends StatefulWidget {
  final String? initialCategory;
  final String? initialLocation;
  final List<ServiceProvider>? initialProviders;
  final VoidCallback? onHomeTap;
  final VoidCallback? onExploreTap;
  final VoidCallback? onBookingsTap;
  final VoidCallback? onProfileTap;

  const ServiceListingScreen({
    super.key,
    this.initialCategory,
    this.initialLocation,
    this.initialProviders,
    this.onHomeTap,
    this.onExploreTap,
    this.onBookingsTap,
    this.onProfileTap,
  });

  @override
  State<ServiceListingScreen> createState() => _ServiceListingScreenState();
}

class _ServiceListingScreenState extends State<ServiceListingScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  late String _selectedCategory;
  late String _selectedLocation;
  String _selectedSort = 'Recommended';
  bool _onlyAvailable = false;

  late List<ServiceProvider> _allProviders;
  late List<ServiceProvider> _filteredProviders;

  final List<String> _categoryFilterChips = const [
    'All',
    'Home Cleaning',
    'Plumbing',
    'Electrician',
    'AC Repair',
    'Carpenter',
    'Painting',
    'Pest Control',
    'Beauty & Salon',
    'Appliance Repair',
    'Computer & Mobile Repair',
    'Other Services',
  ];

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory ?? 'All';
    _selectedLocation = LocationService.instance.label;

    // Strict rule: initial provider list is empty until backend APIs are active.
    _allProviders = widget.initialProviders != null
        ? List<ServiceProvider>.from(widget.initialProviders!)
        : <ServiceProvider>[];
    _filteredProviders = List.from(_allProviders);

    _searchController.addListener(_applyFiltersAndSort);
    _applyFiltersAndSort();
    if (widget.initialProviders == null) _loadFromServer();
  }

  Future<void> _loadFromServer() async {
    final r = await ApiService().getServices(
      city: LocationService.instance.city,
    );
    if (!mounted || !r.ok) return;
    _allProviders = (r.data['services'] as List? ?? [])
        .map((x) => ServiceProvider.fromServer(Map<String, dynamic>.from(x)))
        .toList();
    _applyFiltersAndSort();
  }

  @override
  void dispose() {
    _searchController.removeListener(_applyFiltersAndSort);
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _applyFiltersAndSort() {
    final query = _searchController.text.trim().toLowerCase();

    setState(() {
      _filteredProviders = _allProviders.where((provider) {
        // Search query
        if (query.isNotEmpty) {
          final matchesName = provider.name.toLowerCase().contains(query);
          final matchesCat = provider.serviceCategory.toLowerCase().contains(
            query,
          );
          if (!matchesName && !matchesCat) return false;
        }

        // Category filter
        if (_selectedCategory != 'All' &&
            provider.serviceCategory.toLowerCase() !=
                _selectedCategory.toLowerCase()) {
          return false;
        }

        // Available only filter
        if (_onlyAvailable && provider.isAvailable != true) {
          return false;
        }

        return true;
      }).toList();

      // Sort logic
      switch (_selectedSort) {
        case 'Highest Rated':
          _filteredProviders.sort(
            (a, b) => (b.rating ?? 0.0).compareTo(a.rating ?? 0.0),
          );
          break;
        case 'Price: Low to High':
          _filteredProviders.sort(
            (a, b) =>
                (a.startingPrice ?? 0.0).compareTo(b.startingPrice ?? 0.0),
          );
          break;
        case 'Nearest':
        case 'Recommended':
        default:
          break;
      }
    });
  }

  void _openSortBottomSheet() {
    final sortOptions = [
      'Recommended',
      'Nearest',
      'Highest Rated',
      'Price: Low to High',
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEDEDED),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Sort Providers By',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF171717),
                ),
              ),
              const SizedBox(height: 12),
              ...sortOptions.map((opt) {
                final isSelected = _selectedSort == opt;
                return InkWell(
                  onTap: () {
                    Navigator.of(context).pop();
                    setState(() {
                      _selectedSort = opt;
                    });
                    _applyFiltersAndSort();
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    margin: const EdgeInsets.only(bottom: 6),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.lightOrange
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Text(
                          opt,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isSelected
                                ? AppColors.primary
                                : const Color(0xFF171717),
                          ),
                        ),
                        const Spacer(),
                        if (isSelected)
                          const Icon(
                            Icons.check_rounded,
                            size: 18,
                            color: AppColors.primary,
                          ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToDetails(ServiceProvider provider) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ServiceDetailsScreen(
          provider: provider,
          onHomeTap: widget.onHomeTap,
          onExploreTap: widget.onExploreTap,
          onBookingsTap: widget.onBookingsTap,
          onProfileTap: widget.onProfileTap,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth > 600;

        Widget content = Scaffold(
          bottomNavigationBar: const AppBottomNav(current: AppTab.explore),
          backgroundColor: const Color(0xFFFAFAFA),
          body: SafeArea(
            child: Column(
              children: [
                // 1. Header Section
                _buildHeader(),

                // 2. Search Bar
                _buildSearchBar(),

                // 3. Category Filter Chips
                _buildCategoryFilterChips(),

                // 4. Sort & Filter Toolbar
                _buildToolbar(),

                // 5. Providers List or 6. Clean Empty State
                Expanded(
                  child: _filteredProviders.isEmpty
                      ? _buildEmptyState()
                      : _buildProvidersList(),
                ),
              ],
            ),
          ),
        );

        if (isDesktop) {
          return Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 480),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: const Color(0xFFEDEDED)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: content,
            ),
          );
        }

        return content;
      },
    );
  }

  // ==========================================
  // 1. HEADER SECTION
  // ==========================================

  Widget _buildHeader() {
    final title = _selectedCategory == 'All'
        ? 'All Local Services'
        : '$_selectedCategory Services';

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFEDEDED), width: 1)),
      ),
      child: Row(
        children: [
          // Back Button
          InkWell(
            onTap: () => Navigator.of(context).maybePop(),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFFFAFAFA),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFEDEDED)),
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 16,
                color: Color(0xFF171717),
              ),
            ),
          ),

          const SizedBox(width: 12),

          // Titles & Location
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF171717),
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 12,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        _selectedLocation,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: const Color(0xFF6B6B6B),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // 2. SEARCH BAR
  // ==========================================

  Widget _buildSearchBar() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Container(
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFFAFAFA),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFEDEDED)),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.search_rounded,
              size: 20,
              color: Color(0xFF6B6B6B),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _searchController,
                focusNode: _searchFocusNode,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF171717),
                ),
                decoration: InputDecoration(
                  hintText: 'Search service providers...',
                  hintStyle: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF9E9E9E),
                  ),
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
            if (_searchController.text.isNotEmpty)
              GestureDetector(
                onTap: () {
                  _searchController.clear();
                  _applyFiltersAndSort();
                },
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Color(0xFFEDEDED),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close_rounded,
                    size: 14,
                    color: Color(0xFF171717),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // 3. CATEGORY FILTER CHIPS
  // ==========================================

  Widget _buildCategoryFilterChips() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.only(bottom: 12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: _categoryFilterChips.map((cat) {
            final isSelected = _selectedCategory == cat;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: InkWell(
                onTap: () {
                  setState(() {
                    _selectedCategory = cat;
                  });
                  _applyFiltersAndSort();
                },
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary
                        : const Color(0xFFFAFAFA),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : const Color(0xFFEDEDED),
                    ),
                  ),
                  child: Text(
                    cat,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.w500,
                      color: isSelected
                          ? Colors.white
                          : const Color(0xFF333333),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  // ==========================================
  // 4. SORT & FILTER TOOLBAR
  // ==========================================

  Widget _buildToolbar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFEDEDED), width: 1)),
      ),
      child: Row(
        children: [
          // Sort Button
          Flexible(
            flex: 10,
            child: InkWell(
              onTap: _openSortBottomSheet,
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFAFAFA),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFEDEDED)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.sort_rounded,
                      size: 16,
                      color: Color(0xFF171717),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        _selectedSort,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF171717),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 16,
                      color: Color(0xFF6B6B6B),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(width: 8),

          // Available now toggle
          InkWell(
            onTap: () {
              setState(() {
                _onlyAvailable = !_onlyAvailable;
              });
              _applyFiltersAndSort();
            },
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: _onlyAvailable
                    ? AppColors.lightOrange
                    : const Color(0xFFFAFAFA),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: _onlyAvailable
                      ? AppColors.primary
                      : const Color(0xFFEDEDED),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _onlyAvailable
                          ? AppColors.primary
                          : const Color(0xFF10B981),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Available Now',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _onlyAvailable
                          ? AppColors.primary
                          : const Color(0xFF171717),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const Spacer(),

          if (_allProviders.isNotEmpty)
            Flexible(
              flex: 10,
              child: Text(
                '${_filteredProviders.length} found',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF6B6B6B),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ==========================================
  // 5. PROVIDERS LIST
  // ==========================================

  Widget _buildProvidersList() {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      physics: const BouncingScrollPhysics(),
      itemCount: _filteredProviders.length,
      separatorBuilder: (ctx, i) => const SizedBox(height: 12),
      itemBuilder: (ctx, i) {
        final provider = _filteredProviders[i];
        return _ServiceProviderCard(
          provider: provider,
          onTap: () => _navigateToDetails(provider),
        );
      },
    );
  }

  // ==========================================
  // 6. CLEAN EMPTY STATE
  // ==========================================

  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.lightOrange,
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Icon(
                  Icons.handyman_outlined,
                  size: 38,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'No Service Providers Yet',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF171717),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'We are currently onboarding verified local professionals in this category. Please check again soon.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF6B6B6B),
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (_) => ServiceCategoriesScreen(
                      initialLocation: _selectedLocation,
                      onHomeTap: widget.onHomeTap,
                      onExploreTap: widget.onExploreTap,
                      onBookingsTap: widget.onBookingsTap,
                      onProfileTap: widget.onProfileTap,
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'Explore Other Categories',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// REUSABLE SERVICE PROVIDER CARD
// ==========================================

class _ServiceProviderCard extends StatelessWidget {
  final ServiceProvider provider;
  final VoidCallback onTap;

  const _ServiceProviderCard({required this.provider, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final hasImage =
        provider.imageUrl != null && provider.imageUrl!.trim().isNotEmpty;
    final hasRating = provider.rating != null;
    final hasDistance =
        provider.distance != null && provider.distance!.isNotEmpty;
    final hasPrice = provider.startingPrice != null;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFEDEDED)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Provider Avatar / Image
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 72,
                height: 72,
                color: const Color(0xFFFAFAFA),
                child: hasImage
                    ? Image.network(
                        provider.imageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (ctx, err, st) =>
                            _buildAvatarPlaceholder(),
                      )
                    : _buildAvatarPlaceholder(),
              ),
            ),

            const SizedBox(width: 12),

            // Provider Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          provider.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF171717),
                          ),
                        ),
                      ),
                      if (provider.isVerified) ...[
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.verified_rounded,
                          size: 16,
                          color: AppColors.primary,
                        ),
                      ],
                    ],
                  ),

                  const SizedBox(height: 2),

                  // Service Category Pill
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.lightOrange,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      provider.serviceCategory,
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),

                  const SizedBox(height: 6),

                  // Rating and Distance row
                  Row(
                    children: [
                      if (hasRating) ...[
                        const Icon(
                          Icons.star_rounded,
                          size: 14,
                          color: Color(0xFFFFB800),
                        ),
                        const SizedBox(width: 2),
                        Text(
                          provider.rating!.toStringAsFixed(1),
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF171717),
                          ),
                        ),
                        if (provider.reviewCount != null) ...[
                          const SizedBox(width: 2),
                          Text(
                            '(${provider.reviewCount})',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: const Color(0xFF6B6B6B),
                            ),
                          ),
                        ],
                      ],
                      if (hasRating && hasDistance) ...[
                        const SizedBox(width: 8),
                        const Text(
                          '•',
                          style: TextStyle(color: Color(0xFFD4D4D4)),
                        ),
                        const SizedBox(width: 8),
                      ],
                      if (hasDistance) ...[
                        const Icon(
                          Icons.location_on_outlined,
                          size: 12,
                          color: Color(0xFF6B6B6B),
                        ),
                        const SizedBox(width: 2),
                        Text(
                          provider.distance!,
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: const Color(0xFF6B6B6B),
                          ),
                        ),
                      ],
                    ],
                  ),

                  const SizedBox(height: 6),

                  // Starting price
                  if (hasPrice)
                    Text(
                      'Starting at ₹${provider.startingPrice!.toStringAsFixed(0)}${provider.priceUnit != null ? " / ${provider.priceUnit}" : ""}',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF171717),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatarPlaceholder() {
    return Container(
      color: AppColors.lightOrange.withValues(alpha: 0.6),
      child: const Center(
        child: Icon(Icons.person_rounded, size: 32, color: AppColors.primary),
      ),
    );
  }
}
