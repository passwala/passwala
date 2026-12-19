import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../vendor_registration/data/models/vendor_registration_draft.dart';
import '../../data/models/vendor_service_draft.dart';
import '../../data/models/vendor_service_schedule.dart';
import '../../data/vendor_service_store.dart';

/// SCREEN 50 – SERVICE AVAILABILITY & WORKING SCHEDULE
/// Configures weekly service slots, appointment advance notice, and coverage options.
class VendorServiceAvailabilityScreen extends StatefulWidget {
  final VendorRegistrationDraft? draft;

  const VendorServiceAvailabilityScreen({super.key, this.draft});

  @override
  State<VendorServiceAvailabilityScreen> createState() =>
      _VendorServiceAvailabilityScreenState();
}

class _VendorServiceAvailabilityScreenState
    extends State<VendorServiceAvailabilityScreen> {
  final _formKey = GlobalKey<FormState>();

  late List<ServiceDaySchedule> _weeklySchedule;
  late bool _acceptInquiries;
  late ServiceLocationType _locationPreference;

  final TextEditingController _serviceAreaController = TextEditingController();
  final TextEditingController _advanceNoticeController =
      TextEditingController();
  final TextEditingController _maxDailyCapacityController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    final store = VendorServiceStore.instance;
    _weeklySchedule = store.weeklySchedule.map((d) => d.copyWith()).toList();

    final prefs = store.availabilityPreferences;
    _acceptInquiries = prefs.acceptInquiries;
    _locationPreference = prefs.locationPreference;

    _serviceAreaController.text =
        prefs.serviceAreaReference ??
        (widget.draft?.city.isNotEmpty == true
            ? 'Within ${widget.draft!.serviceRadiusKm} km of ${widget.draft!.city}'
            : 'Within 15 km of service base');
    _advanceNoticeController.text = (prefs.advanceNoticeHours ?? 2).toString();
    _maxDailyCapacityController.text = (prefs.maxDailyCapacity ?? 6).toString();
  }

  @override
  void dispose() {
    _serviceAreaController.dispose();
    _advanceNoticeController.dispose();
    _maxDailyCapacityController.dispose();
    super.dispose();
  }

  TimeOfDay _parseTimeOfDay(String timeStr) {
    try {
      final parts = timeStr.trim().split(' ');
      final hm = parts[0].split(':');
      int hour = int.parse(hm[0]);
      final int minute = int.parse(hm[1]);
      final isPM = parts.length > 1 && parts[1].toUpperCase() == 'PM';
      if (isPM && hour < 12) hour += 12;
      if (!isPM && hour == 12) hour = 0;
      return TimeOfDay(hour: hour, minute: minute);
    } catch (_) {
      return const TimeOfDay(hour: 9, minute: 0);
    }
  }

  String _formatTimeOfDay(TimeOfDay tod) {
    final hour = tod.hourOfPeriod == 0 ? 12 : tod.hourOfPeriod;
    final minute = tod.minute.toString().padLeft(2, '0');
    final period = tod.period == DayPeriod.am ? 'AM' : 'PM';
    final hourStr = hour.toString().padLeft(2, '0');
    return '$hourStr:$minute $period';
  }

  bool _isDayTimeOrderInvalid(ServiceDaySchedule day) {
    if (!day.isOpen) return false;
    final op = _parseTimeOfDay(day.openingTime);
    final cl = _parseTimeOfDay(day.closingTime);
    final opMin = op.hour * 60 + op.minute;
    final clMin = cl.hour * 60 + cl.minute;
    return opMin >= clMin;
  }

  bool get _hasAnyTimeOrderError {
    return _weeklySchedule.any((day) => _isDayTimeOrderInvalid(day));
  }

  Future<void> _pickTime({required int index, required bool isOpening}) async {
    final day = _weeklySchedule[index];
    final currentTimeStr = isOpening ? day.openingTime : day.closingTime;
    final initialTime = _parseTimeOfDay(currentTimeStr);

    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: initialTime,
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: VendorColors.primaryOrange,
              onPrimary: Colors.white,
              onSurface: VendorColors.primaryText,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      final formatted = _formatTimeOfDay(picked);
      setState(() {
        _weeklySchedule[index] = isOpening
            ? day.copyWith(openingTime: formatted)
            : day.copyWith(closingTime: formatted);
      });
    }
  }

  void _copyMondayHoursToAllOpenDays() {
    if (_weeklySchedule.isEmpty) return;
    final monday = _weeklySchedule.firstWhere(
      (d) => d.dayName.toLowerCase() == 'monday',
      orElse: () => _weeklySchedule.first,
    );

    setState(() {
      _weeklySchedule = _weeklySchedule.map((day) {
        if (day.isOpen) {
          return day.copyWith(
            openingTime: monday.openingTime,
            closingTime: monday.closingTime,
          );
        }
        return day;
      }).toList();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Monday hours (${monday.openingTime} – ${monday.closingTime}) copied to all open days.',
          style: GoogleFonts.poppins(color: Colors.white),
        ),
        backgroundColor: VendorColors.primaryOrange,
      ),
    );
  }

  void _markWeekendAsClosed() {
    setState(() {
      _weeklySchedule = _weeklySchedule.map((day) {
        final name = day.dayName.toLowerCase();
        if (name == 'saturday' || name == 'sunday') {
          return day.copyWith(isOpen: false);
        }
        return day;
      }).toList();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Saturday and Sunday marked as closed.',
          style: GoogleFonts.poppins(color: Colors.white),
        ),
        backgroundColor: VendorColors.primaryText,
      ),
    );
  }

  void _saveSchedule() {
    if (_hasAnyTimeOrderError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Closing time must be later than opening time for all open days.',
            style: GoogleFonts.poppins(color: Colors.white),
          ),
          backgroundColor: const Color(0xFFDC2626),
        ),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    final advanceNotice =
        int.tryParse(_advanceNoticeController.text.trim()) ?? 2;
    final maxCapacity =
        int.tryParse(_maxDailyCapacityController.text.trim()) ?? 6;
    final serviceArea = _serviceAreaController.text.trim().isNotEmpty
        ? _serviceAreaController.text.trim()
        : null;

    final updatedPrefs = VendorServiceAvailabilityPreferences(
      acceptInquiries: _acceptInquiries,
      locationPreference: _locationPreference,
      serviceAreaReference: serviceArea,
      advanceNoticeHours: advanceNotice,
      maxDailyCapacity: maxCapacity,
    );

    VendorServiceStore.instance.updateSchedule(_weeklySchedule, updatedPrefs);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Working schedule and availability preferences saved locally as draft.',
          style: GoogleFonts.poppins(color: Colors.white),
        ),
        backgroundColor: VendorColors.success,
      ),
    );

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final openDaysCount = _weeklySchedule.where((d) => d.isOpen).length;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Availability & Working Slots',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
      ),
      body: AppBackground(
        showAmbientGlow: false,
        child: ResponsiveLayout(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Draft / Local Preview Notice
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: VendorColors.surfaceSubtle,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: VendorColors.border),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          size: 18,
                          color: VendorColors.secondaryText,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Working schedule and availability configurations are stored locally in draft mode. Slots will not be published to customers until account approval.',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: VendorColors.secondaryText,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Weekly Schedule Header & Quick Actions
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          'Weekly Operating Hours',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: VendorColors.primaryText,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: openDaysCount > 0
                              ? VendorColors.success.withValues(alpha: 0.1)
                              : VendorColors.borderSubtle,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '$openDaysCount / 7 Days Open',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: openDaysCount > 0
                                ? VendorColors.success
                                : VendorColors.secondaryText,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Quick Action Buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _copyMondayHoursToAllOpenDays,
                          icon: const Icon(Icons.copy_rounded, size: 14),
                          label: Text(
                            'Copy Monday Hours',
                            style: GoogleFonts.poppins(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: VendorColors.primaryOrange,
                            side: const BorderSide(
                              color: VendorColors.primaryOrange,
                            ),
                            padding: const EdgeInsets.symmetric(
                              vertical: 8,
                              horizontal: 8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _markWeekendAsClosed,
                          icon: const Icon(Icons.weekend_outlined, size: 14),
                          label: Text(
                            'Close Weekends',
                            style: GoogleFonts.poppins(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: VendorColors.secondaryText,
                            side: const BorderSide(color: VendorColors.border),
                            padding: const EdgeInsets.symmetric(
                              vertical: 8,
                              horizontal: 8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // Day Schedule Cards
                  ..._weeklySchedule.asMap().entries.map((entry) {
                    final index = entry.key;
                    final day = entry.value;
                    final isInvalid = _isDayTimeOrderInvalid(day);

                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: day.isOpen
                            ? Colors.white
                            : VendorColors.surfaceSubtle,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isInvalid
                              ? const Color(0xFFDC2626)
                              : day.isOpen
                              ? VendorColors.primaryOrange.withValues(
                                  alpha: 0.3,
                                )
                              : VendorColors.border,
                          width: isInvalid || day.isOpen ? 1.3 : 1.0,
                        ),
                        boxShadow: day.isOpen
                            ? [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.02),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ]
                            : null,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  day.dayName,
                                  style: GoogleFonts.poppins(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                    color: day.isOpen
                                        ? VendorColors.primaryText
                                        : VendorColors.secondaryText,
                                  ),
                                ),
                              ),
                              Text(
                                day.isOpen ? 'Open' : 'Closed',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: day.isOpen
                                      ? VendorColors.success
                                      : VendorColors.tertiaryText,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Switch(
                                value: day.isOpen,
                                activeThumbColor: VendorColors.primaryOrange,
                                activeTrackColor: VendorColors.lightOrange,
                                onChanged: (val) {
                                  setState(() {
                                    _weeklySchedule[index] = day.copyWith(
                                      isOpen: val,
                                    );
                                  });
                                },
                              ),
                            ],
                          ),

                          if (day.isOpen) ...[
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildTimePickerBox(
                                    label: 'Start Time',
                                    time: day.openingTime,
                                    onTap: () => _pickTime(
                                      index: index,
                                      isOpening: true,
                                    ),
                                  ),
                                ),
                                const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 10),
                                  child: Text(
                                    'to',
                                    style: TextStyle(
                                      color: VendorColors.secondaryText,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: _buildTimePickerBox(
                                    label: 'End Time',
                                    time: day.closingTime,
                                    onTap: () => _pickTime(
                                      index: index,
                                      isOpening: false,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (isInvalid) ...[
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.error_outline_rounded,
                                    size: 13,
                                    color: Color(0xFFDC2626),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'End time must be later than start time',
                                    style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                      color: const Color(0xFFDC2626),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ],
                      ),
                    );
                  }),

                  const SizedBox(height: 18),

                  // Service Preferences Section
                  Text(
                    'Booking & Service Preferences',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: VendorColors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 12),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: VendorColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Accept Inquiries Toggle
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Accept Service Inquiries',
                                    style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: VendorColors.primaryText,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Allow customers to request appointments during working hours.',
                                    style: GoogleFonts.poppins(
                                      fontSize: 11.5,
                                      color: VendorColors.secondaryText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Switch(
                              value: _acceptInquiries,
                              activeThumbColor: VendorColors.primaryOrange,
                              activeTrackColor: VendorColors.lightOrange,
                              onChanged: (val) {
                                setState(() => _acceptInquiries = val);
                              },
                            ),
                          ],
                        ),

                        const Divider(
                          height: 24,
                          color: VendorColors.borderSubtle,
                        ),

                        // Service Location Preference
                        Text(
                          'Service Location Delivery',
                          style: GoogleFonts.poppins(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: VendorColors.primaryText,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Where your team performs requested services.',
                          style: GoogleFonts.poppins(
                            fontSize: 11.5,
                            color: VendorColors.secondaryText,
                          ),
                        ),
                        const SizedBox(height: 10),

                        Row(
                          children: [
                            _buildLocationOptionChip(
                              type: ServiceLocationType.atCustomerLocation,
                              label: 'Doorstep',
                              icon: Icons.home_repair_service_outlined,
                            ),
                            const SizedBox(width: 8),
                            _buildLocationOptionChip(
                              type: ServiceLocationType.atBusinessLocation,
                              label: 'Workshop',
                              icon: Icons.store_mall_directory_outlined,
                            ),
                            const SizedBox(width: 8),
                            _buildLocationOptionChip(
                              type: ServiceLocationType.both,
                              label: 'Both',
                              icon: Icons.swap_horiz_rounded,
                            ),
                          ],
                        ),

                        const Divider(
                          height: 24,
                          color: VendorColors.borderSubtle,
                        ),

                        // Service Area Reference Input
                        Text(
                          'Service Area Reference',
                          style: GoogleFonts.poppins(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: VendorColors.primaryText,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Descriptive coverage radius shown to customers.',
                          style: GoogleFonts.poppins(
                            fontSize: 11.5,
                            color: VendorColors.secondaryText,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _serviceAreaController,
                          decoration: InputDecoration(
                            hintText: 'e.g. Within 15 km of Downtown',
                            filled: true,
                            fillColor: VendorColors.surfaceSubtle,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: VendorColors.border,
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                          ),
                          style: GoogleFonts.poppins(fontSize: 13),
                        ),

                        const Divider(
                          height: 24,
                          color: VendorColors.borderSubtle,
                        ),

                        // Advance Notice & Max Capacity Row
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Advance Notice',
                                    style: GoogleFonts.poppins(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: VendorColors.primaryText,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Min. lead time in hours',
                                    style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      color: VendorColors.secondaryText,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  TextFormField(
                                    controller: _advanceNoticeController,
                                    keyboardType: TextInputType.number,
                                    decoration: InputDecoration(
                                      suffixText: 'hours',
                                      filled: true,
                                      fillColor: VendorColors.surfaceSubtle,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: const BorderSide(
                                          color: VendorColors.border,
                                        ),
                                      ),
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 10,
                                          ),
                                    ),
                                    style: GoogleFonts.poppins(fontSize: 13),
                                    validator: (val) {
                                      if (val == null || val.trim().isEmpty) {
                                        return 'Required';
                                      }
                                      final parsed = int.tryParse(val.trim());
                                      if (parsed == null || parsed < 0) {
                                        return 'Invalid';
                                      }
                                      return null;
                                    },
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Max Daily Capacity',
                                    style: GoogleFonts.poppins(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: VendorColors.primaryText,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Max appointments/day',
                                    style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      color: VendorColors.secondaryText,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  TextFormField(
                                    controller: _maxDailyCapacityController,
                                    keyboardType: TextInputType.number,
                                    decoration: InputDecoration(
                                      suffixText: 'jobs',
                                      filled: true,
                                      fillColor: VendorColors.surfaceSubtle,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: const BorderSide(
                                          color: VendorColors.border,
                                        ),
                                      ),
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 10,
                                          ),
                                    ),
                                    style: GoogleFonts.poppins(fontSize: 13),
                                    validator: (val) {
                                      if (val == null || val.trim().isEmpty) {
                                        return 'Required';
                                      }
                                      final parsed = int.tryParse(val.trim());
                                      if (parsed == null || parsed <= 0) {
                                        return 'Must be > 0';
                                      }
                                      return null;
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Schedule Preview Card
                  Text(
                    'Schedule Overview',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: VendorColors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 10),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: VendorColors.surfaceSubtle,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: VendorColors.border),
                    ),
                    child: Column(
                      children: [
                        _buildSummaryRow(
                          icon: Icons.calendar_month_outlined,
                          label: 'Weekly Coverage',
                          value:
                              '$openDaysCount days active / ${(7 - openDaysCount)} closed',
                        ),
                        const Divider(height: 14, color: VendorColors.border),
                        _buildSummaryRow(
                          icon: Icons.place_outlined,
                          label: 'Service Mode',
                          value: _locationPreference.label,
                        ),
                        const Divider(height: 14, color: VendorColors.border),
                        _buildSummaryRow(
                          icon: Icons.timelapse_rounded,
                          label: 'Notice Required',
                          value:
                              '${_advanceNoticeController.text.trim().isNotEmpty ? _advanceNoticeController.text.trim() : "2"} hours advance',
                        ),
                        const Divider(height: 14, color: VendorColors.border),
                        _buildSummaryRow(
                          icon: Icons.offline_bolt_outlined,
                          label: 'Daily Workload Limit',
                          value:
                              '${_maxDailyCapacityController.text.trim().isNotEmpty ? _maxDailyCapacityController.text.trim() : "6"} bookings maximum',
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Save Action Button
                  PrimaryButton(
                    text: 'Save Schedule Draft',
                    onPressed: _saveSchedule,
                    icon: Icons.check_circle_outline_rounded,
                  ),

                  const SizedBox(height: 28),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTimePickerBox({
    required String label,
    required String time,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: VendorColors.surfaceSubtle,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: VendorColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: VendorColors.secondaryText,
              ),
            ),
            const SizedBox(height: 2),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    time,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: VendorColors.primaryText,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.access_time_rounded,
                  size: 14,
                  color: VendorColors.primaryOrange,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationOptionChip({
    required ServiceLocationType type,
    required String label,
    required IconData icon,
  }) {
    final isSelected = _locationPreference == type;

    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _locationPreference = type),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(
            color: isSelected
                ? VendorColors.lightOrange
                : VendorColors.surfaceSubtle,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected
                  ? VendorColors.primaryOrange
                  : VendorColors.border,
              width: isSelected ? 1.5 : 1.0,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                size: 18,
                color: isSelected
                    ? VendorColors.primaryOrange
                    : VendorColors.secondaryText,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 11.5,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected
                      ? VendorColors.primaryOrange
                      : VendorColors.primaryText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 16, color: VendorColors.primaryOrange),
        const SizedBox(width: 8),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
            color: VendorColors.secondaryText,
          ),
        ),
        const Spacer(),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: VendorColors.primaryText,
            ),
          ),
        ),
      ],
    );
  }
}
