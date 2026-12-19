import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../data/models/vendor_event_draft.dart';
import '../../data/vendor_event_store.dart';
import '../widgets/event_schedule_item_card.dart';

/// SCREEN 60 – EVENT SCHEDULE & TIMINGS
/// Configure chronological run-of-show, artist stages, and session agendas for event drafts.
class VendorEventScheduleScreen extends StatefulWidget {
  final String? eventId;

  const VendorEventScheduleScreen({super.key, this.eventId});

  @override
  State<VendorEventScheduleScreen> createState() =>
      _VendorEventScheduleScreenState();
}

class _VendorEventScheduleScreenState extends State<VendorEventScheduleScreen> {
  String? _selectedEventId;

  @override
  void initState() {
    super.initState();
    final events = VendorEventStore.instance.events;
    if (widget.eventId != null &&
        VendorEventStore.instance.findEventById(widget.eventId!) != null) {
      _selectedEventId = widget.eventId;
    } else if (events.isNotEmpty) {
      _selectedEventId = events.first.id;
    }
  }

  TimeOfDay _parseTime(String timeStr) {
    try {
      final parts = timeStr.trim().split(' ');
      final hm = parts[0].split(':');
      int hour = int.parse(hm[0]);
      final minute = int.parse(hm[1]);
      final isPM = parts.length > 1 && parts[1].toUpperCase() == 'PM';
      if (isPM && hour < 12) hour += 12;
      if (!isPM && hour == 12) hour = 0;
      return TimeOfDay(hour: hour, minute: minute);
    } catch (_) {
      return const TimeOfDay(hour: 10, minute: 0);
    }
  }

  String _formatTime(TimeOfDay tod) {
    final hour = tod.hourOfPeriod == 0 ? 12 : tod.hourOfPeriod;
    final minute = tod.minute.toString().padLeft(2, '0');
    final period = tod.period == DayPeriod.am ? 'AM' : 'PM';
    final hourStr = hour.toString().padLeft(2, '0');
    return '$hourStr:$minute $period';
  }

  String _normalizeStage(String? stage) {
    if (stage == null || stage.trim().isEmpty) {
      return 'main / general stage';
    }
    return stage.trim().toLowerCase();
  }

  VendorEventScheduleItem? _findConflictingItem({
    required String startTime,
    required String endTime,
    required String? stageOrArea,
    String? excludeId,
  }) {
    if (_selectedEventId == null) return null;
    final newSt = _parseTime(startTime);
    final newEt = _parseTime(endTime);
    final newStartMin = newSt.hour * 60 + newSt.minute;
    final newEndMin = newEt.hour * 60 + newEt.minute;
    final normalizedNewStage = _normalizeStage(stageOrArea);

    final existingItems = VendorEventStore.instance.getScheduleItemsForEvent(
      _selectedEventId!,
    );

    for (final existing in existingItems) {
      if (excludeId != null && existing.id == excludeId) continue;

      final normalizedExistingStage = _normalizeStage(existing.stageOrArea);
      if (normalizedExistingStage != normalizedNewStage) {
        // Parallel sessions on separate stages/areas are allowed
        continue;
      }

      final exSt = _parseTime(existing.startTime);
      final exEt = _parseTime(existing.endTime);
      final exStartMin = exSt.hour * 60 + exSt.minute;
      final exEndMin = exEt.hour * 60 + exEt.minute;

      final overlaps = newStartMin < exEndMin && newEndMin > exStartMin;
      if (overlaps) {
        return existing;
      }
    }
    return null;
  }

