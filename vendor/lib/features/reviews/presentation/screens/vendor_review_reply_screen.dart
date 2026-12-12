import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../data/models/vendor_review.dart';
import '../../data/vendor_review_store.dart';
import '../widgets/review_rating_stars.dart';

/// SCREEN 78 – VENDOR REPLY PREVIEW
/// Response composer allowing vendors to draft and preview public replies to reviews.
class VendorReviewReplyScreen extends StatefulWidget {
  final String reviewId;

  const VendorReviewReplyScreen({
    super.key,
    required this.reviewId,
  });

  @override
  State<VendorReviewReplyScreen> createState() =>
      _VendorReviewReplyScreenState();
}

class _VendorReviewReplyScreenState extends State<VendorReviewReplyScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _replyController;
  final int _maxChars = 500;
  VendorReview? _review;

  @override
  void initState() {
    super.initState();
    _review = VendorReviewStore.instance.getReviewById(widget.reviewId);
    _replyController = TextEditingController(
      text: _review?.reply?.replyText ?? '',
    );
  }

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  void _showConfirmModal() {
    if (!_formKey.currentState!.validate()) return;

    final text = _replyController.text.trim();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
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
                    Icons.preview_rounded,
                    color: VendorColors.primaryOrange,
                    size: 22,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Response Preview (Local Only)',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: VendorColors.primaryText,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'This reply will be saved locally on this device as a preview. No notifications, emails, or live customer-facing messages will be sent until production integration.',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  color: VendorColors.secondaryText,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: VendorColors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: VendorColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Preview of Your Response:',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: VendorColors.secondaryText,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      text,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: VendorColors.primaryText,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    if (_review?.hasReply == true) {
                      VendorReviewStore.instance.updateReply(
                        reviewId: widget.reviewId,
                        replyText: text,
                      );
                    } else {
                      VendorReviewStore.instance.addReply(
                        reviewId: widget.reviewId,
                        replyText: text,
                      );
                    }
                    Navigator.of(ctx).pop();
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Reply saved as a local preview.'),
                        backgroundColor: VendorColors.success,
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
                    'Confirm & Save Preview',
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
  }

  @override
  Widget build(BuildContext context) {
    if (_review == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Reply to Review')),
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
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Return'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final review = _review!;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          review.hasReply ? 'Edit Response Preview' : 'Compose Response',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
      ),
      body: AppBackground(
        showAmbientGlow: false,
        child: ResponsiveLayout(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Quoted Customer Review Card
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: VendorColors.surfaceSubtle,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: VendorColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            ReviewRatingStars(
                              rating: review.rating,
                              size: 15,
                            ),
                            const Spacer(),
                            Text(
                              review.customerDisplayName ??
                                  'Verified Customer',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: VendorColors.secondaryText,
                              ),
                            ),
                          ],
                        ),
                        if (review.title != null &&
                            review.title!.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            review.title!,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: VendorColors.primaryText,
                            ),
                          ),
                        ],
                        const SizedBox(height: 4),
                        Text(
                          review.reviewText,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12.5,
                            color: VendorColors.secondaryText,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Response composer label & counter
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Your Public Response *',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: VendorColors.primaryText,
                        ),
                      ),
                      Text(
                        '${_replyController.text.length} / $_maxChars',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11.5,
                          color: _replyController.text.length > _maxChars
                              ? VendorColors.warning
                              : VendorColors.tertiaryText,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  TextFormField(
                    controller: _replyController,
                    maxLines: 7,
                    maxLength: _maxChars,
                    onChanged: (_) => setState(() {}),
                    style: GoogleFonts.plusJakartaSans(fontSize: 13.5),
                    decoration: InputDecoration(
                      hintText:
                          'Thank the customer for their feedback or address their concern professionally...',
                      hintStyle: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        color: VendorColors.tertiaryText,
                      ),
                      counterText: '',
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.all(16),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide:
                            const BorderSide(color: VendorColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide:
                            const BorderSide(color: VendorColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: VendorColors.primaryOrange,
                          width: 1.5,
                        ),
                      ),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Response cannot be empty.';
                      }
                      if (v.trim().length < 5) {
                        return 'Response should be at least 5 characters long.';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  // Reply Tips
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: VendorColors.lightOrange,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color:
                            VendorColors.primaryOrange.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.lightbulb_outline_rounded,
                          size: 18,
                          color: VendorColors.primaryOrange,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Best practices: Keep responses courteous, empathetic, and constructive. Refrain from sharing customer personal data or disputed charges publicly.',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11.5,
                              color: VendorColors.primaryText,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Submit CTA
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _showConfirmModal,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: VendorColors.primaryOrange,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        'Preview & Save Reply',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 36),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
