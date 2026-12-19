import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../data/vendor_review_store.dart';
import '../widgets/review_rating_stars.dart';

/// SCREEN 79 – REVIEWS & FEEDBACK ANALYTICS
/// Data-grounded satisfaction analysis deriving ratings, response rates, and score distributions.
class VendorReviewAnalyticsScreen extends StatefulWidget {
  const VendorReviewAnalyticsScreen({super.key});

  @override
  State<VendorReviewAnalyticsScreen> createState() =>
      _VendorReviewAnalyticsScreenState();
}

class _VendorReviewAnalyticsScreenState
    extends State<VendorReviewAnalyticsScreen> {
  final VendorReviewStore _store = VendorReviewStore.instance;

  @override
  void initState() {
    super.initState();
    _store.addListener(_onStoreChanged);
  }

  @override
  void dispose() {
    _store.removeListener(_onStoreChanged);
    super.dispose();
  }

  void _onStoreChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final total = _store.totalReviewsCount;
    final avg = _store.averageRating;
    final replied = _store.repliedCount;
    final pending = _store.pendingRepliesCount;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Feedback Analytics',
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
                // Policy Notice Banner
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
                        Icons.insights_rounded,
                        size: 20,
                        color: VendorColors.primaryOrange,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Passwala Honest Analytics: Feedback metrics below represent genuine verified customer records. Zero artificial trends or inflated scores.',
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

                // Overall Score & Summary Card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: VendorColors.border),
                  ),
                  child: Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            total == 0 ? '0.0' : avg.toStringAsFixed(1),
                            style: GoogleFonts.poppins(
                              fontSize: 38,
                              fontWeight: FontWeight.w800,
                              color: VendorColors.primaryText,
                              letterSpacing: -1.0,
                            ),
                          ),
                          const SizedBox(height: 4),
                          ReviewRatingStars(rating: avg.round(), size: 16),
                          const SizedBox(height: 6),
                          Text(
                            total == 0
                                ? 'No ratings recorded'
                                : 'Based on $total authentic reviews',
                            style: GoogleFonts.poppins(
                              fontSize: 11.5,
                              color: VendorColors.secondaryText,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Container(
                        height: 70,
                        width: 1,
                        color: VendorColors.borderSubtle,
                      ),
                      const Spacer(),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildMiniStat(
                            label: 'Total Reviews',
                            value: total.toString(),
                            icon: Icons.chat_bubble_outline_rounded,
                          ),
                          const SizedBox(height: 10),
                          _buildMiniStat(
                            label: 'Response Rate',
                            value: total == 0
                                ? '0%'
                                : '${((replied / total) * 100).toInt()}%',
                            icon: Icons.reply_rounded,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Rating Distribution Breakdown
                Text(
                  'Rating Score Breakdown',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: VendorColors.primaryText,
                  ),
                ),
                const SizedBox(height: 10),

                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: VendorColors.border),
                  ),
                  child: Column(
                    children: [
                      _buildDistributionRow(5, _store.fiveStarCount, total),
                      const SizedBox(height: 8),
                      _buildDistributionRow(4, _store.fourStarCount, total),
                      const SizedBox(height: 8),
                      _buildDistributionRow(3, _store.threeStarCount, total),
                      const SizedBox(height: 8),
                      _buildDistributionRow(2, _store.twoStarCount, total),
                      const SizedBox(height: 8),
                      _buildDistributionRow(1, _store.oneStarCount, total),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Response Status Breakdown
                Text(
                  'Review Response Overview',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: VendorColors.primaryText,
                  ),
                ),
                const SizedBox(height: 10),

                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: VendorColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: Text(
                                    replied.toString(),
                                    style: GoogleFonts.poppins(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                      color: VendorColors.success,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Icon(
                                  Icons.check_circle_outline_rounded,
                                  size: 18,
                                  color: VendorColors.success,
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Replied Reviews',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: VendorColors.primaryText,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Addressed with vendor replies',
                              style: GoogleFonts.poppins(
                                fontSize: 10.5,
                                color: VendorColors.secondaryText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: VendorColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: Text(
                                    pending.toString(),
                                    style: GoogleFonts.poppins(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                      color: VendorColors.warning,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Icon(
                                  Icons.hourglass_top_rounded,
                                  size: 18,
                                  color: VendorColors.warning,
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Pending Reply',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: VendorColors.primaryText,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Awaiting your response',
                              style: GoogleFonts.poppins(
                                fontSize: 10.5,
                                color: VendorColors.secondaryText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Empty notice when 0 reviews
                if (total == 0)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: VendorColors.surfaceSubtle,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: VendorColors.border),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          size: 20,
                          color: VendorColors.secondaryText,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Analytics will dynamically update once your storefront receives customer ratings and review submissions.',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: VendorColors.secondaryText,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 36),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMiniStat({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Row(
      children: [
        Icon(icon, size: 16, color: VendorColors.primaryOrange),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: VendorColors.primaryText,
              ),
            ),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 10.5,
                color: VendorColors.secondaryText,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDistributionRow(int stars, int count, int total) {
    final double fraction = total == 0 ? 0.0 : (count / total);

    return Row(
      children: [
        Text(
          '$stars★',
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: VendorColors.primaryText,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: fraction,
              minHeight: 6,
              backgroundColor: VendorColors.borderSubtle,
              valueColor: AlwaysStoppedAnimation<Color>(
                stars >= 4
                    ? VendorColors.success
                    : stars == 3
                    ? const Color(0xFFF59E0B)
                    : VendorColors.warning,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 32,
          child: Text(
            count.toString(),
            textAlign: TextAlign.right,
            style: GoogleFonts.poppins(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: VendorColors.secondaryText,
            ),
          ),
        ),
      ],
    );
  }
}
