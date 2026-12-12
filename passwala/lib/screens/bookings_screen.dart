import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../constants/category_style.dart';
import '../widgets/passwala_nav_tab.dart';
import '../models/order_invoice_model.dart';
import '../models/service_appointment_model.dart';
import '../services/api_service.dart';
import '../utils/format.dart';
import 'explore_screen.dart';
import 'home_screen.dart';
import 'order_invoice_screen.dart';
import 'profile_screen.dart';
import 'service_appointment_management_screen.dart';

/// Passwala – Screen 11: Bookings Screen
///
/// Features:
/// 1. Header Section:
///    - Title: "My Bookings"
///    - Subtitle: "Manage all your bookings in one place."
///    - Passwala 3D P Logo Mark
/// 2. Booking Overview Summary:
///    - 4 metrics: Upcoming (Orange), Ongoing (Blue), Completed (Green), Cancelled (Red)
///    - Dynamic counts reflecting the real data model (neutral empty counts)
///    - Tapping an overview card switches the active filter tab
/// 3. Booking Filter Tabs:
///    - All (default), Upcoming, Ongoing, Completed, Cancelled
///    - Smooth local state filtering
/// 4. Reusable Booking Model & Card:
///    - Supports 6 categories: Near Shops, Services, Ride, Connect, Shows & Movies, Events
///    - Reference ID, category icon, title, date, time, location, status badge
///    - Reusable data architecture ready for backend API records
/// 5. Status Indicators:
///    - Upcoming: Orange (#FF6B00)
///    - Ongoing: Blue (#2563EB)
///    - Completed: Green (#16A34A)
///    - Cancelled: Red (#DC2626)
/// 6. Premium Empty State:
///    - Custom vector calendar/ticket illustration
///    - "No Bookings Yet" + description
///    - "Explore Services" button routing to ExploreScreen
///    - Context-aware filter messages when filtered lists are empty
/// 7. Booking Details Interaction:
///    - Modal bottom sheet displaying verified record metadata
///    - Safe read-only details without fake cancellation/refund actions
/// 8. Fixed Bottom Navigation:
///    - 4 tabs: Home, Explore, Bookings (Active), Profile
///    - Seamless routing to Home and Explore without duplicate bars
/// 9. Responsive & Desktop Support:
///    - SafeArea, ClampingScrollPhysics, centered mock frame on > 600px screens

enum BookingCategoryType {
  nearShops,
  services,
  ride,
  connect,
  showsAndMovies,
  events,
}

enum BookingStatus { upcoming, ongoing, completed, cancelled }

class BookingItem {
  final String id;
  final String title;
  final BookingCategoryType category;
  final BookingStatus status;
  final String date;
  final String time;
  final String location;
  final String? note;
  final String? serverId; // booking id on the Passwala server
  final String? total;
  final bool canCancel;

  const BookingItem({
    required this.id,
    required this.title,
    required this.category,
    required this.status,
    required this.date,
    required this.time,
    required this.location,
    this.note,
    this.serverId,
    this.total,
    this.canCancel = false,
  });

  /// Builds a card from a booking returned by GET /api/app/bookings.
  factory BookingItem.fromServer(Map<String, dynamic> b) {
    final kind = b['kind'];
    final shop = b['shop'] as Map<String, dynamic>?;
    final service = b['service'] as Map<String, dynamic>?;
    final event = b['event'] as Map<String, dynamic>?;
    final address = b['address'] as Map<String, dynamic>?;

    final when = Fmt.parse(
      kind == 'shop_order' ? b['created_at'] : b['scheduled_at'],
    );
    final status = switch (b['status']) {
      'in_progress' => BookingStatus.ongoing,
      'completed' => BookingStatus.completed,
      'cancelled' => BookingStatus.cancelled,
      _ => BookingStatus.upcoming,
    };
    final Object? titleValue = switch (kind) {
      'shop_order' => shop?['name'],
      'service' => service?['name'],
      _ => event?['title'],
    };
    final Object? placeValue = switch (kind) {
      'event' => event?['venue'],
      _ => address?['full_address'] ?? shop?['address'],
    };
    final started =
        kind != 'shop_order' && when != null && when.isBefore(DateTime.now());

    return BookingItem(
      id: b['reference']?.toString() ?? '',
      serverId: b['id']?.toString(),
      title: titleValue?.toString() ?? 'Booking',
      category: kind == 'shop_order'
          ? BookingCategoryType.nearShops
          : kind == 'service'
          ? BookingCategoryType.services
          : BookingCategoryType.events,
      status: status,
      date: Fmt.date(when),
      time: Fmt.time(when),
      location: placeValue?.toString() ?? '-',
      note: kind == 'event'
          ? '${b['quantity']} ticket(s)'
          : b['notes']?.toString(),
      total: Fmt.rupees(b['total']),
      canCancel:
          (b['status'] == 'pending' || b['status'] == 'confirmed') && !started,
    );
  }

