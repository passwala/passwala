import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/feature_flags.dart';
import '../constants/app_colors.dart';
import 'community_home_screen.dart';
import 'events_home_screen.dart';
import 'global_search_screen.dart';
import 'movies_home_screen.dart';
import 'nearby_shops_screen.dart';
import 'rides_screen.dart';
import 'saved_items_screen.dart';
import 'service_categories_screen.dart';
import 'shop_categories_screen.dart';

/// Passwala – Screen 74: Discover Categories
///
/// Features:
/// 1. Header: "Discover Categories" with "Find everything around you."
/// 2. Global search CTA bar at top -> Screen 70 (GlobalSearchScreen)
/// 3. Saved items shortcut action -> Screen 65 (SavedItemsScreen)
/// 4. Primary category grid:
///    - Shops & Stores -> Screen 13 (NearbyShopsScreen)
///    - Services -> Screen 24 (ServiceCategoriesScreen)
///    - Rides & Mobility -> Screen 30 (RidesScreen)
///    - Community -> Screen 35 (CommunityHomeScreen)
///    - Events -> Screen 40 (EventsHomeScreen)
///    - Movies & Entertainment -> Screen 45 (MoviesHomeScreen)
/// 5. Quick discovery shortcuts
/// 6. Responsive desktop container wrapper
class DiscoverCategoriesScreen extends StatelessWidget {
  const DiscoverCategoriesScreen({super.key});

  final List<Map<String, dynamic>> _categories = const [
    {
      'title': 'Shops & Stores',
      'subtitle': 'Groceries, electronics, fashion & daily essentials',
      'icon': Icons.storefront_rounded,
      'color': Color(0xFFFF6B00),
      'screen': NearbyShopsScreen(),
      'itemCount': 'Local Stores',
    },
    {
      'title': 'Products',
      'subtitle': 'Discover products from nearby shops.',
      'icon': Icons.shopping_bag_outlined,
      'color': Color(0xFFE55800),
      'screen': ShopCategoriesScreen(),
      'itemCount': 'Categories',
    },
    {
      'title': 'Home Services',
      'subtitle': 'Plumbers, electricians, cleaning & verified pros',
      'icon': Icons.build_rounded,
      'color': Color(0xFFF59E0B),
      'screen': ServiceCategoriesScreen(),
      'itemCount': 'Expert Help',
    },
    if (FeatureFlags.showRides)
      {
        'title': 'Rides & Mobility',
        'subtitle': 'Cabs, auto rickshaws, bike taxis & car rentals',
        'icon': Icons.directions_car_rounded,
        'color': Color(0xFFFF8A24),
        'screen': RidesScreen(),
        'itemCount': 'Instant Book',
      },
    if (FeatureFlags.showCommunity)
      {
        'title': 'Community & Social',
        'subtitle': 'Neighbourhood chats, local news & group activities',
        'icon': Icons.groups_rounded,
        'color': Color(0xFFC2410C),
        'screen': CommunityHomeScreen(),
        'itemCount': 'Neighbours',
      },
    {
      'title': 'Events & Shows',
      'subtitle': 'Live concerts, sports, workshops & exhibitions',
      'icon': Icons.celebration_rounded,
      'color': Color(0xFFEA580C),
      'screen': EventsHomeScreen(),
      'itemCount': 'Happening Soon',
    },
    if (FeatureFlags.showMovies)
      {
        'title': 'Movies & Cinema',
        'subtitle': 'Now showing, movie tickets & advance bookings',
        'icon': Icons.movie_rounded,
        'color': Color(0xFFFF5200),
        'screen': MoviesHomeScreen(),
        'itemCount': 'In Theatres',
      },
  ];

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 600;

    final body = Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Color(0xFF171717),
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
          tooltip: 'Back',
        ),
        title: Text(
          'Discover Categories',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF171717),
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(
              Icons.bookmark_outline_rounded,
              color: Color(0xFF171717),
            ),
            tooltip: 'Saved Items',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SavedItemsScreen()),
              );
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Search CTA Bar
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const GlobalSearchScreen(),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  height: 50,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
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
                    children: [
                      const Icon(
                        Icons.search_rounded,
                        color: AppColors.primary,
                        size: 22,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          (FeatureFlags.showRides ||
                                  FeatureFlags.showCommunity ||
                                  FeatureFlags.showMovies)
                              ? 'Search shops, services, rides, events...'
                              : 'Search shops, services, events...',
                          style: GoogleFonts.poppins(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF999999),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF1E6),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Search',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFFFF6B00),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Subtitle
              Text(
                'Explore All Modules',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF171717),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                (FeatureFlags.showRides ||
                        FeatureFlags.showCommunity ||
                        FeatureFlags.showMovies)
                    ? 'Find products, book services, schedule rides, and discover events near you.'
                    : 'Find products, book services, and discover events near you.',
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF6B6B6B),
                ),
              ),

              const SizedBox(height: 16),

              // Categories Grid
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _categories.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.88,
                ),
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  final color = cat['color'] as Color;

                  return InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => cat['screen'] as Widget,
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0xFFEBEBEB)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.02),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: color.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(
                                  cat['icon'] as IconData,
                                  color: color,
                                  size: 24,
                                ),
                              ),
                              const Icon(
                                Icons.arrow_forward_rounded,
                                size: 16,
                                color: Color(0xFFCCCCCC),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Text(
                            cat['title'] as String,
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF171717),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            cat['subtitle'] as String,
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF6B6B6B),
                              height: 1.3,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF4F4F5),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              cat['itemCount'] as String,
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF666666),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 24),

              // Quick Discovery Banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFF6B00), Color(0xFFFF8A24)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFF6B00).withValues(alpha: 0.25),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Can\'t find what you need?',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      (FeatureFlags.showRides ||
                              FeatureFlags.showCommunity ||
                              FeatureFlags.showMovies)
                          ? 'Use our smart search to look across all shops, products, services, events, and movies simultaneously.'
                          : 'Use our smart search to look across all shops, products, services, and events simultaneously.',
                      style: GoogleFonts.poppins(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: Colors.white.withValues(alpha: 0.9),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 14),
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const GlobalSearchScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.search_rounded, size: 16),
                      label: Text(
                        'Open Global Search',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFFFF6B00),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );

    if (isDesktop) {
      return Scaffold(
        backgroundColor: const Color(0xFFF5F5F5),
        body: Center(
          child: Container(
            width: 410,
            height: 870,
            margin: const EdgeInsets.symmetric(vertical: 24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(38),
              border: Border.all(color: const Color(0xFFEDEDED), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: body,
          ),
        ),
      );
    }

    return body;
  }
}
