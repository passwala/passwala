import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/feature_flags.dart';
import '../constants/app_colors.dart';
import '../models/search_model.dart';
import '../services/search_history_service.dart';
import 'community_home_screen.dart';
import 'events_home_screen.dart';
import 'movies_home_screen.dart';
import 'nearby_shops_screen.dart';
import 'recent_searches_screen.dart';
import 'rides_screen.dart';
import 'search_results_screen.dart';
import 'service_categories_screen.dart';
import 'shop_categories_screen.dart';

/// Passwala – Screen 70: Global Search
///
/// Features:
/// 1. Header: "Search Passwala" with back action
/// 2. Large search input with search icon, clear button, and keyboard action
/// 3. Search category selector: All, Shops, Products, Services, Events, Movies
/// 4. Recent Searches section connected to in-memory SearchHistoryService
/// 5. Individual removal & Clear All with confirmation dialog
/// 6. "View All" link to Screen 73 (RecentSearchesScreen)
/// 7. Popular Categories section navigating to existing discovery screens
/// 8. Navigates cleanly to Screen 71 (SearchResultsScreen) on search
/// 9. Responsive desktop container wrapper
class GlobalSearchScreen extends StatefulWidget {
  final String? initialQuery;
  final String initialCategory;

  const GlobalSearchScreen({
    super.key,
    this.initialQuery,
    this.initialCategory = 'All',
  });

  @override
  State<GlobalSearchScreen> createState() => _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends State<GlobalSearchScreen> {
  late TextEditingController _searchController;
  late String _selectedCategory;

  final List<String> _categories = [
    'All',
    'Shops',
    'Products',
    'Services',
    'Events',
    if (FeatureFlags.showMovies) 'Movies',
  ];

  final List<Map<String, dynamic>> _popularCategories = const [
    {
      'title': 'Shops',
      'subtitle': 'Local stores & essentials',
      'icon': Icons.storefront_rounded,
      'color': Color(0xFFFF6B00),
      'screen': NearbyShopsScreen(),
    },
    {
      'title': 'Products',
      'subtitle': 'Discover products from nearby shops',
      'icon': Icons.shopping_bag_outlined,
      'color': Color(0xFFE55800),
      'screen': ShopCategoriesScreen(),
    },
    {
      'title': 'Services',
      'subtitle': 'Repairs, salon & home help',
      'icon': Icons.build_rounded,
      'color': Color(0xFFF59E0B),
      'screen': ServiceCategoriesScreen(),
    },
    if (FeatureFlags.showRides)
      {
        'title': 'Rides',
        'subtitle': 'Cabs, autos & rentals',
        'icon': Icons.directions_car_rounded,
        'color': Color(0xFFFF8A24),
        'screen': RidesScreen(),
      },
    if (FeatureFlags.showCommunity)
      {
        'title': 'Community',
        'subtitle': 'Neighbourhood chats & local groups',
        'icon': Icons.groups_rounded,
        'color': Color(0xFFC2410C),
        'screen': CommunityHomeScreen(),
      },
    {
      'title': 'Events',
      'subtitle': 'Festivals, music & sports',
      'icon': Icons.celebration_rounded,
      'color': Color(0xFFEA580C),
      'screen': EventsHomeScreen(),
    },
    if (FeatureFlags.showMovies)
      {
        'title': 'Movies',
        'subtitle': 'Now showing & coming soon',
        'icon': Icons.movie_rounded,
        'color': Color(0xFFFF5200),
        'screen': MoviesHomeScreen(),
      },
  ];

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.initialQuery ?? '');
    _selectedCategory = widget.initialCategory;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _executeSearch(String query, {String? categoryOverride}) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;

