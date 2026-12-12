import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../widgets/passwala_nav_tab.dart';
import 'bookings_screen.dart';
import 'explore_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'service_listing_screen.dart';

/// Service Category Data Model
class ServiceCategoryItem {
  final String title;
  final String description;
  final IconData icon;

  const ServiceCategoryItem({
    required this.title,
    required this.description,
    required this.icon,
  });
}

/// Passwala – Screen 24: Service Categories Screen
///
/// Features:
/// 1. Premium Header:
///    - Back button, Title: "Services Near You", and Location Selector
/// 2. Search Bar:
///    - Live category search filtering with dynamic clear button
/// 3. Popular Services Section:
///    - Quick-filter chips for frequent local services
/// 4. Featured Banner:
///    - "Verified Neighbourhood Experts" premium banner
/// 5. Two-Column Category Grid:
///    - 16 distinct service categories with clean Apple-inspired layout
///    - Displays title, icon, and short description (no fake counts)
/// 6. Empty Search State:
///    - Helpful fallback when query doesn't match any service category
/// 7. Consistent Passwala Bottom Navigation (Home, Explore, Bookings, Profile)
/// 8. Responsive Desktop Wrapper (> 600px)
class ServiceCategoriesScreen extends StatefulWidget {
  final String? initialLocation;
  final VoidCallback? onHomeTap;
  final VoidCallback? onExploreTap;
  final VoidCallback? onBookingsTap;
  final VoidCallback? onProfileTap;

  const ServiceCategoriesScreen({
    super.key,
    this.initialLocation,
    this.onHomeTap,
    this.onExploreTap,
    this.onBookingsTap,
    this.onProfileTap,
  });

  @override
  State<ServiceCategoriesScreen> createState() =>
      _ServiceCategoriesScreenState();
}

