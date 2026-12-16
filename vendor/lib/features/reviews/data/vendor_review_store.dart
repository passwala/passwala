import 'package:flutter/material.dart';
import 'models/vendor_review.dart';
import 'models/vendor_review_preferences.dart';
import 'models/vendor_review_reply.dart';

/// In-memory store for customer feedback and vendor replies.
/// Strictly conforms to Passwala's Honest Data Policy:
/// Starts with zero reviews. No fabricated ratings, names, or testimonials.
class VendorReviewStore extends ChangeNotifier {
  VendorReviewStore._();
  static final VendorReviewStore instance = VendorReviewStore._();

  final List<VendorReview> _reviews = [];
  VendorReviewPreferences _preferences = const VendorReviewPreferences();

  List<VendorReview> get reviews => List.unmodifiable(_reviews);
  VendorReviewPreferences get preferences => _preferences;

  // Analytics derived strictly from authentic stored records
  int get totalReviewsCount => _reviews.length;

  double get averageRating {
    if (_reviews.isEmpty) return 0.0;
    final sum = _reviews.fold<double>(0.0, (acc, r) => acc + r.rating);
    return double.parse((sum / _reviews.length).toStringAsFixed(1));
  }

  int get fiveStarCount => _reviews.where((r) => r.rating == 5).length;
  int get fourStarCount => _reviews.where((r) => r.rating == 4).length;
  int get threeStarCount => _reviews.where((r) => r.rating == 3).length;
  int get twoStarCount => _reviews.where((r) => r.rating == 2).length;
  int get oneStarCount => _reviews.where((r) => r.rating == 1).length;

  int get repliedCount => _reviews.where((r) => r.hasReply).length;
  int get pendingRepliesCount => _reviews.where((r) => !r.hasReply).length;

  Map<int, int> get ratingDistribution => {
    5: fiveStarCount,
    4: fourStarCount,
    3: threeStarCount,
    2: twoStarCount,
    1: oneStarCount,
  };

  VendorReview? getReviewById(String id) {
    try {
      return _reviews.firstWhere((r) => r.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Empties reviews and preferences (logout / account delete).
  void clear() {
    _reviews.clear();
    _preferences = const VendorReviewPreferences();
  }

  void addReply({required String reviewId, required String replyText}) {
    final index = _reviews.indexWhere((r) => r.id == reviewId);
    if (index != -1) {
      final current = _reviews[index];
      final newReply = VendorReviewReply(
        id: 'RPL-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
        reviewId: reviewId,
        replyText: replyText.trim(),
        createdAt: DateTime.now(),
        isLocalPreview: true,
      );

      _reviews[index] = current.copyWith(
        reply: newReply,
        status: ReviewStatus.replied,
      );
      notifyListeners();
    }
  }

  void updateReply({required String reviewId, required String replyText}) {
    final index = _reviews.indexWhere((r) => r.id == reviewId);
    if (index != -1) {
      final current = _reviews[index];
      if (current.reply != null) {
        final updatedReply = current.reply!.copyWith(
          replyText: replyText.trim(),
          updatedAt: DateTime.now(),
        );

        _reviews[index] = current.copyWith(reply: updatedReply);
        notifyListeners();
      }
    }
  }

  void deleteReply(String reviewId) {
    final index = _reviews.indexWhere((r) => r.id == reviewId);
    if (index != -1) {
      final current = _reviews[index];
      _reviews[index] = current.copyWith(status: ReviewStatus.unreplied);
      // We also need to clear reply field. Since copyWith uses this.reply when null, let's construct fresh:
      _reviews[index] = VendorReview(
        id: current.id,
        rating: current.rating,
        title: current.title,
        reviewText: current.reviewText,
        customerDisplayName: current.customerDisplayName,
        itemOrServiceName: current.itemOrServiceName,
        category: current.category,
        reviewDate: current.reviewDate,
        status: ReviewStatus.unreplied,
        reply: null,
        reportReason: current.reportReason,
      );
      notifyListeners();
    }
  }

  void reportReviewPreview({required String reviewId, required String reason}) {
    final index = _reviews.indexWhere((r) => r.id == reviewId);
    if (index != -1) {
      final current = _reviews[index];
      _reviews[index] = current.copyWith(
        status: ReviewStatus.reported,
        reportReason: reason,
      );
      notifyListeners();
    }
  }

  void updatePreferences(VendorReviewPreferences newPreferences) {
    _preferences = newPreferences;
    notifyListeners();
  }
}
