import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../controllers/saved_items_controller.dart';
import '../services/api_service.dart';
import '../services/cart_service.dart';
import 'nearby_shops_screen.dart';
import 'product_details_screen.dart';
import 'shopping_cart_screen.dart';
import '../widgets/app_bottom_nav.dart';

/// Passwala – Screen 17: Product Listing Screen
///
/// Features:
/// 1. Header Section:
///    - Back navigation button
///    - Title: "Products"
///    - Shop details: Name, Category, and Location (when available)
///    - Cart icon button as future navigation placeholder (no fake counts)
/// 2. Search Bar:
///    - "Search products..." input with clear button and search icon
///    - Real-time client-side search filtering
/// 3. Product Categories:
///    - Horizontally scrollable category chips
/// 4. Sort and Filter Toolbar:
///    - Filter button (opens Apple-inspired bottom sheet)
///    - Sort By button (Recommended, Price Low-High, Price High-Low, Name A-Z)
/// 5. Responsive Product Grid:
///    - Two-column grid with clean ProductCards
///    - Supports image, name, category, price, strikethrough original price, discount badge, stock status
///    - Local favourite toggle
///    - "View Details" CTA ready for Screen 18
/// 6. Empty State:
///    - Heading: "Products Coming Soon"
///    - Description: "This shop hasn't added its products yet. Please check again soon."
///    - Custom vector shopping illustration
///    - "Back to Shop" CTA button
/// 7. Responsive Desktop Wrapper:
///    - Max width constraint (480px) on desktop viewports.

/// Reusable Product Item Model
class ProductItem {
  final String id;
  final String name;
  final String category;
  final double price;
  final double? originalPrice;
  final int? discountPercent;
  final String? imageUrl;
  final bool isAvailable;
  final bool isFavourite;
  final String? description;
  final String? unit;

  const ProductItem({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    this.originalPrice,
    this.discountPercent,
    this.imageUrl,
    this.isAvailable = true,
    this.isFavourite = false,
    this.description,
    this.unit,
  });

  /// From GET /api/app/shops/:id (products list).
  factory ProductItem.fromServer(Map<String, dynamic> p, {String? category}) {
    final price = double.tryParse(p['price']?.toString() ?? '') ?? 0;
    final mrp = double.tryParse(p['mrp']?.toString() ?? '');
    final off = mrp != null && mrp > price
        ? (((mrp - price) / mrp) * 100).round()
        : null;
    return ProductItem(
      id: p['id'].toString(),
      name: p['name']?.toString() ?? '',
      category: category ?? 'Essentials',
      price: price,
      originalPrice: off != null ? mrp : null,
      discountPercent: off,
      imageUrl: p['image_url']?.toString(),
      isAvailable: p['in_stock'] != false,
      description: p['description']?.toString(),
      unit: p['unit']?.toString(),
    );
  }

  ProductItem copyWith({
    String? id,
    String? name,
    String? category,
    double? price,
    double? originalPrice,
    int? discountPercent,
    String? imageUrl,
    bool? isAvailable,
    bool? isFavourite,
    String? description,
    String? unit,
  }) {
    return ProductItem(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      price: price ?? this.price,
      originalPrice: originalPrice ?? this.originalPrice,
      discountPercent: discountPercent ?? this.discountPercent,
      imageUrl: imageUrl ?? this.imageUrl,
      isAvailable: isAvailable ?? this.isAvailable,
      isFavourite: isFavourite ?? this.isFavourite,
      description: description ?? this.description,
      unit: unit ?? this.unit,
    );
  }

