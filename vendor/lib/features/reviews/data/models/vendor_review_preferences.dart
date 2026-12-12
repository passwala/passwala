/// Vendor configuration preferences for customer reviews and reply workflows.
class VendorReviewPreferences {
  final bool allowCustomerReviews;
  final bool notifyOnNewReview;
  final bool notifyOnNegativeReview;
  final bool displayReviewsOnStorefront;
  final String sortReviewsBy;
  final bool autoReplyGreeting;
  final String defaultReplyTemplate;

  const VendorReviewPreferences({
    this.allowCustomerReviews = true,
    this.notifyOnNewReview = true,
    this.notifyOnNegativeReview = true,
    this.displayReviewsOnStorefront = true,
    this.sortReviewsBy = 'Newest First',
    this.autoReplyGreeting = false,
    this.defaultReplyTemplate = '',
  });

  VendorReviewPreferences copyWith({
    bool? allowCustomerReviews,
    bool? notifyOnNewReview,
    bool? notifyOnNegativeReview,
    bool? displayReviewsOnStorefront,
    String? sortReviewsBy,
    bool? autoReplyGreeting,
    String? defaultReplyTemplate,
  }) {
    return VendorReviewPreferences(
      allowCustomerReviews: allowCustomerReviews ?? this.allowCustomerReviews,
      notifyOnNewReview: notifyOnNewReview ?? this.notifyOnNewReview,
      notifyOnNegativeReview:
          notifyOnNegativeReview ?? this.notifyOnNegativeReview,
      displayReviewsOnStorefront:
          displayReviewsOnStorefront ?? this.displayReviewsOnStorefront,
      sortReviewsBy: sortReviewsBy ?? this.sortReviewsBy,
      autoReplyGreeting: autoReplyGreeting ?? this.autoReplyGreeting,
      defaultReplyTemplate:
          defaultReplyTemplate ?? this.defaultReplyTemplate,
    );
  }
}
