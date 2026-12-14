import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/feature_flags.dart';
import '../constants/app_colors.dart';
import '../controllers/saved_items_controller.dart';
import '../models/event_model.dart';
import '../models/movie_model.dart';
import '../models/search_model.dart';
import '../services/api_service.dart';
import '../services/search_history_service.dart';
import 'event_details_screen.dart';
import 'explore_screen.dart';
import 'movie_details_screen.dart';
import 'nearby_shops_screen.dart';
import 'product_details_screen.dart';
import 'product_listing_screen.dart';
import 'search_filters_screen.dart';
import 'service_details_screen.dart';
import 'service_listing_screen.dart';
import 'shop_details_screen.dart';
import '../widgets/app_bottom_nav.dart';

/// Passwala – Screen 71: Search Results
///
/// Features:
/// 1. Header with search input query, clear, and back action
/// 2. Category tabs: All, Shops, Products, Services, Events, Movies
/// 3. Dynamic results counter
/// 4. Filters action button leading to Screen 72
/// 5. Grouped results view for "All" tab
/// 6. Categorized list views for specific tabs
/// 7. Result cards for Shops, Products, Services, Events, and Movies
/// 8. Favourite / bookmark button integrated with SavedItemsController
/// 9. Honest empty state when no matching results exist
/// 10. Navigation to detail screens (Screens 16, 18, 26, 43, 48)
/// 11. Responsive desktop container wrapper
class SearchResultsScreen extends StatefulWidget {
  final String query;
  final String initialCategory;
  final SearchFilterConfig? filterConfig;
  final List<ShopItem>? shops;
  final List<ProductItem>? products;
  final List<ServiceProvider>? services;
  final List<EventModel>? events;
  final List<MovieModel>? movies;

  const SearchResultsScreen({
    super.key,
    required this.query,
    this.initialCategory = 'All',
    this.filterConfig,
    this.shops,
    this.products,
    this.services,
    this.events,
    this.movies,
  });

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  late TextEditingController _searchController;
  late String _currentQuery;
  late String _selectedTab;
  late SearchFilterConfig _filterConfig;

  final List<String> _tabs = [
    'All',
    'Shops',
    'Products',
    'Services',
    'Events',
    if (FeatureFlags.showMovies) 'Movies',
  ];

  @override
  void initState() {
    super.initState();
    _currentQuery = widget.query.trim();
    _searchController = TextEditingController(text: _currentQuery);
    _selectedTab = widget.initialCategory;
    _filterConfig =
        widget.filterConfig ??
        SearchFilterConfig(category: widget.initialCategory);
    _runServerSearch();
  }

  // Results from the server for _currentQuery. Null until loaded or when the
  // server could not be reached (then saved items are searched instead).
  List<ShopItem>? _serverShops;
  List<ProductItem>? _serverProducts;
  List<ServiceProvider>? _serverServices;
  List<EventModel>? _serverEvents;
  final Map<String, ShopItem> _productShops = {};
  bool _searching = false;
  int _searchRun = 0;

  bool get _givenResults =>
      (widget.shops?.isNotEmpty ?? false) ||
      (widget.products?.isNotEmpty ?? false) ||
      (widget.services?.isNotEmpty ?? false) ||
      (widget.events?.isNotEmpty ?? false);

