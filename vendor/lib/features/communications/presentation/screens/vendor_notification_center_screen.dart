import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../data/models/vendor_notification.dart';
import '../../data/vendor_communication_store.dart';
import '../widgets/communication_empty_state.dart';
import '../widgets/notification_tile.dart';
import 'vendor_notification_preferences_screen.dart';

/// SCREEN 84 – NOTIFICATION CENTER
/// Central notification dispatch feed for system alerts, transaction milestones, and operational notices.
class VendorNotificationCenterScreen extends StatefulWidget {
  const VendorNotificationCenterScreen({super.key});

  @override
  State<VendorNotificationCenterScreen> createState() =>
      _VendorNotificationCenterScreenState();
}

class _VendorNotificationCenterScreenState
    extends State<VendorNotificationCenterScreen> {
  final VendorCommunicationStore _store = VendorCommunicationStore.instance;
  NotificationCategory _selectedCategory = NotificationCategory.all;

  @override
  void initState() {
    super.initState();
    _store.addListener(_onStoreChanged);
  }

  @override
  void dispose() {
    _store.removeListener(_onStoreChanged);
    super.dispose();
  }

  void _onStoreChanged() {
    if (mounted) setState(() {});
  }

  List<VendorNotificationItem> get _filteredNotifications {
    return _store.notifications.where((n) {
      if (_selectedCategory == NotificationCategory.all) return true;
      return n.category == _selectedCategory;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredNotifications;
    final hasNotifications = _store.notifications.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Notification Center',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        actions: [
          if (hasNotifications)
            IconButton(
              icon: const Icon(Icons.done_all_rounded, size: 22),
              tooltip: 'Mark All as Read',
              onPressed: () => _store.markAllNotificationsRead(),
            ),
          IconButton(
            icon: const Icon(Icons.tune_rounded, size: 22),
            tooltip: 'Notification Preferences',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) =>
                      const VendorNotificationPreferencesScreen(),
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: AppBackground(
        showAmbientGlow: false,
        child: ResponsiveLayout(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Notice banner
              Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: VendorColors.lightOrange,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: VendorColors.primaryOrange.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.notifications_active_outlined,
                      size: 20,
                      color: VendorColors.primaryOrange,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Push notification delivery is in local preview mode. Alerts here represent local app events and verified status updates.',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11.5,
                          color: VendorColors.primaryText,
                          height: 1.35,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Category Filter Tabs
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: NotificationCategory.values.map((cat) {
                    final isSelected = _selectedCategory == cat;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(cat.label),
                        selected: isSelected,
                        selectedColor: VendorColors.lightOrange,
                        backgroundColor: Colors.white,
                        side: BorderSide(
                          color: isSelected
                              ? VendorColors.primaryOrange
                              : VendorColors.border,
                        ),
                        labelStyle: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected
                              ? VendorColors.primaryOrange
                              : VendorColors.secondaryText,
                        ),
                        onSelected: (val) {
                          if (val) setState(() => _selectedCategory = cat);
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 14),

              // Notification List or Empty State
              Expanded(
                child: !hasNotifications
                    ? const CommunicationEmptyState(
                        icon: Icons.notifications_none_rounded,
                        title: 'All Caught Up!',
                        message:
                            'You have no pending notifications. Alerts about new customer orders, appointments, ticket scans, and settlement payouts will arrive here.',
                      )
                    : filtered.isEmpty
                        ? const Center(
                            child: Padding(
                              padding: EdgeInsets.all(24),
                              child: Text(
                                'No notifications found for this category.',
                                style: TextStyle(
                                  color: VendorColors.secondaryText,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          )
                        : ListView.builder(
                            itemCount: filtered.length,
                            padding: const EdgeInsets.only(bottom: 24),
                            itemBuilder: (context, index) {
                              final item = filtered[index];
                              return NotificationTile(
                                notification: item,
                                onTap: () =>
                                    _store.markNotificationRead(item.id),
                              );
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
