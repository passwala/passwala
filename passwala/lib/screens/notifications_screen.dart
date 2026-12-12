import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/feature_flags.dart';
import '../constants/app_colors.dart';
import '../widgets/passwala_nav_tab.dart';
import '../models/notification_model.dart';
import '../services/api_service.dart';
import '../utils/format.dart';
import 'bookings_screen.dart';
import 'explore_screen.dart';
import 'home_screen.dart';
import 'notification_details_screen.dart';
import 'notification_preferences_screen.dart';
import 'profile_screen.dart';

/// Passwala – Screen 50: Notifications Center Screen
///
/// Features:
/// 1. Top Header: "Notifications" with back navigation & settings action
/// 2. Status Filter Tabs: All, Unread, Read
/// 3. Category Filter Chips: All, Orders, Services, Rides, Community, Events, Movies, Offers
/// 4. Notification Cards with category icon, title, description, and status indicator
/// 5. Single Item "Mark as Read" action
/// 6. "Mark All as Read" action
/// 7. "Clear All" confirmation dialog
/// 8. Honest Empty State when no genuine notifications exist
/// 9. Card tap navigates to Screen 51 (NotificationDetailsScreen)
/// 10. Standard Passwala Bottom Navigation (Home, Explore, Bookings, Profile)
/// 11. Responsive Desktop Wrapper (> 600px)
class NotificationsScreen extends StatefulWidget {
  final List<NotificationModel>? initialNotifications;

  const NotificationsScreen({super.key, this.initialNotifications});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  int _activeNavIndex = 0;
  String _selectedStatus = 'All'; // 'All', 'Unread', 'Read'
  String _selectedCategory = 'All';

  // In-memory notifications list (Empty by default: strictly no fake notifications)
  late List<NotificationModel> _notifications;

  @override
  void initState() {
    super.initState();
    _notifications = List.from(widget.initialNotifications ?? []);
    if (widget.initialNotifications == null) _loadFromServer();
  }

  Future<void> _loadFromServer() async {
    final api = ApiService();
    if (!await api.hasServerSession()) return;
    final r = await api.getNotifications();
    if (!mounted || !r.ok) return;
    setState(() {
      _notifications = (r.data['notifications'] as List? ?? []).map((raw) {
        final n = Map<String, dynamic>.from(raw);
        return NotificationModel(
          id: n['id'].toString(),
          title: n['title']?.toString() ?? '',
          description: n['body']?.toString() ?? '',
          category: n['category']?.toString() ?? 'general',
          timestamp: Fmt.parse(n['created_at']),
          isRead: n['read_at'] != null,
        );
      }).toList();
    });
  }

  void _markAsRead(String id) {
    ApiService().request('POST', '/notifications/$id/read');
    setState(() {
      final index = _notifications.indexWhere((n) => n.id == id);
      if (index != -1) {
        _notifications[index] = _notifications[index].copyWith(isRead: true);
      }
    });
  }