  String get categoryName {
    switch (category) {
      case BookingCategoryType.nearShops:
        return 'Near Shops';
      case BookingCategoryType.services:
        return 'Services';
      case BookingCategoryType.ride:
        return 'Ride';
      case BookingCategoryType.connect:
        return 'Connect';
      case BookingCategoryType.showsAndMovies:
        return 'Shows & Movies';
      case BookingCategoryType.events:
        return 'Events';
    }
  }

  // Each kind of booking has its own icon and colour (see CategoryStyle).
  CategoryStyle get _style {
    switch (category) {
      case BookingCategoryType.nearShops:
        return CategoryStyle.of('order');
      case BookingCategoryType.services:
        return CategoryStyle.of('service');
      case BookingCategoryType.ride:
        return CategoryStyle.of('ride');
      case BookingCategoryType.connect:
        return CategoryStyle.of('community');
      case BookingCategoryType.showsAndMovies:
        return CategoryStyle.of('movie');
      case BookingCategoryType.events:
        return CategoryStyle.of('event');
    }
  }

  IconData get categoryIcon => _style.icon;

  Color get categoryColor => _style.color;

  String get statusLabel {
    switch (status) {
      case BookingStatus.upcoming:
        return 'Upcoming';
      case BookingStatus.ongoing:
        return 'Ongoing';
      case BookingStatus.completed:
        return 'Completed';
      case BookingStatus.cancelled:
        return 'Cancelled';
    }
  }

  Color get statusColor {
    switch (status) {
      case BookingStatus.upcoming:
        return const Color(0xFFFF6B00);
      case BookingStatus.ongoing:
        return const Color(0xFFB45309);
      case BookingStatus.completed:
        return const Color(0xFF16A34A);
      case BookingStatus.cancelled:
        return const Color(0xFFDC2626);
    }
  }

  Color get statusBgColor {
    switch (status) {
      case BookingStatus.upcoming:
        return const Color(0xFFFFF1E6);
      case BookingStatus.ongoing:
        return const Color(0xFFFEF3C7);
      case BookingStatus.completed:
        return const Color(0xFFF0FDF4);
      case BookingStatus.cancelled:
        return const Color(0xFFFEF2F2);
    }
  }
}

class BookingsScreen extends StatefulWidget {
  final VoidCallback? onHomeTap;
  final VoidCallback? onExploreTap;

  const BookingsScreen({super.key, this.onHomeTap, this.onExploreTap});

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  // Filter tabs: 0: All, 1: Upcoming, 2: Ongoing, 3: Completed, 4: Cancelled
  int _selectedFilterIndex = 0;
  int _selectedNavIndex = 2; // Bookings tab is index 2

  final List<String> _filters = const [
    'All',
    'Upcoming',
    'Ongoing',
    'Completed',
    'Cancelled',
  ];

  static const List<IconData> _filterIcons = [
    Icons.apps_rounded,
    Icons.upcoming_rounded,
    Icons.timelapse_rounded,
    Icons.task_alt_rounded,
    Icons.event_busy_rounded,
  ];

