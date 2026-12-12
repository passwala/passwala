import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../vendor_registration/data/models/vendor_registration_draft.dart';
import '../../data/models/vendor_offer.dart';
import '../../data/vendor_offer_store.dart';
import '../widgets/offer_card.dart';
import '../widgets/offer_empty_state.dart';
import 'vendor_coupon_codes_screen.dart';
import 'vendor_create_offer_screen.dart';
import 'vendor_offer_details_screen.dart';

/// SCREEN 71 – OFFERS & PROMOTIONS DASHBOARD
/// Main hub for creating, reviewing, and organizing promotional campaign drafts.
class VendorOffersScreen extends StatefulWidget {
  final VendorRegistrationDraft? draft;

  const VendorOffersScreen({
    super.key,
    this.draft,
  });

  @override
  State<VendorOffersScreen> createState() => _VendorOffersScreenState();
}

class _VendorOffersScreenState extends State<VendorOffersScreen> {
  final VendorOfferStore _store = VendorOfferStore.instance;
  String _selectedFilter = 'All';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  static const List<String> _filters = [
    'All',
    'Draft',
    'Scheduled',
    'Active',
    'Paused',
    'Expired',
  ];

  @override
  void initState() {
    super.initState();
    _store.addListener(_onStoreChanged);
  }

  @override
  void dispose() {
    _store.removeListener(_onStoreChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onStoreChanged() {
    if (mounted) setState(() {});
  }

  List<VendorOffer> get _filteredOffers {
    return _store.offers.where((offer) {
      if (_selectedFilter == 'Draft' && offer.status != OfferStatus.draft) {
        return false;
      }
      if (_selectedFilter == 'Scheduled' &&
          offer.status != OfferStatus.scheduled) {
        return false;
      }
      if (_selectedFilter == 'Active' &&
          offer.status != OfferStatus.activePreview) {
        return false;
      }
      if (_selectedFilter == 'Paused' && offer.status != OfferStatus.paused) {
        return false;
      }
      if (_selectedFilter == 'Expired' &&
          offer.status != OfferStatus.expired &&
          !offer.isExpired) {
        return false;
      }

      if (_searchQuery.trim().isNotEmpty) {
        final query = _searchQuery.trim().toLowerCase();
        final matchTitle = offer.title.toLowerCase().contains(query);
        final matchId = offer.id.toLowerCase().contains(query);
        final matchCoupon =
            offer.couponCode?.toLowerCase().contains(query) ?? false;
        if (!matchTitle && !matchId && !matchCoupon) return false;
      }
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredOffers;
    final hasOffers = _store.offers.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Offers & Promotions',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.confirmation_number_outlined, size: 22),
            tooltip: 'Coupon Codes',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const VendorCouponCodesScreen(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.add_rounded, size: 24),
            tooltip: 'Create Offer',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => VendorCreateOfferScreen(
                    applicableCategory: widget.draft?.vendorType,
                  ),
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Notice banner
              Container(
                margin: const EdgeInsets.only(bottom: 14),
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
                      Icons.campaign_outlined,
                      size: 20,
                      color: VendorColors.primaryOrange,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Promotions prepared here are saved as local drafts for preview. Publishing to customer storefronts requires admin authorization.',
                        style: GoogleFonts.plusJakartaSans(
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

              // Summary Stats Row (Strictly derived from actual store records)
              Row(
                children: [
                  Expanded(
                    child: _buildSummaryCard(
                      label: 'Total Offers',
                      value: _store.totalOffersCount.toString(),
                      icon: Icons.local_offer_outlined,
                      color: VendorColors.primaryOrange,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildSummaryCard(
                      label: 'Draft Offers',
                      value: _store.draftOffersCount.toString(),
                      icon: Icons.edit_note_rounded,
                      color: const Color(0xFF6B7280),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildSummaryCard(
                      label: 'Active (Preview)',
                      value: _store.activeOffersCount.toString(),
                      icon: Icons.check_circle_outline_rounded,
                      color: VendorColors.success,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildSummaryCard(
                      label: 'Expired',
                      value: _store.expiredOffersCount.toString(),
                      icon: Icons.history_rounded,
                      color: const Color(0xFF9E9E9E),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // Search Bar (Active when records exist)
              if (hasOffers) ...[
                Container(
                  height: 42,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: VendorColors.border),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (val) => setState(() => _searchQuery = val),
                    style: GoogleFonts.plusJakartaSans(fontSize: 13),
                    decoration: InputDecoration(
                      hintText: 'Search by offer title, ID, or coupon code...',
                      hintStyle: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        color: VendorColors.tertiaryText,
                      ),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        size: 18,
                        color: VendorColors.secondaryText,
                      ),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 16),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],

              // Filter Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _filters.map((filter) {
                    final isSelected = _selectedFilter == filter;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(filter),
                        selected: isSelected,
                        selectedColor: VendorColors.lightOrange,
                        backgroundColor: Colors.white,
                        side: BorderSide(
                          color: isSelected
                              ? VendorColors.primaryOrange
                              : VendorColors.border,
                        ),
                        labelStyle: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected
                              ? VendorColors.primaryOrange
                              : VendorColors.secondaryText,
                        ),
                        onSelected: (val) {
                          if (val) setState(() => _selectedFilter = filter);
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 14),

              // Offer List or Empty State
              Expanded(
                child: !hasOffers
                    ? OfferEmptyState(
                        title: 'No Promotional Offers',
                        message:
                            'You have not created any promotional offers or coupon discounts yet. Draft customized offers for seasonal discounts or special packages.',
                        buttonText: 'Create First Offer',
                        onAction: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => VendorCreateOfferScreen(
                                applicableCategory: widget.draft?.vendorType,
                              ),
                            ),
                          );
                        },
                      )
                    : filtered.isEmpty
                        ? const Center(
                            child: Padding(
                              padding: EdgeInsets.all(24),
                              child: Text(
                                'No offers match your selected filter or search keyword.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: VendorColors.secondaryText,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          )
                        : ListView.builder(
                            itemCount: filtered.length,
                            padding: const EdgeInsets.only(bottom: 24),
                            itemBuilder: (context, index) {
                              final offer = filtered[index];
                              return OfferCard(
                                offer: offer,
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          VendorOfferDetailsScreen(
                                        offerId: offer.id,
                                      ),
                                    ),
                                  );
                                },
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

  Widget _buildSummaryCard({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: VendorColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                value,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: VendorColors.primaryText,
                ),
              ),
              Icon(icon, size: 16, color: color),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 10.5,
              fontWeight: FontWeight.w500,
              color: VendorColors.secondaryText,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