    final targetCategory = categoryOverride ?? _selectedCategory;
    SearchHistoryService.instance.addSearch(trimmed, category: targetCategory);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SearchResultsScreen(
          query: trimmed,
          initialCategory: targetCategory,
          filterConfig: SearchFilterConfig(category: targetCategory),
        ),
      ),
    );
  }

  void _confirmClearHistory() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Clear Recent Searches?',
          style: GoogleFonts.poppins(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF171717),
          ),
        ),
        content: Text(
          'This will remove all your session search history. This action cannot be undone.',
          style: GoogleFonts.poppins(
            fontSize: 13.5,
            color: const Color(0xFF666666),
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                color: const Color(0xFF6B6B6B),
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              SearchHistoryService.instance.clearHistory();
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              'Clear All',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 600;

    final body = Scaffold(
      backgroundColor: Colors.white,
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
          'Search Passwala',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF171717),
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: AnimatedBuilder(
          animation: SearchHistoryService.instance,
          builder: (context, _) {
            final historyList = SearchHistoryService.instance.history;
            final recentItems = historyList.take(5).toList();

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Search Bar Input
                  _buildSearchBar(),

                  const SizedBox(height: 16),

                  // Category Selector Chips
                  _buildCategoryChips(),

                  const SizedBox(height: 24),

                  // Recent Searches Section
                  if (recentItems.isNotEmpty) ...[
                    _buildRecentSearchesHeader(historyList.length),
                    const SizedBox(height: 8),
                    _buildRecentSearchesList(recentItems),
                    const SizedBox(height: 24),
                  ],

                  // Popular Categories
                  _buildPopularCategoriesSection(),

                  const SizedBox(height: 32),
                ],
              ),
            );
          },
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

  Widget _buildSearchBar() {
    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFA),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEDEDED)),
      ),
      child: Row(
        children: [
          const SizedBox(width: 14),
          const Icon(Icons.search_rounded, color: AppColors.primary, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _searchController,
              autofocus: true,
              textInputAction: TextInputAction.search,
              onSubmitted: (val) => _executeSearch(val),
              style: GoogleFonts.poppins(
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF171717),
              ),
              decoration: InputDecoration(
                hintText: _selectedCategory == 'All'
                    ? 'Search shops, products, services...'
                    : 'Search in $_selectedCategory...',
                hintStyle: GoogleFonts.poppins(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF999999),
                ),
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          if (_searchController.text.isNotEmpty)
            IconButton(
              icon: const Icon(
                Icons.close_rounded,
                size: 18,
                color: Color(0xFF6B6B6B),
              ),
              onPressed: () {
                _searchController.clear();
                setState(() {});
              },
            ),
          IconButton(
            icon: const Icon(
              Icons.arrow_forward_rounded,
              color: AppColors.primary,
              size: 20,
            ),
            onPressed: () => _executeSearch(_searchController.text),
            tooltip: 'Search',
          ),
          const SizedBox(width: 4),
        ],
      ),
    );
  }

  Widget _buildCategoryChips() {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final cat = _categories[index];
          final isSelected = _selectedCategory == cat;

          return ChoiceChip(
            label: Text(
              cat,
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                color: isSelected ? Colors.white : const Color(0xFF555555),
              ),
            ),
            selected: isSelected,
            selectedColor: const Color(0xFFFF6B00),
            backgroundColor: const Color(0xFFF4F4F5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(
                color: isSelected
                    ? const Color(0xFFFF6B00)
                    : const Color(0xFFEDEDED),
              ),
            ),
            showCheckmark: false,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            onSelected: (selected) {
              if (selected) {
                setState(() {
                  _selectedCategory = cat;
                });
              }
            },
          );
        },
      ),
    );
  }

  Widget _buildRecentSearchesHeader(int totalCount) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Recent Searches',
          style: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF171717),
          ),
        ),
        Row(
          children: [
            if (totalCount > 5) ...[
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const RecentSearchesScreen(),
                    ),
                  );
                },
                child: Text(
                  'View All',
                  style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFFF6B00),
                  ),
                ),
              ),
              const SizedBox(width: 14),
            ],
            InkWell(
              onTap: _confirmClearHistory,
              child: Text(
                'Clear All',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF888888),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRecentSearchesList(List<SearchHistoryItem> items) {
    return Column(
      children: items.map((item) {
        return InkWell(
          onTap: () {
            _searchController.text = item.query;
            _executeSearch(item.query, categoryOverride: item.category);
          },
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            child: Row(
              children: [
                const Icon(
                  Icons.history_rounded,
                  size: 18,
                  color: Color(0xFF888888),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.query,
                        style: GoogleFonts.poppins(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF171717),
                        ),
                      ),
                      if (item.category != 'All')
                        Text(
                          'in ${item.category}',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: const Color(0xFF999999),
                          ),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.close_rounded,
                    size: 16,
                    color: Color(0xFFAAAAAA),
                  ),
                  onPressed: () {
                    SearchHistoryService.instance.removeByQuery(item.query);
                  },
                  tooltip: 'Remove',
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                  padding: EdgeInsets.zero,
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPopularCategoriesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Popular Categories',
          style: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF171717),
          ),
        ),
        const SizedBox(height: 12),
        Column(
          children: _popularCategories.map((cat) {
            final color = cat['color'] as Color;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFFAFAFA),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFEDEDED)),
              ),
              child: ListTile(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => cat['screen'] as Widget),
                  );
                },
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 4,
                ),
                leading: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(cat['icon'] as IconData, color: color, size: 22),
                ),
                title: Text(
                  cat['title'] as String,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF171717),
                  ),
                ),
                subtitle: Text(
                  cat['subtitle'] as String,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF6B6B6B),
                  ),
                ),
                trailing: const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: Color(0xFFCCCCCC),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