  void _showAddOrEditScheduleModal({VendorEventScheduleItem? item}) {
    if (_selectedEventId == null) return;

    final isEdit = item != null;
    final titleCtrl = TextEditingController(text: item?.sessionTitle ?? '');
    final descCtrl = TextEditingController(text: item?.description ?? '');
    final speakerCtrl = TextEditingController(
      text: item?.speakerOrPerformer ?? '',
    );
    final stageCtrl = TextEditingController(text: item?.stageOrArea ?? '');

    String startTime = item?.startTime ?? '10:00 AM';
    String endTime = item?.endTime ?? '11:00 AM';

    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final st = _parseTime(startTime);
            final et = _parseTime(endTime);
            final isInvalidTime =
                (et.hour * 60 + et.minute) <= (st.hour * 60 + st.minute);
            final conflict = !isInvalidTime
                ? _findConflictingItem(
                    startTime: startTime,
                    endTime: endTime,
                    stageOrArea: stageCtrl.text,
                    excludeId: item?.id,
                  )
                : null;

            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                16,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: VendorColors.border,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        isEdit
                            ? 'Edit Session / Performance'
                            : 'Add Agenda Item Draft',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: VendorColors.primaryText,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Set session slot, performer name, and stage designation.',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: VendorColors.secondaryText,
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Session Title
                      Text(
                        'Session / Act Title *',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      TextFormField(
                        controller: titleCtrl,
                        decoration: _modalInputDecoration(
                          hint: 'e.g. Opening Keynote / Acoustic Set',
                        ),
                        style: GoogleFonts.poppins(fontSize: 13),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Session title is required';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 12),

                      // Time Pickers
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Start Time *',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                InkWell(
                                  onTap: () async {
                                    final picked = await showTimePicker(
                                      context: ctx,
                                      initialTime: _parseTime(startTime),
                                    );
                                    if (picked != null) {
                                      setModalState(
                                        () => startTime = _formatTime(picked),
                                      );
                                    }
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      color: VendorColors.surfaceSubtle,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: VendorColors.border,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          startTime,
                                          style: GoogleFonts.poppins(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const Icon(
                                          Icons.access_time_rounded,
                                          size: 14,
                                          color: VendorColors.primaryOrange,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'End Time *',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                InkWell(
                                  onTap: () async {
                                    final picked = await showTimePicker(
                                      context: ctx,
                                      initialTime: _parseTime(endTime),
                                    );
                                    if (picked != null) {
                                      setModalState(
                                        () => endTime = _formatTime(picked),
                                      );
                                    }
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      color: VendorColors.surfaceSubtle,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: VendorColors.border,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          endTime,
                                          style: GoogleFonts.poppins(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const Icon(
                                          Icons.access_time_rounded,
                                          size: 14,
                                          color: VendorColors.primaryOrange,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      if (isInvalidTime) ...[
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
                                color: const Color(0xFFDC2626),
                              ),
                            ),
                          ],
                        ),
                      ],

                      const SizedBox(height: 12),

                      // Speaker / Performer & Stage Row
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Performer / Speaker',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                TextFormField(
                                  controller: speakerCtrl,
                                  decoration: _modalInputDecoration(
                                    hint: 'e.g. DJ Shadow / Dr. Roy',
                                  ),
                                  style: GoogleFonts.poppins(fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Stage / Area',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                TextFormField(
                                  controller: stageCtrl,
                                  onChanged: (_) => setModalState(() {}),
                                  decoration: _modalInputDecoration(
                                    hint: 'e.g. Main Stage / Arena B',
                                  ),
                                  style: GoogleFonts.poppins(fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      if (conflict != null) ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFFDC2626,
                            ).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: const Color(
                                0xFFDC2626,
                              ).withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.warning_amber_rounded,
                                size: 16,
                                color: Color(0xFFDC2626),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Schedule Conflict: Overlaps with "${conflict.sessionTitle}" (${conflict.startTime} - ${conflict.endTime}) on ${conflict.stageOrArea?.trim().isNotEmpty == true ? conflict.stageOrArea!.trim() : "Main / General Stage"}. Assign to a different stage or adjust timing.',
                                  style: GoogleFonts.poppins(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFFDC2626),
                                    height: 1.35,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      const SizedBox(height: 12),

                      // Description
                      Text(
                        'Session Description (Optional)',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      TextFormField(
                        controller: descCtrl,
                        maxLines: 2,
                        decoration: _modalInputDecoration(
                          hint: 'Brief synopsis of this performance or track',
                        ),
                        style: GoogleFonts.poppins(fontSize: 13),
                      ),

                      const SizedBox(height: 20),

                      PrimaryButton(
                        text: isEdit
                            ? 'Update Agenda Slot'
                            : 'Save Agenda Slot Draft',
                        onPressed: () {
                          if (!formKey.currentState!.validate()) return;
                          if (isInvalidTime) return;

                          final conflictOnSave = _findConflictingItem(
                            startTime: startTime,
                            endTime: endTime,
                            stageOrArea: stageCtrl.text,
                            excludeId: item?.id,
                          );

                          if (conflictOnSave != null) {
                            final stageDisplay =
                                conflictOnSave.stageOrArea?.trim().isNotEmpty ==
                                    true
                                ? conflictOnSave.stageOrArea!.trim()
                                : 'Main / General Stage';
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Schedule conflict: Overlaps with "${conflictOnSave.sessionTitle}" (${conflictOnSave.startTime} - ${conflictOnSave.endTime}) on $stageDisplay.',
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                  ),
                                ),
                                backgroundColor: const Color(0xFFDC2626),
                              ),
                            );
                            return;
                          }

                          if (isEdit) {
                            final updated = item.copyWith(
                              sessionTitle: titleCtrl.text.trim(),
                              description: descCtrl.text.trim().isNotEmpty
                                  ? descCtrl.text.trim()
                                  : null,
                              startTime: startTime,
                              endTime: endTime,
                              speakerOrPerformer:
                                  speakerCtrl.text.trim().isNotEmpty
                                  ? speakerCtrl.text.trim()
                                  : null,
                              stageOrArea: stageCtrl.text.trim().isNotEmpty
                                  ? stageCtrl.text.trim()
                                  : null,
                            );
                            VendorEventStore.instance.updateScheduleItem(
                              updated,
                            );
                          } else {
                            final newItem = VendorEventScheduleItem(
                              id: 'SCH-${DateTime.now().millisecondsSinceEpoch}',
                              eventId: _selectedEventId!,
                              sessionTitle: titleCtrl.text.trim(),
                              description: descCtrl.text.trim().isNotEmpty
                                  ? descCtrl.text.trim()
                                  : null,
                              startTime: startTime,
                              endTime: endTime,
                              speakerOrPerformer:
                                  speakerCtrl.text.trim().isNotEmpty
                                  ? speakerCtrl.text.trim()
                                  : null,
                              stageOrArea: stageCtrl.text.trim().isNotEmpty
                                  ? stageCtrl.text.trim()
                                  : null,
                            );
                            VendorEventStore.instance.addScheduleItem(newItem);
                          }

                          Navigator.of(ctx).pop();
                          setState(() {});
                        },
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _confirmDeleteItem(VendorEventScheduleItem item) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            'Delete Agenda Slot?',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: VendorColors.primaryText,
            ),
          ),
          content: Text(
            'Remove "${item.sessionTitle}" from this event schedule?',
            style: GoogleFonts.poppins(
              fontSize: 12.5,
              color: VendorColors.secondaryText,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(
                'Cancel',
                style: GoogleFonts.poppins(color: VendorColors.secondaryText),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                VendorEventStore.instance.deleteScheduleItem(item.id);
                setState(() {});
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDC2626),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  InputDecoration _modalInputDecoration({required String hint}) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: VendorColors.surfaceSubtle,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: VendorColors.border),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = VendorEventStore.instance;
    final events = store.events;

    if (events.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Event Schedule')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.schedule_rounded,
                  size: 48,
                  color: VendorColors.secondaryText,
                ),
                const SizedBox(height: 14),
                Text(
                  'No Event Drafts Available',
                  style: GoogleFonts.poppins(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: VendorColors.primaryText,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Create an event draft first before setting up session agendas or artist timings.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    color: VendorColors.secondaryText,
                  ),
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Back to Dashboard'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final currentEvent = store.findEventById(
      _selectedEventId ?? events.first.id,
    );
    final items = currentEvent != null
        ? (List<VendorEventScheduleItem>.from(
            store.getScheduleItemsForEvent(currentEvent.id),
          )..sort((a, b) {
            final aTime = _parseTime(a.startTime);
            final bTime = _parseTime(b.startTime);
            final aMin = aTime.hour * 60 + aTime.minute;
            final bMin = bTime.hour * 60 + bTime.minute;
            return aMin.compareTo(bMin);
          }))
        : <VendorEventScheduleItem>[];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Event Schedule & Agendas',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded, size: 24),
            tooltip: 'Add Session Slot',
            onPressed: () => _showAddOrEditScheduleModal(),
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
              // Event Selector Dropdown
              Text(
                'Selected Event Draft',
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: VendorColors.secondaryText,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: VendorColors.border),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: currentEvent?.id,
                    isExpanded: true,
                    icon: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 20,
                    ),
                    items: events.map((e) {
                      return DropdownMenuItem(
                        value: e.id,
                        child: Text(
                          e.title,
                          style: GoogleFonts.poppins(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: VendorColors.primaryText,
                          ),
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedEventId = val);
                    },
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Banner
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: VendorColors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: VendorColors.border),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      size: 16,
                      color: VendorColors.secondaryText,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Agenda items and stage line-ups are maintained locally in draft mode. Schedules will be published to attendees upon event launch.',
                        style: GoogleFonts.poppins(
                          fontSize: 11.5,
                          color: VendorColors.secondaryText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Sessions Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      'Program Agenda (${items.length})',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: VendorColors.primaryText,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton.icon(
                    onPressed: () => _showAddOrEditScheduleModal(),
                    icon: const Icon(
                      Icons.add_circle_outline_rounded,
                      size: 16,
                    ),
                    label: Text(
                      'Add Session',
                      style: GoogleFonts.poppins(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: VendorColors.primaryOrange,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // Items List or Empty State
              Expanded(
                child: items.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.event_note_outlined,
                              size: 38,
                              color: VendorColors.secondaryText,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'No Agenda Items Scheduled',
                              style: GoogleFonts.poppins(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: VendorColors.primaryText,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Configure performance slots, keynotes, or stage intervals for this event.',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: VendorColors.secondaryText,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        itemCount: items.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final item = items[index];
                          return EventScheduleItemCard(
                            item: item,
                            onEdit: () =>
                                _showAddOrEditScheduleModal(item: item),
                            onDelete: () => _confirmDeleteItem(item),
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
