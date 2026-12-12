import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../data/models/vendor_review.dart';
import '../../data/vendor_review_store.dart';
import '../widgets/review_card.dart';
import '../widgets/review_empty_state.dart';
import 'vendor_review_analytics_screen.dart';
import 'vendor_review_details_screen.dart';
import 'vendor_review_settings_screen.dart';

/// SCREEN 76 – CUSTOMER REVIEWS LIST
/// Central feedback hub managing customer ratings, comments, and vendor reply workflows.
class VendorReviewsScreen extends StatefulWidget {
  const VendorReviewsScreen({super.key});

  @override
  State<VendorReviewsScreen> createState() => _VendorReviewsScreenState();
}

class _VendorReviewsScreenState extends State<VendorReviewsScreen> {
  final VendorReviewStore _store = VendorReviewStore.instance;
  String _selectedFilter = 'All Ratings';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  static const List<String> _filters = [
    'All Ratings',
    '5 Star',
    '4 Star',
    '3 Star',
    '2 Star',
    '1 Star',
    'Replied',
    'Unreplied',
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

  List<VendorReview> get _filteredReviews {
    return _store.reviews.where((review) {
      if (_selectedFilter == '5 Star' && review.rating != 5) return false;
      if (_selectedFilter == '4 Star' && review.rating != 4) return false;
      if (_selectedFilter == '3 Star' && review.rating != 3) return false;
      if (_selectedFilter == '2 Star' && review.rating != 2) return false;
      if (_selectedFilter == '1 Star' && review.rating != 1) return false;
      if (_selectedFilter == 'Replied' && !review.hasReply) return false;
      if (_selectedFilter == 'Unreplied' && review.hasReply) return false;

      if (_searchQuery.trim().isNotEmpty) {
        final query = _searchQuery.trim().toLowerCase();
        final matchText = review.reviewText.toLowerCase().contains(query);
        final matchTitle =
            review.title?.toLowerCase().contains(query) ?? false;
        final matchCustomer =
            review.customerDisplayName?.toLowerCase().contains(query) ?? false;
        final matchItem =
            review.itemOrServiceName?.toLowerCase().contains(query) ?? false;
        if (!matchText && !matchTitle && !matchCustomer && !matchItem) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredReviews;
    final hasReviews = _store.reviews.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Reviews & Feedback',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.analytics_outlined, size: 22),
            tooltip: 'Feedback Analytics',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const VendorReviewAnalyticsScreen(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.tune_rounded, size: 22),
            tooltip: 'Review Preferences',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const VendorReviewSettingsScreen(),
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
              // Honest Metric Notice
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
                      Icons.verified_outlined,
                      size: 20,
                      color: VendorColors.primaryOrange,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Passwala Authentic Review Policy: Only verified buyers and event attendees can leave feedback. Zero artificial or simulated ratings.',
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

              // Summary Stats Row (Strictly computed from actual stored records)
              Row(
                children: [
                  Expanded(
                    child: _buildSummaryCard(
                      label: 'Avg Rating',
                      value: _store.averageRating == 0.0
                          ? '0.0 ★'
                          : '${_store.averageRating} ★',
                      icon: Icons.star_rounded,
                      color: const Color(0xFFF59E0B),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildSummaryCard(
                      label: 'Total Reviews',
                      value: _store.totalReviewsCount.toString(),
                      icon: Icons.chat_bubble_outline_rounded,
                      color: VendorColors.primaryOrange,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildSummaryCard(
                      label: '5-Star',
                      value: _store.fiveStarCount.toString(),
                      icon: Icons.thumb_up_alt_outlined,
                      color: VendorColors.success,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildSummaryCard(
                      label: 'Pending Reply',
                      value: _store.pendingRepliesCount.toString(),
                      icon: Icons.reply_outlined,
                      color: VendorColors.warning,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // Search Bar (Shown when reviews exist)
              if (hasReviews) ...[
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
                      hintText: 'Search review text, customer, or offering...',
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

              // Reviews List or Honest Empty State
              Expanded(
                child: !hasReviews
                    ? const ReviewEmptyState(
                        title: 'No Customer Reviews Yet',
                        message:
                            'Verified customer ratings, feedback, and reviews will appear here once your store and offerings are publicly launched on Passwala.',
                      )
                    : filtered.isEmpty
                        ? const Center(
                            child: Padding(
                              padding: EdgeInsets.all(24),
                              child: Text(
                                'No reviews match your selected filter.',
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
                              final review = filtered[index];
                              return ReviewCard(
                                review: review,
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          VendorReviewDetailsScreen(
                                        reviewId: review.id,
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
                  fontSize: 16,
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