  void _markAllAsRead() {
    if (_notifications.isEmpty) return;
    ApiService().markAllNotificationsRead();
    setState(() {
      _notifications = _notifications
          .map((n) => n.copyWith(isRead: true))
          .toList();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'All notifications marked as read.',
          style: GoogleFonts.poppins(fontSize: 12.5),
        ),
        backgroundColor: AppColors.textPrimary,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _confirmClearAll() {
    if (_notifications.isEmpty) return;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Clear All Notifications?',
          style: GoogleFonts.poppins(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        content: Text(
          'Are you sure you want to dismiss all notifications in this session? This action cannot be undone.',
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: AppColors.textSecondary,
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              setState(() => _notifications.clear());
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'All notifications cleared.',
                    style: GoogleFonts.poppins(fontSize: 12.5),
                  ),
                  backgroundColor: AppColors.textPrimary,
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              'Clear All',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToDetails(NotificationModel notification) {
    _markAsRead(notification.id);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => NotificationDetailsScreen(
          notification: notification,
          onDelete: () {
            setState(() {
              _notifications.removeWhere((n) => n.id == notification.id);
            });
          },
        ),
      ),
    );
  }

  void _navigateToPreferences() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const NotificationPreferencesScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final isDesktop = mediaQuery.size.width > 600;

    final filteredList = _notifications.where((n) {
      // Status filter
      if (_selectedStatus == 'Unread' && n.isRead) return false;
      if (_selectedStatus == 'Read' && !n.isRead) return false;

      // Category filter
      if (_selectedCategory != 'All' &&
          n.category.toLowerCase() != _selectedCategory.toLowerCase()) {
        return false;
      }

      return true;
    }).toList();

    Widget body = Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 20,
            color: AppColors.textPrimary,
          ),
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const HomeScreen()),
              );
            }
          },
        ),
        title: Text(
          'Notifications',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
            letterSpacing: -0.3,
          ),
        ),
        actions: [
          if (_notifications.isNotEmpty) ...[
            IconButton(
              icon: const Icon(
                Icons.done_all_rounded,
                color: AppColors.primary,
              ),
              tooltip: 'Mark All as Read',
              onPressed: _markAllAsRead,
            ),
            IconButton(
              icon: const Icon(
                Icons.delete_sweep_outlined,
                color: AppColors.textSecondary,
              ),
              tooltip: 'Clear All',
              onPressed: _confirmClearAll,
            ),
          ],
          IconButton(
            icon: const Icon(
              Icons.settings_outlined,
              color: AppColors.textPrimary,
            ),
            tooltip: 'Preferences',
            onPressed: _navigateToPreferences,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildStatusFilterRow(),
            _buildCategoryFilterRow(),
            const Divider(height: 1, color: AppColors.borderLight),
            Expanded(
              child: filteredList.isEmpty
                  ? _buildEmptyState()
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      itemCount: filteredList.length,
                      separatorBuilder: (context, index) => const Divider(
                        height: 16,
                        color: AppColors.borderLight,
                      ),
                      itemBuilder: (_, index) {
                        final item = filteredList[index];
                        return _buildNotificationCard(item);
                      },
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavigation(),
    );

    if (!isDesktop) return body;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Center(
        child: Container(
          width: 410,
          height: 870,
          margin: const EdgeInsets.symmetric(vertical: 24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(38),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 36,
                offset: const Offset(0, 16),
              ),
            ],
            border: Border.all(color: const Color(0xFFEDEDED), width: 8),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(30),
            child: body,
          ),
        ),
      ),
    );
  }

  // 1. STATUS FILTER TABS
  Widget _buildStatusFilterRow() {
    final tabs = ['All', 'Unread', 'Read'];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: AppColors.lightBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: tabs.map((tab) {
            final isSelected = _selectedStatus == tab;
            return Expanded(
              child: InkWell(
                onTap: () => setState(() => _selectedStatus = tab),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.04),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Center(
                    child: Text(
                      tab,
                      style: GoogleFonts.poppins(
                        fontSize: 12.5,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  // 2. CATEGORY FILTER ROW
  Widget _buildCategoryFilterRow() {
    final categories = [
      'All',
      'Orders',
      'Services',
      if (FeatureFlags.showRides) 'Rides',
      if (FeatureFlags.showCommunity) 'Community',
      'Events',
      if (FeatureFlags.showMovies) 'Movies',
      'Offers',
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
      child: Row(
        children: categories.map((cat) {
          final isSelected = _selectedCategory == cat;
          return Padding(
            padding: const EdgeInsets.only(right: 6),
            child: FilterChip(
              label: Text(cat),
              selected: isSelected,
              onSelected: (_) => setState(() => _selectedCategory = cat),
              labelStyle: GoogleFonts.poppins(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: isSelected ? AppColors.primary : AppColors.textSecondary,
              ),
              backgroundColor: AppColors.lightBg,
              selectedColor: AppColors.lightOrange,
              checkmarkColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: BorderSide(
                  color: isSelected ? AppColors.primary : AppColors.border,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // 3. NOTIFICATION CARD
  Widget _buildNotificationCard(NotificationModel item) {
    return InkWell(
      onTap: () => _navigateToDetails(item),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: item.isRead ? Colors.white : const Color(0xFFFFF7ED),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: item.isRead ? AppColors.border : const Color(0xFFFFD8B2),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: item.isRead ? AppColors.lightBg : AppColors.lightOrange,
                shape: BoxShape.circle,
              ),
              child: Icon(
                item.categoryItem.icon,
                color: AppColors.primary,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.lightBg,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          item.categoryItem.label,
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                      const Spacer(),
                      if (!item.isRead)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.title,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: item.isRead
                          ? FontWeight.w600
                          : FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    item.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                      height: 1.35,
                    ),
                  ),
                  if (item.timestamp != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      '${item.timestamp!.day}/${item.timestamp!.month}/${item.timestamp!.year}',
                      style: GoogleFonts.poppins(
                        fontSize: 10.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 4. EMPTY STATE
  Widget _buildEmptyState() {
    final bool hasAnyNotifications = _notifications.isNotEmpty;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: const BoxDecoration(
                color: AppColors.lightOrange,
                shape: BoxShape.circle,
              ),
              child: Icon(
                hasAnyNotifications
                    ? Icons.filter_list_off_rounded
                    : Icons.notifications_none_rounded,
                size: 40,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              hasAnyNotifications
                  ? 'No Matching Notifications'
                  : 'No Notifications Yet',
              style: GoogleFonts.poppins(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              hasAnyNotifications
                  ? 'There are no notifications matching your selected filter.'
                  : 'You have no notifications yet. Real notifications will appear here once backend integration is complete.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 22),
            OutlinedButton.icon(
              onPressed: hasAnyNotifications
                  ? () => setState(() {
                      _selectedStatus = 'All';
                      _selectedCategory = 'All';
                    })
                  : _navigateToPreferences,
              icon: Icon(
                hasAnyNotifications
                    ? Icons.refresh_rounded
                    : Icons.tune_rounded,
                size: 16,
                color: AppColors.primary,
              ),
              label: Text(
                hasAnyNotifications
                    ? 'Reset Filters'
                    : 'Notification Preferences',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.primary),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 5. BOTTOM NAVIGATION
  Widget _buildBottomNavigation() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFEDEDED), width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(0, Icons.home_outlined, Icons.home_rounded, 'Home'),
              _buildNavItem(
                1,
                Icons.explore_outlined,
                Icons.explore_rounded,
                'Explore',
              ),
              _buildNavItem(
                2,
                Icons.calendar_today_outlined,
                Icons.calendar_today_rounded,
                'Bookings',
              ),
              _buildNavItem(
                3,
                Icons.person_outline_rounded,
                Icons.person_rounded,
                'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    int index,
    IconData outlineIcon,
    IconData filledIcon,
    String label,
  ) {
    final isSelected = _activeNavIndex == index;

    return InkWell(
      onTap: () {
        setState(() => _activeNavIndex = index);
        if (index == 0) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const HomeScreen()),
            (route) => false,
          );
        } else if (index == 1) {
          Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const ExploreScreen()));
        } else if (index == 2) {
          Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const BookingsScreen()));
        } else if (index == 3) {
          Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const ProfileScreen()));
        }
      },
      child: PasswalaNavTab(
        icon: isSelected ? filledIcon : outlineIcon,
        label: label,
        isSelected: isSelected,
      ),
    );
  }
}
