import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../data/models/vendor_registration_draft.dart';

class WorkingDayCard extends StatelessWidget {
  final DaySchedule schedule;
  final ValueChanged<DaySchedule> onScheduleChanged;

  const WorkingDayCard({
    super.key,
    required this.schedule,
    required this.onScheduleChanged,
  });

  Future<void> _selectTime(
    BuildContext context, {
    required bool isOpening,
  }) async {
    final currentTimeStr = isOpening
        ? schedule.openingTime
        : schedule.closingTime;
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
      if (isOpening) {
        onScheduleChanged(schedule.copyWith(openingTime: formatted));
      } else {
        onScheduleChanged(schedule.copyWith(closingTime: formatted));
      }
    }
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

  bool get _hasInvalidTimeOrder {
    if (!schedule.isOpen || schedule.is24Hours) return false;
    final op = _parseTimeOfDay(schedule.openingTime);
    final cl = _parseTimeOfDay(schedule.closingTime);
    final opMin = op.hour * 60 + op.minute;
    final clMin = cl.hour * 60 + cl.minute;
    return opMin >= clMin;
  }

  @override
  Widget build(BuildContext context) {
    final isOpen = schedule.isOpen;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isOpen ? Colors.white : VendorColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _hasInvalidTimeOrder
              ? const Color(0xFFDC2626)
              : isOpen
              ? VendorColors.primaryOrange.withValues(alpha: 0.3)
              : VendorColors.border,
          width: _hasInvalidTimeOrder || isOpen ? 1.4 : 1.0,
        ),
        boxShadow: isOpen
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 8,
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
                  schedule.dayName,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: isOpen
                        ? VendorColors.primaryText
                        : VendorColors.secondaryText,
                  ),
                ),
              ),
              Text(
                isOpen ? 'Open' : 'Closed',
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: isOpen
                      ? VendorColors.success
                      : VendorColors.tertiaryText,
                ),
              ),
              const SizedBox(width: 8),
              Switch(
                value: isOpen,
                activeThumbColor: VendorColors.primaryOrange,
                activeTrackColor: VendorColors.lightOrange,
                onChanged: (val) {
                  onScheduleChanged(schedule.copyWith(isOpen: val));
                },
              ),
            ],
          ),

          if (isOpen) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _buildTimeBtn(
                    context,
                    label: 'Opens at',
                    time: schedule.openingTime,
                    onTap: () => _selectTime(context, isOpening: true),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    'to',
                    style: TextStyle(
                      color: VendorColors.secondaryText,
                      fontSize: 13,
                    ),
                  ),
                ),
                Expanded(
                  child: _buildTimeBtn(
                    context,
                    label: 'Closes at',
                    time: schedule.closingTime,
                    onTap: () => _selectTime(context, isOpening: false),
                  ),
                ),
              ],
            ),
            if (_hasInvalidTimeOrder) ...[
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
                    'Closing time must be later than opening time',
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
  }

  Widget _buildTimeBtn(
    BuildContext context, {
    required String label,
    required String time,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
                fontSize: 10.5,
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
                      fontSize: 13,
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
}
