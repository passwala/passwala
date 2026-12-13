import 'package:flutter/material.dart';
import '../constants/legal_texts.dart';
import 'account_deactivation_screen.dart';
import 'contact_support_screen.dart';
import 'support_tickets_screen.dart';
import 'wallet_screen.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/feature_flags.dart';
import '../constants/app_colors.dart';
import '../widgets/passwala_nav_tab.dart';
import '../services/api_service.dart';
import 'email_verify_screen.dart';
import '../services/notification_permission.dart';
import '../services/google_auth_service.dart';
import 'bookings_screen.dart';
import 'get_started_screen.dart';
import 'explore_screen.dart';
import 'home_screen.dart';
import 'saved_items_screen.dart';

/// Passwala – Screen 12: Profile Screen
///
/// Features:
/// 1. Profile Header:
///    - Profile avatar placeholder with user icon
///    - Name: "Welcome to Passwala" (Neutral guest state)
///    - Subtitle: "Manage your account and preferences."
///    - "Edit Profile" action
/// 2. Personal Information Section:
///    - Full Name, Email Address, Mobile Number (shows "Not added" until configured)
///    - Interactive local edit sheet ready for backend user profile integration
/// 3. My Addresses:
///    - Saved locations menu card
///    - Empty state sheet with frontend-only address entry form
/// 4. Saved Items:
///    - "No Saved Items Yet" empty state bottom sheet with "Explore Services" action
/// 5. Payment Methods:
///    - Informational placeholder explaining gateway integration in future update
/// 6. Notification Settings:
///    - UI toggles for Booking Updates, Offers & Announcements, Nearby Activity
/// 7. Help & Support:
///    - FAQ accordion & Support channel notice without invented phone/email
/// 8. Legal Information:
///    - Privacy Policy & Terms & Conditions placeholder views
/// 9. Logout:
///    - Separated red button with confirmation dialog and informational notice
/// 10. Bottom Navigation:
///    - 4 tabs: Home, Explore, Bookings, Profile (Active)
/// 11. Responsive Design:
///    - SafeArea, SingleChildScrollView, centered mock frame on > 600px screens
class ProfileScreen extends StatefulWidget {
  final VoidCallback? onHomeTap;
  final VoidCallback? onExploreTap;
  final VoidCallback? onBookingsTap;

  const ProfileScreen({
    super.key,
    this.onHomeTap,
    this.onExploreTap,
    this.onBookingsTap,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Local profile state (neutral guest by default)
  String _fullName = 'Not added';
  String _emailAddress = 'Not added';
  String _mobileNumber = 'Not added';
  bool _hasPassword = false;
  bool _emailVerified = false;
  bool _phoneNotificationsOn = false;

  // Notification toggles (local UI state only)
  bool _notifBookingUpdates = true;
  bool _notifOffersAnnouncements = true;
  bool _notifNearbyActivity = false;

  // Saved addresses list (local UI state)
  final List<Map<String, String>> _savedAddresses = [];

  @override
  void initState() {
    super.initState();
    _loadSignedInUser();
    _loadNotifPrefs();
  }

  Future<void> _loadNotifPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final on = await NotificationPermission.isGranted();
    if (!mounted) return;
    setState(() {
      _phoneNotificationsOn = on;
      _notifBookingUpdates = prefs.getBool('notifBookingUpdates') ?? true;
      _notifOffersAnnouncements = prefs.getBool('notifOffers') ?? true;
      _notifNearbyActivity = prefs.getBool('notifNearby') ?? false;
    });
  }

  Future<void> _saveNotifPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifBookingUpdates', _notifBookingUpdates);
    await prefs.setBool('notifOffers', _notifOffersAnnouncements);
    await prefs.setBool('notifNearby', _notifNearbyActivity);
  }

  Future<void> _loadSignedInUser() async {
    final api = ApiService();
    final saved = await api.getCurrentUser();
    if (saved != null && mounted) _applyUser(saved);
    final fresh = await api.refreshProfile();
    if (fresh != null && mounted) _applyUser(fresh);
  }

