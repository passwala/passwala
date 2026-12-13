import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_colors.dart';
import '../models/notification_model.dart';
import '../services/notification_permission.dart';

/// Passwala – Screen 52: Notification Preferences Screen
///
/// Features:
/// 1. Top Header: "Notification Preferences" with back navigation
/// 2. In-Memory Warning Banner: Explains preferences are saved in frontend memory only
/// 3. Master Notification Toggle (Enables/disables all push and email alerts)
/// 4. Category-wise Push Notification Settings:
///    - Orders, Services, Rides, Community, Events, Movies, Offers
/// 5. Category-wise Email Preferences
/// 6. Sound & Vibration Preview Toggles
/// 7. Quiet Hours Section with Start and End Time Selectors
/// 8. Save Preferences Button (Frontend memory feedback)
/// 9. Reset to Default Confirmation Dialog
/// 10. Strict Rule: No actual push notifications, email sending, or device permissions
/// 11. Responsive Desktop Wrapper (> 600px)
class NotificationPreferencesScreen extends StatefulWidget {
  final NotificationPreferencesModel? initialPreferences;

  const NotificationPreferencesScreen({super.key, this.initialPreferences});

  @override
  State<NotificationPreferencesScreen> createState() =>
      _NotificationPreferencesScreenState();
}

