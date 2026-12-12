/// Passwala – Review Submission Model
///
/// Encapsulates local review drafts for stores and products (Screen 110).
/// Strictly frontend-only: reviews are not published to external servers.
class ReviewSubmissionModel {
  final String targetType; // 'Store' or 'Product'
  final String targetName;
  final String? targetImageUrl;
  final int rating; // 1 to 5
  final String? title;
  final String description;
  final List<String> tags;
  final DateTime createdAt;
  final bool isLocalPreview;

  ReviewSubmissionModel({
    required this.targetType,
    required this.targetName,
    this.targetImageUrl,
    required this.rating,
    this.title,
    required this.description,
    this.tags = const [],
    DateTime? createdAt,
    this.isLocalPreview = true,
  }) : createdAt = createdAt ?? DateTime.now();
}
