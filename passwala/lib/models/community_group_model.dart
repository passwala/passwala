import 'community_post_model.dart';

/// Passwala – Community Group Model
///
/// Encapsulates local resident, neighborhood, business, or hobby groups.
/// Safe and local frontend representation for Screens 103 & 104.
class CommunityGroupModel {
  final String id;
  final String name;
  final String description;
  final String
  category; // 'Neighborhood', 'Business', 'Education', 'Sports', 'Culture', 'Events'
  final String? location;
  final int? memberCount;
  final String? coverImageUrl;
  final List<String> rules;
  final List<CommunityPostModel> recentPosts;
  final bool isMember;

  const CommunityGroupModel({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    this.location,
    this.memberCount,
    this.coverImageUrl,
    this.rules = const [
      'Be respectful and kind to all community members.',
      'No spam, unauthorized commercial solicitation, or misleading posts.',
      'Protect neighborhood privacy; do not share personal contact details without consent.',
      'Follow local civic norms and community guidelines.',
    ],
    this.recentPosts = const [],
    this.isMember = false,
  });

  CommunityGroupModel copyWith({
    String? id,
    String? name,
    String? description,
    String? category,
    String? location,
    int? memberCount,
    String? coverImageUrl,
    List<String>? rules,
    List<CommunityPostModel>? recentPosts,
    bool? isMember,
  }) {
    return CommunityGroupModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      location: location ?? this.location,
      memberCount: memberCount ?? this.memberCount,
      coverImageUrl: coverImageUrl ?? this.coverImageUrl,
      rules: rules ?? this.rules,
      recentPosts: recentPosts ?? this.recentPosts,
      isMember: isMember ?? this.isMember,
    );
  }
}

/// In-memory session store for community groups.
/// Strictly empty by default to prevent fabricated group listings.
class CommunityGroupSession {
  static final List<CommunityGroupModel> groups = [];
}
