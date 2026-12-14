import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import 'nearby_shops_screen.dart';
import 'shop_details_screen.dart';
import 'write_review_screen.dart';
import '../widgets/app_bottom_nav.dart';

/// Passwala – Screen 23: Shop Reviews & Ratings Screen
///
/// Features:
/// 1. Screen Header:
///    - Back button, shop name, and category badge
/// 2. Overall Rating Section:
///    - Large rating score, star icons, and total reviews count (only when genuine data exists)
/// 3. Rating Distribution Bars:
///    - 5★ to 1★ distribution bars rendered dynamically from verified reviews
/// 4. Sort and Filter Toolbar:
///    - Filter chips: All, 5★, 4★, 3★, 2★, 1★
///    - Sort options: Most Recent, Highest Rated, Lowest Rated
/// 5. Reusable Review List Cards:
///    - Customer avatar initials, customer name, star rating, verified date, review text
///    - Optional review images preview
/// 6. "Write a Review" Action & Apple-Inspired Bottom Sheet:
///    - Interactive 1–5 star rating picker
///    - Review title and description text fields
///    - Optional photo attachment UI
///    - "Submit Review" button with transparent frontend confirmation
/// 7. Clean Empty State:
///    - "Be the first to review this shop."
/// 8. Responsive Desktop Wrapper (> 600px)
class ShopReviewsScreen extends StatefulWidget {
  final ShopItem shop;
  final List<ShopReview>? initialReviews;
  final VoidCallback? onHomeTap;
  final VoidCallback? onExploreTap;
  final VoidCallback? onBookingsTap;
  final VoidCallback? onProfileTap;

  const ShopReviewsScreen({
    super.key,
    required this.shop,
    this.initialReviews,
    this.onHomeTap,
    this.onExploreTap,
    this.onBookingsTap,
    this.onProfileTap,
  });

  @override
  State<ShopReviewsScreen> createState() => _ShopReviewsScreenState();
}

class _ShopReviewsScreenState extends State<ShopReviewsScreen> {
  late List<ShopReview> _allReviews;
  late List<ShopReview> _filteredReviews;

  String _selectedFilter = 'All';
  String _selectedSort = 'Most Recent';

  @override
  void initState() {
    super.initState();
    _allReviews = widget.initialReviews != null
        ? List<ShopReview>.from(widget.initialReviews!)
        : <ShopReview>[];
    _filteredReviews = List<ShopReview>.from(_allReviews);
    _applyFilterAndSort();
    if (widget.initialReviews == null) _loadFromServer();
  }

  /// Published reviews of this shop, newest first.
  Future<void> _loadFromServer() async {
    if (!RegExp(r'^[0-9a-f-]{36}$').hasMatch(widget.shop.id)) return;
    final r = await ApiService().getReviews('shop', widget.shop.id);
    if (!mounted || !r.ok) return;
    String date(dynamic v) {
      final d = DateTime.tryParse(v?.toString() ?? '')?.toLocal();
      return d == null ? '' : '${d.day}/${d.month}/${d.year}';
    }

    _allReviews = [
      for (final x in (r.data['reviews'] as List? ?? const []))
        if (x is Map)
          ShopReview(
            id: x['id'].toString(),
            customerName:
                ((x['user'] is Map ? x['user']['full_name'] : null) ??
                        'Passwala customer')
                    .toString(),
            rating: double.tryParse(x['rating'].toString()) ?? 0,
            reviewDate: date(x['created_at']),
            reviewText: [x['title'], x['comment']]
                .where((s) => s != null && s.toString().trim().isNotEmpty)
                .join(' – '),
          ),
    ];
    _applyFilterAndSort();
  }

