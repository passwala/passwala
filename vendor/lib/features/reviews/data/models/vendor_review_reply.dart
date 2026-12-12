/// Represents a vendor reply to a customer review.
class VendorReviewReply {
  final String id;
  final String reviewId;
  final String replyText;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final bool isLocalPreview;

  const VendorReviewReply({
    required this.id,
    required this.reviewId,
    required this.replyText,
    required this.createdAt,
    this.updatedAt,
    this.isLocalPreview = true,
  });

  VendorReviewReply copyWith({
    String? id,
    String? reviewId,
    String? replyText,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isLocalPreview,
  }) {
    return VendorReviewReply(
      id: id ?? this.id,
      reviewId: reviewId ?? this.reviewId,
      replyText: replyText ?? this.replyText,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isLocalPreview: isLocalPreview ?? this.isLocalPreview,
    );
  }
}
