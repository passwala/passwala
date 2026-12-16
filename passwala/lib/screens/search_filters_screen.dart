import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/feature_flags.dart';
import '../models/search_model.dart';

class SearchFiltersScreen extends StatefulWidget {
  final SearchFilterConfig initialConfig;
  final List<String>? availableSubCategories;

  const SearchFiltersScreen({
    super.key,
    required this.initialConfig,
    this.availableSubCategories,
  });

  @override
  State<SearchFiltersScreen> createState() => _SearchFiltersScreenState();
}

class _SearchFiltersScreenState extends State<SearchFiltersScreen> {
  late String _category;
  String? _subCategory;
  late String _sortBy;
  late bool _openNowOnly;
  late bool _freeEventsOnly;

  final List<String> _categories = [
    'Shops',
    'Products',
    'Services',
    'Events',
    if (FeatureFlags.showMovies) 'Movies',
  ];

  @override
  void initState() {
    super.initState();
    _category = widget.initialConfig.category == 'All'
        ? 'Shops'
        : widget.initialConfig.category;
    _subCategory = widget.initialConfig.subCategory;
    _sortBy = widget.initialConfig.sortBy;
    _openNowOnly = widget.initialConfig.openNowOnly;
    _freeEventsOnly = widget.initialConfig.freeEventsOnly;

    // Reset sort if category doesn't support price sorting
    if (!_supportsPriceSorting(_category) &&
        (_sortBy == 'Price: Low to High' || _sortBy == 'Price: High to Low')) {
      _sortBy = 'Relevance';
    }
  }

  bool _supportsPriceSorting(String category) {
    return category == 'Products' ||
        category == 'Services' ||
        category == 'Events';
  }

  void _onCategoryChanged(String newCat) {
    setState(() {
      _category = newCat;
      _subCategory = null;
      if (!_supportsPriceSorting(newCat) &&
          (_sortBy == 'Price: Low to High' ||
              _sortBy == 'Price: High to Low')) {
        _sortBy = 'Relevance';
      }
      if (newCat != 'Shops') {
        _openNowOnly = false;
      }
      if (newCat != 'Events') {
        _freeEventsOnly = false;
      }
    });
  }

  void _resetAll() {
    setState(() {
      _subCategory = null;
      _sortBy = 'Relevance';
      _openNowOnly = false;
      _freeEventsOnly = false;
    });
  }

  SearchFilterConfig get _currentConfig => SearchFilterConfig(
    category: _category,
    subCategory: _subCategory,
    sortBy: _sortBy,
    openNowOnly: _openNowOnly,
    freeEventsOnly: _freeEventsOnly,
  );

