import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../inventory/presentation/screens/vendor_inventory_screen.dart';
import '../../../product_catalog/data/models/vendor_product_draft.dart';
import '../../../product_catalog/data/vendor_catalog_store.dart';
import '../widgets/analytics_empty_state.dart';
import '../widgets/analytics_metric_card.dart';

/// SCREEN 88 – PRODUCT & INVENTORY PERFORMANCE REPORT
/// Stock movement intelligence, SKU sales velocity, and inventory health tracking.
class VendorProductPerformanceScreen extends StatefulWidget {
  const VendorProductPerformanceScreen({super.key});

  @override
  State<VendorProductPerformanceScreen> createState() =>
      _VendorProductPerformanceScreenState();
}

class _VendorProductPerformanceScreenState
    extends State<VendorProductPerformanceScreen> {
  final VendorCatalogStore _catalogStore = VendorCatalogStore.instance;

  @override
  Widget build(BuildContext context) {
    final products = _catalogStore.products;
    final hasProducts = products.isNotEmpty;

    // Derived inventory metrics from authentic local products
    final int totalSkus = products.length;
    final int configuredStockCount = products
        .where((p) => p.isStockConfigured)
        .length;
    final int lowStockCount = products
        .where(
          (p) => p.isStockConfigured && p.stockStatus == StockStatus.lowStock,
        )
        .length;
    final int outOfStockCount = products
        .where(
          (p) => p.isStockConfigured && p.stockStatus == StockStatus.outOfStock,
        )
        .length;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Product Performance',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 18),
        ),
      ),
      body: AppBackground(
        showAmbientGlow: false,
        child: ResponsiveLayout(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Notice banner
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: VendorColors.lightOrange,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: VendorColors.primaryOrange.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.inventory_2_outlined,
                        size: 20,
                        color: VendorColors.primaryOrange,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Inventory Velocity: Stock counts and product ranks are computed from your configured store catalog. No synthetic bestsellers are invented.',
                          style: GoogleFonts.poppins(
                            fontSize: 11.5,
                            color: VendorColors.primaryText,
                            height: 1.35,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // Inventory KPI Cards
                Row(
                  children: [
                    Expanded(
                      child: AnalyticsMetricCard(
                        title: 'Catalog SKUs',
                        value: totalSkus > 0 ? totalSkus.toString() : '--',
                        subtitle: '$configuredStockCount stock tracked',
                        icon: Icons.list_alt_rounded,
                        iconColor: VendorColors.primaryOrange,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AnalyticsMetricCard(
                        title: 'Low Stock SKUs',
                        value: lowStockCount > 0
                            ? lowStockCount.toString()
                            : (hasProducts ? '0' : '--'),
                        subtitle: 'Below safety threshold',
                        icon: Icons.warning_amber_rounded,
                        iconColor: VendorColors.warning,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: AnalyticsMetricCard(
                        title: 'Out of Stock',
                        value: outOfStockCount > 0
                            ? outOfStockCount.toString()
                            : (hasProducts ? '0' : '--'),
                        subtitle: 'Needs restocking',
                        icon: Icons.remove_shopping_cart_outlined,
                        iconColor: const Color(0xFFDC2626),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AnalyticsMetricCard(
                        title: 'Sales Velocity',
                        value: '--',
                        subtitle: 'Awaiting order data',
                        icon: Icons.speed_rounded,
                        iconColor: const Color(0xFFFF6B00),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Best-Selling Product Performance Section
                Text(
                  'Sales Performance & Bestsellers',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: VendorColors.primaryText,
                  ),
                ),
                const SizedBox(height: 10),

                const AnalyticsEmptyState(
                  icon: Icons.star_border_rounded,
                  title: 'No Product Sales Data Recorded',
                  message:
                      'Product velocity ranking, top revenue contributors, and units sold will compute automatically once customers place orders.',
                ),

                const SizedBox(height: 24),

                // Stock Movement Status Breakdown
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        'Catalog Inventory Status',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: VendorColors.primaryText,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (hasProducts)
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) =>
                                  const VendorInventoryScreen(),
                            ),
                          );
                        },
                        child: Text(
                          'Manage Stock →',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: VendorColors.primaryOrange,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),

                if (!hasProducts) ...[
                  const AnalyticsEmptyState(
                    icon: Icons.shelves,
                    title: 'No Products in Catalog',
                    message:
                        'Add items to your catalog to unlock stock tracking, inventory health indicators, and reorder alerts.',
                  ),
                ] else ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: VendorColors.border),
                    ),
                    child: Column(
                      children: products.take(5).map((p) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: VendorColors.surfaceSubtle,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.inventory_2_outlined,
                                  size: 18,
                                  color: VendorColors.secondaryText,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      p.productName,
                                      style: GoogleFonts.poppins(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                        color: VendorColors.primaryText,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      '₹${p.sellingPrice.toStringAsFixed(0)} • ${p.categoryName}',
                                      style: GoogleFonts.poppins(
                                        fontSize: 11.5,
                                        color: VendorColors.secondaryText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                p.isStockConfigured
                                    ? '${p.stockQuantity} in stock'
                                    : 'Not set',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: p.stockStatus == StockStatus.outOfStock
                                      ? const Color(0xFFDC2626)
                                      : p.stockStatus == StockStatus.lowStock
                                      ? VendorColors.warning
                                      : const Color(0xFF16A34A),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],

                const SizedBox(height: 36),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
