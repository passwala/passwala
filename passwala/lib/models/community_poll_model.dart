/// Passwala – Community Poll Model
///
/// Encapsulates neighborhood polling data for Screen 105.
/// Strictly safe and empty by default to ensure zero fabricated engagement.
class CommunityPollModel {
  final String id;
  final String question;
  final String description;
  final String
  category; // 'Civic', 'Maintenance', 'Events', 'Safety', 'General'
  final List<String> options;
  final int? totalVotes;
  final DateTime? closingDate;
  final String? status; // 'Active', 'Closed'
  final int? userVotedOptionIndex; // Local preview selection only

  const CommunityPollModel({
    required this.id,
    required this.question,
    required this.description,
    required this.category,
    required this.options,
    this.totalVotes,
    this.closingDate,
    this.status,
    this.userVotedOptionIndex,
  });

  CommunityPollModel copyWith({
    String? id,
    String? question,
    String? description,
    String? category,
    List<String>? options,
    int? totalVotes,
    DateTime? closingDate,
    String? status,
    int? userVotedOptionIndex,
  }) {
    return CommunityPollModel(
      id: id ?? this.id,
      question: question ?? this.question,
      description: description ?? this.description,
      category: category ?? this.category,
      options: options ?? this.options,
      totalVotes: totalVotes ?? this.totalVotes,
      closingDate: closingDate ?? this.closingDate,
      status: status ?? this.status,
      userVotedOptionIndex: userVotedOptionIndex ?? this.userVotedOptionIndex,
    );
  }
}

/// In-memory session collection for community polls.
/// Strictly empty by default to avoid fabricated questions or synthetic counts.
class CommunityPollSession {
  static final List<CommunityPollModel> polls = [];
}