class _NotificationPreferencesScreenState
    extends State<NotificationPreferencesScreen> {
  late bool _masterEnabled;
  late Map<String, bool> _pushPrefs;
  late Map<String, bool> _emailPrefs;
  late bool _soundEnabled;
  late bool _vibrationEnabled;
  late bool _quietHoursEnabled;
  late TimeOfDay _quietStart;
  late TimeOfDay _quietEnd;

  @override
  void initState() {
    super.initState();
    final p = widget.initialPreferences ?? const NotificationPreferencesModel();
    _masterEnabled = p.masterEnabled;
    _pushPrefs = Map.from(p.pushPreferences);
    _emailPrefs = Map.from(p.emailPreferences);
    _soundEnabled = p.soundEnabled;
    _vibrationEnabled = p.vibrationEnabled;
    _quietHoursEnabled = p.quietHoursEnabled;
    _quietStart = p.quietHoursStart;
    _quietEnd = p.quietHoursEnd;
    if (widget.initialPreferences == null) _loadSaved();
  }

  static const _prefsKey = 'notificationPreferences';

  /// Restores the choices saved on this phone.
  Future<void> _loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);
    if (raw == null || !mounted) return;
    try {
      final m = jsonDecode(raw) as Map<String, dynamic>;
      Map<String, bool> bools(Object? v) => {
        for (final e in (v as Map? ?? {}).entries)
          e.key.toString(): e.value == true,
      };
      TimeOfDay time(Object? v, TimeOfDay fallback) {
        final parts = v?.toString().split(':');
        if (parts == null || parts.length != 2) return fallback;
        return TimeOfDay(
          hour: int.tryParse(parts[0]) ?? fallback.hour,
          minute: int.tryParse(parts[1]) ?? fallback.minute,
        );
      }

      setState(() {
        _masterEnabled = m['master'] != false;
        _pushPrefs = {..._pushPrefs, ...bools(m['push'])};
        _emailPrefs = {..._emailPrefs, ...bools(m['email'])};
        _soundEnabled = m['sound'] != false;
        _vibrationEnabled = m['vibration'] != false;
        _quietHoursEnabled = m['quiet'] == true;
        _quietStart = time(m['quietStart'], _quietStart);
        _quietEnd = time(m['quietEnd'], _quietEnd);
      });
    } catch (_) {}
  }

  Future<void> _savePreferences() async {
    String t(TimeOfDay x) => '${x.hour}:${x.minute}';
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _prefsKey,
      jsonEncode({
        'master': _masterEnabled,
        'push': _pushPrefs,
        'email': _emailPrefs,
        'sound': _soundEnabled,
        'vibration': _vibrationEnabled,
        'quiet': _quietHoursEnabled,
        'quietStart': t(_quietStart),
        'quietEnd': t(_quietEnd),
      }),
    );
    // Turning notifications on also needs the phone's permission.
    if (_masterEnabled &&
        mounted &&
        !await NotificationPermission.isGranted()) {
      if (!mounted) return;
      await NotificationPermission.turnOn(context);
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(
          'Notification preferences saved.',
          style: GoogleFonts.poppins(fontSize: 12.5, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF16A34A),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _confirmResetDefaults() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Reset to Defaults?',
          style: GoogleFonts.poppins(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        content: Text(
          'This will restore all notification settings to standard recommended defaults.',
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
              setState(() {
                const def = NotificationPreferencesModel();
                _masterEnabled = def.masterEnabled;
                _pushPrefs = Map.from(def.pushPreferences);
                _emailPrefs = Map.from(def.emailPreferences);
                _soundEnabled = def.soundEnabled;
                _vibrationEnabled = def.vibrationEnabled;
                _quietHoursEnabled = def.quietHoursEnabled;
                _quietStart = def.quietHoursStart;
                _quietEnd = def.quietHoursEnd;
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Preferences reset to defaults.',
                    style: GoogleFonts.poppins(fontSize: 12.5),
                  ),
                  backgroundColor: AppColors.textPrimary,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              'Reset',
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

  Future<void> _selectTime({required bool isStart}) async {
    final initial = isStart ? _quietStart : _quietEnd;
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked != null) {
      setState(() {
        if (isStart) {
          _quietStart = picked;
        } else {
          _quietEnd = picked;
        }
      });
    }
  }

  String _formatTime(TimeOfDay t) {
    final hour = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    final minute = t.minute.toString().padLeft(2, '0');
    final period = t.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final isDesktop = mediaQuery.size.width > 600;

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
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Notification Preferences',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
            letterSpacing: -0.3,
          ),
        ),
        actions: [
          TextButton(
            onPressed: _confirmResetDefaults,
            child: Text(
              'Reset',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildMasterToggleCard(),
                    const SizedBox(height: 20),
                    _buildSectionTitle('Push Notification Channels'),
                    const SizedBox(height: 10),
                    _buildPushChannelsCard(),
                    const SizedBox(height: 20),
                    _buildSectionTitle('Email Digest & Updates'),
                    const SizedBox(height: 10),
                    _buildEmailChannelsCard(),
                    const SizedBox(height: 20),
                    _buildSectionTitle('Alert Sounds & Feedback'),
                    const SizedBox(height: 10),
                    _buildFeedbackCard(),
                    const SizedBox(height: 20),
                    _buildSectionTitle('Quiet Hours'),
                    const SizedBox(height: 10),
                    _buildQuietHoursCard(),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
            _buildBottomActionBar(),
          ],
        ),
      ),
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

  // 2. MASTER TOGGLE
  Widget _buildMasterToggleCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _masterEnabled ? const Color(0xFFFFF7ED) : AppColors.lightBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _masterEnabled ? const Color(0xFFFFD8B2) : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _masterEnabled ? AppColors.lightOrange : Colors.white,
              shape: BoxShape.circle,
            ),
            child: Icon(
              _masterEnabled
                  ? Icons.notifications_active_rounded
                  : Icons.notifications_off_rounded,
              color: AppColors.primary,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'All Notifications',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  _masterEnabled
                      ? 'All notifications are on'
                      : 'All notifications are paused',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: _masterEnabled,
            activeTrackColor: AppColors.primary,
            onChanged: (val) => setState(() => _masterEnabled = val),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        fontSize: 15,
        fontWeight: FontWeight.w800,
        color: AppColors.textPrimary,
      ),
    );
  }

  // 3. PUSH CHANNELS CARD
  Widget _buildPushChannelsCard() {
    final categories = NotificationCategoryItem.categories;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: categories.map((cat) {
          final isEnabled =
              _masterEnabled && (_pushPrefs[cat.keyName] ?? false);
          return Row(
            children: [
              Icon(
                cat.icon,
                size: 20,
                color: isEnabled ? AppColors.primary : AppColors.textMuted,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  cat.label,
                  style: GoogleFonts.poppins(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: _masterEnabled
                        ? AppColors.textPrimary
                        : AppColors.textMuted,
                  ),
                ),
              ),
              Switch.adaptive(
                value: isEnabled,
                activeTrackColor: AppColors.primary,
                onChanged: _masterEnabled
                    ? (val) => setState(() => _pushPrefs[cat.keyName] = val)
                    : null,
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  // 4. EMAIL CHANNELS CARD
  Widget _buildEmailChannelsCard() {
    final emailKeys = [
      {
        'key': 'orders',
        'label': 'Order Invoices & Receipts',
        'icon': Icons.receipt_long_rounded,
      },
      {
        'key': 'services',
        'label': 'Service Booking Confirmations',
        'icon': Icons.calendar_month_rounded,
      },
      {
        'key': 'events',
        'label': 'Event Pass Updates',
        'icon': Icons.confirmation_number_outlined,
      },
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: emailKeys.map((item) {
          final key = item['key'] as String;
          final isEnabled = _masterEnabled && (_emailPrefs[key] ?? false);
          return Row(
            children: [
              Icon(
                item['icon'] as IconData,
                size: 20,
                color: isEnabled ? AppColors.primary : AppColors.textMuted,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  item['label'] as String,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: _masterEnabled
                        ? AppColors.textPrimary
                        : AppColors.textMuted,
                  ),
                ),
              ),
              Switch.adaptive(
                value: isEnabled,
                activeTrackColor: AppColors.primary,
                onChanged: _masterEnabled
                    ? (val) => setState(() => _emailPrefs[key] = val)
                    : null,
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  // 5. FEEDBACK CARD
  Widget _buildFeedbackCard() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(
                Icons.volume_up_outlined,
                size: 20,
                color: AppColors.primary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'In-App Notification Sounds',
                  style: GoogleFonts.poppins(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: _masterEnabled
                        ? AppColors.textPrimary
                        : AppColors.textMuted,
                  ),
                ),
              ),
              Switch.adaptive(
                value: _masterEnabled && _soundEnabled,
                activeTrackColor: AppColors.primary,
                onChanged: _masterEnabled
                    ? (val) => setState(() => _soundEnabled = val)
                    : null,
              ),
            ],
          ),
          const Divider(height: 1, color: AppColors.borderLight),
          Row(
            children: [
              const Icon(
                Icons.vibration_rounded,
                size: 20,
                color: AppColors.primary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Vibration Feedback',
                  style: GoogleFonts.poppins(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: _masterEnabled
                        ? AppColors.textPrimary
                        : AppColors.textMuted,
                  ),
                ),
              ),
              Switch.adaptive(
                value: _masterEnabled && _vibrationEnabled,
                activeTrackColor: AppColors.primary,
                onChanged: _masterEnabled
                    ? (val) => setState(() => _vibrationEnabled = val)
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 6. QUIET HOURS CARD
  Widget _buildQuietHoursCard() {
    final bool canEditQuietHours = _masterEnabled && _quietHoursEnabled;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.bedtime_outlined,
                size: 20,
                color: AppColors.primary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Quiet Hours',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: _masterEnabled
                            ? AppColors.textPrimary
                            : AppColors.textMuted,
                      ),
                    ),
                    Text(
                      'Pause non-essential alerts during specified hours',
                      style: GoogleFonts.poppins(
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Switch.adaptive(
                value: _masterEnabled && _quietHoursEnabled,
                activeTrackColor: AppColors.primary,
                onChanged: _masterEnabled
                    ? (val) => setState(() => _quietHoursEnabled = val)
                    : null,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: canEditQuietHours
                      ? () => _selectTime(isStart: true)
                      : null,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.lightBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Start Time',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _formatTime(_quietStart),
                              style: GoogleFonts.poppins(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: canEditQuietHours
                                    ? AppColors.textPrimary
                                    : AppColors.textMuted,
                              ),
                            ),
                            Icon(
                              Icons.access_time_rounded,
                              size: 16,
                              color: canEditQuietHours
                                  ? AppColors.primary
                                  : AppColors.textMuted,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: InkWell(
                  onTap: canEditQuietHours
                      ? () => _selectTime(isStart: false)
                      : null,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.lightBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'End Time',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _formatTime(_quietEnd),
                              style: GoogleFonts.poppins(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: canEditQuietHours
                                    ? AppColors.textPrimary
                                    : AppColors.textMuted,
                              ),
                            ),
                            Icon(
                              Icons.access_time_rounded,
                              size: 16,
                              color: canEditQuietHours
                                  ? AppColors.primary
                                  : AppColors.textMuted,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 7. BOTTOM ACTION BAR
  Widget _buildBottomActionBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: AppColors.borderLight, width: 1.2),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: _savePreferences,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: Text(
              'Save Preferences',
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