class _ServiceCategoriesScreenState extends State<ServiceCategoriesScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  late String _selectedLocation;
  int _activeNavIndex = 1; // Explore tab active

  final List<String> _popularShortcuts = const [
    'Home Cleaning',
    'Plumbing',
    'Electrician',
    'AC Repair',
    'Beauty & Salon',
    'Appliance Repair',
  ];

  final List<ServiceCategoryItem> _allCategories = const [
    ServiceCategoryItem(
      title: 'Home Cleaning',
      description: 'Deep cleaning, dusting & housekeeping',
      icon: Icons.cleaning_services_outlined,
    ),
    ServiceCategoryItem(
      title: 'Plumbing',
      description: 'Pipes, leakage, taps & sanitary fittings',
      icon: Icons.plumbing_outlined,
    ),
    ServiceCategoryItem(
      title: 'Electrician',
      description: 'Wiring, switches, fuse & fan repairs',
      icon: Icons.bolt_outlined,
    ),
    ServiceCategoryItem(
      title: 'AC Repair',
      description: 'Servicing, gas refill & installations',
      icon: Icons.ac_unit_outlined,
    ),
    ServiceCategoryItem(
      title: 'Carpenter',
      description: 'Furniture repair, doors & assembly',
      icon: Icons.handyman_outlined,
    ),
    ServiceCategoryItem(
      title: 'Painting',
      description: 'Interior, exterior & wall waterproofing',
      icon: Icons.format_paint_outlined,
    ),
    ServiceCategoryItem(
      title: 'Pest Control',
      description: 'Termite, cockroach & bed bug treatment',
      icon: Icons.pest_control_outlined,
    ),
    ServiceCategoryItem(
      title: 'Beauty & Salon',
      description: 'Haircut, facial, grooming & spa at home',
      icon: Icons.face_retouching_natural_outlined,
    ),
    ServiceCategoryItem(
      title: 'Appliance Repair',
      description: 'Refrigerator, washing machine & microwave',
      icon: Icons.microwave_outlined,
    ),
    ServiceCategoryItem(
      title: 'Computer & Mobile Repair',
      description: 'Screen replacement, OS & laptop service',
      icon: Icons.devices_outlined,
    ),
    ServiceCategoryItem(
      title: 'Photography',
      description: 'Portraits, family events & functions',
      icon: Icons.camera_alt_outlined,
    ),
    ServiceCategoryItem(
      title: 'Tutors',
      description: 'School subjects, languages & coaching',
      icon: Icons.school_outlined,
    ),
    ServiceCategoryItem(
      title: 'Fitness & Yoga',
      description: 'Personal training & home wellness sessions',
      icon: Icons.fitness_center_outlined,
    ),
    ServiceCategoryItem(
      title: 'Event Services',
      description: 'Decoration, catering & sound equipment',
      icon: Icons.celebration_outlined,
    ),
    ServiceCategoryItem(
      title: 'Vehicle Repair',
      description: 'Doorstep bike & car servicing & battery',
      icon: Icons.two_wheeler_outlined,
    ),
    ServiceCategoryItem(
      title: 'Other Services',
      description: 'Explore more verified local professionals',
      icon: Icons.more_horiz_rounded,
    ),
  ];

  late List<ServiceCategoryItem> _filteredCategories;

  @override
  void initState() {
    super.initState();
    _selectedLocation = widget.initialLocation ?? 'Navrangpura, Ahmedabad';
    _filteredCategories = List.from(_allCategories);
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final query = _searchController.text.trim().toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredCategories = List.from(_allCategories);
      } else {
        _filteredCategories = _allCategories.where((cat) {
          return cat.title.toLowerCase().contains(query) ||
              cat.description.toLowerCase().contains(query);
        }).toList();
      }
    });
  }

  void _navigateToServiceListing(String categoryTitle) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ServiceListingScreen(
          initialCategory: categoryTitle,
          initialLocation: _selectedLocation,
          onHomeTap: widget.onHomeTap,
          onExploreTap: widget.onExploreTap,
          onBookingsTap: widget.onBookingsTap,
          onProfileTap: widget.onProfileTap,
        ),
      ),
    );
  }

  void _showLocationPicker() {
    final locations = [
      'Navrangpura, Ahmedabad',
      'Vastrapur, Ahmedabad',
      'Bodakdev, Ahmedabad',
      'Satellite, Ahmedabad',
      'Paldi, Ahmedabad',
      'Thaltej, Ahmedabad',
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
                'Select Neighbourhood',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF171717),
                ),
              ),
              const SizedBox(height: 12),
              ...locations.map((loc) {
                final isSelected = _selectedLocation == loc;
                return InkWell(
                  onTap: () {
                    setState(() {
                      _selectedLocation = loc;
                    });
                    Navigator.of(context).pop();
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
                        Icon(
                          Icons.location_on_outlined,
                          size: 18,
                          color: isSelected
                              ? AppColors.primary
                              : const Color(0xFF6B6B6B),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          loc,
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

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth > 600;

        Widget content = Scaffold(
          backgroundColor: const Color(0xFFFAFAFA),
          body: SafeArea(
            child: Column(
              children: [
                // 1. Premium Header
                _buildHeader(),

                // Scrollable Content
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 2. Search Bar
                        _buildSearchBar(),

                        const SizedBox(height: 14),

                        // 3. Popular Services Chips
                        _buildPopularShortcuts(),

                        const SizedBox(height: 16),

                        // 4. Featured Banner
                        _buildFeaturedBanner(),

                        const SizedBox(height: 20),

                        // Section Title
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'All Categories',
                              style: GoogleFonts.poppins(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF171717),
                              ),
                            ),
                            Text(
                              '${_filteredCategories.length} categories',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF6B6B6B),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        // 5. Two-Column Category Grid or Empty Search State
                        if (_filteredCategories.isEmpty)
                          _buildEmptySearchState()
                        else
                          _buildCategoryGrid(),
                      ],
                    ),
                  ),
                ),

                // 7. Bottom Navigation
                _buildBottomNavigation(),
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

          // Title & Location
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Services Near You',
                  style: GoogleFonts.poppins(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF171717),
                  ),
                ),
                const SizedBox(height: 2),
                GestureDetector(
                  onTap: _showLocationPicker,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 13,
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
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF6B6B6B),
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 14,
                        color: Color(0xFF6B6B6B),
                      ),
                    ],
                  ),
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
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEDEDED)),
      ),
      child: Row(
        children: [
          const Icon(Icons.search_rounded, size: 20, color: Color(0xFF6B6B6B)),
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
                hintText: 'Search services (cleaning, plumbing, salon)...',
                hintStyle: GoogleFonts.poppins(
                  fontSize: 13,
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
                _onSearchChanged();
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
    );
  }

  // ==========================================
  // 3. POPULAR SHORTCUTS
  // ==========================================

  Widget _buildPopularShortcuts() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: _popularShortcuts.map((title) {
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: InkWell(
              onTap: () => _navigateToServiceListing(title),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFEDEDED)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.trending_up_rounded,
                      size: 14,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      title,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF333333),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ==========================================
  // 4. FEATURED BANNER
  // ==========================================

  Widget _buildFeaturedBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.lightOrange,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'LOCAL PROS',
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Verified Neighbourhood Experts',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF171717),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Book trusted carpenters, plumbers, cleaning experts & more at your doorstep.',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF555555),
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Icon(
                Icons.verified_user_outlined,
                size: 28,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // 5. TWO-COLUMN CATEGORY GRID
  // ==========================================

  Widget _buildCategoryGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _filteredCategories.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.05,
      ),
      itemBuilder: (context, index) {
        final cat = _filteredCategories[index];
        return InkWell(
          onTap: () => _navigateToServiceListing(cat.title),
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Icon pill
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.lightOrange,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Icon(cat.icon, size: 20, color: AppColors.primary),
                  ),
                ),
                const Spacer(),
                // Title
                Text(
                  cat.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF171717),
                  ),
                ),
                const SizedBox(height: 3),
                // Short Description
                Text(
                  cat.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF6B6B6B),
                    height: 1.25,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ==========================================
  // 6. EMPTY SEARCH STATE
  // ==========================================

  Widget _buildEmptySearchState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 36),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEDEDED)),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.search_off_rounded,
            size: 38,
            color: Color(0xFFB0B0B0),
          ),
          const SizedBox(height: 12),
          Text(
            'No Service Category Found',
            style: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF171717),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Try searching with a different keyword like "cleaning" or "plumbing".',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF6B6B6B),
            ),
          ),
          const SizedBox(height: 14),
          TextButton(
            onPressed: () {
              _searchController.clear();
              _onSearchChanged();
            },
            child: Text(
              'Reset Search',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // 7. BOTTOM NAVIGATION
  // ==========================================

  Widget _buildBottomNavigation() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFEDEDED), width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(0, Icons.home_outlined, Icons.home_rounded, 'Home'),
              _buildNavItem(
                1,
                Icons.explore_outlined,
                Icons.explore_rounded,
                'Explore',
              ),
              _buildNavItem(
                2,
                Icons.calendar_today_outlined,
                Icons.calendar_today_rounded,
                'Bookings',
              ),
              _buildNavItem(
                3,
                Icons.person_outline_rounded,
                Icons.person_rounded,
                'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    int index,
    IconData outlineIcon,
    IconData filledIcon,
    String label,
  ) {
    final isSelected = _activeNavIndex == index;

    return InkWell(
      onTap: () {
        setState(() {
          _activeNavIndex = index;
        });

        if (index == 0) {
          if (widget.onHomeTap != null) {
            widget.onHomeTap!();
          } else {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const HomeScreen()),
              (route) => false,
            );
          }
        } else if (index == 1) {
          if (widget.onExploreTap != null) {
            widget.onExploreTap!();
          } else {
            Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const ExploreScreen()));
          }
        } else if (index == 2) {
          if (widget.onBookingsTap != null) {
            widget.onBookingsTap!();
          } else {
            Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const BookingsScreen()));
          }
        } else if (index == 3) {
          if (widget.onProfileTap != null) {
            widget.onProfileTap!();
          } else {
            Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const ProfileScreen()));
          }
        }
      },
      child: PasswalaNavTab(
        icon: isSelected ? filledIcon : outlineIcon,
        label: label,
        isSelected: isSelected,
      ),
    );
  }
}
