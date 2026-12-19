import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import '../../../../core/widgets/app_text_scale.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../vendor_registration/data/models/vendor_registration_draft.dart';
import '../../data/models/vendor_appointment_draft.dart';
import '../../data/vendor_appointment_store.dart';
import '../widgets/appointment_empty_state.dart';
import '../widgets/appointment_summary_card.dart';
import '../widgets/vendor_appointment_card.dart';
import 'vendor_appointment_details_screen.dart';

/// SCREEN 51 – APPOINTMENT LIST
/// Central appointment management hub for service providers.
class VendorAppointmentsScreen extends StatefulWidget {
  final VendorRegistrationDraft? draft;

  const VendorAppointmentsScreen({super.key, this.draft});

  @override
  State<VendorAppointmentsScreen> createState() =>
      _VendorAppointmentsScreenState();
}

class _VendorAppointmentsScreenState extends State<VendorAppointmentsScreen> {
  final TextEditingController _searchController = TextEditingController();
  AppointmentStatus? _selectedStatusFilter;
  String _selectedCategoryFilter = 'All Categories';
  String _selectedDateFilter = 'All Dates';

  static const List<String> _dateFilters = [
    'All Dates',
    'Today',
    'Upcoming',
    'Past',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<VendorAppointmentDraft> get _filteredAppointments {
    final store = VendorAppointmentStore.instance;
    return store.appointments.where((apt) {
      // Status filter
      if (_selectedStatusFilter != null &&
          apt.status != _selectedStatusFilter) {
        return false;
      }

      // Search query
      final query = _searchController.text.trim().toLowerCase();
      if (query.isNotEmpty) {
        final matchesRef = apt.appointmentReference.toLowerCase().contains(
          query,
        );
        final matchesTitle = apt.serviceDetails.serviceTitle
            .toLowerCase()
            .contains(query);
        final matchesCustomer = apt.customerDetails.customerName
            .toLowerCase()
            .contains(query);
        if (!matchesRef && !matchesTitle && !matchesCustomer) return false;
      }

      // Category filter
      if (_selectedCategoryFilter != 'All Categories' &&
          apt.serviceDetails.categoryName != _selectedCategoryFilter) {
        return false;
      }

      // Date filter
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final aptDate = DateTime(
        apt.appointmentDate.year,
        apt.appointmentDate.month,
        apt.appointmentDate.day,
      );

      if (_selectedDateFilter == 'Today' && !aptDate.isAtSameMomentAs(today)) {
        return false;
      } else if (_selectedDateFilter == 'Upcoming' && aptDate.isBefore(today)) {
        return false;
      } else if (_selectedDateFilter == 'Past' && !aptDate.isBefore(today)) {
        return false;
      }

      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final store = VendorAppointmentStore.instance;
    final filtered = _filteredAppointments;

    // Collect available categories from actual records
    final categories = <String>{'All Categories'};
    for (final a in store.appointments) {
      categories.add(a.serviceDetails.categoryName);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Appointments',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
      ),
      body: AppBackground(
        showAmbientGlow: false,
        child: ResponsiveLayout(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Local Preview Banner
              // Notes like this are hidden on short screens / large fonts so the lists keep their room.
              Visibility(
                visible: !needsScroll(context, shorterThan: 720),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: VendorColors.surfaceSubtle,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: VendorColors.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.cloud_off_rounded,
                        size: 18,
                        color: VendorColors.secondaryText,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Bookings go live once your business is verified.',
                          style: GoogleFonts.poppins(
                            fontSize: 11.5,
                            color: VendorColors.secondaryText,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Summary Metrics Grid (derived strictly from honest local records)
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                mainAxisExtent: tileHeight(context, 112),
                children: [
                  AppointmentSummaryCard(
                    title: 'Total Bookings',
                    count: store.totalCount,
                    subtitle: 'Local appointment records',
                    icon: Icons.calendar_month_outlined,
                  ),
                  AppointmentSummaryCard(
                    title: 'Pending Requests',
                    count: store.pendingCount,
                    subtitle: 'Awaiting vendor action',
                    icon: Icons.hourglass_top_rounded,
                    accentColor: const Color(0xFFD97706),
                  ),
                  AppointmentSummaryCard(
                    title: 'Confirmed',
                    count: store.confirmedCount,
                    subtitle: 'Scheduled appointments',
                    icon: Icons.event_available_rounded,
                    accentColor: const Color(0xFFFF6B00),
                  ),
                  AppointmentSummaryCard(
                    title: 'Completed',
                    count: store.completedCount,
                    subtitle: 'Finished service visits',
                    icon: Icons.check_circle_outline_rounded,
                    accentColor: const Color(0xFF059669),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Search Bar
              TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Search by reference, service, or customer...',
                  prefixIcon: const Icon(Icons.search_rounded, size: 20),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: VendorColors.border),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                ),
                style: GoogleFonts.poppins(fontSize: 13),
              ),

              const SizedBox(height: 10),

              // Filters Row
              Row(
                children: [
                  // Date filter dropdown
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: VendorColors.border),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedDateFilter,
                          isExpanded: true,
                          icon: const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 18,
                          ),
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: VendorColors.primaryText,
                          ),
                          items: _dateFilters.map((df) {
                            return DropdownMenuItem<String>(
                              value: df,
                              child: Text(df),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _selectedDateFilter = val);
                            }
                          },
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Category filter dropdown
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: VendorColors.border),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: categories.contains(_selectedCategoryFilter)
                              ? _selectedCategoryFilter
                              : 'All Categories',
                          isExpanded: true,
                          icon: const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 18,
                          ),
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: VendorColors.primaryText,
                          ),
                          items: categories.map((cat) {
                            return DropdownMenuItem<String>(
                              value: cat,
                              child: Text(cat, overflow: TextOverflow.ellipsis),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _selectedCategoryFilter = val);
                            }
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // Status Filter Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        label: const Text('All Statuses'),
                        selected: _selectedStatusFilter == null,
                        selectedColor: VendorColors.lightOrange,
                        backgroundColor: Colors.white,
                        side: BorderSide(
                          color: _selectedStatusFilter == null
                              ? VendorColors.primaryOrange
                              : VendorColors.border,
                        ),
                        labelStyle: GoogleFonts.poppins(
                          fontSize: 11.5,
                          fontWeight: _selectedStatusFilter == null
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: _selectedStatusFilter == null
                              ? VendorColors.primaryOrange
                              : VendorColors.secondaryText,
                        ),
                        onSelected: (val) {
                          if (val) setState(() => _selectedStatusFilter = null);
                        },
                      ),
                    ),
                    ...AppointmentStatus.values.map((status) {
                      final isSelected = _selectedStatusFilter == status;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text(status.label),
                          selected: isSelected,
                          selectedColor: status.color.withValues(alpha: 0.15),
                          backgroundColor: Colors.white,
                          side: BorderSide(
                            color: isSelected
                                ? status.color
                                : VendorColors.border,
                          ),
                          labelStyle: GoogleFonts.poppins(
                            fontSize: 11.5,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isSelected
                                ? status.color
                                : VendorColors.secondaryText,
                          ),
                          onSelected: (val) {
                            setState(() {
                              _selectedStatusFilter = val ? status : null;
                            });
                          },
                        ),
                      );
                    }),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Appointments List or Empty State
              Expanded(
                child: filtered.isEmpty
                    ? const SingleChildScrollView(
                        child: AppointmentEmptyState(
                          title: 'No Appointments Found',
                          message:
                              'No local appointment records match your criteria. Real customer appointments will appear automatically after business verification.',
                        ),
                      )
                    : ListView.separated(
                        itemCount: filtered.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final apt = filtered[index];
                          return VendorAppointmentCard(
                            appointment: apt,
                            onTap: () {
                              Navigator.of(context)
                                  .push(
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          VendorAppointmentDetailsScreen(
                                            appointmentId: apt.id,
                                            draft: widget.draft,
                                          ),
                                    ),
                                  )
                                  .then((_) => setState(() {}));
                            },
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
