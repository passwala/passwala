import 'package:flutter/material.dart';

/// Community category definition
class CommunityCategoryItem {
  final String title;
  final String description;
  final IconData icon;

  const CommunityCategoryItem({
    required this.title,
    required this.description,
    required this.icon,
  });

  static const List<CommunityCategoryItem> categories = [
    CommunityCategoryItem(
      title: 'General',
      description: 'General neighbourhood chit-chat and conversations.',
      icon: Icons.chat_bubble_outline_rounded,
    ),
    CommunityCategoryItem(
      title: 'Local Help',
      description: 'Request or offer local assistance and support.',
      icon: Icons.volunteer_activism_outlined,
    ),
    CommunityCategoryItem(
      title: 'Recommendations',
      description: 'Discover and share trusted local vendor recommendations.',
      icon: Icons.thumb_up_alt_outlined,
    ),
    CommunityCategoryItem(
      title: 'Buy & Sell',
      description: 'Pre-owned items and local resident marketplace listings.',
      icon: Icons.storefront_outlined,
    ),
    CommunityCategoryItem(
      title: 'Lost & Found',
      description: 'Report lost keys, pets, or recovered community items.',
      icon: Icons.search_rounded,
    ),
    CommunityCategoryItem(
      title: 'Events',
      description:
          'Neighbourhood gatherings, society meetings, and celebrations.',
      icon: Icons.event_available_outlined,
    ),
    CommunityCategoryItem(
      title: 'Discussions',
      description: 'Civic topics, resident welfare, and community initiatives.',
      icon: Icons.forum_outlined,
    ),
    CommunityCategoryItem(
      title: 'Announcements',
      description: 'Important society notices, maintenance, and alerts.',
      icon: Icons.campaign_outlined,
    ),
  ];

  static CommunityCategoryItem findByTitle(String title) {
    return categories.firstWhere(
      (c) => c.title.toLowerCase() == title.toLowerCase(),
      orElse: () => categories[0],
    );
  }
}

/// Community Post Model
class CommunityPostModel {
  final String? id;
  final String title;
  final String description;
  final String category;
  final String? authorName;
  final String? authorImageUrl;
  final String? location;
  final List<String> imageUrls;
  final DateTime? createdAt;
  final int? likesCount;
  final int? commentsCount;
  final bool isLiked;
  final bool isSaved;

  const CommunityPostModel({
    this.id,
    required this.title,
    required this.description,
    required this.category,
    this.authorName,
    this.authorImageUrl,
    this.location,
    this.imageUrls = const [],
    this.createdAt,
    this.likesCount,
    this.commentsCount,
    this.isLiked = false,
    this.isSaved = false,
  });

  CommunityPostModel copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    String? authorName,
    String? authorImageUrl,
    String? location,
    List<String>? imageUrls,
    DateTime? createdAt,
    int? likesCount,
    int? commentsCount,
    bool? isLiked,
    bool? isSaved,
  }) {
    return CommunityPostModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      authorName: authorName ?? this.authorName,
      authorImageUrl: authorImageUrl ?? this.authorImageUrl,
      location: location ?? this.location,
      imageUrls: imageUrls ?? this.imageUrls,
      createdAt: createdAt ?? this.createdAt,
      likesCount: likesCount ?? this.likesCount,
      commentsCount: commentsCount ?? this.commentsCount,
      isLiked: isLiked ?? this.isLiked,
      isSaved: isSaved ?? this.isSaved,
    );
  }
}

/// In-memory comment model for frontend previews
class CommunityCommentModel {
  final String? id;
  final String authorName;
  final String content;
  final DateTime createdAt;

  const CommunityCommentModel({
    this.id,
    required this.authorName,
    required this.content,
    required this.createdAt,
  });
}

/// Community user profile state
class CommunityProfileModel {
  final String? name;
  final String? bio;
  final String? location;
  final String? avatarUrl;
  final int? postsCount;
  final int? commentsCount;
  final int? helpedCount;

  const CommunityProfileModel({
    this.name,
    this.bio,
    this.location,
    this.avatarUrl,
    this.postsCount,
    this.commentsCount,
    this.helpedCount,
  });

  bool get isGuest => name == null || name!.trim().isEmpty;

  CommunityProfileModel copyWith({
    String? name,
    String? bio,
    String? location,
    String? avatarUrl,
    int? postsCount,
    int? commentsCount,
    int? helpedCount,
  }) {
    return CommunityProfileModel(
      name: name ?? this.name,
      bio: bio ?? this.bio,
      location: location ?? this.location,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      postsCount: postsCount ?? this.postsCount,
      commentsCount: commentsCount ?? this.commentsCount,
      helpedCount: helpedCount ?? this.helpedCount,
    );
  }
}