  factory ProductItem.fromJson(Map<String, dynamic> json) {
    return ProductItem(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      category: json['category'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      originalPrice: (json['original_price'] as num?)?.toDouble(),
      discountPercent: json['discount_percent'] as int?,
      imageUrl: json['image_url'] as String?,
      isAvailable: json['is_available'] as bool? ?? true,
      isFavourite: json['is_favourite'] as bool? ?? false,
      description: json['description'] as String?,
      unit: json['unit'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'price': price,
      if (originalPrice != null) 'original_price': originalPrice,
      if (discountPercent != null) 'discount_percent': discountPercent,
      if (imageUrl != null) 'image_url': imageUrl,
      'is_available': isAvailable,
      'is_favourite': isFavourite,
      if (description != null) 'description': description,
      if (unit != null) 'unit': unit,
    };
  }
}

class ProductListingScreen extends StatefulWidget {
  final ShopItem shop;
  final List<ProductItem>? initialProducts;
  final VoidCallback? onHomeTap;
  final VoidCallback? onExploreTap;
  final VoidCallback? onBookingsTap;
  final VoidCallback? onProfileTap;

  const ProductListingScreen({
    super.key,
    required this.shop,
    this.initialProducts,
    this.onHomeTap,
    this.onExploreTap,
    this.onBookingsTap,
    this.onProfileTap,
  });

  @override
  State<ProductListingScreen> createState() => _ProductListingScreenState();
}

class _ProductListingScreenState extends State<ProductListingScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  late List<ProductItem> _allProducts;
  late List<ProductItem> _filteredProducts;

  String _selectedCategory = 'All';
  String _selectedSort = 'Recommended';
  bool _onlyInStock = false;
  RangeValues _priceRange = const RangeValues(0, 10000);

  final List<String> _defaultCategories = const [
    'All',
    'Popular',
    'Essentials',
    'New Arrivals',
  ];

  @override
  void initState() {
    super.initState();
    _allProducts = widget.initialProducts != null
        ? List<ProductItem>.from(widget.initialProducts!)
        : <ProductItem>[];
    _filteredProducts = List<ProductItem>.from(_allProducts);
    _searchController.addListener(_onSearchChanged);
    if (widget.initialProducts == null &&
        RegExp(r'^[0-9a-f-]{36}$').hasMatch(widget.shop.id)) {
      _loadFromServer();
    }
  }

  Future<void> _loadFromServer() async {
    final r = await ApiService().getShop(widget.shop.id);
    if (!mounted || !r.ok) return;
    _allProducts = (r.data['products'] as List? ?? [])
        .map(
          (x) => ProductItem.fromServer(
            Map<String, dynamic>.from(x),
            category: widget.shop.category,
          ),
        )
        .toList();
    _applyFiltersAndSort();
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    _applyFiltersAndSort();
  }

  void _applyFiltersAndSort() {
    final query = _searchController.text.trim().toLowerCase();

    setState(() {
      _filteredProducts = _allProducts.where((product) {
        // Search filter
        if (query.isNotEmpty) {
          final matchesName = product.name.toLowerCase().contains(query);
          final matchesCategory = product.category.toLowerCase().contains(
            query,
          );
          if (!matchesName && !matchesCategory) return false;
        }

        // Category filter
        if (_selectedCategory != 'All' &&
            product.category.toLowerCase() != _selectedCategory.toLowerCase()) {
          return false;
        }

        // In-stock filter
        if (_onlyInStock && !product.isAvailable) {
          return false;
        }

        // Price range
        if (product.price < _priceRange.start ||
            product.price > _priceRange.end) {
          return false;
        }

        return true;
      }).toList();

      // Sort
      switch (_selectedSort) {
        case 'Price: Low to High':
          _filteredProducts.sort((a, b) => a.price.compareTo(b.price));
          break;
        case 'Price: High to Low':
          _filteredProducts.sort((a, b) => b.price.compareTo(a.price));
          break;
        case 'Name: A to Z':
          _filteredProducts.sort((a, b) => a.name.compareTo(b.name));
          break;
        case 'Recommended':
        default:
          break;
      }
    });
  }

  void _toggleProductFavourite(int index) {
    final item = _filteredProducts[index];
    SavedItemsController.instance.toggleProduct(item);
    final isFav = SavedItemsController.instance.isProductSaved(item.id);

    setState(() {
      final updated = item.copyWith(isFavourite: isFav);
      _filteredProducts[index] = updated;

      final allIndex = _allProducts.indexWhere((p) => p.id == item.id);
      if (allIndex != -1) {
        _allProducts[allIndex] = updated;
      }
    });
  }

  void _openCart() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ShoppingCartScreen(
          onHomeTap: widget.onHomeTap,
          onExploreTap: widget.onExploreTap,
          onBookingsTap: widget.onBookingsTap,
          onProfileTap: widget.onProfileTap,
        ),
      ),
    );
  }

  void _openSortBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return _SortBottomSheet(
          currentSort: _selectedSort,
          onSortSelected: (val) {
            setState(() {
              _selectedSort = val;
            });
            _applyFiltersAndSort();
          },
        );
      },
    );
  }

  void _openFilterBottomSheet() {
    final availableCategories = _getCategoriesList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return _FilterBottomSheet(
          categories: availableCategories,
          selectedCategory: _selectedCategory,
          onlyInStock: _onlyInStock,
          priceRange: _priceRange,
          onApply: (cat, inStock, range) {
            setState(() {
              _selectedCategory = cat;
              _onlyInStock = inStock;
              _priceRange = range;
            });
            _applyFiltersAndSort();
          },
          onReset: () {
            setState(() {
              _selectedCategory = 'All';
              _onlyInStock = false;
              _priceRange = const RangeValues(0, 10000);
            });
            _applyFiltersAndSort();
          },
        );
      },
    );
  }

  List<String> _getCategoriesList() {
    if (_allProducts.isEmpty) return _defaultCategories;
    final Set<String> set = {'All'};
    for (final p in _allProducts) {
      if (p.category.trim().isNotEmpty) {
        set.add(p.category.trim());
      }
    }
    return set.toList();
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
                // STEP 4: HEADER SECTION
                _buildHeader(),

                // STEP 5: SEARCH BAR
                _buildSearchBar(),

                // STEP 6: PRODUCT CATEGORIES
                _buildCategoryChips(),

                // STEP 7: SORT AND FILTER TOOLBAR
                _buildSortAndFilterBar(),

                // STEP 8 & 10: PRODUCT GRID OR EMPTY STATE
                Expanded(
                  child: _filteredProducts.isEmpty
                      ? _buildEmptyState()
                      : _buildProductGrid(),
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
  // STEP 4: HEADER SECTION
  // ==========================================

  Widget _buildHeader() {
    final hasAddress =
        widget.shop.address != null && widget.shop.address!.trim().isNotEmpty;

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

          // Titles & Shop Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Text(
                      'Products',
                      style: GoogleFonts.poppins(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF171717),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.lightOrange,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        widget.shop.category.isNotEmpty
                            ? widget.shop.category
                            : 'Shop',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  widget.shop.name +
                      (hasAddress ? ' • ${widget.shop.address}' : ''),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF6B6B6B),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          // Cart Icon with Live Badge
          ListenableBuilder(
            listenable: CartService.instance,
            builder: (context, _) {
              final count = CartService.instance.totalItemCount;
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  InkWell(
                    onTap: _openCart,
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
                        Icons.shopping_bag_outlined,
                        size: 20,
                        color: Color(0xFF171717),
                      ),
                    ),
                  ),
                  if (count > 0)
                    Positioned(
                      top: -4,
                      right: -4,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 18,
                          minHeight: 18,
                        ),
                        child: Center(
                          child: Text(
                            count > 99 ? '99+' : count.toString(),
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  // ==========================================
  // STEP 5: SEARCH BAR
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
                  hintText: 'Search products...',
                  hintStyle: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF6B6B6B),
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
  // STEP 6: PRODUCT CATEGORIES
  // ==========================================

  Widget _buildCategoryChips() {
    final categories = _getCategoriesList();

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.only(bottom: 12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: categories.map((cat) {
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
  // STEP 7: SORT AND FILTER TOOLBAR
  // ==========================================

  Widget _buildSortAndFilterBar() {
    final isFiltered =
        _selectedCategory != 'All' ||
        _onlyInStock ||
        _priceRange.start > 0 ||
        _priceRange.end < 10000;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFEDEDED), width: 1)),
      ),
      child: Row(
        children: [
          // Filter Button
          InkWell(
            onTap: _openFilterBottomSheet,
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: isFiltered
                    ? AppColors.lightOrange
                    : const Color(0xFFFAFAFA),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isFiltered
                      ? AppColors.primary
                      : const Color(0xFFEDEDED),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.tune_rounded,
                    size: 16,
                    color: isFiltered
                        ? AppColors.primary
                        : const Color(0xFF171717),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Filter',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isFiltered
                          ? AppColors.primary
                          : const Color(0xFF171717),
                    ),
                  ),
                  if (isFiltered) ...[
                    const SizedBox(width: 4),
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

          const Spacer(),

          // Results count indicator
          if (_allProducts.isNotEmpty)
            Text(
              '${_filteredProducts.length} items',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF6B6B6B),
              ),
            ),
        ],
      ),
    );
  }

  // ==========================================
  // STEP 8 & 9: PRODUCT GRID
  // ==========================================

  Widget _buildProductGrid() {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      physics: const BouncingScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        mainAxisExtent: 252,
      ),
      itemCount: _filteredProducts.length,
      itemBuilder: (context, index) {
        final product = _filteredProducts[index];
        return _ProductCard(
          product: product,
          onFavouriteTap: () => _toggleProductFavourite(index),
          onViewDetails: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ProductDetailsScreen(
                  product: product,
                  shop: widget.shop,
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
  // STEP 10: EMPTY STATE
  // ==========================================

  Widget _buildEmptyState() {
    final isFiltered =
        _searchController.text.isNotEmpty ||
        _selectedCategory != 'All' ||
        _onlyInStock;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Custom minimal vector shopping illustration
            CustomPaint(
              size: const Size(110, 110),
              painter: _ShoppingBagIllustrationPainter(),
            ),

            const SizedBox(height: 20),

            // Heading
            Text(
              isFiltered ? 'No Matching Products' : 'No products yet',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF171717),
              ),
            ),

            const SizedBox(height: 8),

            // Description
            Text(
              isFiltered
                  ? 'No products matched your search or active filters. Try adjusting them.'
                  : "This shop hasn't added its products yet. Please check again soon.",
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF6B6B6B),
                height: 1.5,
              ),
            ),

            const SizedBox(height: 24),

            // Action Button
            if (isFiltered)
              ElevatedButton(
                onPressed: () {
                  _searchController.clear();
                  setState(() {
                    _selectedCategory = 'All';
                    _onlyInStock = false;
                    _priceRange = const RangeValues(0, 10000);
                  });
                  _applyFiltersAndSort();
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
                  'Reset Filters',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              )
            else
              ElevatedButton.icon(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  size: 16,
                  color: Colors.white,
                ),
                label: Text(
                  'Back to Shop',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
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
              ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// STEP 9: PRODUCT CARD DESIGN
// ==========================================

class _ProductCard extends StatelessWidget {
  final ProductItem product;
  final VoidCallback onFavouriteTap;
  final VoidCallback onViewDetails;

  const _ProductCard({
    required this.product,
    required this.onFavouriteTap,
    required this.onViewDetails,
  });

  @override
  Widget build(BuildContext context) {
    final hasImage =
        product.imageUrl != null && product.imageUrl!.trim().isNotEmpty;
    final hasDiscount =
        product.discountPercent != null && product.discountPercent! > 0;
    final hasOriginalPrice =
        product.originalPrice != null && product.originalPrice! > product.price;

    return Container(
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
          // Top Image area with discount & favourite
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
                child: Container(
                  height: 108,
                  width: double.infinity,
                  color: const Color(0xFFFAFAFA),
                  child: hasImage
                      ? Image.network(
                          product.imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              _buildImagePlaceholder(),
                        )
                      : _buildImagePlaceholder(),
                ),
              ),

              // Discount badge (only when valid)
              if (hasDiscount)
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${product.discountPercent}% OFF',
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),

              // Favourite heart button
              Positioned(
                top: 8,
                right: 8,
                child: InkWell(
                  onTap: onFavouriteTap,
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.9),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: Icon(
                      (SavedItemsController.instance.isProductSaved(
                                product.id,
                              ) ||
                              product.isFavourite)
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      size: 16,
                      color:
                          (SavedItemsController.instance.isProductSaved(
                                product.id,
                              ) ||
                              product.isFavourite)
                          ? const Color(0xFFEF4444)
                          : const Color(0xFF6B6B6B),
                    ),
                  ),
                ),
              ),
            ],
          ),

          // Content area
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category tag
                  if (product.category.isNotEmpty)
                    Text(
                      product.category.toUpperCase(),
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                        letterSpacing: 0.4,
                      ),
                    ),

                  const SizedBox(height: 3),

                  // Product Name
                  Text(
                    product.name,
                    // One line when the unit row is shown, so the card fits.
                    maxLines: (product.unit?.isNotEmpty ?? false) ? 1 : 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF171717),
                      height: 1.25,
                    ),
                  ),

                  // Unit info if available
                  if (product.unit != null && product.unit!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      product.unit!,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF6B6B6B),
                      ),
                    ),
                  ],

                  const Spacer(),

                  // Prices
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        '₹${product.price.toStringAsFixed(product.price.truncateToDouble() == product.price ? 0 : 2)}',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF171717),
                        ),
                      ),
                      if (hasOriginalPrice) ...[
                        const SizedBox(width: 6),
                        Text(
                          '₹${product.originalPrice!.toStringAsFixed(0)}',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w400,
                            color: const Color(0xFF9E9E9E),
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ],
                    ],
                  ),

                  const SizedBox(height: 8),

                  // View Details Button
                  SizedBox(
                    width: double.infinity,
                    height: 32,
                    child: OutlinedButton(
                      onPressed: onViewDetails,
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFEDEDED)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: EdgeInsets.zero,
                      ),
                      child: Text(
                        'View Details',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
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

  Widget _buildImagePlaceholder() {
    return Container(
      color: AppColors.lightOrange.withValues(alpha: 0.4),
      child: Center(
        child: Icon(
          Icons.inventory_2_outlined,
          size: 32,
          color: AppColors.primary.withValues(alpha: 0.6),
        ),
      ),
    );
  }
}

