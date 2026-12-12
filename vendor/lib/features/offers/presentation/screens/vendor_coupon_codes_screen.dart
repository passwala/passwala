import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../data/models/vendor_coupon_code.dart';
import '../../data/vendor_offer_store.dart';
import 'vendor_create_offer_screen.dart';
import 'vendor_offer_details_screen.dart';

/// SCREEN 74 – COUPON CODE MANAGEMENT
/// Dedicated directory for managing promo codes attached to promotional campaigns.
class VendorCouponCodesScreen extends StatefulWidget {
  const VendorCouponCodesScreen({super.key});

  @override
  State<VendorCouponCodesScreen> createState() =>
      _VendorCouponCodesScreenState();
}

class _VendorCouponCodesScreenState extends State<VendorCouponCodesScreen> {
  final VendorOfferStore _store = VendorOfferStore.instance;
  String _selectedFilter = 'All';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  static const List<String> _filters = [
    'All',
    'Draft',
    'Scheduled',
    'Active Preview',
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

  List<VendorCouponCode> get _filteredCoupons {
    return _store.coupons.where((coupon) {
      if (_selectedFilter == 'Draft' && coupon.status != CouponStatus.draft) {
        return false;
      }
      if (_selectedFilter == 'Scheduled' &&
          coupon.status != CouponStatus.scheduled) {
        return false;
      }
      if (_selectedFilter == 'Active Preview' &&
          coupon.status != CouponStatus.activePreview) {
        return false;
      }
      if (_selectedFilter == 'Paused' &&
          coupon.status != CouponStatus.paused) {
        return false;
      }
      if (_selectedFilter == 'Expired' &&
          coupon.status != CouponStatus.expired &&
          !coupon.isExpired) {
        return false;
      }

      if (_searchQuery.trim().isNotEmpty) {
        final query = _searchQuery.trim().toLowerCase();
        final matchCode = coupon.code.toLowerCase().contains(query);
        final matchOffer = coupon.offerTitle.toLowerCase().contains(query);
        if (!matchCode && !matchOffer) return false;
      }
      return true;
    }).toList();
  }

  void _copyCouponCode(String code) {
    Clipboard.setData(ClipboardData(text: code));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Coupon code "$code" copied to clipboard (Local Preview).',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
        ),
        backgroundColor: VendorColors.primaryOrange,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredCoupons;
    final hasCoupons = _store.coupons.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Coupon Codes',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded, size: 24),
            tooltip: 'New Offer with Coupon',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const VendorCreateOfferScreen(),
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
                      Icons.lock_clock_outlined,
                      size: 20,
                      color: VendorColors.primaryOrange,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Coupon codes here are local draft previews. Real customer redemption is locked until vendor approval.',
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

              // Search Bar
              if (hasCoupons) ...[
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
                      hintText: 'Search coupon code or linked offer...',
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

              // Coupon List or Empty State
              Expanded(
                child: !hasCoupons
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 28),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 68,
                                height: 68,
                                decoration: BoxDecoration(
                                  color: VendorColors.lightOrange,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.confirmation_number_outlined,
                                  size: 32,
                                  color: VendorColors.primaryOrange,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No Coupon Codes Yet',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  color: VendorColors.primaryText,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Create a promotional offer and specify a promo code (e.g. SAVE20) to manage and distribute it from here.',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  color: VendorColors.secondaryText,
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 20),
                              ElevatedButton.icon(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const VendorCreateOfferScreen(),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.add_rounded, size: 18),
                                label: Text(
                                  'Create Offer with Coupon',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: VendorColors.primaryOrange,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : filtered.isEmpty
                        ? const Center(
                            child: Padding(
                              padding: EdgeInsets.all(24),
                              child: Text(
                                'No coupons match your current filter.',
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
                              final coupon = filtered[index];
                              return _buildCouponCard(coupon);
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCouponCard(VendorCouponCode coupon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: VendorColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            final offer = _store.getOfferById(coupon.offerId);
            if (offer != null) {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) =>
                      VendorOfferDetailsScreen(offerId: offer.id),
                ),
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Linked offer is no longer available.'),
                  backgroundColor: VendorColors.warning,
                ),
              );
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // Coupon Code Badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: VendorColors.lightOrange,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: VendorColors.primaryOrange
                              .withValues(alpha: 0.4),
                          style: BorderStyle.solid,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.confirmation_number_rounded,
                            size: 14,
                            color: VendorColors.primaryOrange,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            coupon.code,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                              color: VendorColors.primaryOrange,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(
                        Icons.copy_rounded,
                        size: 16,
                        color: VendorColors.secondaryText,
                      ),
                      tooltip: 'Copy Code',
                      visualDensity: VisualDensity.compact,
                      onPressed: () => _copyCouponCode(coupon.code),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: coupon.status.backgroundColor,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        coupon.status.label,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: coupon.status.color,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  coupon.offerTitle,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: VendorColors.primaryText,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.person_outline_rounded,
                      size: 13,
                      color: VendorColors.tertiaryText,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      coupon.totalLimit != null
                          ? 'Total Limit: ${coupon.totalLimit} redemptions'
                          : 'No total usage limit',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        color: VendorColors.secondaryText,
                      ),
                    ),
                    const Spacer(),
                    if (coupon.expiresAt != null) ...[
                      Icon(
                        Icons.event_outlined,
                        size: 13,
                        color: VendorColors.tertiaryText,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Till ${_formatDate(coupon.expiresAt!)}',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11.5,
                          color: VendorColors.secondaryText,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }
}
