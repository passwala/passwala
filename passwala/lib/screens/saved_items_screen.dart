import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/feature_flags.dart';
import '../controllers/saved_items_controller.dart';
import 'bookings_screen.dart';
import 'explore_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'saved_events_movies_screen.dart';
import 'saved_products_screen.dart';
import 'saved_services_screen.dart';
import 'saved_shops_screen.dart';

class SavedItemsScreen extends StatefulWidget {
  const SavedItemsScreen({super.key});

  @override
  State<SavedItemsScreen> createState() => _SavedItemsScreenState();
}

class _SavedItemsScreenState extends State<SavedItemsScreen> {
  int _activeNavIndex =
      3; // Saved Items usually accessed under Profile / Personal tab
  String _selectedTab =
      'All'; // 'All', 'Shops', 'Products', 'Services', 'Events', 'Movies'

  @override
  void initState() {
    super.initState();
    SavedItemsController.instance.addListener(_onControllerChanged);
    SavedItemsController.instance.loadFromServer();
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    SavedItemsController.instance.removeListener(_onControllerChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 600;

    final controller = SavedItemsController.instance;
    final shopsCount = controller.savedShops.length;
    final productsCount = controller.savedProducts.length;
    final servicesCount = controller.savedServices.length;
    final eventsCount = controller.savedEvents.length;
    final moviesCount = controller.savedMovies.length;
    final totalCount = controller.totalCount;

    Widget body = Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 20,
            color: Color(0xFF171717),
          ),
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const HomeScreen()),
              );
            }
          },
        ),
        title: Text(
          'Saved Items',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF171717),
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFFEDEDED), height: 1),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Notice Banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1E6),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFFFD8BF)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      color: Color(0xFFFF6B00),
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Saved items are kept in your Passwala account.',
                        style: GoogleFonts.poppins(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          height: 1.4,
                          color: const Color(0xFF171717),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Subtitle & Total Count
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Your Wishlist',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF171717),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Everything you love, all in one place.',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: const Color(0xFF6B6B6B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF1E6),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '$totalCount saved',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFFF6B00),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // Filter Tabs (All, Shops, Products, Services, Events, Movies)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children:
                      [
                        'All',
                        'Shops',
                        'Products',
                        'Services',
                        'Events',
                        if (FeatureFlags.showMovies) 'Movies',
                      ].map((tab) {
                        final isSelected = _selectedTab == tab;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: FilterChip(
                            selected: isSelected,
                            label: Text(tab),
                            labelStyle: GoogleFonts.poppins(
                              fontSize: 12.5,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: isSelected
                                  ? Colors.white
                                  : const Color(0xFF171717),
                            ),
                            backgroundColor: Colors.white,
                            selectedColor: const Color(0xFFFF6B00),
                            side: BorderSide(
                              color: isSelected
                                  ? const Color(0xFFFF6B00)
                                  : const Color(0xFFEDEDED),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            onSelected: (selected) {
                              setState(() => _selectedTab = tab);
                            },
                          ),
                        );
                      }).toList(),
                ),
              ),

              const SizedBox(height: 20),

              // Category Cards Grid / Overview
              Text(
                'Browse by Category',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF171717),
                ),
              ),
              const SizedBox(height: 12),

              Column(
                children: [
                  if (_selectedTab == 'All' || _selectedTab == 'Shops')
                    _buildCategoryCard(
                      icon: Icons.storefront_outlined,
                      title: 'Shops & Stores',
                      count: shopsCount,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SavedShopsScreen(),
                          ),
                        );
                      },
                    ),
                  if (_selectedTab == 'All' || _selectedTab == 'Products')
                    _buildCategoryCard(
                      icon: Icons.shopping_bag_outlined,
                      title: 'Products & Groceries',
                      count: productsCount,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SavedProductsScreen(),
                          ),
                        );
                      },
                    ),
                  if (_selectedTab == 'All' || _selectedTab == 'Services')
                    _buildCategoryCard(
                      icon: Icons.handyman_outlined,
                      title: 'Home & Professional Services',
                      count: servicesCount,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SavedServicesScreen(),
                          ),
                        );
                      },
                    ),
                  if (_selectedTab == 'All' || _selectedTab == 'Events')
                    _buildCategoryCard(
                      icon: Icons.celebration_outlined,
                      title: 'Events & Experiences',
                      count: eventsCount,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SavedEventsMoviesScreen(
                              initialTabIndex: 0,
                            ),
                          ),
                        );
                      },
                    ),
                  if (FeatureFlags.showMovies &&
                      (_selectedTab == 'All' || _selectedTab == 'Movies'))
                    _buildCategoryCard(
                      icon: Icons.movie_outlined,
                      title: 'Movies & Entertainment',
                      count: moviesCount,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SavedEventsMoviesScreen(
                              initialTabIndex: 1,
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),

              const SizedBox(height: 24),

              // Recently Saved Section OR Clean Empty State
              if (totalCount == 0)
                _buildOverallEmptyState()
              else
                _buildRecentlySavedSection(controller),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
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

  Widget _buildCategoryCard({
    required IconData icon,
    required String title,
    required int count,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEDEDED)),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF1E6),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: const Color(0xFFFF6B00), size: 22),
        ),
        title: Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF171717),
          ),
        ),
        subtitle: Text(
          '$count items saved',
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: const Color(0xFF6B6B6B),
          ),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios_rounded,
          size: 15,
          color: Color(0xFFB0B0B0),
        ),
      ),
    );
  }

  Widget _buildOverallEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFEDEDED)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: const BoxDecoration(
              color: Color(0xFFFFF1E6),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.favorite_border_rounded,
              size: 40,
              color: Color(0xFFFF6B00),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'No Saved Items Yet',
            style: GoogleFonts.poppins(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF171717),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Explore neighborhood stores, home services, and city events, and tap the heart icon to save your favourites for quick access.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 12.5,
              height: 1.45,
              color: const Color(0xFF6B6B6B),
            ),
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: 170,
            height: 44,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ExploreScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.explore_outlined, size: 18),
              label: Text(
                'Explore Now',
                style: GoogleFonts.poppins(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF6B00),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentlySavedSection(SavedItemsController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recently Saved in Session',
          style: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF171717),
          ),
        ),
        const SizedBox(height: 12),
        // Display sample preview of actual saved items across categories
        ...controller.savedShops
            .take(2)
            .map(
              (shop) => _buildPreviewCard(
                category: 'Shop',
                title: shop.name,
                subtitle: shop.category,
                icon: Icons.storefront_rounded,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SavedShopsScreen(),
                    ),
                  );
                },
              ),
            ),
        ...controller.savedProducts
            .take(2)
            .map(
              (prod) => _buildPreviewCard(
                category: 'Product',
                title: prod.name,
                subtitle:
                    '₹${prod.price.toStringAsFixed(0)} • ${prod.category}',
                icon: Icons.shopping_basket_rounded,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SavedProductsScreen(),
                    ),
                  );
                },
              ),
            ),
        ...controller.savedServices
            .take(2)
            .map(
              (serv) => _buildPreviewCard(
                category: 'Service',
                title: serv.name,
                subtitle: serv.serviceCategory,
                icon: Icons.handyman_rounded,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SavedServicesScreen(),
                    ),
                  );
                },
              ),
            ),
        ...controller.savedEvents
            .take(2)
            .map(
              (ev) => _buildPreviewCard(
                category: 'Event',
                title: ev.title,
                subtitle: ev.category,
                icon: Icons.celebration_rounded,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          const SavedEventsMoviesScreen(initialTabIndex: 0),
                    ),
                  );
                },
              ),
            ),
        if (FeatureFlags.showMovies)
          ...controller.savedMovies
              .take(2)
              .map(
                (mov) => _buildPreviewCard(
                  category: 'Movie',
                  title: mov.title,
                  subtitle: mov.genre,
                  icon: Icons.movie_rounded,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            const SavedEventsMoviesScreen(initialTabIndex: 1),
                      ),
                    );
                  },
                ),
              ),
      ],
    );
  }

  Widget _buildPreviewCard({
    required String category,
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEDEDED)),
      ),
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: [
            Icon(icon, size: 20, color: const Color(0xFFFF6B00)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF1E6),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          category,
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFFFF6B00),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          title,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF171717),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 11.5,
                      color: const Color(0xFF6B6B6B),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14,
              color: Color(0xFFCCCCCC),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFEDEDED), width: 1)),
      ),
      child: BottomNavigationBar(
        currentIndex: _activeNavIndex,
        onTap: (index) {
          setState(() => _activeNavIndex = index);
          if (index == 0) {
            Navigator.popUntil(context, (route) => route.isFirst);
          } else if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ExploreScreen()),
            );
          } else if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const BookingsScreen()),
            );
          } else if (index == 3) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ProfileScreen()),
            );
          }
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFFFF6B00),
        unselectedItemColor: const Color(0xFF9E9E9E),
        selectedLabelStyle: GoogleFonts.poppins(
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: GoogleFonts.poppins(
          fontSize: 11,
          fontWeight: FontWeight.w500,
        ),
        elevation: 0,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.explore_outlined),
            activeIcon: Icon(Icons.explore_rounded),
            label: 'Explore',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today_outlined),
            activeIcon: Icon(Icons.calendar_today_rounded),
            label: 'Bookings',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline_rounded),
            activeIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
