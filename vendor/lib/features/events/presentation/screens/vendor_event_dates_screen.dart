import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/api/vendor_api.dart';
import '../../../../core/state/vendor_sync.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../data/models/vendor_event_date.dart';
import '../../data/vendor_event_store.dart';

/// Event type (single, multi-day, tour) and the dates of the event.
class VendorEventDatesScreen extends StatefulWidget {
  final String eventId;
  const VendorEventDatesScreen({super.key, required this.eventId});

  @override
  State<VendorEventDatesScreen> createState() => _VendorEventDatesScreenState();
}

class _VendorEventDatesScreenState extends State<VendorEventDatesScreen> {
  static const _types = {
    'single': 'Single event',
    'multi_day': 'Multiple days',
    'tour': 'Tour (several cities / venues)',
  };

  late String _type;
  late List<VendorEventDate> _dates;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _type =
        (VendorSync.instance.eventExtras[widget.eventId]?['eventType']
            as String?) ??
        'single';
    _dates = VendorEventStore.instance.datesFor(widget.eventId)
      ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
  }

  String _fmt(DateTime d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.day)}/${two(d.month)}/${d.year} · ${two(d.hour)}:${two(d.minute)}';
  }

  void _snack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _addDate() async {
    final now = DateTime.now();
    final day = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 7)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (day == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 18, minute: 0),
    );
    if (time == null || !mounted) return;
    final place = await _askVenueCity();
    if (place == null || !mounted) return;
    setState(() {
      _dates.add(
        VendorEventDate(
          id: 'D-${DateTime.now().millisecondsSinceEpoch}',
          eventId: widget.eventId,
          startsAt: DateTime(
            day.year,
            day.month,
            day.day,
            time.hour,
            time.minute,
          ),
          venue: place.$1,
          city: place.$2,
        ),
      );
      _dates.sort((a, b) => a.startsAt.compareTo(b.startsAt));
    });
  }

  Future<(String, String)?> _askVenueCity() async {
    final event = VendorEventStore.instance.findEventById(widget.eventId);
    final venueCtrl = TextEditingController(text: event?.venueName ?? '');
    final cityCtrl = TextEditingController(text: event?.city ?? '');
    return showDialog<(String, String)>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Venue and city',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: venueCtrl,
              decoration: const InputDecoration(labelText: 'Venue'),
            ),
            TextField(
              controller: cityCtrl,
              decoration: const InputDecoration(labelText: 'City'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final venue = venueCtrl.text.trim();
              final city = cityCtrl.text.trim();
              if (venue.length < 2 || city.length < 2) return;
              Navigator.of(ctx).pop((venue, city));
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    if (_type != 'single' && _dates.isEmpty) {
      _snack('Add at least one date.');
      return;
    }
    setState(() => _saving = true);
    try {
      await VendorSync.instance.saveEventType(widget.eventId, _type);
      await VendorSync.instance.syncEventDates(
        widget.eventId,
        _type == 'single' ? const [] : _dates,
      );
      if (!mounted) return;
      _snack('Dates saved.');
      Navigator.of(context).pop();
    } on VendorApiException catch (e) {
      _snack(e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final multi = _type != 'single';
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Event Type & Dates',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
      ),
      body: AppBackground(
        showAmbientGlow: false,
        child: ResponsiveLayout(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: ListView(
            children: [
              Text(
                'Event type',
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: VendorColors.secondaryText,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final e in _types.entries)
                    ChoiceChip(
                      label: Text(
                        e.value,
                        style: GoogleFonts.poppins(fontSize: 12.5),
                      ),
                      selected: _type == e.key,
                      onSelected: (_) => setState(() => _type = e.key),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              if (!multi)
                Text(
                  'A single event uses the start time and city from the event form. Choose "Multiple days" or "Tour" to add dates.',
                  style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    color: VendorColors.secondaryText,
                  ),
                )
              else ...[
                Text(
                  'Dates (${_dates.length})',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                for (final d in _dates)
                  Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: VendorColors.border),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _fmt(d.startsAt),
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                '${d.venue}, ${d.city}',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: VendorColors.secondaryText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline_rounded),
                          tooltip: 'Remove date',
                          onPressed: () => setState(() => _dates.remove(d)),
                        ),
                      ],
                    ),
                  ),
                TextButton.icon(
                  onPressed: _addDate,
                  icon: const Icon(Icons.add_rounded),
                  label: Text(
                    'Add date',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
              const SizedBox(height: 24),
              PrimaryButton(
                text: _saving ? 'Saving...' : 'Save',
                onPressed: _saving ? null : _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