  void _applyFilterAndSort() {
    setState(() {
      _filteredReviews = _allReviews.where((review) {
        if (_selectedFilter == 'All') return true;
        final targetRating = int.tryParse(_selectedFilter.replaceAll('★', ''));
        if (targetRating == null) return true;
        return review.rating.round() == targetRating;
      }).toList();

      switch (_selectedSort) {
        case 'Highest Rated':
          _filteredReviews.sort((a, b) => b.rating.compareTo(a.rating));
          break;
        case 'Lowest Rated':
          _filteredReviews.sort((a, b) => a.rating.compareTo(b.rating));
          break;
        case 'Most Recent':
        default:
          break;
      }
    });
  }

  Future<void> _openWriteReviewSheet() async {
    final published = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => WriteReviewScreen(
          targetName: widget.shop.name,
          targetType: 'Store',
          targetId: widget.shop.id,
        ),
      ),
    );
    if (published == true) _loadFromServer();
  }

  void _openSortMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEDEDED),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Sort Reviews By',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF171717),
                ),
              ),
              const SizedBox(height: 12),
              ...['Most Recent', 'Highest Rated', 'Lowest Rated'].map((opt) {
                final isSelected = _selectedSort == opt;
                return InkWell(
                  onTap: () {
                    Navigator.of(context).pop();
                    setState(() {
                      _selectedSort = opt;
                    });
                    _applyFilterAndSort();
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    margin: const EdgeInsets.only(bottom: 6),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.lightOrange
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Text(
                          opt,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isSelected
                                ? AppColors.primary
                                : const Color(0xFF171717),
                          ),
                        ),
                        const Spacer(),
                        if (isSelected)
                          const Icon(
                            Icons.check_rounded,
                            size: 18,
                            color: AppColors.primary,
                          ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasGenuineReviews = _allReviews.isNotEmpty;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth > 600;

        Widget content = Scaffold(
          bottomNavigationBar: const AppBottomNav(current: AppTab.explore),
          backgroundColor: const Color(0xFFFAFAFA),
          body: SafeArea(
            child: Column(
              children: [
                // 1. Header Section
                _buildHeader(),

                // Scrollable Content
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 2 & 3. Overall Rating & Distribution
                        if (hasGenuineReviews) ...[
                          _buildOverallRatingCard(),
                          const SizedBox(height: 16),
                          _buildFilterAndSortToolbar(),
                          const SizedBox(height: 16),
                        ],

                        // 4 & 5. Review Cards or 7. Empty State
                        if (!hasGenuineReviews)
                          _buildEmptyReviewsState()
                        else if (_filteredReviews.isEmpty)
                          _buildNoFilterMatchesState()
                        else
                          ..._filteredReviews.map((review) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _ShopReviewCard(review: review),
                            );
                          }),
                      ],
                    ),
                  ),
                ),

                // 9. Bottom "Write a Review" bar
                _buildBottomBar(),
              ],
            ),
          ),
        );

        if (isDesktop) {
          return Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 480),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: const Color(0xFFEDEDED)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: content,
            ),
          );
        }

        return content;
      },
    );
  }

  // ==========================================
  // 1. HEADER SECTION
  // ==========================================

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFEDEDED), width: 1)),
      ),
      child: Row(
        children: [
          // Back Button
          InkWell(
            onTap: () => Navigator.of(context).maybePop(),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFFFAFAFA),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFEDEDED)),
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 16,
                color: Color(0xFF171717),
              ),
            ),
          ),

          const SizedBox(width: 14),

          // Titles
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Text(
                      'Reviews & Ratings',
                      style: GoogleFonts.poppins(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF171717),
                      ),
                    ),
                    if (widget.shop.category.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.lightOrange,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          widget.shop.category,
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                Text(
                  widget.shop.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF6B6B6B),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // 2 & 3. OVERALL RATING & DISTRIBUTION CARD
  // ==========================================

  Widget _buildOverallRatingCard() {
    final averageRating = _allReviews.isNotEmpty
        ? _allReviews.fold<double>(0.0, (sum, r) => sum + r.rating) /
              _allReviews.length
        : 0.0;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEDEDED)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Left: Big Rating Number & Stars
          Column(
            children: [
              Text(
                averageRating.toStringAsFixed(1),
                style: GoogleFonts.poppins(
                  fontSize: 38,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF171717),
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(5, (index) {
                  final filled = index < averageRating.round();
                  return Icon(
                    filled ? Icons.star_rounded : Icons.star_outline_rounded,
                    size: 16,
                    color: filled
                        ? const Color(0xFFFFB800)
                        : const Color(0xFFD4D4D4),
                  );
                }),
              ),
              const SizedBox(height: 6),
              Text(
                '${_allReviews.length} verified review${_allReviews.length > 1 ? "s" : ""}',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF6B6B6B),
                ),
              ),
            ],
          ),

          const SizedBox(width: 20),
          Container(width: 1, height: 80, color: const Color(0xFFEDEDED)),
          const SizedBox(width: 20),

          // Right: Distribution Bars (5★ to 1★)
          Expanded(
            child: Column(
              children: List.generate(5, (index) {
                final starLevel = 5 - index;
                final count = _allReviews
                    .where((r) => r.rating.round() == starLevel)
                    .length;
                final ratio = _allReviews.isNotEmpty
                    ? count / _allReviews.length
                    : 0.0;

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      Text(
                        '$starLevel★',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF555555),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: ratio,
                            minHeight: 6,
                            backgroundColor: const Color(0xFFF5F5F5),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // 4. SORT AND FILTER TOOLBAR
  // ==========================================

  Widget _buildFilterAndSortToolbar() {
    final filters = ['All', '5★', '4★', '3★', '2★', '1★'];

    return Row(
      children: [
        // Filter Chips
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: filters.map((f) {
                final isSelected = _selectedFilter == f;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        _selectedFilter = f;
                      });
                      _applyFilterAndSort();
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primary
                            : const Color(0xFFFAFAFA),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primary
                              : const Color(0xFFEDEDED),
                        ),
                      ),
                      child: Text(
                        f,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: isSelected
                              ? Colors.white
                              : const Color(0xFF333333),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),

        const SizedBox(width: 8),

        // Sort Button
        InkWell(
          onTap: _openSortMenu,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFFAFAFA),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFEDEDED)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.sort_rounded,
                  size: 14,
                  color: Color(0xFF171717),
                ),
                const SizedBox(width: 4),
                Text(
                  _selectedSort,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF171717),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // 7. CLEAN EMPTY STATE
  // ==========================================

  Widget _buildEmptyReviewsState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFEDEDED)),
      ),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.lightOrange,
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Icon(
                Icons.rate_review_outlined,
                size: 34,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Be the first to review this shop.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF171717),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Share your shopping experience with the neighbourhood once you visit.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF6B6B6B),
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoFilterMatchesState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEDEDED)),
      ),
      child: Column(
        children: [
          Text(
            'No reviews match this star rating.',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF171717),
            ),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () {
              setState(() {
                _selectedFilter = 'All';
              });
              _applyFilterAndSort();
            },
            child: Text(
              'Reset Filter',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // 9. BOTTOM "WRITE A REVIEW" BAR
  // ==========================================

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(
          top: BorderSide(color: Color(0xFFEDEDED), width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton.icon(
          onPressed: _openWriteReviewSheet,
          icon: const Icon(
            Icons.rate_review_outlined,
            size: 18,
            color: Colors.white,
          ),
          label: Text(
            'Write a Review',
            style: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      ),
    );
  }
}

// ==========================================
// REUSABLE SHOP REVIEW CARD (STEP 5)
// ==========================================

class _ShopReviewCard extends StatelessWidget {
  final ShopReview review;

  const _ShopReviewCard({required this.review});

  @override
  Widget build(BuildContext context) {
    final hasImages = review.imageUrls != null && review.imageUrls!.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEDEDED)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row: Avatar, Name, Rating & Date
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.lightOrange,
                child: Text(
                  review.customerName.isNotEmpty
                      ? review.customerName[0].toUpperCase()
                      : 'C',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.customerName,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF171717),
                      ),
                    ),
                    Text(
                      review.reviewDate,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF6B6B6B),
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.star_rounded,
                    size: 16,
                    color: Color(0xFFFFB800),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    review.rating.toStringAsFixed(1),
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF171717),
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Review Text
          Text(
            review.reviewText,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF333333),
              height: 1.45,
            ),
          ),

          // Review Images (only when genuine image URLs exist)
          if (hasImages) ...[
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: review.imageUrls!.map((url) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        width: 60,
                        height: 60,
                        color: const Color(0xFFF5F5F5),
                        child: Image.network(
                          url,
                          fit: BoxFit.cover,
                          errorBuilder: (ctx, err, st) => const Icon(
                            Icons.image_not_supported_outlined,
                            size: 20,
                            color: Color(0xFFD4D4D4),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ==========================================
// WRITE REVIEW BOTTOM SHEET (STEP 10)
// ==========================================

class _WriteReviewBottomSheet extends StatefulWidget {
  final String shopName;

  const _WriteReviewBottomSheet({required this.shopName});

  @override
  State<_WriteReviewBottomSheet> createState() =>
      _WriteReviewBottomSheetState();
}

class _WriteReviewBottomSheetState extends State<_WriteReviewBottomSheet> {
  int _selectedRating = 5;
  final _titleController = TextEditingController();
  final _descController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _submitReview() {
    Navigator.of(context).pop();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Thank you for your feedback!',
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF171717),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        14,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag Handle
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEDEDED),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              Text(
                'Write a Review',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF171717),
                ),
              ),
              Text(
                'Rate your experience with ${widget.shopName}',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF6B6B6B),
                ),
              ),
              const SizedBox(height: 18),

              // Star Rating Selector
              Text(
                'Your Rating',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF171717),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: List.generate(5, (index) {
                  final star = index + 1;
                  return InkWell(
                    onTap: () {
                      setState(() {
                        _selectedRating = star;
                      });
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Icon(
                        star <= _selectedRating
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        size: 32,
                        color: star <= _selectedRating
                            ? const Color(0xFFFFB800)
                            : const Color(0xFFD4D4D4),
                      ),
                    ),
                  );
                }),
              ),

              const SizedBox(height: 16),

              // Review Title
              Text(
                'Review Title',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF171717),
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _titleController,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF171717),
                ),
                decoration: InputDecoration(
                  hintText: 'e.g. Great quality and fast service!',
                  hintStyle: GoogleFonts.poppins(
                    fontSize: 13,
                    color: const Color(0xFF9E9E9E),
                  ),
                  filled: true,
                  fillColor: const Color(0xFFFAFAFA),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFEDEDED)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFEDEDED)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.primary),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // Review Description
              Text(
                'Detailed Experience',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF171717),
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _descController,
                maxLines: 4,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF171717),
                ),
                decoration: InputDecoration(
                  hintText:
                      'Tell the neighbourhood more about what you liked...',
                  hintStyle: GoogleFonts.poppins(
                    fontSize: 13,
                    color: const Color(0xFF9E9E9E),
                  ),
                  filled: true,
                  fillColor: const Color(0xFFFAFAFA),
                  contentPadding: const EdgeInsets.all(14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFEDEDED)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFEDEDED)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.primary),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // Optional Image Attachment UI
              InkWell(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Photo upload will be enabled upon media storage configuration.',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.white,
                        ),
                      ),
                      backgroundColor: const Color(0xFF171717),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFAFAFA),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFFEDEDED),
                      style: BorderStyle.solid,
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.add_photo_alternate_outlined,
                        size: 20,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Add Photos (Optional)',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF333333),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Submit Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _submitReview,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Submit Review',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
