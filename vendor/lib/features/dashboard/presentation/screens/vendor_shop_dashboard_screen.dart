import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../vendor_registration/data/models/vendor_registration_draft.dart';
import '../widgets/dashboard_empty_state.dart';
import '../widgets/dashboard_preview_banner.dart';
import '../widgets/dashboard_quick_action_card.dart';
import '../widgets/dashboard_summary_card.dart';
import 'vendor_business_overview_screen.dart';
import '../../../product_catalog/presentation/screens/vendor_add_product_screen.dart';
import '../../../product_catalog/presentation/screens/vendor_product_catalog_screen.dart';
import '../../../product_catalog/presentation/screens/vendor_product_categories_screen.dart';
import '../../../inventory/presentation/screens/vendor_inventory_screen.dart';
import '../../../inventory/presentation/screens/vendor_stock_alerts_screen.dart';
import '../../../orders/presentation/screens/vendor_orders_screen.dart';
import '../../../offers/presentation/screens/vendor_offers_screen.dart';
import '../../../reviews/presentation/screens/vendor_reviews_screen.dart';
import '../../../communications/presentation/screens/vendor_inbox_screen.dart';
import '../../../analytics/presentation/screens/vendor_analytics_overview_screen.dart';
import '../widgets/vendor_bottom_navigation.dart';
import '../widgets/vendor_tab_router.dart';

/// SCREEN 27 – SHOP / RETAIL DASHBOARD
/// Dedicated operational hub preview for retail vendors, storefront stock, and order fulfillment.
class VendorShopDashboardScreen extends StatefulWidget {
  final VendorRegistrationDraft draft;

  const VendorShopDashboardScreen({super.key, required this.draft});

  @override
  State<VendorShopDashboardScreen> createState() =>
      _VendorShopDashboardScreenState();
}

class _VendorShopDashboardScreenState extends State<VendorShopDashboardScreen> {
  int _selectedOrderFilterIndex = 0;
  static const List<String> _orderFilters = [
    'New (0)',
    'Processing (0)',
    'Completed (0)',
    'Cancelled (0)',
  ];

  @override
  Widget build(BuildContext context) {
    final draft = widget.draft;
    final businessTitle = draft.businessName.isNotEmpty
        ? draft.businessName
        : 'Your Retail Store';
    final categoryLabel =
        draft.customBusinessCategory ?? draft.businessCategory;

    return Scaffold(
      bottomNavigationBar: VendorBottomNavigation(
        currentIndex: 1,
        onTabSelected: (i) => openVendorTab(context, i, draft),
      ),
      appBar: AppBar(
        title: Text(
          'Shop & Retail Hub',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.storefront_rounded, size: 22),
            tooltip: 'Store Overview',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) =>
                      VendorBusinessOverviewScreen(draft: draft),
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: AppBackground(
        showAmbientGlow: false,
        child: ResponsiveLayout(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Mandatory Read-Only Preview Banner
                DashboardPreviewBanner(status: draft.verificationStatus),

                // Shop Header Summary
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: VendorColors.border),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: VendorColors.lightOrange,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.shopping_bag_outlined,
                          size: 24,
                          color: VendorColors.primaryOrange,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              businessTitle,
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: VendorColors.primaryText,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '$categoryLabel • ${draft.shopType?.label ?? "Retail Store"}',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: VendorColors.secondaryText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // Summary Cards (2x2 Grid) without fake metrics
                Text(
                  'Retail Summary',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: VendorColors.primaryText,
                  ),
                ),
                const SizedBox(height: 10),

                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 1.35,
                  children: const [
                    DashboardSummaryCard(
                      title: 'Total Products',
                      emptyValue: '--',
                      subtitle: 'No products added yet',
                      icon: Icons.inventory_2_outlined,
                    ),
                    DashboardSummaryCard(
                      title: 'Available Stock',
                      emptyValue: '--',
                      subtitle: 'Inventory not configured',
                      icon: Icons.shelves,
                    ),
                    DashboardSummaryCard(
                      title: 'Pending Orders',
                      emptyValue: '--',
                      subtitle: 'No orders received yet',
                      icon: Icons.pending_actions_outlined,
                    ),
                    DashboardSummaryCard(
                      title: 'Completed Orders',
                      emptyValue: '--',
                      subtitle: 'Activates after approval',
                      icon: Icons.task_alt_rounded,
                      accentColor: Color(0xFF059669),
                    ),
                  ],
                ),

                const SizedBox(height: 22),

                // Product Management Shortcuts
                Text(
                  'Product Management',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: VendorColors.primaryText,
                  ),
                ),
                const SizedBox(height: 10),

