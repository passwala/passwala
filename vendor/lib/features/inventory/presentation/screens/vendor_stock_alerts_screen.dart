import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../vendor_registration/data/models/vendor_registration_draft.dart';
import '../../../product_catalog/data/models/vendor_product_draft.dart';
import '../../../product_catalog/data/vendor_catalog_store.dart';
import '../widgets/stock_alert_card.dart';
import 'vendor_stock_adjustment_screen.dart';

enum AlertFilter { all, outOfStock, lowStock, notConfigured }

/// Screen 40: Stock Alerts Center.
/// Displays dynamic alerts for products requiring stock intervention.
class VendorStockAlertsScreen extends StatefulWidget {
  final VendorRegistrationDraft? draft;

  const VendorStockAlertsScreen({super.key, this.draft});

  @override
  State<VendorStockAlertsScreen> createState() =>
      _VendorStockAlertsScreenState();
}

class _VendorStockAlertsScreenState extends State<VendorStockAlertsScreen> {
  AlertFilter _activeFilter = AlertFilter.all;

  List<VendorProductDraft> _getFilteredProducts() {
    final all = VendorCatalogStore.instance.products;
    switch (_activeFilter) {
      case AlertFilter.all:
        // Return products that have an active alert (out of stock, low stock, or not configured)
        return all.where((p) => p.stockStatus != StockStatus.inStock).toList();
      case AlertFilter.outOfStock:
        return all
            .where((p) => p.stockStatus == StockStatus.outOfStock)
            .toList();
      case AlertFilter.lowStock:
        return all.where((p) => p.stockStatus == StockStatus.lowStock).toList();
      case AlertFilter.notConfigured:
        return all
            .where((p) => p.stockStatus == StockStatus.notConfigured)
            .toList();
    }
  }

  void _navigateToStockAdjustment(VendorProductDraft product) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            VendorStockAdjustmentScreen(draft: widget.draft, product: product),
      ),
    );
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = VendorCatalogStore.instance;
    final filtered = _getFilteredProducts();

    return Scaffold(
      backgroundColor: VendorColors.background,
      appBar: AppBar(
        title: Text(
          'Stock Alerts',
          style: GoogleFonts.poppins(
            color: VendorColors.primaryText,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: VendorColors.primaryText),
      ),
      body: Column(
        children: [
          // Local notice banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: VendorColors.surfaceSubtle,
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  size: 16,
                  color: VendorColors.secondaryText,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Alerts are evaluated locally using your draft stock and reorder thresholds.',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: VendorColors.secondaryText,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Filter bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: Colors.white,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip(
                    label:
                        'All Alerts (${store.outOfStockCount + store.lowStockCount + store.notConfiguredCount})',
                    filter: AlertFilter.all,
                  ),
                  const SizedBox(width: 8),
                  _buildFilterChip(
                    label: 'Out of Stock (${store.outOfStockCount})',
                    filter: AlertFilter.outOfStock,
                    badgeColor: const Color(0xFFDC2626),
                  ),
                  const SizedBox(width: 8),
                  _buildFilterChip(
                    label: 'Low Stock (${store.lowStockCount})',
                    filter: AlertFilter.lowStock,
                    badgeColor: const Color(0xFFD97706),
                  ),
                  const SizedBox(width: 8),
                  _buildFilterChip(
                    label: 'Not Configured (${store.notConfiguredCount})',
                    filter: AlertFilter.notConfigured,
                    badgeColor: const Color(0xFF6B7280),
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1),

          // Alerts List
          Expanded(
            child: filtered.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final product = filtered[index];
                      return StockAlertCard(
                        product: product,
                        onAdjust: () => _navigateToStockAdjustment(product),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required AlertFilter filter,
    Color? badgeColor,
  }) {
    final isSelected = _activeFilter == filter;
    return GestureDetector(
      onTap: () => setState(() => _activeFilter = filter),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? VendorColors.primaryOrange : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? VendorColors.primaryOrange
                : VendorColors.border,
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? Colors.white : VendorColors.primaryText,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Color(0xFFECFDF5),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_rounded,
                size: 48,
                color: VendorColors.success,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'No Stock Alerts',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: VendorColors.primaryText,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'All product stock levels in this filter are healthy or no alerts match your selection.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: VendorColors.secondaryText,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