  Future<void> _runServerSearch() async {
    if (_givenResults) return;
    final q = _currentQuery.trim();
    final run = ++_searchRun;
    if (q.length < 2) {
      setState(() {
        _serverShops = [];
        _serverProducts = [];
        _serverServices = [];
        _serverEvents = [];
        _searching = false;
      });
      return;
    }
    setState(() => _searching = true);
    final r = await ApiService().search(q);
    if (!mounted || run != _searchRun) return;
    if (!r.ok) {
      setState(() {
        _serverShops = null;
        _serverProducts = null;
        _serverServices = null;
        _serverEvents = null;
        _searching = false;
      });
      return;
    }
    List<Map<String, dynamic>> rows(String key) => [
      for (final x in (r.data[key] as List? ?? const []))
        Map<String, dynamic>.from(x as Map),
    ];
    _productShops.clear();
    final products = <ProductItem>[];
    for (final p in rows('products')) {
      final rawShop = p['shop'];
      if (rawShop is! Map) continue;
      final shop = ShopItem.fromServer(Map<String, dynamic>.from(rawShop));
      final product = ProductItem.fromServer(p, category: shop.category);
      _productShops[product.id] = shop;
      products.add(product);
    }
    setState(() {
      _serverShops = rows('shops').map(ShopItem.fromServer).toList();
      _serverProducts = products;
      _serverServices = rows(
        'services',
      ).map(ServiceProvider.fromServer).toList();
      _serverEvents = rows('events').map(EventModel.fromServer).toList();
      _searching = false;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ShopItem> get _availableShops {
    if (widget.shops != null && widget.shops!.isNotEmpty) return widget.shops!;
    return _serverShops ?? SavedItemsController.instance.savedShops;
  }

  List<ProductItem> get _availableProducts {
    if (widget.products != null && widget.products!.isNotEmpty) {
      return widget.products!;
    }
    return _serverProducts ?? SavedItemsController.instance.savedProducts;
  }

  List<ServiceProvider> get _availableServices {
    if (widget.services != null && widget.services!.isNotEmpty) {
      return widget.services!;
    }
    return _serverServices ?? SavedItemsController.instance.savedServices;
  }

  List<EventModel> get _availableEvents {
    if (widget.events != null && widget.events!.isNotEmpty) {
      return widget.events!;
    }
    return _serverEvents ?? SavedItemsController.instance.savedEvents;
  }

  List<MovieModel> get _availableMovies {
    if (widget.movies != null && widget.movies!.isNotEmpty) {
      return widget.movies!;
    }
    return SavedItemsController.instance.savedMovies;
  }

  List<ShopItem> get _filteredShops {
    final q = _currentQuery.trim().toLowerCase();
    final list = _availableShops.where((item) {
      final matchesQuery =
          q.isEmpty ||
          item.name.toLowerCase().contains(q) ||
          item.category.toLowerCase().contains(q) ||
          (item.address?.toLowerCase().contains(q) ?? false) ||
          (item.shortDescription?.toLowerCase().contains(q) ?? false) ||
          (item.availableServices?.any((s) => s.toLowerCase().contains(q)) ??
              false);
      if (!matchesQuery) return false;

      if (_filterConfig.subCategory != null &&
          _filterConfig.subCategory!.isNotEmpty &&
          _filterConfig.subCategory != 'All') {
        if (!item.category.toLowerCase().contains(
          _filterConfig.subCategory!.toLowerCase(),
        )) {
          return false;
        }
      }

      if (_filterConfig.openNowOnly && item.isOpen != true) {
        return false;
      }

      return true;
    }).toList();

    if (_filterConfig.sortBy == 'Name A–Z') {
      list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    }
    return list;
  }

  List<ProductItem> get _filteredProducts {
    final q = _currentQuery.trim().toLowerCase();
    final list = _availableProducts.where((item) {
      final matchesQuery =
          q.isEmpty ||
          item.name.toLowerCase().contains(q) ||
          item.category.toLowerCase().contains(q) ||
          (item.description?.toLowerCase().contains(q) ?? false) ||
          (item.unit?.toLowerCase().contains(q) ?? false);
      if (!matchesQuery) return false;

      if (_filterConfig.subCategory != null &&
          _filterConfig.subCategory!.isNotEmpty &&
          _filterConfig.subCategory != 'All') {
        if (!item.category.toLowerCase().contains(
          _filterConfig.subCategory!.toLowerCase(),
        )) {
          return false;
        }
      }

      if (_filterConfig.maxPrice != null &&
          item.price > _filterConfig.maxPrice!) {
        return false;
      }

      return true;
    }).toList();

    if (_filterConfig.sortBy == 'Name A–Z') {
      list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    } else if (_filterConfig.sortBy == 'Price: Low to High') {
      list.sort((a, b) => a.price.compareTo(b.price));
    } else if (_filterConfig.sortBy == 'Price: High to Low') {
      list.sort((a, b) => b.price.compareTo(a.price));
    }
    return list;
  }

  List<ServiceProvider> get _filteredServices {
    final q = _currentQuery.trim().toLowerCase();
    final list = _availableServices.where((item) {
      final matchesQuery =
          q.isEmpty ||
          item.name.toLowerCase().contains(q) ||
          item.serviceCategory.toLowerCase().contains(q) ||
          (item.description?.toLowerCase().contains(q) ?? false) ||
          (item.address?.toLowerCase().contains(q) ?? false) ||
          (item.servicesOffered?.any((s) => s.toLowerCase().contains(q)) ??
              false);
      if (!matchesQuery) return false;

      if (_filterConfig.subCategory != null &&
          _filterConfig.subCategory!.isNotEmpty &&
          _filterConfig.subCategory != 'All') {
        if (!item.serviceCategory.toLowerCase().contains(
          _filterConfig.subCategory!.toLowerCase(),
        )) {
          return false;
        }
      }

      // Ensure filters do not silently exclude records because a price is missing
      if (_filterConfig.maxPrice != null &&
          item.startingPrice != null &&
          item.startingPrice! > _filterConfig.maxPrice!) {
        return false;
      }

      return true;
    }).toList();

    if (_filterConfig.sortBy == 'Name A–Z') {
      list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    } else if (_filterConfig.sortBy == 'Price: Low to High') {
      list.sort((a, b) {
        final pA = a.startingPrice;
        final pB = b.startingPrice;
        if (pA == null && pB == null) return 0;
        if (pA == null) {
          return 1; // missing prices not converted to zero, placed at end
        }
        if (pB == null) return -1;
        return pA.compareTo(pB);
      });
    } else if (_filterConfig.sortBy == 'Price: High to Low') {
      list.sort((a, b) {
        final pA = a.startingPrice;
        final pB = b.startingPrice;
        if (pA == null && pB == null) return 0;
        if (pA == null) {
          return 1; // missing prices not converted to zero, placed at end
        }
        if (pB == null) return -1;
        return pB.compareTo(pA);
      });
    }
    return list;
  }

  List<EventModel> get _filteredEvents {
    final q = _currentQuery.trim().toLowerCase();
    final list = _availableEvents.where((item) {
      final matchesQuery =
          q.isEmpty ||
          item.title.toLowerCase().contains(q) ||
          item.category.toLowerCase().contains(q) ||
          item.description.toLowerCase().contains(q) ||
          (item.venue?.toLowerCase().contains(q) ?? false) ||
          (item.city?.toLowerCase().contains(q) ?? false) ||
          (item.organizerName?.toLowerCase().contains(q) ?? false) ||
          item.tags.any((t) => t.toLowerCase().contains(q));
      if (!matchesQuery) return false;

      if (_filterConfig.subCategory != null &&
          _filterConfig.subCategory!.isNotEmpty &&
          _filterConfig.subCategory != 'All') {
        if (!item.category.toLowerCase().contains(
          _filterConfig.subCategory!.toLowerCase(),
        )) {
          return false;
        }
      }

      // Only show Free Event filtering when EventModel.isFree is genuinely available
      if (_filterConfig.freeEventsOnly && !item.isFree) {
        return false;
      }

      // Ensure filters do not silently exclude records because a price is missing
      if (_filterConfig.maxPrice != null &&
          item.price != null &&
          item.price! > _filterConfig.maxPrice!) {
        return false;
      }

      return true;
    }).toList();

    if (_filterConfig.sortBy == 'Name A–Z') {
      list.sort(
        (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
      );
    } else if (_filterConfig.sortBy == 'Price: Low to High') {
      list.sort((a, b) {
        final pA = a.price;
        final pB = b.price;
        if (pA == null && pB == null) return 0;
        if (pA == null) {
          return 1; // missing prices not converted to zero, placed at end
        }
        if (pB == null) return -1;
        return pA.compareTo(pB);
      });
    } else if (_filterConfig.sortBy == 'Price: High to Low') {
      list.sort((a, b) {
        final pA = a.price;
        final pB = b.price;
        if (pA == null && pB == null) return 0;
        if (pA == null) {
          return 1; // missing prices not converted to zero, placed at end
        }
        if (pB == null) return -1;
        return pB.compareTo(pA);
      });
    }
    return list;
  }

  List<MovieModel> get _filteredMovies {
    final q = _currentQuery.trim().toLowerCase();
    final list = _availableMovies.where((item) {
      final matchesQuery =
          q.isEmpty ||
          item.title.toLowerCase().contains(q) ||
          item.genre.toLowerCase().contains(q) ||
          item.description.toLowerCase().contains(q) ||
          (item.language?.toLowerCase().contains(q) ?? false) ||
          (item.director?.toLowerCase().contains(q) ?? false) ||
          item.cast.any((c) => c.toLowerCase().contains(q));
      if (!matchesQuery) return false;

      if (_filterConfig.subCategory != null &&
          _filterConfig.subCategory!.isNotEmpty &&
          _filterConfig.subCategory != 'All') {
        if (!item.genre.toLowerCase().contains(
          _filterConfig.subCategory!.toLowerCase(),
        )) {
          return false;
        }
      }

      return true;
    }).toList();

    if (_filterConfig.sortBy == 'Name A–Z') {
      list.sort(
        (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
      );
    }
    return list;
  }

  int get _totalCount {
    if (_selectedTab == 'Shops') return _filteredShops.length;
    if (_selectedTab == 'Products') return _filteredProducts.length;
    if (_selectedTab == 'Services') return _filteredServices.length;
    if (_selectedTab == 'Events') return _filteredEvents.length;
    if (_selectedTab == 'Movies') return _filteredMovies.length;
    return _filteredShops.length +
        _filteredProducts.length +
        _filteredServices.length +
        _filteredEvents.length +
        _filteredMovies.length;
  }

  void _submitSearch(String query) {
    final trimmed = query.trim();
    setState(() {
      _currentQuery = trimmed;
    });
    _runServerSearch();
    if (trimmed.isNotEmpty) {
      SearchHistoryService.instance.addSearch(trimmed, category: _selectedTab);
    }
  }

  Future<void> _openFilters() async {
    final result = await Navigator.push<SearchFilterConfig>(
      context,
      MaterialPageRoute(
        builder: (_) => SearchFiltersScreen(
          initialConfig: _filterConfig.copyWith(
            category: _selectedTab == 'All' ? 'Shops' : _selectedTab,
          ),
        ),
      ),
    );

    if (result != null && mounted) {
      setState(() {
        _filterConfig = result;
      });
    }
  }

  void _resetFilters() {
    setState(() {
      _filterConfig = const SearchFilterConfig();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 600;

    final body = Scaffold(
      bottomNavigationBar: const AppBottomNav(current: AppTab.explore),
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
        titleSpacing: 0,
        title: Container(
          height: 44,
          margin: const EdgeInsets.only(right: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFF4F4F5),
            borderRadius: BorderRadius.circular(12),
          ),
          child: TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            onSubmitted: _submitSearch,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF171717),
            ),
            decoration: InputDecoration(
              hintText: 'Search Passwala...',
              hintStyle: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF999999),
              ),
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: Color(0xFF6B6B6B),
                size: 20,
              ),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: Color(0xFF6B6B6B),
                      ),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {
                          _currentQuery = '';
                        });
                        _runServerSearch();
                      },
                    )
                  : null,
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
            ),
          ),
        ),
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.tune_rounded, color: Color(0xFF171717)),
                onPressed: _openFilters,
                tooltip: 'Filters',
              ),
              if (_filterConfig.activeFilterCount > 0)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Color(0xFFFF6B00),
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    child: Text(
                      '${_filterConfig.activeFilterCount}',
                      style: GoogleFonts.poppins(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 8),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: _buildTabBar(),
        ),
      ),
      body: AnimatedBuilder(
        animation: SavedItemsController.instance,
        builder: (context, _) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Results summary banner
              _buildResultsSummary(),

              // Results content or empty state
              Expanded(
                child: _searching && _totalCount == 0
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFFFF6B00),
                        ),
                      )
                    : _totalCount == 0
                    ? _buildEmptyState()
                    : _buildResultsList(),
              ),
            ],
          );
        },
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

  Widget _buildTabBar() {
    return Container(
      height: 48,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFEDEDED))),
      ),
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        scrollDirection: Axis.horizontal,
        itemCount: _tabs.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final tab = _tabs[index];
          final isSelected = _selectedTab == tab;

          return InkWell(
            onTap: () {
              setState(() {
                _selectedTab = tab;
              });
            },
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFFFF6B00)
                    : const Color(0xFFF4F4F5),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                tab,
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                  color: isSelected ? Colors.white : const Color(0xFF666666),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildResultsSummary() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: Colors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              _currentQuery.isEmpty
                  ? 'Showing all items in $_selectedTab ($_totalCount)'
                  : '$_totalCount result${_totalCount == 1 ? '' : 's'} for "$_currentQuery"',
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF666666),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (_filterConfig.activeFilterCount > 0)
            InkWell(
              onTap: _resetFilters,
              child: Text(
                'Reset Filters',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFFFF6B00),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildResultsList() {
    if (_selectedTab == 'All') {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_filteredShops.isNotEmpty) ...[
            _buildSectionHeader('Shops', _filteredShops.length, 'Shops'),
            ..._filteredShops.map((s) => _buildShopCard(s)),
            const SizedBox(height: 16),
          ],
          if (_filteredProducts.isNotEmpty) ...[
            _buildSectionHeader(
              'Products',
              _filteredProducts.length,
              'Products',
            ),
            ..._filteredProducts.map((p) => _buildProductCard(p)),
            const SizedBox(height: 16),
          ],
          if (_filteredServices.isNotEmpty) ...[
            _buildSectionHeader(
              'Services',
              _filteredServices.length,
              'Services',
            ),
            ..._filteredServices.map((s) => _buildServiceCard(s)),
            const SizedBox(height: 16),
          ],
          if (_filteredEvents.isNotEmpty) ...[
            _buildSectionHeader('Events', _filteredEvents.length, 'Events'),
            ..._filteredEvents.map((e) => _buildEventCard(e)),
            const SizedBox(height: 16),
          ],
          if (FeatureFlags.showMovies && _filteredMovies.isNotEmpty) ...[
            _buildSectionHeader('Movies', _filteredMovies.length, 'Movies'),
            ..._filteredMovies.map((m) => _buildMovieCard(m)),
            const SizedBox(height: 16),
          ],
        ],
      );
    }

    if (_selectedTab == 'Shops') {
      return ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _filteredShops.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, i) => _buildShopCard(_filteredShops[i]),
      );
    }

    if (_selectedTab == 'Products') {
      return ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _filteredProducts.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, i) => _buildProductCard(_filteredProducts[i]),
      );
    }

    if (_selectedTab == 'Services') {
      return ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _filteredServices.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, i) => _buildServiceCard(_filteredServices[i]),
      );
    }

    if (_selectedTab == 'Events') {
      return ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _filteredEvents.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, i) => _buildEventCard(_filteredEvents[i]),
      );
    }

    if (_selectedTab == 'Movies') {
      return ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _filteredMovies.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, i) => _buildMovieCard(_filteredMovies[i]),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildSectionHeader(String title, int count, String targetTab) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '$title ($count)',
            style: GoogleFonts.poppins(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF171717),
            ),
          ),
          InkWell(
            onTap: () {
              setState(() {
                _selectedTab = targetTab;
              });
            },
            child: Text(
              'See All',
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: const Color(0xFFFF6B00),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- Result Cards ---

  Widget _buildShopCard(ShopItem shop) {
    final isSaved = SavedItemsController.instance.isShopSaved(shop.id);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEDEDED)),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ShopDetailsScreen(shop: shop)),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1E6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.storefront_rounded,
                  color: Color(0xFFFF6B00),
                  size: 28,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      shop.name,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF171717),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      shop.category,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF6B6B6B),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        if (shop.isOpen != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: shop.isOpen!
                                  ? const Color(0xFFECFDF5)
                                  : const Color(0xFFF5F5F5),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              shop.isOpen! ? 'Open' : 'Closed',
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: shop.isOpen!
                                    ? const Color(0xFF059669)
                                    : const Color(0xFF6B6B6B),
                              ),
                            ),
                          ),
                        if (shop.distance != null) ...[
                          const SizedBox(width: 8),
                          Text(
                            shop.distance!,
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: const Color(0xFF888888),
                            ),
                          ),
                        ],
                        if (shop.rating != null) ...[
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.star_rounded,
                            size: 14,
                            color: Color(0xFFF59E0B),
                          ),
                          const SizedBox(width: 2),
                          Text(
                            '${shop.rating}',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF171717),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(
                  isSaved
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: isSaved
                      ? const Color(0xFFFF6B00)
                      : const Color(0xFF999999),
                  size: 20,
                ),
                onPressed: () {
                  SavedItemsController.instance.toggleShop(shop);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProductCard(ProductItem product) {
    final isSaved = SavedItemsController.instance.isProductSaved(product.id);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEDEDED)),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ProductDetailsScreen(
                product: product,
                shop: _productShops[product.id],
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1E6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.shopping_bag_outlined,
                  color: Color(0xFFFF6B00),
                  size: 28,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF171717),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      product.category,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF6B6B6B),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '₹${product.price.toStringAsFixed(0)}${product.unit != null ? ' / ${product.unit}' : ''}',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFFF6B00),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(
                  isSaved
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: isSaved
                      ? const Color(0xFFFF6B00)
                      : const Color(0xFF999999),
                  size: 20,
                ),
                onPressed: () {
                  SavedItemsController.instance.toggleProduct(product);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildServiceCard(ServiceProvider service) {
    final isSaved = SavedItemsController.instance.isServiceSaved(service.id);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEDEDED)),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ServiceDetailsScreen(provider: service),
            ),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.build_rounded,
                  color: Color(0xFFD97706),
                  size: 28,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      service.name,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF171717),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      service.serviceCategory,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF6B6B6B),
                      ),
                    ),
                    const SizedBox(height: 4),
                    if (service.startingPrice != null)
                      Text(
                        'Starts at ₹${service.startingPrice!.toStringAsFixed(0)}',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF171717),
                        ),
                      ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(
                  isSaved
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: isSaved
                      ? const Color(0xFFFF6B00)
                      : const Color(0xFF999999),
                  size: 20,
                ),
                onPressed: () {
                  SavedItemsController.instance.toggleService(service);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEventCard(EventModel event) {
    final isSaved = SavedItemsController.instance.isEventSaved(event.id);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEDEDED)),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => EventDetailsScreen(
                event: event,
                location: event.city ?? 'Current Location',
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1E6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.celebration_rounded,
                  color: Color(0xFFEA580C),
                  size: 28,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.title,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF171717),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      event.category,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF6B6B6B),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      event.priceDisplay,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFFF6B00),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(
                  isSaved
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: isSaved
                      ? const Color(0xFFFF6B00)
                      : const Color(0xFF999999),
                  size: 20,
                ),
                onPressed: () {
                  SavedItemsController.instance.toggleEvent(event);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMovieCard(MovieModel movie) {
    final isSaved = SavedItemsController.instance.isMovieSaved(movie.id);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEDEDED)),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => MovieDetailsScreen(
                movie: movie,
                location: 'Current Location',
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEDD5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.movie_rounded,
                  color: Color(0xFFFF5200),
                  size: 28,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      movie.title,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF171717),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${movie.genre}${movie.language != null ? ' • ${movie.language}' : ''}',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF6B6B6B),
                      ),
                    ),
                    if (movie.duration != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        movie.duration!,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: const Color(0xFF888888),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                icon: Icon(
                  isSaved
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: isSaved
                      ? const Color(0xFFFF6B00)
                      : const Color(0xFF999999),
                  size: 20,
                ),
                onPressed: () {
                  SavedItemsController.instance.toggleMovie(movie);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- Empty State ---

  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: const BoxDecoration(
                color: Color(0xFFFFF1E6),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.search_off_rounded,
                size: 40,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              _currentQuery.isEmpty
                  ? 'No items available'
                  : 'No results found for "$_currentQuery"',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF171717),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Try checking your spelling, using different keywords, or adjusting your filter preferences.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 13.5,
                color: const Color(0xFF6B6B6B),
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            if (_filterConfig.activeFilterCount > 0) ...[
              OutlinedButton.icon(
                onPressed: _resetFilters,
                icon: const Icon(Icons.clear_all_rounded, size: 18),
                label: const Text('Clear Filters'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFFF6B00),
                  side: const BorderSide(color: Color(0xFFFF6B00)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            ElevatedButton(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const ExploreScreen()),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF6B00),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
              child: Text(
                'Explore Categories',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
