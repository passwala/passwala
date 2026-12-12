/// Search Filter Configuration Model
class SearchFilterConfig {
  final String
  category; // 'All', 'Shops', 'Products', 'Services', 'Events', 'Movies'
  final String? subCategory;
  final String
  sortBy; // 'Relevance', 'Name A–Z', 'Price: Low to High', 'Price: High to Low'
  final bool openNowOnly; // Applies ONLY to Shops with confirmed open status
  final double? maxPrice;
  final bool
  freeEventsOnly; // Applies ONLY to Events with EventModel.isFree == true

  const SearchFilterConfig({
    this.category = 'All',
    this.subCategory,
    this.sortBy = 'Relevance',
    this.openNowOnly = false,
    this.maxPrice,
    this.freeEventsOnly = false,
  });

  /// Backwards-compatible alias for freeEventsOnly
  bool get isFreeOnly => freeEventsOnly;

  int get activeFilterCount {
    int count = 0;
    if (subCategory != null &&
        subCategory!.isNotEmpty &&
        subCategory != 'All') {
      count++;
    }
    if (sortBy != 'Relevance') count++;
    if (openNowOnly) count++;
    if (maxPrice != null) count++;
    if (freeEventsOnly) count++;
    return count;
  }

  SearchFilterConfig copyWith({
    String? category,
    String? subCategory,
    String? sortBy,
    bool? openNowOnly,
    double? maxPrice,
    bool? freeEventsOnly,
    bool? isFreeOnly,
  }) {
    return SearchFilterConfig(
      category: category ?? this.category,
      subCategory: subCategory ?? this.subCategory,
      sortBy: sortBy ?? this.sortBy,
      openNowOnly: openNowOnly ?? this.openNowOnly,
      maxPrice: maxPrice ?? this.maxPrice,
      freeEventsOnly: freeEventsOnly ?? (isFreeOnly ?? this.freeEventsOnly),
    );
  }
}

/// Search History Item Model (Frontend Memory Only)
class SearchHistoryItem {
  final String query;
  final String category;
  final DateTime timestamp;

  const SearchHistoryItem({
    required this.query,
    this.category = 'All',
    required this.timestamp,
  });
}
