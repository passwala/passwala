import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../services/api_service.dart';

/// Passwala – Screen 110: Write Store/Product Review
///
/// Dedicated review composition interface for customer feedback on local stores
/// and purchased products.
///
/// The review is published on the server (one per person per shop or
/// product; writing again updates it). Pops with 	rue once published.
class WriteReviewScreen extends StatefulWidget {
  final String targetName;
  final String targetType; // 'Store' or 'Product'
  final String? targetImageUrl;

  /// Server id of the shop or product being reviewed.
  final String? targetId;

  const WriteReviewScreen({
    super.key,
    required this.targetName,
    this.targetType = 'Store',
    this.targetImageUrl,
    this.targetId,
  });

  @override
  State<WriteReviewScreen> createState() => _WriteReviewScreenState();
}

class _WriteReviewScreenState extends State<WriteReviewScreen> {
  int _selectedRating = 5;
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final Set<String> _selectedTags = {};
  bool _hasSubmittedPreview = false;
  bool _sending = false;

  final List<String> _availableTags = [
    'Quality',
    'Value for Money',
    'Customer Service',
    'Packaging',
    'Delivery Experience',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  String get _ratingDescription {
    switch (_selectedRating) {
      case 1:
        return 'Poor – Dissatisfied with service or item';
      case 2:
        return 'Fair – Needs noticeable improvement';
      case 3:
        return 'Good – Met general expectations';
      case 4:
        return 'Very Good – Highly recommended';
      case 5:
        return 'Excellent – Exceptional neighbourhood experience';
      default:
        return '';
    }
  }

  bool get _isValid =>
      _selectedRating >= 1 && _descriptionController.text.trim().length >= 10;

  void _showPreviewDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Your Review',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF171717),
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ...List.generate(5, (index) {
                  return Icon(
                    index < _selectedRating
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    color: index < _selectedRating
                        ? const Color(0xFFF59E0B)
                        : const Color(0xFFD4D4D4),
                    size: 20,
                  );
                }),
                const SizedBox(width: 8),
                Text(
                  '$_selectedRating.0',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            if (_titleController.text.trim().isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                _titleController.text.trim(),
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
            const SizedBox(height: 6),
            Text(
              _descriptionController.text.trim().isNotEmpty
                  ? _descriptionController.text.trim()
                  : '(No description entered)',
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                color: const Color(0xFF525252),
              ),
            ),
            if (_selectedTags.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                children: _selectedTags.map((tag) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF1E6),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      tag,
                      style: GoogleFonts.poppins(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Back to Edit',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                color: const Color(0xFF6B6B6B),
              ),
            ),
          ),
        ],
      ),
    );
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
    if (!_isValid) {
      _snack(
        'Please select a rating and write a review of at least 10 characters.',
        error: true,
      );
      return;
    }
    if (_hasSubmittedPreview || _sending) return;

    final id = widget.targetId ?? '';
    if (!RegExp(r'^[0-9a-f-]{36}$').hasMatch(id)) {
      _snack(
        'Reviews can be written for Passwala shops and products only.',
        error: true,
      );
      return;
    }
    final api = ApiService();
    if (!await api.hasServerSession()) {
      if (mounted) _snack('Please log in to write a review.', error: true);
      return;
    }
    setState(() => _sending = true);
    final r = await api.addReview({
      'targetType': widget.targetType == 'Product' ? 'product' : 'shop',
      'targetId': id,
      'rating': _selectedRating,
      if (_titleController.text.trim().isNotEmpty)
        'title': _titleController.text.trim(),
      'comment': _descriptionController.text.trim(),
      'tags': _selectedTags.toList(),
    });
    if (!mounted) return;
    setState(() => _sending = false);
    if (!r.ok) {
      _snack(
        r.error ?? 'Could not publish your review. Please try again.',
        error: true,
      );
      return;
    }
    setState(() => _hasSubmittedPreview = true);
    _snack('Thanks! Your review is published.');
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
              'Write a Review',
              style: GoogleFonts.poppins(
                color: const Color(0xFF171717),
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              'Customer Feedback',
              style: GoogleFonts.poppins(
                color: const Color(0xFF6B6B6B),
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: _isValid ? _showPreviewDialog : null,
            child: Text(
              'Preview',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: _isValid ? AppColors.primary : const Color(0xFFD4D4D4),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Target Info Card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFEDEDED)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF1E6),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      widget.targetType.toLowerCase() == 'product'
                          ? Icons.inventory_2_outlined
                          : Icons.storefront_rounded,
                      color: AppColors.primary,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${widget.targetType} Review'.toUpperCase(),
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.targetName,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF171717),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Star Rating Section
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
                    'Overall Rating *',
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
                        final starIndex = index + 1;
                        return IconButton(
                          icon: Icon(
                            starIndex <= _selectedRating
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            color: starIndex <= _selectedRating
                                ? const Color(0xFFF59E0B)
                                : const Color(0xFFD4D4D4),
                            size: 36,
                          ),
                          onPressed: () =>
                              setState(() => _selectedRating = starIndex),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 6),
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
            const SizedBox(height: 18),

            // Review Title (Optional)
            Text(
              'Review Title (Optional)',
              style: GoogleFonts.poppins(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF171717),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                hintText: 'e.g. Fresh produce and polite staff',
                hintStyle: GoogleFonts.poppins(
                  fontSize: 13,
                  color: const Color(0xFFAAAAAA),
                ),
                filled: true,
                fillColor: Colors.white,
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
              ),
            ),
            const SizedBox(height: 18),

            // Detailed Description Field
            Text(
              'Your Detailed Review *',
              style: GoogleFonts.poppins(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF171717),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _descriptionController,
              maxLines: 4,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText:
                    'Share what you liked, product quality, or areas for improvement (minimum 10 characters)...',
                hintStyle: GoogleFonts.poppins(
                  fontSize: 12.5,
                  color: const Color(0xFFAAAAAA),
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.all(14),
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
            Padding(
              padding: const EdgeInsets.only(top: 4, left: 4),
              child: Text(
                '${_descriptionController.text.trim().length} characters (min 10 required)',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: _descriptionController.text.trim().length >= 10
                      ? const Color(0xFF059669)
                      : const Color(0xFF9E9E9E),
                ),
              ),
            ),
            const SizedBox(height: 18),

            // Optional Experience Tags
            Text(
              'Highlights (Optional)',
              style: GoogleFonts.poppins(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF171717),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _availableTags.map((tag) {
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
            const SizedBox(height: 18),

            // Privacy & Authenticity Notice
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
                    Icons.verified_user_outlined,
                    color: Color(0xFFFF6B00),
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Your name and review will be visible to other customers. Writing again later updates your review.',
                      style: GoogleFonts.poppins(
                        fontSize: 11.5,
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
                onPressed: _isValid && !_hasSubmittedPreview && !_sending
                    ? _handleSubmitPreview
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: const Color(0xFFD4D4D4),
                  elevation: 0,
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
                            ? 'Review Published'
                            : 'Publish Review',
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