// ==========================================
// STEP 11: SORT BOTTOM SHEET
// ==========================================

class _SortBottomSheet extends StatelessWidget {
  final String currentSort;
  final ValueChanged<String> onSortSelected;

  const _SortBottomSheet({
    required this.currentSort,
    required this.onSortSelected,
  });

  final List<String> _sortOptions = const [
    'Recommended',
    'Price: Low to High',
    'Price: High to Low',
    'Name: A to Z',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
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
              'Sort Products By',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF171717),
              ),
            ),
            const SizedBox(height: 14),
            ..._sortOptions.map((opt) {
              final isSelected = currentSort == opt;
              return InkWell(
                onTap: () {
                  Navigator.of(context).pop();
                  onSortSelected(opt);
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
                              ? FontWeight.w600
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
    );
  }
}

// ==========================================
// STEP 11: FILTER BOTTOM SHEET
// ==========================================

class _FilterBottomSheet extends StatefulWidget {
  final List<String> categories;
  final String selectedCategory;
  final bool onlyInStock;
  final RangeValues priceRange;
  final Function(String category, bool onlyInStock, RangeValues priceRange)
  onApply;
  final VoidCallback onReset;

  const _FilterBottomSheet({
    required this.categories,
    required this.selectedCategory,
    required this.onlyInStock,
    required this.priceRange,
    required this.onApply,
    required this.onReset,
  });

  @override
  State<_FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<_FilterBottomSheet> {
  late String _currentCategory;
  late bool _currentInStock;
  late RangeValues _currentPriceRange;

  @override
  void initState() {
    super.initState();
    _currentCategory = widget.selectedCategory;
    _currentInStock = widget.onlyInStock;
    _currentPriceRange = widget.priceRange;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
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
            Row(
              children: [
                Text(
                  'Filter Products',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF171717),
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () {
                    widget.onReset();
                    Navigator.of(context).pop();
                  },
                  child: Text(
                    'Reset',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Category section
            Text(
              'Category',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF171717),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: widget.categories.map((cat) {
                final isSelected = _currentCategory == cat;
                return ChoiceChip(
                  label: Text(cat),
                  selected: isSelected,
                  selectedColor: AppColors.primary,
                  backgroundColor: const Color(0xFFFAFAFA),
                  labelStyle: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected ? Colors.white : const Color(0xFF171717),
                  ),
                  onSelected: (selected) {
                    if (selected) {
                      setState(() {
                        _currentCategory = cat;
                      });
                    }
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 16),

            // Availability toggle
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'In Stock Only',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF171717),
                        ),
                      ),
                      Text(
                        'Show only items available right now',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w400,
                          color: const Color(0xFF6B6B6B),
                        ),
                      ),
                    ],
                  ),
                ),
                Switch.adaptive(
                  value: _currentInStock,
                  activeTrackColor: AppColors.primary,
                  onChanged: (val) {
                    setState(() {
                      _currentInStock = val;
                    });
                  },
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Apply Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  widget.onApply(
                    _currentCategory,
                    _currentInStock,
                    _currentPriceRange,
                  );
                  Navigator.of(context).pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Apply Filters',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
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
// MINIMAL SHOPPING BAG PAINTER (STEP 10)
// ==========================================

class _ShoppingBagIllustrationPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Soft circular halo
    final haloPaint = Paint()
      ..color = AppColors.lightOrange.withValues(alpha: 0.8)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 46, haloPaint);

    // Bag body
    final bagPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    final bagBorder = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;

    final bagRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(center.dx, center.dy + 8),
        width: 48,
        height: 52,
      ),
      const Radius.circular(10),
    );
    canvas.drawRRect(bagRect, bagPaint);
    canvas.drawRRect(bagRect, bagBorder);

    // Bag handles
    final handlePaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    final handleRect = Rect.fromCenter(
      center: Offset(center.dx, center.dy - 18),
      width: 22,
      height: 26,
    );
    canvas.drawArc(handleRect, 3.14159, 3.14159, false, handlePaint);

    // Accent sparkle/dot
    final dotPaint = Paint()..color = const Color(0xFFFF8A24);
    canvas.drawCircle(Offset(center.dx + 26, center.dy - 20), 3.5, dotPaint);
    canvas.drawCircle(Offset(center.dx - 24, center.dy - 12), 2.5, dotPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
