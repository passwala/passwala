/// Passwala – Content Report Model
///
/// Encapsulates community moderation reports for Screen 106.
/// Preview-only model; no reports are submitted to real users or live servers.
class ContentReportModel {
  final String? contentId;
  final String? contentTitle;
  final String contentType; // 'Group', 'Post', 'Comment', 'Profile', 'Other'
  final String reason;
  final String? description;
  final DateTime createdAt;
  final bool isPreview;

  ContentReportModel({
    this.contentId,
    this.contentTitle,
    required this.contentType,
    required this.reason,
    this.description,
    DateTime? createdAt,
    this.isPreview = true,
  }) : createdAt = createdAt ?? DateTime.now();
}
