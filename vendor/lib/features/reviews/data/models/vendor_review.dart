import 'package:flutter/material.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/vendor_category_card.dart';
import 'vendor_review_reply.dart';

/// Review reply and moderation lifecycle status.
enum ReviewStatus {
  unreplied,
  replied,
  reported,
}

extension ReviewStatusExtension on ReviewStatus {
  String get label {
    switch (this) {
      case ReviewStatus.unreplied:
        return 'Pending Reply';
      case ReviewStatus.replied:
        return 'Replied';
      case ReviewStatus.reported:
        return 'Reported (Preview)';
    }
  }

  Color get color {
    switch (this) {
      case ReviewStatus.unreplied:
        return VendorColors.warning;
      case ReviewStatus.replied:
        return VendorColors.success;
      case ReviewStatus.reported:
        return const Color(0xFF6B7280);
    }
  }

  Color get backgroundColor {
    switch (this) {
      case ReviewStatus.unreplied:
        return VendorColors.warningLight;
      case ReviewStatus.replied:
        return VendorColors.successLight;
      case ReviewStatus.reported:
        return const Color(0xFFF3F4F6);
    }
  }
}

/// Represents a customer review.
/// Initialized and populated solely from authentic feedback records.
class VendorReview {
  final String id;
  final int rating; // 1 to 5
  final String? title;
  final String reviewText;
  final String? customerDisplayName; // Authentic display name or anonymous
  final String? itemOrServiceName;
  final VendorCategoryType? category;
  final DateTime? reviewDate;
  final ReviewStatus status;
  final VendorReviewReply? reply;
  final String? reportReason;

  const VendorReview({
    required this.id,
    required this.rating,
    this.title,
    required this.reviewText,
    this.customerDisplayName,
    this.itemOrServiceName,
    this.category,
    this.reviewDate,
    this.status = ReviewStatus.unreplied,
    this.reply,
    this.reportReason,
  });

  bool get hasReply => reply != null;

  VendorReview copyWith({
    String? id,
    int? rating,
    String? title,
    String? reviewText,
    String? customerDisplayName,
    String? itemOrServiceName,
    VendorCategoryType? category,
    DateTime? reviewDate,
    ReviewStatus? status,
    VendorReviewReply? reply,
    String? reportReason,
  }) {
    return VendorReview(
      id: id ?? this.id,
      rating: rating ?? this.rating,
      title: title ?? this.title,
      reviewText: reviewText ?? this.reviewText,
      customerDisplayName: customerDisplayName ?? this.customerDisplayName,
      itemOrServiceName: itemOrServiceName ?? this.itemOrServiceName,
      category: category ?? this.category,
      reviewDate: reviewDate ?? this.reviewDate,
      status: status ?? this.status,
      reply: reply ?? this.reply,
      reportReason: reportReason ?? this.reportReason,
    );
  }
}
