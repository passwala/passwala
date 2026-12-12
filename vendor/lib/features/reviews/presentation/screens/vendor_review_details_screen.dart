import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../data/models/vendor_review.dart';
import '../../data/vendor_review_store.dart';
import '../widgets/review_rating_stars.dart';
import 'vendor_review_reply_screen.dart';

/// SCREEN 77 – REVIEW DETAILS
/// In-depth view of customer feedback, verified purchase tags, and vendor reply timeline.
class VendorReviewDetailsScreen extends StatefulWidget {
  final String reviewId;

  const VendorReviewDetailsScreen({
    super.key,
    required this.reviewId,
  });

  @override
  State<VendorReviewDetailsScreen> createState() =>
      _VendorReviewDetailsScreenState();
}

class _VendorReviewDetailsScreenState extends State<VendorReviewDetailsScreen> {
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

  void _showReportModal(VendorReview review) {
    String selectedReason = 'Spam or Advertising';
    final reasons = [
      'Spam or Advertising',
      'Profanity or Inappropriate Language',
      'Irrelevant to Product / Service',
      'Suspected Fraud / Competitor Misuse',
      'Contains Private Personal Information',
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: VendorColors.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      const Icon(
                        Icons.flag_outlined,
                        color: VendorColors.warning,
                        size: 22,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Report Review (Preview)',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: VendorColors.primaryText,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Select a violation reason. Passwala maintains strict neutrality: genuine negative feedback cannot be taken down, but policy violations are moderated.',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      color: VendorColors.secondaryText,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    decoration: BoxDecoration(
                      color: VendorColors.surfaceSubtle,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: VendorColors.border),
                    ),
                    child: Column(
                      children: reasons.asMap().entries.map((entry) {
                        final r = entry.value;
                        final isSel = selectedReason == r;
                        final isLast = entry.key == reasons.length - 1;

                        return Column(
                          children: [
                            InkWell(
                              onTap: () {
                                setModalState(() => selectedReason = r);
                              },
                              borderRadius: BorderRadius.circular(12),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 12),
                                child: Row(
                                  children: [
                                    Icon(
                                      isSel
                                          ? Icons.radio_button_checked
                                          : Icons.radio_button_off,
                                      size: 18,
                                      color: isSel
                                          ? VendorColors.primaryOrange
                                          : VendorColors.secondaryText,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        r,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 13,
                                          fontWeight: isSel
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                          color: isSel
                                              ? VendorColors.primaryText
                                              : VendorColors.secondaryText,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (!isLast)
                              const Divider(
                                  height: 1, color: VendorColors.borderSubtle),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () {
                        _store.reportReviewPreview(
                          reviewId: review.id,
                          reason: selectedReason,
                        );
                        Navigator.of(ctx).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Review marked as reported for preview ("$selectedReason").',
                            ),
                            backgroundColor: VendorColors.primaryOrange,
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: VendorColors.primaryOrange,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Submit Local Report Preview',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final review = _store.getReviewById(widget.reviewId);

    if (review == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Review Details')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  size: 48,
                  color: VendorColors.warning,
                ),
                const SizedBox(height: 16),
                Text(
                  'Review Not Available',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: VendorColors.primaryText,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'The requested customer review does not exist in local records.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    color: VendorColors.secondaryText,
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Back to Reviews'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Review Details',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.flag_outlined, size: 20),
            tooltip: 'Report Review',
            onPressed: () => _showReportModal(review),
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
                // Rating & Reviewer Card
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: VendorColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              ReviewRatingStars(
                                rating: review.rating,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${review.rating}.0',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: VendorColors.primaryText,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: review.status.backgroundColor,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              review.status.label,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: review.status.color,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (review.title != null &&
                          review.title!.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text(
                          review.title!,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: VendorColors.primaryText,
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Text(
                        review.reviewText,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13.5,
                          color: VendorColors.primaryText,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Divider(
                          height: 1, color: VendorColors.borderSubtle),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: VendorColors.lightOrange,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.person_rounded,
                              size: 16,
                              color: VendorColors.primaryOrange,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  review.customerDisplayName ??
                                      'Verified Customer',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: VendorColors.primaryText,
                                  ),
                                ),
                                if (review.itemOrServiceName != null)
                                  Text(
                                    'Purchased: ${review.itemOrServiceName}',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11,
                                      color: VendorColors.secondaryText,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                              ],
                            ),
                          ),
                          if (review.reviewDate != null)
                            Text(
                              _formatDate(review.reviewDate!),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                color: VendorColors.tertiaryText,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // Vendor Reply Card
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: VendorColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.reply_rounded,
                                size: 18,
                                color: VendorColors.primaryOrange,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Vendor Public Response',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: VendorColors.primaryText,
                                ),
                              ),
                            ],
                          ),
                          if (review.hasReply)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: VendorColors.lightOrange,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'Local Preview',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: VendorColors.primaryOrange,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (review.hasReply) ...[
                        Text(
                          review.reply!.replyText,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            color: VendorColors.primaryText,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Text(
                              'Replied on ${_formatDate(review.reply!.createdAt)}',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                color: VendorColors.tertiaryText,
                              ),
                            ),
                            const Spacer(),
                            TextButton.icon(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        VendorReviewReplyScreen(
                                      reviewId: review.id,
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.edit_rounded, size: 14),
                              label: const Text('Edit Reply'),
                            ),
                          ],
                        ),
                      ] else ...[
                        Text(
                          'You haven\'t replied to this review yet. Replying to customer feedback demonstrates attentiveness and builds brand loyalty.',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12.5,
                            color: VendorColors.secondaryText,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          height: 44,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) =>
                                      VendorReviewReplyScreen(
                                    reviewId: review.id,
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.reply_rounded, size: 16),
                            label: Text(
                              'Write a Response (Preview)',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: VendorColors.primaryOrange,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Authenticity Note
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: VendorColors.surfaceSubtle,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: VendorColors.borderSubtle),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.shield_outlined,
                        size: 18,
                        color: VendorColors.secondaryText,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Passwala protects consumer transparency. Original review scores and content cannot be edited or erased by vendors.',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11.5,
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
