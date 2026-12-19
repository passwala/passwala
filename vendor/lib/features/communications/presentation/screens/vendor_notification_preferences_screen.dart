import 'package:flutter/material.dart' hide Text;
import '../../../../core/services/notifier.dart';
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../data/models/vendor_notification_settings.dart';
import '../../data/vendor_communication_store.dart';

/// SCREEN 85 – NOTIFICATION PREFERENCES
/// Configuration dashboard for alert channels, operational reminders, and category subscriptions.
class VendorNotificationPreferencesScreen extends StatefulWidget {
  const VendorNotificationPreferencesScreen({super.key});

  @override
  State<VendorNotificationPreferencesScreen> createState() =>
      _VendorNotificationPreferencesScreenState();
}

class _VendorNotificationPreferencesScreenState
    extends State<VendorNotificationPreferencesScreen> {
  final VendorCommunicationStore _store = VendorCommunicationStore.instance;

  late bool _inAppAlerts;
  late bool _emailAlerts;
  late bool _pushAlerts;
  late bool _orderUpdates;
  late bool _appointmentReminders;
  late bool _ticketSales;
  late bool _paymentSettlements;
  late bool _customerInquiries;
  late bool _reviewAlerts;
  late bool _marketingTips;

  @override
  void initState() {
    super.initState();
    final s = _store.settings;
    _inAppAlerts = s.inAppAlerts;
    _emailAlerts = s.emailAlerts;
    _pushAlerts = s.pushAlerts;
    _orderUpdates = s.orderUpdates;
    _appointmentReminders = s.appointmentReminders;
    _ticketSales = s.ticketSales;
    _paymentSettlements = s.paymentSettlements;
    _customerInquiries = s.customerInquiries;
    _reviewAlerts = s.reviewAlerts;
    _marketingTips = s.marketingTips;
  }

  Future<void> _askPermission() async {
    final ok = await Notifier.instance.requestPermission();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          tr(
            ok
                ? 'Notifications are on.'
                : 'Notifications are blocked. Turn them on in phone Settings.',
          ),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _sendTest() async {
    final ok = await Notifier.instance.requestPermission();
    if (!mounted) return;
    if (!ok) {
      _askPermission();
      return;
    }
    await Notifier.instance.show(
      tr('Notifications work'),
      tr('You will see alerts like this for new orders.'),
    );
  }

  void _savePreferences() {
    final updated = VendorNotificationSettings(
      inAppAlerts: _inAppAlerts,
      emailAlerts: _emailAlerts,
      pushAlerts: _pushAlerts,
      orderUpdates: _orderUpdates,
      appointmentReminders: _appointmentReminders,
      ticketSales: _ticketSales,
      paymentSettlements: _paymentSettlements,
      customerInquiries: _customerInquiries,
      reviewAlerts: _reviewAlerts,
      marketingTips: _marketingTips,
    );

    _store.updateSettings(updated);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Notification settings updated.'),
        backgroundColor: VendorColors.success,
      ),
    );

    Navigator.of(context).pop();
  }

  void _resetToDefault() {
    setState(() {
      _inAppAlerts = true;
      _emailAlerts = true;
      _pushAlerts = true;
      _orderUpdates = true;
      _appointmentReminders = true;
      _ticketSales = true;
      _paymentSettlements = true;
      _customerInquiries = true;
      _reviewAlerts = true;
      _marketingTips = false;
    });

    _store.resetSettingsToDefault();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Preferences reset to platform defaults.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Notification Preferences',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 18),
        ),
        actions: [
          TextButton(
            onPressed: _resetToDefault,
            child: Text(
              'Reset',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: VendorColors.primaryOrange,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: AppBackground(
        showAmbientGlow: false,
        child: ResponsiveLayout(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Notice Banner
                Container(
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
                        Icons.info_outline_rounded,
                        size: 20,
                        color: VendorColors.primaryOrange,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Choose which alerts you want.',
                          style: GoogleFonts.poppins(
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

                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _sendTest,
                  icon: const Icon(Icons.notifications_active_outlined),
                  label: const Text('Send test notification'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: VendorColors.primaryOrange,
                    side: const BorderSide(color: VendorColors.primaryOrange),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                // Delivery Channels Section
                _buildSectionHeader('Delivery Channels'),
                const SizedBox(height: 8),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: VendorColors.border),
                  ),
                  child: Column(
                    children: [
                      SwitchListTile.adaptive(
                        title: Text(
                          'In-App Activity Feed',
                          style: GoogleFonts.poppins(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: VendorColors.primaryText,
                          ),
                        ),
                        subtitle: Text(
                          'Show alerts inside Notification Center.',
                          style: GoogleFonts.poppins(
                            fontSize: 11.5,
                            color: VendorColors.secondaryText,
                          ),
                        ),
                        value: _inAppAlerts,
                        activeTrackColor: VendorColors.primaryOrange,
                        onChanged: (val) => setState(() => _inAppAlerts = val),
                      ),
                      const Divider(
                        height: 1,
                        color: VendorColors.borderSubtle,
                      ),
                      SwitchListTile.adaptive(
                        title: Text(
                          'Push Notifications',
                          style: GoogleFonts.poppins(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: VendorColors.primaryText,
                          ),
                        ),
                        subtitle: Text(
                          'Show alerts on the lock screen for important updates.',
                          style: GoogleFonts.poppins(
                            fontSize: 11.5,
                            color: VendorColors.secondaryText,
                          ),
                        ),
                        value: _pushAlerts,
                        activeTrackColor: VendorColors.primaryOrange,
                        onChanged: (val) {
                          setState(() => _pushAlerts = val);
                          if (val) _askPermission();
                        },
                      ),
                      const Divider(
                        height: 1,
                        color: VendorColors.borderSubtle,
                      ),
                      SwitchListTile.adaptive(
                        title: Text(
                          'Email Notifications',
                          style: GoogleFonts.poppins(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: VendorColors.primaryText,
                          ),
                        ),
                        subtitle: Text(
                          'Send transaction receipts and payout summaries to vendor email.',
                          style: GoogleFonts.poppins(
                            fontSize: 11.5,
                            color: VendorColors.secondaryText,
                          ),
                        ),
                        value: _emailAlerts,
                        activeTrackColor: VendorColors.primaryOrange,
                        onChanged: (val) => setState(() => _emailAlerts = val),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Operational Category Subscriptions
                _buildSectionHeader('Operational Alert Categories'),
                const SizedBox(height: 8),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: VendorColors.border),
                  ),
                  child: Column(
                    children: [
                      SwitchListTile.adaptive(
                        title: Text(
                          'Store Orders & Deliveries',
                          style: GoogleFonts.poppins(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: VendorColors.primaryText,
                          ),
                        ),
                        value: _orderUpdates,
                        activeTrackColor: VendorColors.primaryOrange,
                        onChanged: (val) => setState(() => _orderUpdates = val),
                      ),
                      const Divider(
                        height: 1,
                        color: VendorColors.borderSubtle,
                      ),
                      SwitchListTile.adaptive(
                        title: Text(
                          'Appointments & Client Visits',
                          style: GoogleFonts.poppins(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: VendorColors.primaryText,
                          ),
                        ),
                        value: _appointmentReminders,
                        activeTrackColor: VendorColors.primaryOrange,
                        onChanged: (val) =>
                            setState(() => _appointmentReminders = val),
                      ),
                      const Divider(
                        height: 1,
                        color: VendorColors.borderSubtle,
                      ),
                      SwitchListTile.adaptive(
                        title: Text(
                          'Event Ticket Sales & Gate Passes',
                          style: GoogleFonts.poppins(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: VendorColors.primaryText,
                          ),
                        ),
                        value: _ticketSales,
                        activeTrackColor: VendorColors.primaryOrange,
                        onChanged: (val) => setState(() => _ticketSales = val),
                      ),
                      const Divider(
                        height: 1,
                        color: VendorColors.borderSubtle,
                      ),
                      SwitchListTile.adaptive(
                        title: Text(
                          'Settlement & Payout Milestones',
                          style: GoogleFonts.poppins(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: VendorColors.primaryText,
                          ),
                        ),
                        value: _paymentSettlements,
                        activeTrackColor: VendorColors.primaryOrange,
                        onChanged: (val) =>
                            setState(() => _paymentSettlements = val),
                      ),
                      const Divider(
                        height: 1,
                        color: VendorColors.borderSubtle,
                      ),
                      SwitchListTile.adaptive(
                        title: Text(
                          'Customer Inquiries & Messages',
                          style: GoogleFonts.poppins(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: VendorColors.primaryText,
                          ),
                        ),
                        value: _customerInquiries,
                        activeTrackColor: VendorColors.primaryOrange,
                        onChanged: (val) =>
                            setState(() => _customerInquiries = val),
                      ),
                      const Divider(
                        height: 1,
                        color: VendorColors.borderSubtle,
                      ),
                      SwitchListTile.adaptive(
                        title: Text(
                          'New Customer Reviews',
                          style: GoogleFonts.poppins(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: VendorColors.primaryText,
                          ),
                        ),
                        value: _reviewAlerts,
                        activeTrackColor: VendorColors.primaryOrange,
                        onChanged: (val) => setState(() => _reviewAlerts = val),
                      ),
                      const Divider(
                        height: 1,
                        color: VendorColors.borderSubtle,
                      ),
                      SwitchListTile.adaptive(
                        title: Text(
                          'Promotional & Seasonal Tips',
                          style: GoogleFonts.poppins(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: VendorColors.primaryText,
                          ),
                        ),
                        value: _marketingTips,
                        activeTrackColor: VendorColors.primaryOrange,
                        onChanged: (val) =>
                            setState(() => _marketingTips = val),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 26),

                // Save Action
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _savePreferences,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: VendorColors.primaryOrange,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      'Save Preferences',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 36),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w800,
        color: VendorColors.primaryText,
      ),
    );
  }
}
