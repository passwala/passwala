import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../vendor_registration/data/models/vendor_registration_draft.dart';
import '../../data/models/vendor_service_draft.dart';
import '../../data/vendor_service_store.dart';
import '../widgets/service_empty_state.dart';
import '../widgets/service_preview_card.dart';
import '../widgets/service_summary_card.dart';
import '../widgets/vendor_service_card.dart';
import 'vendor_add_service_screen.dart';
import 'vendor_edit_service_screen.dart';
import 'vendor_service_availability_screen.dart';
import 'vendor_service_pricing_screen.dart';

/// SCREEN 46 – SERVICE CATALOG
/// Central management screen for Home / Local Service providers.
class VendorServiceCatalogScreen extends StatefulWidget {
  final VendorRegistrationDraft? draft;

  const VendorServiceCatalogScreen({super.key, this.draft});

  @override
  State<VendorServiceCatalogScreen> createState() =>
      _VendorServiceCatalogScreenState();
}

class _VendorServiceCatalogScreenState
    extends State<VendorServiceCatalogScreen> {
  final TextEditingController _searchController = TextEditingController();
  int _selectedFilterIndex = 0;

  static const List<String> _filters = [
    'All Services',
    'Active Drafts',
    'Inactive Drafts',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _navigateToAddService() async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) => VendorAddServiceScreen(draft: widget.draft),
      ),
    );
    if (result == true && mounted) {
      setState(() {});
    }
  }

  void _navigateToEditService(VendorServiceDraft service) async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) =>
            VendorEditServiceScreen(draft: widget.draft, service: service),
      ),
    );
    if (result == true && mounted) {
      setState(() {});
    }
  }

  void _navigateToPricing() async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) => VendorServicePricingScreen(draft: widget.draft),
      ),
    );
    if (result == true && mounted) {
      setState(() {});
    }
  }

  void _navigateToAvailability() async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) =>
            VendorServiceAvailabilityScreen(draft: widget.draft),
      ),
    );
    if (result == true && mounted) {
      setState(() {});
    }
  }

  void _showServiceDetailsModal(VendorServiceDraft service) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: VendorColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              ServicePreviewCard(service: service),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _navigateToEditService(service);
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(
                          color: VendorColors.primaryOrange,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: Text(
                        'Edit Service',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w700,
                          color: VendorColors.primaryOrange,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: VendorColors.primaryOrange,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: Text(
                        'Done',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  List<VendorServiceDraft> _getFilteredServices() {
    final all = VendorServiceStore.instance.services;
    final query = _searchController.text.trim().toLowerCase();

    var list = all;

    if (_selectedFilterIndex == 1) {
      list = all.where((s) => s.isActiveDraft).toList();
    } else if (_selectedFilterIndex == 2) {
      list = all.where((s) => !s.isActiveDraft).toList();
    }

    if (query.isNotEmpty) {
      list = list.where((s) {
        final matchName = s.serviceName.toLowerCase().contains(query);
        final matchCat = s.categoryName.toLowerCase().contains(query);
        return matchName || matchCat;
      }).toList();
    }

    return list;
  }

  @override
  Widget build(BuildContext context) {
    final store = VendorServiceStore.instance;
    final filteredServices = _getFilteredServices();
    final businessTitle = widget.draft?.businessName.isNotEmpty == true
        ? widget.draft!.businessName
        : 'Service Catalog';

    return Scaffold(
      backgroundColor: VendorColors.background,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'My Services',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: VendorColors.primaryText,
              ),
            ),
            Text(
              '$businessTitle • Manage services your business provides',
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
            icon: const Icon(Icons.price_change_outlined, size: 22),
            tooltip: 'Rate Cards & Pricing',
            onPressed: _navigateToPricing,
          ),
          IconButton(
            icon: const Icon(Icons.schedule_rounded, size: 22),
            tooltip: 'Service Availability',
            onPressed: _navigateToAvailability,
          ),
          const SizedBox(width: 6),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: VendorColors.primaryOrange,
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text(
          'Add Service',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        onPressed: _navigateToAddService,
      ),
      body: AppBackground(
        showAmbientGlow: false,
        child: ResponsiveLayout(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Local Draft / Preview Only Banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1E6),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFFD8BF)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      size: 18,
                      color: Color(0xFFFF6B00),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Services are saved as drafts until your account is approved.',
                        style: GoogleFonts.poppins(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFFC2410C),
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Summary Metrics Row (Derived strictly from actual local records)
              Row(
                children: [
                  ServiceSummaryCard(
                    title: 'Total Services',
                    count: store.totalCount,
                    icon: Icons.design_services_outlined,
                  ),
                  const SizedBox(width: 8),
                  ServiceSummaryCard(
                    title: 'Active Drafts',
                    count: store.activeCount,
                    icon: Icons.check_circle_outline_rounded,
                    accentColor: const Color(0xFF059669),
                  ),
                  const SizedBox(width: 8),
                  ServiceSummaryCard(
                    title: 'Inactive',
                    count: store.inactiveCount,
                    icon: Icons.pause_circle_outline_rounded,
                    accentColor: const Color(0xFF6B7280),
                  ),
                  const SizedBox(width: 8),
                  ServiceSummaryCard(
                    title: 'Categories',
                    count: store.categoriesCount,
                    icon: Icons.category_outlined,
                    accentColor: const Color(0xFFEA580C),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Search Field
              TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Search services by name or category...',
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

              // Services List or Honest Empty State
              Expanded(
                child: filteredServices.isEmpty
                    ? ServiceEmptyState(
                        title: _selectedFilterIndex == 0
                            ? 'No Services Listed Yet'
                            : 'No ${_filters[_selectedFilterIndex]} Found',
                        message: _selectedFilterIndex == 0
                            ? 'Start building your service menu. Define the repair, maintenance, or trade services you offer to local clients.'
                            : 'There are no service drafts matching the active filter. Use the "Add Service" button below to create one.',
                        onAddService: _navigateToAddService,
                      )
                    : ListView.builder(
                        itemCount: filteredServices.length,
                        itemBuilder: (context, index) {
                          final service = filteredServices[index];
                          return VendorServiceCard(
                            service: service,
                            onEdit: () => _navigateToEditService(service),
                            onView: () => _showServiceDetailsModal(service),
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
