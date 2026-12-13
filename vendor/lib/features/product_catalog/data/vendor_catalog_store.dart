import 'models/vendor_product_draft.dart';

/// Lightweight in-memory state store for local product drafts and category suggestions.
class VendorCatalogStore {
  // Singleton pattern for session-wide state retention
  static final VendorCatalogStore instance = VendorCatalogStore._internal();

  VendorCatalogStore._internal() {
    _categories = List.from(ProductCategoryDraft.defaultCategories());
    _products = []; // Starts strictly empty: no fabricated products
  }

  late List<ProductCategoryDraft> _categories;
  late List<VendorProductDraft> _products;

  List<ProductCategoryDraft> get categories => List.unmodifiable(_categories);
  List<VendorProductDraft> get products => List.unmodifiable(_products);

  int get totalCount => _products.length;

  // Batch 08 Inventory Metrics (Calculated strictly from actual local records)
  int get stockConfiguredCount =>
      _products.where((p) => p.isStockConfigured).length;
  int get lowStockCount =>
      _products.where((p) => p.stockStatus == StockStatus.lowStock).length;
  int get outOfStockCount =>
      _products.where((p) => p.stockStatus == StockStatus.outOfStock).length;
  int get notConfiguredCount =>
      _products.where((p) => p.stockStatus == StockStatus.notConfigured).length;

  int getCategoryProductCount(String categoryName) {
    return _products
        .where(
          (p) => p.categoryName.toLowerCase() == categoryName.toLowerCase(),
        )
        .length;
  }

  VendorProductDraft? findProductById(String id) {
    final matches = _products.where((p) => p.id == id);
    return matches.isNotEmpty ? matches.first : null;
  }

  void addProduct(VendorProductDraft product) {
    _products.add(product);
  }

  void updateProduct(VendorProductDraft updated) {
    final index = _products.indexWhere((p) => p.id == updated.id);
    if (index != -1) {
      _products[index] = updated;
    }
  }

  void deleteProduct(String id) {
    _products.removeWhere((p) => p.id == id);
  }

  void recordStockAdjustment(
    String productId,
    StockAdjustmentDraft adjustment,
  ) {
    final index = _products.indexWhere((p) => p.id == productId);
    if (index != -1) {
      final p = _products[index];
      final history = List<StockAdjustmentDraft>.from(p.adjustmentHistory)
        ..add(adjustment);
      _products[index] = p.copyWith(
        stockQuantity: adjustment.newQuantity,
        adjustmentHistory: history,
        updatedAt: DateTime.now(),
      );
    }
  }

  void updateProductPricing(
    String productId, {
    required double sellingPrice,
    double? mrp,
    double? costPrice,
  }) {
    final index = _products.indexWhere((p) => p.id == productId);
    if (index != -1) {
      final p = _products[index];
      _products[index] = p.copyWith(
        sellingPrice: sellingPrice,
        mrp: mrp,
        costPrice: costPrice,
        updatedAt: DateTime.now(),
      );
    }
  }

  void updateReorderThreshold(String productId, int? threshold) {
    final index = _products.indexWhere((p) => p.id == productId);
    if (index != -1) {
      final p = _products[index];
      _products[index] = p.copyWith(
        reorderThreshold: threshold,
        updatedAt: DateTime.now(),
      );
    }
  }

  bool addCategory(ProductCategoryDraft category) {
    // Prevent duplicates
    final exists = _categories.any(
      (c) => c.name.trim().toLowerCase() == category.name.trim().toLowerCase(),
    );
    if (exists) return false;
    _categories.add(category);
    return true;
  }

  bool updateCategory(ProductCategoryDraft updated) {
    final index = _categories.indexWhere((c) => c.id == updated.id);
    if (index != -1) {
      // Check duplicate name on other categories
      final duplicate = _categories.any(
        (c) =>
            c.id != updated.id &&
            c.name.trim().toLowerCase() == updated.name.trim().toLowerCase(),
      );
      if (duplicate) return false;
      _categories[index] = updated;
      return true;
    }
    return false;
  }

  void deleteCategory(String id) {
    _categories.removeWhere((c) => c.id == id);
  }

  /// Replaces everything with the list from the server.
  void replaceAll(List<VendorProductDraft> items) {
    _products = List.of(items);
  }

  /// Adds or replaces one item (matched by id).
  void upsert(VendorProductDraft item) {
    final i = _products.indexWhere((x) => x.id == item.id);
    if (i == -1) {
      _products.insert(0, item);
    } else {
      _products[i] = item;
    }
  }
}
