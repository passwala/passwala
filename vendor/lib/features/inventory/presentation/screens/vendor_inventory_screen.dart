import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import '../../../../core/widgets/app_text_scale.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../product_catalog/data/models/vendor_product_draft.dart';
import '../../../product_catalog/data/vendor_catalog_store.dart';
import '../../../vendor_registration/data/models/vendor_registration_draft.dart';
import '../widgets/inventory_product_card.dart';
import '../widgets/inventory_summary_card.dart';
import 'vendor_bulk_import_screen.dart';
import 'vendor_inventory_pricing_screen.dart';
import 'vendor_stock_adjustment_screen.dart';
import 'vendor_stock_alerts_screen.dart';

/// SCREEN 36 – INVENTORY OVERVIEW
/// Comprehensive stock management dashboard for retail vendors tracking local SKU availability.
class VendorInventoryScreen extends StatefulWidget {
  final VendorRegistrationDraft? draft;

  const VendorInventoryScreen({super.key, this.draft});

  @override
  State<VendorInventoryScreen> createState() => _VendorInventoryScreenState();
}

class _VendorInventoryScreenState extends State<VendorInventoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  int _selectedFilterIndex = 0;
  static const List<String> _filters = [
    'All',
    'In Stock',
    'Low Stock',
    'Out of Stock',
    'Not Configured',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _navigateToStockAdjustment(VendorProductDraft product) async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) =>
            VendorStockAdjustmentScreen(draft: widget.draft, product: product),
      ),
    );
    if (result == true && mounted) {
      setState(() {});
    }
  }

  void _navigateToStockAlerts() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => VendorStockAlertsScreen(draft: widget.draft),
      ),
    );
    if (mounted) {
      setState(() {});
    }
  }

  void _navigateToPricing() async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) => VendorInventoryPricingScreen(draft: widget.draft),
      ),
    );
    if (result == true && mounted) {
      setState(() {});
    }
  }

  void _navigateToBulkImport() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => VendorBulkImportScreen(draft: widget.draft),
      ),
    );
  }

  List<VendorProductDraft> _getFilteredProducts() {
    final allProducts = VendorCatalogStore.instance.products;
    final query = _searchController.text.trim().toLowerCase();

    var list = allProducts;

    // Filter by tab
    if (_selectedFilterIndex == 1) {
      list = allProducts
          .where((p) => p.stockStatus == StockStatus.inStock)
          .toList();
    } else if (_selectedFilterIndex == 2) {
      list = allProducts
          .where((p) => p.stockStatus == StockStatus.lowStock)
          .toList();
    } else if (_selectedFilterIndex == 3) {
      list = allProducts
          .where((p) => p.stockStatus == StockStatus.outOfStock)
          .toList();
    } else if (_selectedFilterIndex == 4) {
      list = allProducts
          .where((p) => p.stockStatus == StockStatus.notConfigured)
          .toList();
    }

    // Filter by search
    if (query.isNotEmpty) {
      list = list.where((p) {
        final matchName = p.productName.toLowerCase().contains(query);
        final matchCategory = p.categoryName.toLowerCase().contains(query);
        return matchName || matchCategory;
      }).toList();
    }

    return list;
  }

  @override
  Widget build(BuildContext context) {
    final businessTitle = widget.draft?.businessName.isNotEmpty == true
        ? widget.draft!.businessName
        : 'Retail Store';
    final store = VendorCatalogStore.instance;
    final filteredProducts = _getFilteredProducts();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Inventory',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: VendorColors.primaryText,
              ),
            ),
            Text(
              '$businessTitle • Manage your product stock',
              style: GoogleFonts.poppins(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: VendorColors.secondaryText,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.notifications_active_outlined,
              size: 22,
              color: VendorColors.primaryOrange,
            ),
            tooltip: 'Stock Alerts',
            onPressed: _navigateToStockAlerts,
          ),
          IconButton(
            icon: const Icon(Icons.price_change_outlined, size: 22),
            tooltip: 'Manage Pricing',
            onPressed: _navigateToPricing,
          ),
          IconButton(
            icon: const Icon(Icons.upload_file_outlined, size: 22),
            tooltip: 'Bulk Import',
            onPressed: _navigateToBulkImport,
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: AppBackground(
        showAmbientGlow: false,
        child: ResponsiveLayout(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Mandatory Demo Only Notice Banner
              // Notes like this are hidden on short screens / large fonts so the lists keep their room.
              Visibility(
                visible: !needsScroll(context, shorterThan: 720),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF8F2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFFFE0C7)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        size: 18,
                        color: Color(0xFFD97706),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Stock is saved on this phone until your shop is live.',
                          style: GoogleFonts.poppins(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF9A3412),
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Summary Cards (2x2 Grid) calculated strictly from actual local records
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                mainAxisExtent: tileHeight(context, 128),
                children: [
                  InventorySummaryCard(
                    title: 'Total Products',
                    value: '${store.totalCount}',
                    subtitle: 'Catalog items in draft',
                    icon: Icons.inventory_2_outlined,
                  ),
                  InventorySummaryCard(
                    title: 'Stock Configured',
                    value: '${store.stockConfiguredCount}',
                    subtitle: 'Quantities initialized',
                    icon: Icons.check_circle_outline_rounded,
                    color: const Color(0xFF059669),
                  ),
                  InventorySummaryCard(
                    title: 'Low Stock',
                    value: '${store.lowStockCount}',
                    subtitle: 'Below threshold level',
                    icon: Icons.warning_amber_rounded,
                    color: const Color(0xFFD97706),
                    onTap: _navigateToStockAlerts,
                  ),
                  InventorySummaryCard(
                    title: 'Out of Stock',
                    value: '${store.outOfStockCount}',
                    subtitle: 'Zero units remaining',
                    icon: Icons.cancel_outlined,
                    color: const Color(0xFFDC2626),
                    onTap: _navigateToStockAlerts,
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Search Box
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: VendorColors.border),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.02),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() {}),
                  style: GoogleFonts.poppins(fontSize: 13.5),
                  decoration: InputDecoration(
                    hintText: 'Search products by name or category...',
                    hintStyle: GoogleFonts.poppins(
                      fontSize: 13,
                      color: VendorColors.secondaryText,
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      size: 20,
                      color: VendorColors.secondaryText,
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Filter Tabs
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _filters.asMap().entries.map((entry) {
                    final isSelected = _selectedFilterIndex == entry.key;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(entry.value),
                        selected: isSelected,
                        selectedColor: VendorColors.lightOrange,
                        backgroundColor: Colors.white,
                        side: BorderSide(
                          color: isSelected
                              ? VendorColors.primaryOrange
                              : VendorColors.border,
                        ),
                        labelStyle: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: isSelected
                              ? VendorColors.primaryOrange
                              : VendorColors.secondaryText,
                        ),
                        onSelected: (val) {
                          if (val) {
                            setState(() => _selectedFilterIndex = entry.key);
                          }
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 14),

              // Inventory List or Empty State
              Expanded(
                child: filteredProducts.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        itemCount: filteredProducts.length,
                        itemBuilder: (context, index) {
                          final p = filteredProducts[index];
                          return InventoryProductCard(
                            product: p,
                            onManageStock: () => _navigateToStockAdjustment(p),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: VendorColors.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: VendorColors.surfaceSubtle,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.shelves,
                  size: 38,
                  color: VendorColors.secondaryText,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'No Inventory Records Found',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: VendorColors.primaryText,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Add products in your catalog first, then manage stock quantities and reorder thresholds here.',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w400,
                  color: VendorColors.secondaryText,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 20),
              PrimaryButton(
                text: 'View Product Catalog',
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
