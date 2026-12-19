import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/form_section.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../data/models/vendor_registration_draft.dart';
import '../widgets/vendor_registration_progress.dart';
import '../widgets/working_day_card.dart';
import 'vendor_service_area_screen.dart';

/// SCREEN 18 – BUSINESS WORKING HOURS SCREEN
/// Weekly operating schedule, opening/closing hours, and quick replication shortcuts.
class VendorWorkingHoursScreen extends StatefulWidget {
  final VendorRegistrationDraft draft;

  const VendorWorkingHoursScreen({super.key, required this.draft});

  @override
  State<VendorWorkingHoursScreen> createState() =>
      _VendorWorkingHoursScreenState();
}

class _VendorWorkingHoursScreenState extends State<VendorWorkingHoursScreen> {
  late List<DaySchedule> _schedule;
  late bool _isSameHoursEveryDay;
  late bool _isOpen24Hours;

  @override
  void initState() {
    super.initState();
    _schedule = List.from(widget.draft.weeklySchedule);
    _isSameHoursEveryDay = widget.draft.isSameHoursEveryDay;
    _isOpen24Hours = widget.draft.isOpen24Hours;
  }

  void _applySameHoursEveryDay(bool value) {
    setState(() {
      _isSameHoursEveryDay = value;
      if (value && _schedule.isNotEmpty) {
        final monday = _schedule[0];
        _schedule = _schedule.map((day) {
          return day.copyWith(
            isOpen: monday.isOpen,
            openingTime: monday.openingTime,
            closingTime: monday.closingTime,
            is24Hours: monday.is24Hours,
          );
        }).toList();
      }
    });
  }

  void _copyMondayToWeekdays() {
    if (_schedule.isEmpty) return;
    final monday = _schedule[0];
    setState(() {
      _schedule = _schedule.map((day) {
        if (day.dayName != 'Saturday' && day.dayName != 'Sunday') {
          return day.copyWith(
            isOpen: monday.isOpen,
            openingTime: monday.openingTime,
            closingTime: monday.closingTime,
          );
        }
        return day;
      }).toList();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: VendorColors.primaryOrange,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        content: Text(
          "Applied Monday's schedule to all weekdays (Mon–Fri)",
          style: GoogleFonts.poppins(fontSize: 12.5, color: Colors.white),
        ),
      ),
    );
  }

  void _applyOpen24Hours(bool value) {
    setState(() {
      _isOpen24Hours = value;
      _schedule = _schedule.map((day) {
        return day.copyWith(
          isOpen: true,
          is24Hours: value,
          openingTime: value ? '12:00 AM' : '09:00 AM',
          closingTime: value ? '11:59 PM' : '08:00 PM',
        );
      }).toList();
    });
  }

  bool _validateSchedule() {
    final hasAnyOpenDay = _schedule.any((d) => d.isOpen);
    if (!hasAnyOpenDay) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFFDC2626),
          content: Text(
            'Please select at least one working day for your business',
            style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
          ),
        ),
      );
      return false;
    }
    return true;
  }

  void _handleContinue() {
    if (!_validateSchedule()) return;

    final updatedDraft = widget.draft.copyWith(
      weeklySchedule: _schedule,
      isSameHoursEveryDay: _isSameHoursEveryDay,
      isOpen24Hours: _isOpen24Hours,
    );

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => VendorServiceAreaScreen(draft: updatedDraft),
      ),
    );
  }

  String _getWeeklySummaryText() {
    final openDays = _schedule.where((d) => d.isOpen).length;
    if (_isOpen24Hours) return 'Open 24 Hours • 7 Days a Week';
    if (openDays == 7) return 'Open every day (7 days a week)';
    if (openDays == 6) {
      return 'Open 6 days a week (Closed on ${_schedule.firstWhere((d) => !d.isOpen).dayName})';
    }
    if (openDays == 0) return 'Currently marked closed all days';
    return 'Open $openDays days a week';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: formPageColor,
        title: const Text('Working Hours'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: AppBackground(
        showAmbientGlow: false,
        color: formPageColor,
        child: ResponsiveLayout(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Progress (Step 8 of 10)
              const VendorRegistrationProgress(currentStep: 8),

              const SizedBox(height: 20),

              Text(
                'What Are Your Working Hours?',
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: VendorColors.primaryText,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Set the days and times when customers can visit or contact your business.',
                style: GoogleFonts.poppins(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w400,
                  color: VendorColors.secondaryText,
                ),
              ),

              const SizedBox(height: 18),

              // Weekly Summary Banner
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: VendorColors.lightOrange,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: VendorColors.primaryOrange.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.schedule_rounded,
                      color: VendorColors.primaryOrange,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _getWeeklySummaryText(),
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: VendorColors.primaryOrange,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Quick Setting Shortcuts
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 8,
                        ),
                        side: const BorderSide(color: VendorColors.border),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: _copyMondayToWeekdays,
                      icon: const Icon(
                        Icons.copy_rounded,
                        size: 14,
                        color: VendorColors.primaryText,
                      ),
                      label: Text(
                        'Copy Mon to Weekdays',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: VendorColors.primaryText,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 8,
                        ),
                        side: BorderSide(
                          color: _isOpen24Hours
                              ? VendorColors.primaryOrange
                              : VendorColors.border,
                        ),
                        backgroundColor: _isOpen24Hours
                            ? VendorColors.lightOrange
                            : Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () => _applyOpen24Hours(!_isOpen24Hours),
                      icon: Icon(
                        Icons.all_inclusive_rounded,
                        size: 14,
                        color: _isOpen24Hours
                            ? VendorColors.primaryOrange
                            : VendorColors.primaryText,
                      ),
                      label: Text(
                        'Open 24/7 Hours',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: _isOpen24Hours
                              ? VendorColors.primaryOrange
                              : VendorColors.primaryText,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Same hours every day checkbox
              Row(
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: Checkbox(
                      value: _isSameHoursEveryDay,
                      activeColor: VendorColors.primaryOrange,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                      side: const BorderSide(
                        color: VendorColors.border,
                        width: 1.4,
                      ),
                      onChanged: (val) => _applySameHoursEveryDay(val ?? false),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => _applySameHoursEveryDay(!_isSameHoursEveryDay),
                    child: Text(
                      'Apply same hours to all active working days',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: VendorColors.secondaryText,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // 7 Day Cards
              ..._schedule.asMap().entries.map((entry) {
                final index = entry.key;
                final daySchedule = entry.value;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: WorkingDayCard(
                    schedule: daySchedule,
                    onScheduleChanged: (updated) {
                      setState(() {
                        _schedule[index] = updated;
                        if (_isSameHoursEveryDay && updated.isOpen) {
                          _schedule = _schedule.map((d) {
                            if (d.isOpen) {
                              return d.copyWith(
                                openingTime: updated.openingTime,
                                closingTime: updated.closingTime,
                              );
                            }
                            return d;
                          }).toList();
                        }
                      });
                    },
                  ),
                );
              }),

              const Spacer(),
              const SizedBox(height: 20),

              // Continue CTA
              PrimaryButton(
                text: 'Continue to Service Area',
                onPressed: _handleContinue,
              ),

              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