                DashboardQuickActionCard(
                  title: 'Add New Product',
                  subtitle: 'Create single item or batch import catalog',
                  icon: Icons.add_circle_outline_rounded,
                  isHighlight: true,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) =>
                            VendorAddProductScreen(draft: draft),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),
                DashboardQuickActionCard(
                  title: 'Manage Catalog Products',
                  subtitle: 'Update prices, photos, and item variants',
                  icon: Icons.list_alt_rounded,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) =>
                            VendorProductCatalogScreen(draft: draft),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),
                DashboardQuickActionCard(
                  title: 'Product Categories',
                  subtitle: 'Organize items into store departments',
                  icon: Icons.category_outlined,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) =>
                            VendorProductCategoriesScreen(draft: draft),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),
                DashboardQuickActionCard(
                  title: 'Inventory & Stock Overview',
                  subtitle: 'Track stock, reorder levels, and adjustments',
                  icon: Icons.shelves,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) =>
                            VendorInventoryScreen(draft: draft),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),
                DashboardQuickActionCard(
                  title: 'Stock & Inventory Alerts',
                  subtitle: 'Set low-stock thresholds & supplier notes',
                  icon: Icons.warning_amber_rounded,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) =>
                            VendorStockAlertsScreen(draft: draft),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),
                DashboardQuickActionCard(
                  title: 'Customer Orders',
                  subtitle: 'Review, accept, and manage retail store orders',
                  icon: Icons.receipt_long_rounded,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => VendorOrdersScreen(draft: draft),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),
                DashboardQuickActionCard(
                  title: 'Offers & Promotions',
                  subtitle: 'Configure discounts and promo coupon codes',
                  icon: Icons.local_offer_outlined,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => VendorOffersScreen(draft: draft),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),
                DashboardQuickActionCard(
                  title: 'Customer Reviews & Feedback',
                  subtitle: 'Review patron ratings and draft public responses',
                  icon: Icons.rate_review_outlined,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const VendorReviewsScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),
                DashboardQuickActionCard(
                  title: 'Messages & Customer Inquiries',
                  subtitle:
                      'Direct customer communications and pre-sales questions',
                  icon: Icons.chat_outlined,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const VendorInboxScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),
                DashboardQuickActionCard(
                  title: 'Sales & Inventory Analytics',
                  subtitle:
                      'Revenue metrics, sales velocity, and inventory reports',
                  icon: Icons.analytics_outlined,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) =>
                            VendorAnalyticsOverviewScreen(draft: draft),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 22),

                // Order Management Preview Tabs
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Store Orders',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: VendorColors.primaryText,
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) =>
                                VendorOrdersScreen(draft: draft),
                          ),
                        );
                      },
                      child: Text(
                        'View All Orders',
                        style: GoogleFonts.poppins(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: VendorColors.primaryOrange,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _orderFilters.asMap().entries.map((entry) {
                      final isSelected = _selectedOrderFilterIndex == entry.key;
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
                              setState(
                                () => _selectedOrderFilterIndex = entry.key,
                              );
                            }
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),

                const SizedBox(height: 12),

                const DashboardEmptyState(
                  icon: Icons.shopping_basket_outlined,
                  title: 'No Orders In This Queue',
                  message:
                      'Your customer orders will appear here once your retail store is activated by the admin.',
                ),

                const SizedBox(height: 22),

                // Shop Operations (Registration Draft Previews)
                Text(
                  'Registered Shop Operations',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: VendorColors.primaryText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Values configured during onboarding registration.',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: VendorColors.secondaryText,
                  ),
                ),
                const SizedBox(height: 10),

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: VendorColors.border),
                  ),
                  child: Column(
                    children: [
                      _buildOperationRow(
                        icon: Icons.access_time_rounded,
                        label: 'Working Hours',
                        value: draft.isOpen24Hours
                            ? 'Open 24 Hours'
                            : '${draft.weeklySchedule.where((d) => d.isOpen).length} Active Days/Week',
                      ),
                      const Divider(
                        height: 16,
                        color: VendorColors.borderSubtle,
                      ),
                      _buildOperationRow(
                        icon: Icons.delivery_dining_outlined,
                        label: 'Local Delivery',
                        value: draft.localDeliveryAvailable
                            ? 'Enabled (${draft.deliveryRadiusKm} km radius)'
                            : 'Disabled',
                      ),
                      const Divider(
                        height: 16,
                        color: VendorColors.borderSubtle,
                      ),
                      _buildOperationRow(
                        icon: Icons.store_mall_directory_outlined,
                        label: 'Customer Store Pickup',
                        value: draft.storePickupAvailable
                            ? 'Enabled'
                            : 'Disabled',
                      ),
                      const Divider(
                        height: 16,
                        color: VendorColors.borderSubtle,
                      ),
                      _buildOperationRow(
                        icon: Icons.location_on_outlined,
                        label: 'Store Location',
                        value:
                            '${draft.streetRoad.isNotEmpty ? draft.streetRoad : draft.areaLocality}, ${draft.city}',
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOperationRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 18, color: VendorColors.primaryOrange),
        const SizedBox(width: 10),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: VendorColors.secondaryText,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: VendorColors.primaryText,
          ),
        ),
      ],
    );
  }
}
