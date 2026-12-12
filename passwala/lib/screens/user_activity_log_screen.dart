import 'package:flutter/material.dart';
import '../models/user_activity_model.dart';

/// Passwala – Screen 102: User Activity Log
///
/// Audit interface for monitoring recent account sessions, security events,
/// and profile updates.
///
/// Strictly UI-only:
/// - Real-time activity monitoring requires backend session integration.
/// - Zero fabricated login records, fake IP addresses, or spoofed devices.
/// - Shows honest empty states when no activity logs are present.
class UserActivityLogScreen extends StatefulWidget {
  const UserActivityLogScreen({super.key});

  @override
  State<UserActivityLogScreen> createState() => _UserActivityLogScreenState();
}

class _UserActivityLogScreenState extends State<UserActivityLogScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<String> _tabs = [
    'All Activity',
    'Login Activity',
    'Profile Changes',
    'Security Activity',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<UserActivityModel> _filterLogs(String tab) {
    final all = UserActivitySession.logs;
    if (tab == 'All Activity') return all;
    return all
        .where((log) => log.type.toLowerCase() == tab.toLowerCase())
        .toList();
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
          tooltip: 'Back to Security',
        ),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Activity Log',
              style: TextStyle(
                color: Color(0xFF262626),
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Security & Session Audit',
              style: TextStyle(
                color: Color(0xFF6B6B6B),
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          labelColor: const Color(0xFFFF6B00),
          unselectedLabelColor: const Color(0xFF6B6B6B),
          indicatorColor: const Color(0xFFFF6B00),
          indicatorWeight: 3,
          labelStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
          unselectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 13,
          ),
          tabs: _tabs.map((tab) => Tab(text: tab)).toList(),
        ),
      ),
      body: Column(
        children: [
          // Security disclaimer banner
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: Color(0xFFFFF1E6),
              border: Border(bottom: BorderSide(color: Color(0xFFFFD8BF))),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.shield_outlined, color: Color(0xFFFF6B00), size: 20),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Audit records are strictly encrypted. Passwala does not monitor or store unauthorized device telemetry without active session consent.',
                    style: TextStyle(
                      fontSize: 11,
                      color: Color(0xFF9A3412),
                      height: 1.35,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Tab content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: _tabs.map((tab) {
                final filtered = _filterLogs(tab);
                if (filtered.isEmpty) {
                  return _buildEmptyState(tab);
                }
                return _buildLogList(filtered);
              }).toList(),
            ),
          ),
        ],
      ),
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

  Widget _buildEmptyState(String tabName) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFEDEDED)),
              ),
              child: const Icon(
                Icons.history_toggle_off_rounded,
                size: 52,
                color: Color(0xFF9E9E9E),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'No $tabName Recorded',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF262626),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Your account does not have any recorded activity in this category yet. When session authentication is fully integrated with live servers, verified logins and security events will appear here in chronological order.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: Color(0xFF6B6B6B),
                height: 1.45,
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFEDEDED)),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.verified_user_outlined,
                    size: 16,
                    color: Color(0xFF10B981),
                  ),
                  SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'Audit Trail Status: Inactive (Frontend Preview)',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF404040),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogList(List<UserActivityModel> items) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final item = items[index];
        IconData iconData = Icons.security_rounded;
        Color iconColor = const Color(0xFFFF6B00);
        Color iconBg = const Color(0xFFFFF1E6);

        if (item.type.toLowerCase().contains('login')) {
          iconData = Icons.login_rounded;
          iconColor = const Color(0xFF10B981);
          iconBg = const Color(0xFFECFDF5);
        } else if (item.type.toLowerCase().contains('profile')) {
          iconData = Icons.person_outline_rounded;
          iconColor = const Color(0xFFFF6B00);
          iconBg = const Color(0xFFFFF7ED);
        }

        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFEDEDED)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(iconData, color: iconColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            item.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: Color(0xFF262626),
                            ),
                          ),
                        ),
                        Text(
                          _formatTime(item.dateTime),
                          style: const TextStyle(
                            fontSize: 10,
                            color: Color(0xFF9E9E9E),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.description,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF525252),
                        height: 1.3,
                      ),
                    ),
                    if (item.deviceInfo != null || item.location != null) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          if (item.deviceInfo != null) ...[
                            const Icon(
                              Icons.devices_rounded,
                              size: 12,
                              color: Color(0xFF6B6B6B),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              item.deviceInfo!,
                              style: const TextStyle(
                                fontSize: 10,
                                color: Color(0xFF6B6B6B),
                              ),
                            ),
                            const SizedBox(width: 10),
                          ],
                          if (item.location != null) ...[
                            const Icon(
                              Icons.location_on_outlined,
                              size: 12,
                              color: Color(0xFF6B6B6B),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              item.location!,
                              style: const TextStyle(
                                fontSize: 10,
                                color: Color(0xFF6B6B6B),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatTime(DateTime dt) {
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    final day = dt.day.toString().padLeft(2, '0');
    final month = dt.month.toString().padLeft(2, '0');
    return '$day/$month $hour:$minute';
  }
}
