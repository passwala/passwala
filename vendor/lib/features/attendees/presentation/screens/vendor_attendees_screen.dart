import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import '../../../../core/widgets/app_text_scale.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../events/data/vendor_event_store.dart';
import '../../data/models/vendor_attendee.dart';
import '../../data/vendor_attendee_store.dart';
import '../widgets/attendee_card.dart';
import '../widgets/attendee_empty_state.dart';
import 'vendor_attendee_checkin_screen.dart';
import 'vendor_attendee_details_screen.dart';

/// SCREEN 64 – ATTENDEE LIST
/// Centralized attendee registry and gate entry list for event organizers.
class VendorAttendeesScreen extends StatefulWidget {
  final String? initialEventId;

  const VendorAttendeesScreen({super.key, this.initialEventId});

  @override
  State<VendorAttendeesScreen> createState() => _VendorAttendeesScreenState();
}

class _VendorAttendeesScreenState extends State<VendorAttendeesScreen> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedEventId;
  AttendeeCheckInStatus? _selectedStatusFilter;

  @override
  void initState() {
    super.initState();
    _selectedEventId = widget.initialEventId;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<VendorAttendee> get _filteredAttendees {
    final store = VendorAttendeeStore.instance;
    return store.attendees.where((a) {
      if (_selectedEventId != null && a.eventId != _selectedEventId) {
        return false;
      }

      if (_selectedStatusFilter != null &&
          a.checkInStatus != _selectedStatusFilter) {
        return false;
      }

      final query = _searchController.text.trim().toLowerCase();
      if (query.isNotEmpty) {
        final matchesName = a.attendeeName.toLowerCase().contains(query);
        final matchesPass = a.passNumber.toLowerCase().contains(query);
        final matchesOrder = a.orderReference.toLowerCase().contains(query);
        if (!matchesName && !matchesPass && !matchesOrder) return false;
      }

      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final store = VendorAttendeeStore.instance;
    final events = VendorEventStore.instance.events;
    final filtered = _filteredAttendees;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Attendees',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner_rounded, size: 22),
            tooltip: 'Check-in Gate',
            onPressed: () {
              Navigator.of(context)
                  .push(
                    MaterialPageRoute(
                      builder: (context) => VendorAttendeeCheckinScreen(
                        initialEventId: _selectedEventId,
                      ),
                    ),
                  )
                  .then((_) => setState(() {}));
            },
          ),
          const SizedBox(width: 8),
        ],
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
                        Icons.shield_outlined,
                        size: 16,
                        color: VendorColors.secondaryText,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Attendee Registry • Records reflect verified ticket holders. Real-time scanning activates on event launch.',
                          style: GoogleFonts.poppins(
                            fontSize: 11.5,
                            color: VendorColors.secondaryText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // Summary Metrics (Honest counts from local data)
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                mainAxisExtent: tileHeight(context, 112),
                children: [
                  _buildSummaryTile(
                    title: 'Total Passes',
                    count: store.totalAttendeesCount,
                    subtitle: 'Allocated entry passes',
                    icon: Icons.groups_outlined,
                    color: VendorColors.primaryOrange,
                  ),
                  _buildSummaryTile(
                    title: 'Checked In',
                    count: store.checkedInCount,
                    subtitle: 'Admitted to venue',
                    icon: Icons.check_circle_rounded,
                    color: const Color(0xFF059669),
                  ),
                  _buildSummaryTile(
                    title: 'Not Checked In',
                    count: store.notCheckedInCount,
                    subtitle: 'Awaiting venue arrival',
                    icon: Icons.radio_button_unchecked_rounded,
                    color: const Color(0xFFD97706),
                  ),
                  _buildSummaryTile(
                    title: 'Cancelled Passes',
                    count: store.cancelledCount,
                    subtitle: 'Voided admissions',
                    icon: Icons.block_rounded,
                    color: const Color(0xFF6B7280),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // Event Selector Dropdown
              if (events.isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: VendorColors.border),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String?>(
                      value: _selectedEventId,
                      isExpanded: true,
                      hint: Text(
                        'All Events (${events.length})',
                        style: GoogleFonts.poppins(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      items: [
                        DropdownMenuItem<String?>(
                          value: null,
                          child: Text(
                            'All Events',
                            style: GoogleFonts.poppins(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        ...events.map((e) {
                          return DropdownMenuItem<String?>(
                            value: e.id,
                            child: Text(
                              e.title,
                              style: GoogleFonts.poppins(fontSize: 12.5),
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }),
                      ],
                      onChanged: (val) {
                        setState(() => _selectedEventId = val);
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],

              // Search Bar
              TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Search attendee name, pass # or order ref...',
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

              // Status Filter Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        label: const Text('All Attendees'),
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
                    ...AttendeeCheckInStatus.values.map((status) {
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

              // Attendees List or Empty State
              Expanded(
                child: filtered.isEmpty
                    ? const SingleChildScrollView(child: AttendeeEmptyState())
                    : ListView.separated(
                        itemCount: filtered.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final attendee = filtered[index];
                          return AttendeeCard(
                            attendee: attendee,
                            onTap: () {
                              Navigator.of(context)
                                  .push(
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          VendorAttendeeDetailsScreen(
                                            attendeeId: attendee.id,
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

  Widget _buildSummaryTile({
    required String title,
    required int count,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: VendorColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: VendorColors.secondaryText,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 14, color: color),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            count.toString(),
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: VendorColors.primaryText,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 10.5,
              color: VendorColors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }
}
