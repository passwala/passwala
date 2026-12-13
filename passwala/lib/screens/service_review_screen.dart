import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../services/api_service.dart';

/// Passwala – Screen 112: Service Pro Rating & Feedback
///
/// Dedicated review and rating portal for completed home & personal services.
///
/// STRICT RULES:
/// - Feedback is published on the server as the service's review.
/// - Requires overall star rating; optional sub-categories are not mandatory.
/// - Zero fake review counts, artificial badges, or fabricated provider credentials.
class ServiceReviewScreen extends StatefulWidget {
  final String? serviceName;
  final String? providerName;
  final String? providerCategory;
  final String? bookingReference;

  /// Server id of the service being reviewed.
  final String? serviceId;

  const ServiceReviewScreen({
    super.key,
    this.serviceId,
    this.serviceName,
    this.providerName,
    this.providerCategory,
    this.bookingReference,
  });

  @override
  State<ServiceReviewScreen> createState() => _ServiceReviewScreenState();
}

class _ServiceReviewScreenState extends State<ServiceReviewScreen> {
  int _overallRating = 5;
  final Map<String, int> _categoryRatings = {
    'Service Quality': 5,
    'Professionalism': 5,
    'Punctuality': 5,
    'Communication': 5,
    'Value for Money': 5,
  };

  final TextEditingController _feedbackController = TextEditingController();
  final Set<String> _selectedTags = {};
  bool _hasSubmittedPreview = false;
  bool _sending = false;

  final List<String> _tags = [
    'Professional',
    'On Time',
    'Friendly',
    'Quality Work',
    'Good Communication',
  ];

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  String get _ratingDescription {
    switch (_overallRating) {
      case 1:
        return 'Needs Major Improvement';
      case 2:
        return 'Below Expectations';
      case 3:
        return 'Good – Met Expectations';
      case 4:
        return 'Very Good – Courteous & Prompt';
      case 5:
        return 'Exceptional – Outstanding Craftsmanship';
      default:
        return '';
    }
  }

  void _snack(String text, {bool error = false}) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text, style: GoogleFonts.poppins(fontSize: 12.5)),
        backgroundColor: error
            ? const Color(0xFFDC2626)
            : const Color(0xFF171717),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _handleSubmitPreview() async {
    if (_hasSubmittedPreview || _sending) return;
    final id = widget.serviceId ?? '';
    if (!RegExp(r'^[0-9a-f-]{36}$').hasMatch(id)) {
      _snack('Feedback can be given for Passwala services only.', error: true);
      return;
    }
    final api = ApiService();
    if (!await api.hasServerSession()) {
      if (mounted) _snack('Please log in to give feedback.', error: true);
      return;
    }
    setState(() => _sending = true);
    final r = await api.addReview({
      'targetType': 'service',
      'targetId': id,
      'rating': _overallRating,
      'comment': _feedbackController.text.trim(),
      'tags': _selectedTags.toList(),
    });
    if (!mounted) return;
    setState(() => _sending = false);
    if (!r.ok) {
      _snack(
        r.error ?? 'Could not send your feedback. Please try again.',
        error: true,
      );
      return;
    }
    setState(() => _hasSubmittedPreview = true);
    _snack('Thanks! Your feedback is published.');
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 600;

    final content = Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF171717)),
          onPressed: () => Navigator.pop(context),
          tooltip: 'Back',
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Rate Your Service',
              style: GoogleFonts.poppins(
                color: const Color(0xFF171717),
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              'Service Provider Feedback',
              style: GoogleFonts.poppins(
                color: const Color(0xFF6B6B6B),
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Provider & Service Card (only if supplied)
            if (widget.providerName != null || widget.serviceName != null) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFEDEDED)),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: const Color(0xFFFFF1E6),
                      child: const Icon(
                        Icons.handyman_outlined,
                        color: AppColors.primary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (widget.serviceName != null)
                            Text(
                              widget.serviceName!,
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          if (widget.providerName != null)
                            Text(
                              'Provider: ${widget.providerName!}',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: const Color(0xFF6B6B6B),
                              ),
                            ),
                          if (widget.bookingReference != null)
                            Text(
                              'Booking Ref: ${widget.bookingReference!}',
                              style: GoogleFonts.poppins(
                                fontSize: 10.5,
                                color: const Color(0xFF9E9E9E),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Overall Star Rating
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFEDEDED)),
              ),
              child: Column(
                children: [
                  Text(
                    'Overall Service Experience *',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF171717),
                    ),
                  ),
                  const SizedBox(height: 10),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        final star = index + 1;
                        return IconButton(
                          icon: Icon(
                            star <= _overallRating
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            color: star <= _overallRating
                                ? const Color(0xFFF59E0B)
                                : const Color(0xFFD4D4D4),
                            size: 38,
                          ),
                          onPressed: () =>
                              setState(() => _overallRating = star),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _ratingDescription,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Individual Sub-Category Ratings (Optional)
            Text(
              'Detailed Category Ratings (Optional)',
              style: GoogleFonts.poppins(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF171717),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFEDEDED)),
              ),
              child: Column(
                children: _categoryRatings.keys.map((cat) {
                  final score = _categoryRatings[cat]!;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            cat,
                            style: GoogleFonts.poppins(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Row(
                          children: List.generate(5, (i) {
                            final s = i + 1;
                            return InkWell(
                              onTap: () =>
                                  setState(() => _categoryRatings[cat] = s),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 2,
                                ),
                                child: Icon(
                                  s <= score
                                      ? Icons.star_rounded
                                      : Icons.star_outline_rounded,
                                  color: s <= score
                                      ? const Color(0xFFF59E0B)
                                      : const Color(0xFFD4D4D4),
                                  size: 22,
                                ),
                              ),
                            );
                          }),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),

            // Experience Tags
            Text(
              'What went well? (Optional)',
              style: GoogleFonts.poppins(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF171717),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _tags.map((tag) {
                final isSelected = _selectedTags.contains(tag);
                return FilterChip(
                  label: Text(tag),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _selectedTags.add(tag);
                      } else {
                        _selectedTags.remove(tag);
                      }
                    });
                  },
                  labelStyle: GoogleFonts.poppins(
                    fontSize: 11.5,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    color: isSelected ? Colors.white : const Color(0xFF525252),
                  ),
                  selectedColor: AppColors.primary,
                  backgroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: BorderSide(
                      color: isSelected
                          ? AppColors.primary
                          : const Color(0xFFEDEDED),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            // Optional Feedback Notes
            Text(
              'Additional Comments (Optional)',
              style: GoogleFonts.poppins(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF171717),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _feedbackController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Share helpful feedback to guide your neighbours...',
                hintStyle: GoogleFonts.poppins(
                  fontSize: 12.5,
                  color: const Color(0xFFAAAAAA),
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.all(12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFEDEDED)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFEDEDED)),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Privacy Notice
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF1E6),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFFD8BF)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.lock_outline,
                    color: Color(0xFFFF6B00),
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Your review will be shared with the community after backend verification. Personal telephone numbers and addresses are strictly concealed.',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: const Color(0xFF9A3412),
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Submit Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: !_hasSubmittedPreview && !_sending
                    ? _handleSubmitPreview
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: const Color(0xFFD4D4D4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _sending
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        _hasSubmittedPreview
                            ? 'Feedback Published'
                            : 'Publish Feedback',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );

    if (isDesktop) {
      return Scaffold(
        backgroundColor: const Color(0xFFEDEDED),
        body: Center(
          child: Container(
            width: 410,
            height: 870,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(38),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: content,
          ),
        ),
      );
    }

    return content;
  }
}