  List<String> _getSubCategoriesForCategory(String cat) {
    if (widget.availableSubCategories != null &&
        widget.availableSubCategories!.isNotEmpty) {
      return ['All', ...widget.availableSubCategories!];
    }
    switch (cat) {
      case 'Shops':
        return [
          'All',
          'Grocery',
          'Fashion',
          'Electronics',
          'Pharmacy',
          'Bakery',
          'Beauty',
          'Hardware',
        ];
      case 'Products':
        return [
          'All',
          'Food',
          'Groceries',
          'Beverages',
          'Electronics',
          'Fashion',
          'Essentials',
        ];
      case 'Services':
        return [
          'All',
          'Home Cleaning',
          'Plumbing',
          'Electrician',
          'AC Repair',
          'Carpenter',
          'Painting',
          'Appliance Repair',
        ];
      case 'Events':
        return [
          'All',
          'Music',
          'Food',
          'Sports',
          'Education',
          'Business',
          'Cultural',
          'Family',
          'Community',
        ];
      case 'Movies':
        return [
          'All',
          'Action',
          'Comedy',
          'Drama',
          'Thriller',
          'Romance',
          'Horror',
          'Adventure',
          'Animation',
          'Sci-Fi',
        ];
      default:
        return ['All'];
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 600;
    final activeCount = _currentConfig.activeFilterCount;
    final subCategories = _getSubCategoriesForCategory(_category);

    Widget body = Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
      automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.close_rounded,
            size: 22,
            color: Color(0xFF171717),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Filters',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF171717),
          ),
        ),
        actions: [
          TextButton(
            onPressed: _resetAll,
            child: Text(
              'Reset All',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: const Color(0xFFFF6B00),
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFFEDEDED), height: 1),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Search Category Selector
              _buildSectionTitle('Search Category'),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _categories.map((cat) {
                    final isSelected = _category == cat;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: FilterChip(
                        selected: isSelected,
                        label: Text(cat),
                        labelStyle: GoogleFonts.poppins(
                          fontSize: 13,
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
                          if (selected) {
                            _onCategoryChanged(cat);
                          }
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 24),

              // 2. Sub-Category / Genre
              _buildSectionTitle(
                _category == 'Movies' ? 'Genre' : '$_category Category',
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: subCategories.map((sub) {
                  final isSelected =
                      (_subCategory == null && sub == 'All') ||
                      (_subCategory == sub);
                  return ChoiceChip(
                    label: Text(sub),
                    selected: isSelected,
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
                      borderRadius: BorderRadius.circular(14),
                    ),
                    onSelected: (selected) {
                      if (selected) {
                        setState(() {
                          _subCategory = sub == 'All' ? null : sub;
                        });
                      }
                    },
                  );
                }).toList(),
              ),

              const SizedBox(height: 24),

              // 3. Category Specific Toggles
              if (_category == 'Shops') ...[
                _buildSectionTitle('Store Availability'),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFEDEDED)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Open Stores Only',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            'Show stores with confirmed open status',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: const Color(0xFF6B6B6B),
                            ),
                          ),
                        ],
                      ),
                      Switch.adaptive(
                        value: _openNowOnly,
                        activeTrackColor: const Color(0xFFFF6B00),
                        onChanged: (val) => setState(() => _openNowOnly = val),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],

              if (_category == 'Events') ...[
                _buildSectionTitle('Admission Pricing'),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFEDEDED)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Free Events Only',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            'Show events with confirmed free admission',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: const Color(0xFF6B6B6B),
                            ),
                          ),
                        ],
                      ),
                      Switch.adaptive(
                        value: _freeEventsOnly,
                        activeTrackColor: const Color(0xFFFF6B00),
                        onChanged: (val) =>
                            setState(() => _freeEventsOnly = val),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // 4. Sort Options
              _buildSectionTitle('Sort Results By'),
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFEDEDED)),
                ),
                child: Column(
                  children: [
                    _buildSortTile('Relevance'),
                    const Divider(
                      height: 1,
                      indent: 16,
                      color: Color(0xFFEDEDED),
                    ),
                    _buildSortTile('Name A–Z'),
                    if (_supportsPriceSorting(_category)) ...[
                      const Divider(
                        height: 1,
                        indent: 16,
                        color: Color(0xFFEDEDED),
                      ),
                      _buildSortTile('Price: Low to High'),
                      const Divider(
                        height: 1,
                        indent: 16,
                        color: Color(0xFFEDEDED),
                      ),
                      _buildSortTile('Price: High to Low'),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Apply Filters Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context, _currentConfig);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF6B00),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    activeCount > 0
                        ? 'Apply Filters ($activeCount)'
                        : 'Apply Filters',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),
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

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        fontSize: 14.5,
        fontWeight: FontWeight.w700,
        color: const Color(0xFF171717),
      ),
    );
  }

  Widget _buildSortTile(String sortOption) {
    final isSelected = _sortBy == sortOption;
    return ListTile(
      onTap: () => setState(() => _sortBy = sortOption),
      title: Text(
        sortOption,
        style: GoogleFonts.poppins(
          fontSize: 13.5,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          color: const Color(0xFF171717),
        ),
      ),
      trailing: Icon(
        isSelected
            ? Icons.radio_button_checked_rounded
            : Icons.radio_button_off_rounded,
        color: isSelected ? const Color(0xFFFF6B00) : const Color(0xFFCCCCCC),
        size: 20,
      ),
    );
  }
}