  static const List<Color> _filterColors = [
    AppColors.primary,
    Color(0xFF2563EB),
    Color(0xFFD97706),
    Color(0xFF16A34A),
    Color(0xFFDC2626),
  ];

  // Bookings from the Passwala server (empty until loaded).
  List<BookingItem> _bookings = const [];
  bool _isLoading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  Future<void> _loadBookings() async {
    final api = ApiService();
    if (!await api.hasServerSession()) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }
    final r = await api.getBookings();
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _loadError = r.ok ? null : r.error;
      if (r.ok) {
        _bookings = (r.data['bookings'] as List? ?? [])
            .map((b) => BookingItem.fromServer(Map<String, dynamic>.from(b)))
            .toList();
      }
    });
  }

  Future<void> _cancelBooking(BookingItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dCtx) => AlertDialog(
        title: Text(
          'Cancel booking?',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
        content: Text(
          'Cancel ${item.title} (${item.id})? Wallet payments are refunded.',
          style: GoogleFonts.poppins(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dCtx).pop(false),
            child: const Text('Keep'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dCtx).pop(true),
            child: const Text(
              'Cancel booking',
              style: TextStyle(color: Color(0xFFDC2626)),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final r = await ApiService().cancelBooking(item.serverId!);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: r.ok ? AppColors.textPrimary : AppColors.error,
        content: Text(
          r.ok ? 'Booking cancelled.' : (r.error ?? 'Could not cancel.'),
          style: GoogleFonts.poppins(color: Colors.white),
        ),
      ),
    );
    if (r.ok) _loadBookings();
  }

  List<BookingItem> get _filteredBookings {
    if (_selectedFilterIndex == 0) return _bookings;
    final targetStatus = BookingStatus.values[_selectedFilterIndex - 1];
    return _bookings.where((b) => b.status == targetStatus).toList();
  }

  int _countByStatus(BookingStatus status) {
    return _bookings.where((b) => b.status == status).length;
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

  void _handleNavTap(int index) {
    if (index == 0) {
      _navigateToHome();
      return;
    }
    if (index == 1) {
      _navigateToExplore();
      return;
    }
    if (index == 3) {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              const ProfileScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) =>
              FadeTransition(opacity: animation, child: child),
          transitionDuration: const Duration(milliseconds: 200),
        ),
      );
      return;
    }
    setState(() => _selectedNavIndex = index);
  }

  void _openBookingDetails(BookingItem item) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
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

              // Category & Status Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: item.categoryColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          item.categoryIcon,
                          color: item.categoryColor,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        item.categoryName,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: item.statusBgColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      item.statusLabel,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: item.statusColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              Text(
                item.title,
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Reference ID: ${item.id}',
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              const Divider(color: Color(0xFFEDEDED), height: 1),
              const SizedBox(height: 16),

              // Date & Time
              Row(
                children: [
                  const Icon(
                    Icons.calendar_today_rounded,
                    size: 16,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    item.date,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Icon(
                    Icons.access_time_rounded,
                    size: 16,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    item.time,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Location
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.location_on_rounded,
                    size: 16,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item.location,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFAFAFA),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFEDEDED)),
                ),
                child: Text(
                  item.serverId == null
                      ? 'Booking details are read-only.'
                      : 'Booking ID ${item.id}  •  Total ${item.total ?? '-'}\n'
                            '${item.canCancel ? 'You can cancel this booking before it starts.' : 'This booking can no longer be changed.'}',
                  style: GoogleFonts.poppins(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ),

              if (item.category == BookingCategoryType.nearShops) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => OrderInvoiceScreen(
                            invoice: OrderInvoiceModel(
                              orderReference: item.id,
                              shopName: item.title,
                              shopAddress: item.location,
                              items: const [],
                              paymentStatus:
                                  item.status == BookingStatus.completed
                                  ? 'Paid'
                                  : 'Pending',
                            ),
                          ),
                        ),
                      );
                    },
                    icon: const Icon(
                      Icons.receipt_long_outlined,
                      size: 18,
                      color: AppColors.primary,
                    ),
                    label: Text(
                      'View Order Details & Tax Invoice',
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
                    ),
                  ),
                ),
              ],
              if (item.category == BookingCategoryType.services) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ServiceAppointmentManagementScreen(
                            initialAppointments: [
                              ServiceAppointmentModel(
                                id: item.id,
                                serviceName: item.title,
                                serviceCategory: 'Home Service',
                                providerName: 'Assigned Partner Pro',
                                appointmentDate: DateTime.now(),
                                appointmentTime: item.time,
                                location: item.location,
                                status: item.status == BookingStatus.completed
                                    ? 'Completed'
                                    : item.status == BookingStatus.cancelled
                                    ? 'Cancelled'
                                    : 'Upcoming',
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    icon: const Icon(
                      Icons.calendar_month_outlined,
                      size: 18,
                      color: AppColors.primary,
                    ),
                    label: Text(
                      'Manage Appointment & Reschedule',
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
                    ),
                  ),
                ),
              ],

              if (item.canCancel && item.serverId != null) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      _cancelBooking(item);
                    },
                    icon: const Icon(
                      Icons.cancel_outlined,
                      size: 18,
                      color: Color(0xFFDC2626),
                    ),
                    label: Text(
                      'Cancel Booking',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFDC2626),
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFFFCA5A5)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(ctx).pop(),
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

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final isDesktop = mediaQuery.size.width > 600;

    Widget content;
    if (_selectedNavIndex == 2) {
      content = _buildBookingsTab();
    } else {
      content = _buildPlaceholderTab(_selectedNavIndex);
    }

    Widget body = Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(child: content),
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

  Widget _buildBookingsTab() {
    final list = _filteredBookings;

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _loadBookings,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: ClampingScrollPhysics(),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),

            // STEP 3: Header Section
            _buildTopHeader(),

            const SizedBox(height: 18),

            // STEP 4: Booking Summary (Booking Overview)
            _buildBookingOverview(),

            const SizedBox(height: 20),

            // STEP 5: Booking Filter Tabs
            _buildFilterTabs(),

            const SizedBox(height: 18),

            // STEP 6, 7 & 8: Booking Cards List or Empty State
            if (_loadError != null) ...[
              _buildLoadError(),
              const SizedBox(height: 12),
            ],
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
              )
            else if (list.isEmpty)
              _buildEmptyState()
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: list.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 12),
                itemBuilder: (context, index) => _buildBookingCard(list[index]),
              ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildTopHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Image.asset(
          'assets/images/passwala_p_logo.png',
          width: 38,
          height: 42,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) => Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Center(
              child: Text(
                'P',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 20,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'My Bookings',
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Manage all your bookings in one place.',
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// STEP 4: Booking Overview (4 Summary Metric Cards)
  Widget _buildBookingOverview() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Booking Overview',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
            letterSpacing: -0.2,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildOverviewCard(
                label: 'Upcoming',
                count: _countByStatus(BookingStatus.upcoming),
                icon: Icons.upcoming_rounded,
                color: const Color(0xFF2563EB),
                bgColor: const Color(0xFFEFF6FF),
                filterIndex: 1,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildOverviewCard(
                label: 'Ongoing',
                count: _countByStatus(BookingStatus.ongoing),
                icon: Icons.timelapse_rounded,
                color: const Color(0xFFD97706),
                bgColor: const Color(0xFFFFFBEB),
                filterIndex: 2,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildOverviewCard(
                label: 'Completed',
                count: _countByStatus(BookingStatus.completed),
                icon: Icons.task_alt_rounded,
                color: const Color(0xFF16A34A),
                bgColor: const Color(0xFFF0FDF4),
                filterIndex: 3,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildOverviewCard(
                label: 'Cancelled',
                count: _countByStatus(BookingStatus.cancelled),
                icon: Icons.event_busy_rounded,
                color: const Color(0xFFDC2626),
                bgColor: const Color(0xFFFEF2F2),
                filterIndex: 4,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildOverviewCard({
    required String label,
    required int count,
    required IconData icon,
    required Color color,
    required Color bgColor,
    required int filterIndex,
  }) {
    final isSelected = _selectedFilterIndex == filterIndex;

    return GestureDetector(
      onTap: () => setState(() => _selectedFilterIndex = filterIndex),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? color : const Color(0xFFEDEDED),
            width: isSelected ? 1.5 : 1.1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
              child: Icon(icon, color: color, size: 17),
            ),
            const SizedBox(height: 8),
            Text(
              '$count',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// STEP 5: Booking Filter Tabs
  Widget _buildFilterTabs() {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: _filters.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final isSelected = _selectedFilterIndex == index;

          return GestureDetector(
            onTap: () => setState(() => _selectedFilterIndex = index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : const Color(0xFFFAFAFA),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected
                      ? AppColors.primary
                      : const Color(0xFFEDEDED),
                  width: 1.0,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.25),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _filterIcons[index],
                    size: 15,
                    color: isSelected ? Colors.white : _filterColors[index],
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _filters[index],
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: isSelected ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// STEP 6 & 7: Reusable Booking Card
  Widget _buildBookingCard(BookingItem item) {
    return GestureDetector(
      onTap: () => _openBookingDetails(item),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFEDEDED), width: 1.1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Category + Status Badge
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: item.categoryColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    item.categoryIcon,
                    color: item.categoryColor,
                    size: 17,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  item.categoryName,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: item.statusBgColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    item.statusLabel,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: item.statusColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Title & ID
            Text(
              item.title,
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'ID: ${item.id}',
              style: GoogleFonts.poppins(
                fontSize: 11,
                color: AppColors.textMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),

            // Date, Time & Action
            Row(
              children: [
                const Icon(
                  Icons.calendar_today_rounded,
                  size: 13,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 4),
                Text(
                  item.date,
                  style: GoogleFonts.poppins(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 10),
                const Icon(
                  Icons.access_time_rounded,
                  size: 13,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 4),
                Text(
                  item.time,
                  style: GoogleFonts.poppins(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                Text(
                  'Details',
                  style: GoogleFonts.poppins(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 2),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 10,
                  color: AppColors.primary,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// STEP 8: Premium Empty State
  Widget _buildLoadError() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFCA5A5)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.wifi_off_rounded,
            color: Color(0xFFDC2626),
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _loadError!,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: const Color(0xFFB91C1C),
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              setState(() => _isLoading = true);
              _loadBookings();
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    final currentFilter = _filters[_selectedFilterIndex];
    final String emptyTitle = _selectedFilterIndex == 0
        ? 'No Bookings Yet'
        : 'No $currentFilter Bookings';
    final String emptySubtitle = _selectedFilterIndex == 0
        ? 'Your bookings will appear here once you book a service, event or experience.'
        : 'You do not have any $currentFilter bookings at the moment.';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 36),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFEDEDED), width: 1.1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Custom Vector Calendar Illustration
          SizedBox(
            width: 110,
            height: 100,
            child: CustomPaint(painter: _BookingVectorIllustrationPainter()),
          ),
          const SizedBox(height: 20),

          Text(
            emptyTitle,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            emptySubtitle,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 22),

          SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              onPressed: _navigateToExplore,
              icon: const Icon(Icons.travel_explore_rounded, size: 18),
              label: Text(
                'Explore Services',
                style: GoogleFonts.poppins(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 22),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// STEP 10: Fixed Bottom Navigation Bar (4 tabs, Bookings active)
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
          _buildNavTab(3, Icons.person_outline_rounded, 'Profile'),
        ],
      ),
    );
  }

  Widget _buildNavTab(int index, IconData icon, String label) {
    final isSelected = _selectedNavIndex == index;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _handleNavTap(index),
      child: PasswalaNavTab(icon: icon, label: label, isSelected: isSelected),
    );
  }

  /// Placeholder View for Profile Tab (Index 3)
  Widget _buildPlaceholderTab(int index) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 74,
              height: 74,
              decoration: const BoxDecoration(
                color: AppColors.lightOrange,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.person_rounded,
                size: 36,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'My Profile',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Manage your Passwala account details, saved addresses, preferences and security.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 13.5,
                color: AppColors.textSecondary,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => setState(() => _selectedNavIndex = 2),
              icon: const Icon(Icons.arrow_back_rounded, size: 16),
              label: Text(
                'Back to Bookings',
                style: GoogleFonts.poppins(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Custom Vector Calendar & Ticket Illustration for Empty State
class _BookingVectorIllustrationPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w / 2, h / 2);

    // 1. Ambient warm circular glow
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.lightOrange.withValues(alpha: 0.90),
          AppColors.lightOrange.withValues(alpha: 0.20),
          Colors.white.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: 48))
      ..isAntiAlias = true;

    canvas.drawCircle(center, 48, glowPaint);

    // 2. Calendar Back Plate
    final calRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(center.dx, center.dy + 4),
        width: 62,
        height: 60,
      ),
      const Radius.circular(14),
    );

    // Subtle drop shadow
    canvas.drawRRect(
      calRect.shift(const Offset(0, 4)),
      Paint()
        ..color = AppColors.primary.withValues(alpha: 0.12)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );

    // White surface fill
    canvas.drawRRect(calRect, Paint()..color = Colors.white);
    // Border
    canvas.drawRRect(
      calRect,
      Paint()
        ..color = const Color(0xFFEDEDED)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    // 3. Orange Calendar Header Bar
    final headerPath = Path();
    headerPath.moveTo(center.dx - 31, center.dy - 12);
    headerPath.lineTo(center.dx + 31, center.dy - 12);
    headerPath.lineTo(center.dx + 31, center.dy - 26);
    headerPath.quadraticBezierTo(
      center.dx + 31,
      center.dy - 30,
      center.dx + 27,
      center.dy - 30,
    );
    headerPath.lineTo(center.dx - 27, center.dy - 30);
    headerPath.quadraticBezierTo(
      center.dx - 31,
      center.dy - 30,
      center.dx - 31,
      center.dy - 26,
    );
    headerPath.close();

    final headerGradient = const LinearGradient(
      colors: [Color(0xFFFF7A00), Color(0xFFFF5200)],
    ).createShader(Rect.fromLTWH(center.dx - 31, center.dy - 30, 62, 18));

    canvas.drawPath(headerPath, Paint()..shader = headerGradient);

    // 4. Calendar Hanging Rings
    _drawRing(canvas, Offset(center.dx - 14, center.dy - 26));
    _drawRing(canvas, Offset(center.dx + 14, center.dy - 26));

    // 5. Stylized Ticket Badge overlaying bottom right
    final badgeCenter = Offset(center.dx + 16, center.dy + 18);
    canvas.drawCircle(badgeCenter, 14, Paint()..color = AppColors.primary);
    canvas.drawCircle(
      badgeCenter,
      14,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // Checkmark inside badge
    final checkPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final checkPath = Path();
    checkPath.moveTo(badgeCenter.dx - 4.5, badgeCenter.dy);
    checkPath.lineTo(badgeCenter.dx - 1, badgeCenter.dy + 3.5);
    checkPath.lineTo(badgeCenter.dx + 5, badgeCenter.dy - 3.5);
    canvas.drawPath(checkPath, checkPaint);

    // 6. Calendar Interior Grid Dots
    final dotPaint = Paint()
      ..color = const Color(0xFFD4D4D4)
      ..style = PaintingStyle.fill;

    for (int r = 0; r < 2; r++) {
      for (int c = 0; c < 3; c++) {
        final dotX = center.dx - 16 + (c * 10);
        final dotY = center.dy - 2 + (r * 10);
        canvas.drawCircle(Offset(dotX, dotY), 1.8, dotPaint);
      }
    }
  }

  void _drawRing(Canvas canvas, Offset top) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: top, width: 3.5, height: 7),
        const Radius.circular(1.8),
      ),
      Paint()..color = const Color(0xFF6B6B6B),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