  void _applyUser(Map<String, dynamic> user) {
    String pick(List<String> keys) {
      for (final k in keys) {
        final v = user[k]?.toString().trim() ?? '';
        if (v.isNotEmpty && v != 'null') return v;
      }
      return 'Not added';
    }

    setState(() {
      _fullName = pick(['displayName', 'name', 'full_name']);
      _emailAddress = pick(['email']);
      _mobileNumber = pick(['phoneNumber', 'phone']);
      _hasPassword = user['hasPassword'] == true;
      _emailVerified = user['emailVerified'] == true;
    });
  }

  /// Mail a code to the profile email and verify it.
  Future<void> _verifyEmail() async {
    final ok = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => EmailVerifyScreen(email: _emailAddress),
      ),
    );
    if (ok == true && mounted) setState(() => _emailVerified = true);
    final fresh = await ApiService().refreshProfile();
    if (fresh != null && mounted) _applyUser(fresh);
  }

  /// Set or change the password used for email login.
  Future<void> _openPasswordSheet() async {
    if (_emailAddress == 'Not added') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Add your email in Edit Profile first, then set a password.',
          ),
        ),
      );
      _openEditProfileSheet();
      return;
    }
    final pass = TextEditingController();
    final confirm = TextEditingController();
    String? error;
    bool saving = false;
    bool hide = true;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          Future<void> save() async {
            final p = pass.text;
            if (p.length < 8 ||
                !RegExp(r'[A-Za-z]').hasMatch(p) ||
                !RegExp(r'\d').hasMatch(p)) {
              setSheet(
                () => error =
                    'Use at least 8 characters with a letter and a number.',
              );
              return;
            }
            if (p != confirm.text) {
              setSheet(() => error = 'Passwords do not match.');
              return;
            }
            setSheet(() {
              saving = true;
              error = null;
            });
            final r = await ApiService().setPassword(p);
            if (!ctx.mounted) return;
            if (!r.ok) {
              setSheet(() {
                saving = false;
                error = r.error ?? 'Could not save the password.';
              });
              return;
            }
            Navigator.of(ctx).pop();
            if (!mounted) return;
            setState(() => _hasPassword = true);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                backgroundColor: const Color(0xFF16A34A),
                behavior: SnackBarBehavior.floating,
                content: Text(
                  _emailVerified
                      ? 'Password saved. You can now log in with $_emailAddress.'
                      : 'Password saved. Verify your email to log in with it.',
                ),
                action: _emailVerified
                    ? null
                    : SnackBarAction(
                        label: 'VERIFY',
                        textColor: Colors.white,
                        onPressed: _verifyEmail,
                      ),
              ),
            );
          }

          InputDecoration deco(String label) => InputDecoration(
            labelText: label,
            prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
            suffixIcon: IconButton(
              icon: Icon(
                hide
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 20,
              ),
              onPressed: () => setSheet(() => hide = !hide),
            ),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.primary,
                width: 1.5,
              ),
            ),
          );

          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              20,
              20,
              MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _hasPassword ? 'Change Password' : 'Set Password',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _emailVerified
                      ? 'Log in with $_emailAddress and this password.'
                      : 'For $_emailAddress. Verify this email to log in with it.',
                  style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  key: const Key('new_password'),
                  controller: pass,
                  obscureText: hide,
                  decoration: deco('New password'),
                ),
                const SizedBox(height: 12),
                TextField(
                  key: const Key('confirm_password'),
                  controller: confirm,
                  obscureText: hide,
                  decoration: deco('Confirm password'),
                ),
                if (error != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    error!,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: Colors.red.shade700,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: saving ? null : save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      saving ? 'Saving...' : 'Save Password',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _logOut() async {
    await ApiService().logout();
    await GoogleAuthService().signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const GetStartedScreen()),
      (route) => false,
    );
  }

  void _navigateToHome() {
    if (widget.onHomeTap != null) {
      widget.onHomeTap!();
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    } else {
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => const HomeScreen()));
    }
  }

  void _navigateToExplore() {
    if (widget.onExploreTap != null) {
      widget.onExploreTap!();
    } else {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              const ExploreScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) =>
              FadeTransition(opacity: animation, child: child),
          transitionDuration: const Duration(milliseconds: 200),
        ),
      );
    }
  }

  void _navigateToBookings() {
    if (widget.onBookingsTap != null) {
      widget.onBookingsTap!();
    } else {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              const BookingsScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) =>
              FadeTransition(opacity: animation, child: child),
          transitionDuration: const Duration(milliseconds: 200),
        ),
      );
    }
  }

  void _handleNavTap(int index) {
    if (index == 0) {
      _navigateToHome();
      return;
    }
    if (index == 1) {
      _navigateToExplore();
      return;
    }
    if (index == 2) {
      _navigateToBookings();
      return;
    }
  }

  void _openEditProfileSheet() {
    final nameController = TextEditingController(
      text: _fullName == 'Not added' ? '' : _fullName,
    );
    final emailController = TextEditingController(
      text: _emailAddress == 'Not added' ? '' : _emailAddress,
    );
    final phoneController = TextEditingController(
      text: _mobileNumber == 'Not added' ? '' : _mobileNumber,
    );

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEDEDED),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Edit Personal Information',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'A new email or mobile number is saved only after you verify it with a code.',
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 18),

              // Full Name Field
              _buildModalTextField(
                label: 'Full Name',
                controller: nameController,
                hintText: 'Enter your full name',
                icon: Icons.person_outline_rounded,
              ),
              const SizedBox(height: 14),

              // Email Address Field
              _buildModalTextField(
                label: 'Email Address',
                controller: emailController,
                hintText: 'Enter your email address',
                icon: Icons.mail_outline_rounded,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 14),

              // Mobile Number Field
              _buildModalTextField(
                label: 'Mobile Number',
                controller: phoneController,
                hintText: 'Enter 10-digit mobile number',
                icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 22),

              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () async {
                    final n = nameController.text.trim();
                    final e = emailController.text.trim().toLowerCase();
                    final p = phoneController.text.replaceAll(
                      RegExp(r'\D'),
                      '',
                    );
                    final newPhone = p.length > 10
                        ? p.substring(p.length - 10)
                        : p;
                    final oldEmail = _emailAddress == 'Not added'
                        ? ''
                        : _emailAddress.toLowerCase();
                    final oldDigits = _mobileNumber.replaceAll(
                      RegExp(r'\D'),
                      '',
                    );
                    final oldPhone = oldDigits.length > 10
                        ? oldDigits.substring(oldDigits.length - 10)
                        : oldDigits;
                    final emailChanged = e.isNotEmpty && e != oldEmail;
                    final phoneChanged =
                        newPhone.isNotEmpty && newPhone != oldPhone;
                    final messenger = ScaffoldMessenger.of(context);
                    void say(String text) => messenger.showSnackBar(
                      SnackBar(
                        backgroundColor: AppColors.error,
                        behavior: SnackBarBehavior.floating,
                        content: Text(
                          text,
                          style: GoogleFonts.poppins(color: Colors.white),
                        ),
                      ),
                    );

                    if (emailChanged &&
                        !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(e)) {
                      say('Enter a valid email address.');
                      return;
                    }
                    if (phoneChanged &&
                        !RegExp(r'^[6-9]\d{9}$').hasMatch(newPhone)) {
                      say('Enter a valid 10-digit mobile number.');
                      return;
                    }

                    final api = ApiService();
                    if (!await api.hasServerSession()) {
                      say('Please log in again to change your details.');
                      return;
                    }
                    if (n.isNotEmpty && n != _fullName) {
                      final r = await api.updateProfile(fullName: n);
                      if (!r.ok) {
                        say(r.error ?? 'Could not save your name.');
                        return;
                      }
                      if (mounted) setState(() => _fullName = n);
                    }
                    if (ctx.mounted) Navigator.of(ctx).pop();
                    if (!mounted) return;

                    // Email and mobile change only after the code is right.
                    if (emailChanged) {
                      final ok = await Navigator.of(context).push<bool>(
                        MaterialPageRoute(
                          builder: (_) => EmailVerifyScreen(email: e),
                        ),
                      );
                      if (ok == true && mounted) {
                        setState(() {
                          _emailAddress = e;
                          _emailVerified = true;
                        });
                      }
                    }
                    if (phoneChanged && mounted) {
                      final ok = await Navigator.of(context).push<bool>(
                        MaterialPageRoute(
                          builder: (_) =>
                              EmailVerifyScreen(email: newPhone, isPhone: true),
                        ),
                      );
                      if (ok == true && mounted) {
                        setState(() => _mobileNumber = '+91$newPhone');
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    'Save Details',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildModalTextField({
    required String label,
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          style: GoogleFonts.poppins(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: GoogleFonts.poppins(
              fontSize: 12.5,
              color: AppColors.textMuted,
            ),
            prefixIcon: Icon(icon, color: AppColors.textSecondary, size: 18),
            filled: true,
            fillColor: const Color(0xFFFAFAFA),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFEDEDED)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFEDEDED)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.primary,
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _openAddressesSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEDEDED),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'My Addresses',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Manage your saved home, work, and service locations.',
                    style: GoogleFonts.poppins(
                      fontSize: 12.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 18),

                  if (_savedAddresses.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        vertical: 24,
                        horizontal: 16,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFAFAFA),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFEDEDED)),
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: const BoxDecoration(
                              color: AppColors.lightOrange,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.location_on_rounded,
                              color: AppColors.primary,
                              size: 24,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No Saved Addresses Yet',
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            FeatureFlags.showRides
                                ? 'Add your frequently visited addresses to speed up rides and service deliveries.'
                                : 'Add your frequently visited addresses to speed up orders and service deliveries.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ..._savedAddresses.map(
                      (addr) => Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFEDEDED)),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.location_on_rounded,
                              color: AppColors.primary,
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    addr['label'] ?? 'Address',
                                    style: GoogleFonts.poppins(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    addr['address'] ?? '',
                                    style: GoogleFonts.poppins(
                                      fontSize: 11.5,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        // Quick frontend address addition demonstration
                        final labelCtrl = TextEditingController();
                        final addressCtrl = TextEditingController();

                        showDialog(
                          context: ctx,
                          builder: (dCtx) => AlertDialog(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            title: Text(
                              'Add New Address',
                              style: GoogleFonts.poppins(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            content: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                TextField(
                                  controller: labelCtrl,
                                  decoration: const InputDecoration(
                                    hintText: 'Label (e.g. Home, Office)',
                                  ),
                                ),
                                const SizedBox(height: 10),
                                TextField(
                                  controller: addressCtrl,
                                  decoration: const InputDecoration(
                                    hintText: 'Address details',
                                  ),
                                ),
                              ],
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(dCtx).pop(),
                                child: const Text('Cancel'),
                              ),
                              ElevatedButton(
                                onPressed: () {
                                  if (labelCtrl.text.trim().isNotEmpty &&
                                      addressCtrl.text.trim().isNotEmpty) {
                                    setState(() {
                                      _savedAddresses.add({
                                        'label': labelCtrl.text.trim(),
                                        'address': addressCtrl.text.trim(),
                                      });
                                    });
                                    setSheetState(() {});
                                  }
                                  Navigator.of(dCtx).pop();
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                ),
                                child: const Text(
                                  'Add',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                      icon: const Icon(
                        Icons.add_location_alt_outlined,
                        size: 18,
                      ),
                      label: Text(
                        'Add New Address',
                        style: GoogleFonts.poppins(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.primary),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _openSavedItemsSheet() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SavedItemsScreen()),
    );
  }

  Future<void> _openNotificationSettingsSheet() async {
    final on = await NotificationPermission.isGranted();
    if (!mounted) return;
    setState(() => _phoneNotificationsOn = on);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEDEDED),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Notification Settings',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Choose what Passwala tells you about.',
                    style: GoogleFonts.poppins(
                      fontSize: 12.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),

                  SwitchListTile(
                    key: const Key('phone_notifications_switch'),
                    secondary: _notifIcon(
                      Icons.notifications_active_rounded,
                      const Color(0xFFFF6B00),
                    ),
                    value: _phoneNotificationsOn,
                    activeThumbColor: Colors.white,
                    activeTrackColor: AppColors.primary,
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      'Allow Notifications',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(
                      _phoneNotificationsOn
                          ? 'Passwala can send notifications to this phone'
                          : 'Off on this phone. Tap to turn on.',
                      style: GoogleFonts.poppins(
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    onChanged: (val) async {
                      // Show the new position at once; correct it if the
                      // phone says otherwise.
                      setState(() => _phoneNotificationsOn = val);
                      setSheetState(() {});
                      final bool on;
                      if (val) {
                        on = await NotificationPermission.turnOn(context);
                      } else {
                        on = await NotificationPermission.turnOff(context);
                      }
                      if (!mounted) return;
                      setState(() => _phoneNotificationsOn = on);
                      if (context.mounted) setSheetState(() {});
                    },
                  ),
                  const Divider(height: 18, color: Color(0xFFF1F1F1)),

                  SwitchListTile(
                    value: _notifBookingUpdates,
                    secondary: _notifIcon(
                      Icons.event_available_rounded,
                      const Color(0xFF2563EB),
                    ),
                    activeThumbColor: Colors.white,
                    activeTrackColor: AppColors.primary,
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      'Booking Updates',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(
                      'Status changes on your bookings and orders',
                      style: GoogleFonts.poppins(
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    onChanged: (val) {
                      setState(() => _notifBookingUpdates = val);
                      _saveNotifPrefs();
                      setSheetState(() {});
                    },
                  ),
                  SwitchListTile(
                    value: _notifOffersAnnouncements,
                    secondary: _notifIcon(
                      Icons.local_offer_rounded,
                      const Color(0xFFDB2777),
                    ),
                    activeThumbColor: Colors.white,
                    activeTrackColor: AppColors.primary,
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      'Offers & Announcements',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(
                      'Curated highlights and community updates',
                      style: GoogleFonts.poppins(
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    onChanged: (val) {
                      setState(() => _notifOffersAnnouncements = val);
                      _saveNotifPrefs();
                      setSheetState(() {});
                    },
                  ),
                  SwitchListTile(
                    value: _notifNearbyActivity,
                    secondary: _notifIcon(
                      Icons.near_me_rounded,
                      const Color(0xFF0E9F6E),
                    ),
                    activeThumbColor: Colors.white,
                    activeTrackColor: AppColors.primary,
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      'Nearby Activity',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(
                      'Alerts when new events or services launch near you',
                      style: GoogleFonts.poppins(
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    onChanged: (val) {
                      setState(() => _notifNearbyActivity = val);
                      _saveNotifPrefs();
                      setSheetState(() {});
                    },
                  ),

                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF8F2),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      'Your choices are saved on this phone.',
                      style: GoogleFonts.poppins(
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _notifIcon(IconData icon, Color color) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, size: 20, color: color),
    );
  }

  void _openHelpSupportSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEDEDED),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Help & Support',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Frequently asked questions and support channels.',
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),

              _buildFaqItem(
                question: 'How do I explore shops and services?',
                answer:
                    (FeatureFlags.showRides ||
                        FeatureFlags.showCommunity ||
                        FeatureFlags.showMovies)
                    ? 'Use the Explore tab to browse by category or use the search bar to locate nearby professionals, rides, shows, and local businesses.'
                    : 'Use the Explore tab to browse by category or use the search bar to locate nearby professionals, events, and local businesses.',
              ),
              _buildFaqItem(
                question: 'How do bookings work in Passwala?',
                answer:
                    (FeatureFlags.showRides ||
                        FeatureFlags.showCommunity ||
                        FeatureFlags.showMovies)
                    ? 'Bookings placed across services, rides, or shows appear under the "My Bookings" tab, categorized by Upcoming, Ongoing, Completed, or Cancelled.'
                    : 'Bookings placed across services, orders, or events appear under the "My Bookings" tab, categorized by Upcoming, Ongoing, Completed, or Cancelled.',
              ),
              _buildFaqItem(
                question: 'How can I connect with customer care?',
                answer:
                    'Tap Contact support below and send your question. You can follow its status under My support requests.',
              ),

              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    _push(const ContactSupportScreen());
                  },
                  icon: const Icon(Icons.support_agent_rounded, size: 18),
                  label: const Text('Contact support'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    _push(const SupportTicketsScreen());
                  },
                  icon: const Icon(
                    Icons.confirmation_number_outlined,
                    size: 18,
                  ),
                  label: const Text('My support requests'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textPrimary,
                    side: const BorderSide(color: Color(0xFFEDEDED)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    'Close',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFaqItem({required String question, required String answer}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEDEDED)),
      ),
      child: ExpansionTile(
        title: Text(
          question,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        children: [
          Text(
            answer,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  void _push(Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  void _openLegalSheet(String title, String subtitle) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFEDEDED),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                width: 58,
                height: 58,
                decoration: const BoxDecoration(
                  color: AppColors.lightOrange,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.description_outlined,
                  color: AppColors.primary,
                  size: 28,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                LegalTexts.updated,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 12),
              Flexible(
                child: SingleChildScrollView(
                  child: Text(
                    subtitle,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: AppColors.textPrimary,
                      height: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    'Close',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _handleLogoutTap() {
    showDialog(
      context: context,
      builder: (dCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Log Out?',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        content: Text(
          'Are you sure you want to log out of your Passwala account?',
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: AppColors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dCtx).pop(),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(dCtx).pop();
              _logOut();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'Log Out',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final isDesktop = mediaQuery.size.width > 600;

    Widget body = Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),

              // STEP 3: Profile Header
              _buildProfileHeader(),

              const SizedBox(height: 20),

              // STEP 4: Personal Information Section
              _buildPersonalInformation(),

              const SizedBox(height: 20),

              // STEP 5–9: Profile Menu Options
              _buildSectionTitle('Account & Activity'),
              const SizedBox(height: 10),

              _buildMenuCard(
                icon: Icons.location_on_outlined,
                iconColor: const Color(0xFFFF6B00),
                bgColor: const Color(0xFFFFF1E6),
                title: 'My Addresses',
                subtitle: 'Manage your saved locations.',
                onTap: _openAddressesSheet,
              ),
              const SizedBox(height: 8),

              _buildMenuCard(
                icon: Icons.bookmark_outline_rounded,
                iconColor: const Color(0xFFF59E0B),
                bgColor: const Color(0xFFFEF3C7),
                title: 'Saved Items',
                subtitle: 'Your favourite places and services.',
                onTap: _openSavedItemsSheet,
              ),
              const SizedBox(height: 8),

              _buildMenuCard(
                icon: Icons.account_balance_wallet_outlined,
                iconColor: const Color(0xFFFF6B00),
                bgColor: const Color(0xFFFFF1E6),
                title: 'Wallet',
                subtitle: 'Balance, refunds and payments.',
                onTap: () => _push(const WalletScreen()),
              ),
              const SizedBox(height: 8),

              _buildMenuCard(
                icon: Icons.notifications_none_rounded,
                iconColor: const Color(0xFFEA580C),
                bgColor: const Color(0xFFFFF1E6),
                title: 'Notifications',
                subtitle: 'Manage your notification preferences.',
                onTap: _openNotificationSettingsSheet,
              ),
              const SizedBox(height: 8),

              _buildMenuCard(
                icon: Icons.lock_outline_rounded,
                iconColor: const Color(0xFFFF6B00),
                bgColor: const Color(0xFFFFF1E6),
                title: _hasPassword ? 'Change Password' : 'Set Password',
                subtitle: 'For logging in with your email.',
                onTap: _openPasswordSheet,
              ),

              const SizedBox(height: 22),

              // STEP 9 & 10: Help, Support & Legal
              _buildSectionTitle('Support & Legal'),
              const SizedBox(height: 10),

              _buildMenuCard(
                icon: Icons.headset_mic_outlined,
                iconColor: const Color(0xFFD97706),
                bgColor: const Color(0xFFFEF3C7),
                title: 'Help & Support',
                subtitle: "We're here to help you.",
                onTap: _openHelpSupportSheet,
              ),
              const SizedBox(height: 8),

              _buildMenuCard(
                icon: Icons.privacy_tip_outlined,
                iconColor: const Color(0xFF525252),
                bgColor: const Color(0xFFF5F5F5),
                title: 'Privacy Policy',
                subtitle: 'Learn how your data is handled.',
                onTap: () =>
                    _openLegalSheet('Privacy Policy', LegalTexts.privacy),
              ),
              const SizedBox(height: 8),

              _buildMenuCard(
                icon: Icons.description_outlined,
                iconColor: const Color(0xFF525252),
                bgColor: const Color(0xFFF5F5F5),
                title: 'Terms & Conditions',
                subtitle: 'Terms governing Passwala services.',
                onTap: () =>
                    _openLegalSheet('Terms & Conditions', LegalTexts.terms),
              ),

              const SizedBox(height: 24),

              // STEP 11: Logout Option
              _buildLogoutButton(),
              const SizedBox(height: 8),
              Center(
                child: TextButton(
                  onPressed: () => _push(const AccountDeactivationScreen()),
                  child: Text(
                    'Delete Account',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFFDC2626),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );

    if (!isDesktop) {
      return body;
    }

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

  /// STEP 3: Profile Header
  Widget _buildProfileHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFEDEDED), width: 1.1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Avatar Placeholder
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFFF8A24), Color(0xFFFF6B00)],
                  ),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2.5),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.25),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Center(
                  child: Icon(
                    Icons.person_rounded,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
              ),
              const SizedBox(width: 14),

              // User Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _fullName != 'Not added'
                          ? _fullName
                          : 'Welcome to Passwala',
                      style: GoogleFonts.poppins(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                        letterSpacing: -0.3,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Manage your account and preferences.',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Edit Profile Action Pill
          SizedBox(
            width: double.infinity,
            height: 38,
            child: OutlinedButton.icon(
              onPressed: _openEditProfileSheet,
              icon: const Icon(Icons.edit_outlined, size: 15),
              label: Text(
                'Edit Profile',
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.primary, width: 1.1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// STEP 4: Personal Information Section
  Widget _buildPersonalInformation() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFEDEDED), width: 1.1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Personal Information',
            style: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 14),

          _buildInfoRow(
            icon: Icons.person_outline_rounded,
            label: 'Full Name',
            value: _fullName,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Divider(color: Color(0xFFEDEDED), height: 1),
          ),
          _buildInfoRow(
            icon: Icons.mail_outline_rounded,
            label: 'Email Address',
            value: _emailAddress,
          ),
          if (_emailAddress != 'Not added') ...[
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerRight,
              child: _emailVerified
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.verified_rounded,
                          size: 15,
                          color: Color(0xFF16A34A),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Verified',
                          style: GoogleFonts.poppins(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF16A34A),
                          ),
                        ),
                      ],
                    )
                  : InkWell(
                      key: const Key('verify_email_link'),
                      onTap: _verifyEmail,
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 3,
                        ),
                        child: Text(
                          'Not verified · Verify now',
                          style: GoogleFonts.poppins(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
            ),
          ],
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Divider(color: Color(0xFFEDEDED), height: 1),
          ),
          _buildInfoRow(
            icon: Icons.phone_outlined,
            label: 'Mobile Number',
            value: _mobileNumber,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    final bool isNotAdded = value == 'Not added';

    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.textSecondary),
        const SizedBox(width: 10),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 12.5,
              fontWeight: isNotAdded ? FontWeight.w500 : FontWeight.w700,
              color: isNotAdded ? AppColors.textMuted : AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        fontSize: 14.5,
        fontWeight: FontWeight.w800,
        color: AppColors.textPrimary,
      ),
    );
  }

  Widget _buildMenuCard({
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFEDEDED), width: 1.1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    subtitle,
                    style: GoogleFonts.poppins(
                      fontSize: 11.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 13,
              color: Color(0xFF9E9E9E),
            ),
          ],
        ),
      ),
    );
  }

  /// STEP 11: Logout Button
  Widget _buildLogoutButton() {
    return GestureDetector(
      onTap: _handleLogoutTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFFEF2F2),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFFCA5A5), width: 1.0),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.logout_rounded,
              color: Color(0xFFDC2626),
              size: 19,
            ),
            const SizedBox(width: 8),
            Text(
              'Log Out',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: const Color(0xFFDC2626),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// STEP 12: Fixed Bottom Navigation Bar (4 tabs, Profile Active)
  Widget _buildBottomNavigationBar() {
    return Container(
      height: 68,
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(
          top: BorderSide(color: Color(0xFFEDEDED), width: 1.0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavTab(0, Icons.home_rounded, 'Home'),
          _buildNavTab(1, Icons.explore_rounded, 'Explore'),
          _buildNavTab(2, Icons.bookmark_border_rounded, 'Bookings'),
          _buildNavTab(3, Icons.person_rounded, 'Profile'),
        ],
      ),
    );
  }

  Widget _buildNavTab(int index, IconData icon, String label) {
    final isSelected = index == 3;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _handleNavTap(index),
      child: PasswalaNavTab(icon: icon, label: label, isSelected: isSelected),
    );
  }
}
