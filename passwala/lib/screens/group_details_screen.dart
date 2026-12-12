import 'package:flutter/material.dart';
import '../models/community_group_model.dart';
import 'report_content_screen.dart';

/// Passwala – Screen 104: Group Details
///
/// Detailed overview of a community group including rules, description,
/// member preview count, and recent discussion topics.
///
/// Strictly UI-only:
/// - Zero synthetic posts or fabricated user accounts.
/// - Shows honest empty state when no posts are available.
/// - Join/Leave actions are local preview only.
/// - Report action displays an honest placeholder notice for Screen 106 (Batch 25).
class GroupDetailsScreen extends StatefulWidget {
  final CommunityGroupModel? group;

  const GroupDetailsScreen({super.key, this.group});

  @override
  State<GroupDetailsScreen> createState() => _GroupDetailsScreenState();
}

class _GroupDetailsScreenState extends State<GroupDetailsScreen> {
  late bool _isMember;
  int? _memberCount;

  @override
  void initState() {
    super.initState();
    _isMember = widget.group?.isMember ?? false;
    _memberCount = widget.group?.memberCount;
  }

  void _toggleMembership() {
    setState(() {
      _isMember = !_isMember;
      if (_memberCount != null) {
        _memberCount = _isMember ? _memberCount! + 1 : _memberCount! - 1;
      }
    });

    // Update session model if present
    if (widget.group != null) {
      final index = CommunityGroupSession.groups.indexWhere(
        (g) => g.id == widget.group!.id,
      );
      if (index != -1) {
        CommunityGroupSession.groups[index] = widget.group!.copyWith(
          isMember: _isMember,
          memberCount: _memberCount,
        );
      }
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isMember
              ? 'Preview: Joined "${widget.group?.name ?? 'Group'}". (Local state only)'
              : 'Preview: Left "${widget.group?.name ?? 'Group'}".',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _onReportGroup() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReportContentScreen(
          contentId: widget.group?.id,
          contentTitle: widget.group?.name,
          contentType: 'Group',
        ),
      ),
    );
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
          icon: const Icon(Icons.arrow_back, color: Color(0xFF262626)),
          onPressed: () => Navigator.pop(context),
          tooltip: 'Back to Groups',
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.group?.name ?? 'Group Details',
              style: const TextStyle(
                color: Color(0xFF262626),
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const Text(
              'Community Group Overview',
              style: TextStyle(
                color: Color(0xFF6B6B6B),
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Color(0xFF6B6B6B)),
            onSelected: (val) {
              if (val == 'report') _onReportGroup();
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'report',
                child: Row(
                  children: [
                    Icon(
                      Icons.flag_outlined,
                      size: 18,
                      color: Color(0xFFEF4444),
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Report Group',
                      style: TextStyle(fontSize: 13, color: Color(0xFFEF4444)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: widget.group == null
          ? _buildNoGroupFallback()
          : _buildGroupContent(),
      bottomNavigationBar: widget.group == null ? null : _buildBottomCta(),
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

  Widget _buildNoGroupFallback() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.group_off_outlined,
              size: 54,
              color: Color(0xFF9E9E9E),
            ),
            const SizedBox(height: 16),
            const Text(
              'No Group Information Available',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF262626),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Please select a verified community group from Local Groups Hub to inspect its details and community guidelines.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: Color(0xFF6B6B6B),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF6B00),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Back to Groups Hub'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGroupContent() {
    final group = widget.group!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner & Basic Header
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFF7ED), Colors.white],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFFFEDD5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF6B00),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.groups_rounded,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFE8D6),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              group.category.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFFC2410C),
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            group.name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF262626),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    if (group.location != null) ...[
                      const Icon(
                        Icons.location_on_outlined,
                        size: 16,
                        color: Color(0xFF6B6B6B),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        group.location!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF6B6B6B),
                        ),
                      ),
                      const SizedBox(width: 16),
                    ],
                    if (_memberCount != null) ...[
                      const Icon(
                        Icons.people_outline,
                        size: 16,
                        color: Color(0xFF6B6B6B),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$_memberCount members',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF262626),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // About Section
          const Text(
            'About this group',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Color(0xFF262626),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFEDEDED)),
            ),
            child: Text(
              group.description,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF525252),
                height: 1.45,
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Community Rules & Guidelines
          const Text(
            'Group Rules & Norms',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Color(0xFF262626),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFEDEDED)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: group.rules.asMap().entries.map((entry) {
                final idx = entry.key + 1;
                final rule = entry.value;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F5F5),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '$idx',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF6B6B6B),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          rule,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF404040),
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),

          // Recent Discussions Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent Group Discussions',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF262626),
                ),
              ),
              Text(
                '${group.recentPosts.length} posts',
                style: const TextStyle(fontSize: 12, color: Color(0xFF9E9E9E)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (group.recentPosts.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFEDEDED)),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.forum_outlined,
                    size: 36,
                    color: Color(0xFF9E9E9E),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'No Discussions Published Yet',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF404040),
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Discussions started by verified community members will appear here once published to this group.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      color: Color(0xFF6B6B6B),
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            )
          else
            Column(
              children: group.recentPosts.map((post) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFEDEDED)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 12,
                            backgroundColor: const Color(0xFFEDEDED),
                            child: Text(
                              (post.authorName != null &&
                                      post.authorName!.isNotEmpty)
                                  ? post.authorName![0]
                                  : '?',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            post.authorName ?? 'Community Member',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (post.title.isNotEmpty) ...[
                        Text(
                          post.title,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF262626),
                          ),
                        ),
                        const SizedBox(height: 4),
                      ],
                      Text(
                        post.description,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF404040),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildBottomCta() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFEDEDED))),
      ),
      child: SafeArea(
        child: SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton.icon(
            onPressed: _toggleMembership,
            icon: Icon(
              _isMember ? Icons.check_circle_outline : Icons.group_add_outlined,
              size: 20,
            ),
            label: Text(
              _isMember
                  ? 'Joined (Tap to Leave Preview)'
                  : 'Join Group (Preview)',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: _isMember
                  ? const Color(0xFFF5F5F5)
                  : const Color(0xFFFF6B00),
              foregroundColor: _isMember
                  ? const Color(0xFF525252)
                  : Colors.white,
              elevation: _isMember ? 0 : 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: _isMember
                      ? const Color(0xFFD4D4D4)
                      : Colors.transparent,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
