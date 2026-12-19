import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../vendor_registration/data/models/vendor_registration_draft.dart';
import '../../data/models/vendor_order.dart';
import '../../data/vendor_order_store.dart';
import '../widgets/order_empty_state.dart';
import '../widgets/order_preview_banner.dart';
import '../widgets/order_summary_card.dart';
import '../widgets/vendor_order_card.dart';
import 'vendor_order_details_screen.dart';

/// SCREEN 41 – ORDERS LIST
/// Central order management overview for shop/retail vendors.
/// Shows genuine orders or an honest empty state when no real orders exist.
class VendorOrdersScreen extends StatefulWidget {
  final VendorRegistrationDraft? draft;

  const VendorOrdersScreen({super.key, this.draft});

  @override
  State<VendorOrdersScreen> createState() => _VendorOrdersScreenState();
}

class _VendorOrdersScreenState extends State<VendorOrdersScreen> {
  final TextEditingController _searchController = TextEditingController();
  int _selectedFilterIndex = 0;

  static const List<String> _filters = [
    'All',
    'New',
    'Accepted',
    'Preparing',
    'Ready',
    'Completed',
    'Cancelled',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _navigateToOrderDetails(VendorOrder order) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) =>
            VendorOrderDetailsScreen(draft: widget.draft, order: order),
      ),
    );
    if (mounted) {
      setState(() {});
    }
  }

  List<VendorOrder> _getFilteredOrders() {
    final all = VendorOrderStore.instance.orders;
    final query = _searchController.text.trim().toLowerCase();

    var list = all;

    if (_selectedFilterIndex == 1) {
      list = all.where((o) => o.status == OrderStatus.newOrder).toList();
    } else if (_selectedFilterIndex == 2) {
      list = all.where((o) => o.status == OrderStatus.accepted).toList();
    } else if (_selectedFilterIndex == 3) {
      list = all.where((o) => o.status == OrderStatus.preparing).toList();
    } else if (_selectedFilterIndex == 4) {
      list = all.where((o) => o.status == OrderStatus.ready).toList();
    } else if (_selectedFilterIndex == 5) {
      list = all.where((o) => o.status == OrderStatus.completed).toList();
    } else if (_selectedFilterIndex == 6) {
      list = all.where((o) => o.status == OrderStatus.cancelled).toList();
    }

    if (query.isNotEmpty) {
      list = list.where((o) {
        final matchId = o.id.toLowerCase().contains(query);
        final matchCustomer = o.customerName.toLowerCase().contains(query);
        return matchId || matchCustomer;
      }).toList();
    }

    return list;
  }

  @override
  Widget build(BuildContext context) {
    final store = VendorOrderStore.instance;
    final filteredOrders = _getFilteredOrders();
    final businessTitle = widget.draft?.businessName.isNotEmpty == true
        ? widget.draft!.businessName
        : 'Store Orders';

    return Scaffold(
      backgroundColor: VendorColors.background,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'Orders',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: VendorColors.primaryText,
              ),
            ),
            Text(
              businessTitle,
              style: GoogleFonts.poppins(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: VendorColors.secondaryText,
              ),
            ),
          ],
        ),
      ),
      body: AppBackground(
        showAmbientGlow: false,
        child: ResponsiveLayout(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Preview Only Banner
              const OrderPreviewBanner(),
              const SizedBox(height: 14),

              // Summary Metrics Row (Derived strictly from actual local records)
              Row(
                children: [
                  OrderSummaryCard(
                    title: 'All orders',
                    count: store.totalCount,
                    icon: Icons.receipt_long_outlined,
                  ),
                  const SizedBox(width: 8),
                  OrderSummaryCard(
                    title: 'New',
                    count: store.newOrdersCount,
                    icon: Icons.fiber_new_outlined,
                    accentColor: const Color(0xFFFF6B00),
                  ),
                  const SizedBox(width: 8),
                  OrderSummaryCard(
                    title: 'Ready',
                    count: store.readyCount,
                    icon: Icons.checklist_rtl_rounded,
                    accentColor: VendorColors.primaryOrange,
                  ),
                  const SizedBox(width: 8),
                  OrderSummaryCard(
                    title: 'Completed',
                    count: store.completedCount,
                    icon: Icons.task_alt_rounded,
                    accentColor: const Color(0xFF16A34A),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Search Field for Future Order Lookup
              TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Search orders by ID or customer name...',
                  hintStyle: GoogleFonts.poppins(
                    fontSize: 13,
                    color: VendorColors.secondaryText,
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    size: 20,
                    color: VendorColors.secondaryText,
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: VendorColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: VendorColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: VendorColors.primaryOrange,
                      width: 1.6,
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Filter Tabs
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: List.generate(_filters.length, (index) {
                    final isSelected = _selectedFilterIndex == index;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(_filters[index]),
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
                          if (val) setState(() => _selectedFilterIndex = index);
                        },
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 12),

              // Orders List or Honest Empty State
              Expanded(
                child: filteredOrders.isEmpty
                    ? OrderEmptyState(
                        title: _selectedFilterIndex == 0
                            ? 'No orders yet'
                            : 'No ${_filters[_selectedFilterIndex]} Orders',
                        message: _selectedFilterIndex == 0
                            ? 'New orders from customers nearby will show up here. We will alert you for each one.'
                            : 'Nothing in this list right now.',
                      )
                    : ListView.builder(
                        itemCount: filteredOrders.length,
                        itemBuilder: (context, index) {
                          final order = filteredOrders[index];
                          return VendorOrderCard(
                            order: order,
                            onTap: () => _navigateToOrderDetails(order),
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
}
