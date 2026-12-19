import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/api/vendor_api.dart';
import '../../../../core/state/vendor_account.dart';
import '../../../../core/state/vendor_sync.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/form_section.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../vendor_registration/data/models/vendor_registration_draft.dart';
import '../../data/models/vendor_event_draft.dart';
import '../../data/vendor_event_store.dart';

/// SCREEN 58 – EDIT EVENT
/// Modification screen for existing event drafts.
class VendorEditEventScreen extends StatefulWidget {
  final String eventId;
  final VendorRegistrationDraft? draft;

  const VendorEditEventScreen({super.key, required this.eventId, this.draft});

  @override
  State<VendorEditEventScreen> createState() => _VendorEditEventScreenState();
}

class _VendorEditEventScreenState extends State<VendorEditEventScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _titleController;
  late TextEditingController _shortDescController;
  late TextEditingController _detailedDescController;
  late TextEditingController _venueNameController;
  late TextEditingController _addressController;
  late TextEditingController _cityController;
  late TextEditingController _locationDescController;
  late TextEditingController _organizerController;
  late TextEditingController _instructionsController;
  late TextEditingController _ageGuidanceController;
  late TextEditingController _contactController;

  late String _selectedCategory;
  late EventVenueType _venueType;
  late EventDraftStatus _status;

  late DateTime _startDate;
  late DateTime _endDate;
  late String _startTime;
  late String _endTime;

  VendorEventDraft? _event;

  @override
  void initState() {
    super.initState();
    _event = VendorEventStore.instance.findEventById(widget.eventId);
    if (_event != null) {
      final e = _event!;
      _titleController = TextEditingController(text: e.title);
      _shortDescController = TextEditingController(text: e.shortDescription);
      _detailedDescController = TextEditingController(
        text: e.detailedDescription,
      );
      _venueNameController = TextEditingController(text: e.venueName ?? '');
      _addressController = TextEditingController(text: e.address ?? '');
      _cityController = TextEditingController(text: e.city ?? '');
      _locationDescController = TextEditingController(
        text: e.locationDescription ?? '',
      );
      _organizerController = TextEditingController(text: e.organizerName ?? '');
      _instructionsController = TextEditingController(
        text: e.eventInstructions ?? '',
      );
      _ageGuidanceController = TextEditingController(text: e.ageGuidance ?? '');
      _contactController = TextEditingController(text: e.contactDetails ?? '');

      _selectedCategory = e.category;
      _venueType = e.venueType;
      _status = e.status;
      _startDate = e.startDate;
      _endDate = e.endDate;
      _startTime = e.startTime;
      _endTime = e.endTime;
    } else {
      _titleController = TextEditingController();
      _shortDescController = TextEditingController();
      _detailedDescController = TextEditingController();
      _venueNameController = TextEditingController();
      _addressController = TextEditingController();
      _cityController = TextEditingController();
      _locationDescController = TextEditingController();
      _organizerController = TextEditingController();
      _instructionsController = TextEditingController();
      _ageGuidanceController = TextEditingController();
      _contactController = TextEditingController();
      _selectedCategory = VendorEventStore.defaultEventCategories.first;
      _venueType = EventVenueType.indoor;
      _status = EventDraftStatus.draft;
      _startDate = DateTime.now();
      _endDate = DateTime.now();
      _startTime = '06:00 PM';
      _endTime = '10:00 PM';
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _shortDescController.dispose();
    _detailedDescController.dispose();
    _venueNameController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _locationDescController.dispose();
    _organizerController.dispose();
    _instructionsController.dispose();
    _ageGuidanceController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isStart}) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _startDate : _endDate,
      firstDate: now.subtract(const Duration(days: 30)),
      lastDate: now.add(const Duration(days: 365)),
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
      setState(() {
        if (isStart) {
          _startDate = picked;
          if (_endDate.isBefore(_startDate)) {
            _endDate = _startDate;
          }
        } else {
          _endDate = picked;
        }
      });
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
      return const TimeOfDay(hour: 18, minute: 0);
    }
  }

  String _formatTime(TimeOfDay tod) {
    final hour = tod.hourOfPeriod == 0 ? 12 : tod.hourOfPeriod;
    final minute = tod.minute.toString().padLeft(2, '0');
    final period = tod.period == DayPeriod.am ? 'AM' : 'PM';
    final hourStr = hour.toString().padLeft(2, '0');
    return '$hourStr:$minute $period';
  }

  Future<void> _pickTime({required bool isStart}) async {
    final currentStr = isStart ? _startTime : _endTime;
    final initial = _parseTime(currentStr);

    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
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
      setState(() {
        final formatted = _formatTime(picked);
        if (isStart) {
          _startTime = formatted;
        } else {
          _endTime = formatted;
        }
      });
    }
  }

  bool _saving = false;

  List<String> get _categoryOptions {
    final names = VendorSync.instance.cachedCategoryNames(
      'event',
      VendorEventStore.defaultEventCategories,
    );
    return [
      ...names,
      if (!names.contains(_selectedCategory)) _selectedCategory,
    ];
  }

  Future<void> _saveChanges() async {
    if (_saving) return;
    if (!_formKey.currentState!.validate() || _event == null) return;

    if (_endDate.isBefore(_startDate)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Event end date cannot be earlier than start date.',
            style: GoogleFonts.poppins(color: Colors.white),
          ),
          backgroundColor: const Color(0xFFDC2626),
        ),
      );
      return;
    }

    final updated = _event!.copyWith(
      title: _titleController.text.trim(),
      category: _selectedCategory,
      shortDescription: _shortDescController.text.trim(),
      detailedDescription: _detailedDescController.text.trim(),
      startDate: _startDate,
      endDate: _endDate,
      startTime: _startTime,
      endTime: _endTime,
      venueType: _venueType,
      venueName: _venueType.requiresPhysicalAddress
          ? _venueNameController.text.trim()
          : null,
      address: _venueType.requiresPhysicalAddress
          ? _addressController.text.trim()
          : null,
      city: _cityController.text.trim().isNotEmpty
          ? _cityController.text.trim()
          : _event!.city,
      locationDescription: _locationDescController.text.trim().isNotEmpty
          ? _locationDescController.text.trim()
          : null,
      organizerName: _organizerController.text.trim().isNotEmpty
          ? _organizerController.text.trim()
          : null,
      eventInstructions: _instructionsController.text.trim().isNotEmpty
          ? _instructionsController.text.trim()
          : null,
      ageGuidance: _ageGuidanceController.text.trim().isNotEmpty
          ? _ageGuidanceController.text.trim()
          : null,
      contactDetails: _contactController.text.trim().isNotEmpty
          ? _contactController.text.trim()
          : null,
      status: _status,
      updatedAt: DateTime.now(),
    );

    setState(() => _saving = true);
    try {
      await VendorSync.instance.saveEvent(updated);
      if (!mounted) return;
      showVendorMessage(context, 'Event updated.', error: false);
      Navigator.of(context).pop(true);
    } on VendorApiException catch (e) {
      if (mounted) showVendorMessage(context, e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            'Remove this event?',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: VendorColors.primaryText,
            ),
          ),
          content: Text(
            '"${_event?.title}" will be hidden from customers. Tickets already booked stay in your orders.',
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
              onPressed: () async {
                Navigator.of(ctx).pop();
                try {
                  await VendorSync.instance.deleteEvent(widget.eventId);
                  if (!mounted) return;
                  showVendorMessage(context, 'Event removed.', error: false);
                  Navigator.of(context).pop(true);
                } on VendorApiException catch (e) {
                  if (mounted) showVendorMessage(context, e.message);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDC2626),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Delete Event'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_event == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Edit Event')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 48,
                color: VendorColors.secondaryText,
              ),
              const SizedBox(height: 12),
              Text(
                'Event Draft Not Found',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Back to Events'),
              ),
            ],
          ),
        ),
      );
    }

    final startStr =
        '${_startDate.day.toString().padLeft(2, '0')}/${_startDate.month.toString().padLeft(2, '0')}/${_startDate.year}';
    final endStr =
        '${_endDate.day.toString().padLeft(2, '0')}/${_endDate.month.toString().padLeft(2, '0')}/${_endDate.year}';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: formPageColor,
        title: Text(
          'Edit Event Draft',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: Color(0xFFDC2626),
            ),
            tooltip: 'Delete Event Draft',
            onPressed: _confirmDelete,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: AppBackground(
        showAmbientGlow: false,
        color: formPageColor,
        child: ResponsiveLayout(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Event Status Selector
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: VendorColors.border),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            'Event Status',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: VendorColors.primaryText,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        DropdownButtonHideUnderline(
                          child: DropdownButton<EventDraftStatus>(
                            value: _status,
                            items: EventDraftStatus.values.map((s) {
                              return DropdownMenuItem(
                                value: s,
                                child: Text(
                                  s.label,
                                  style: GoogleFonts.poppins(fontSize: 12.5),
                                ),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) setState(() => _status = val);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Title
                  _buildFieldLabel('Event Title *'),
                  TextFormField(
                    controller: _titleController,
                    decoration: _inputDecoration(hint: 'Event Title'),
                    style: GoogleFonts.poppins(fontSize: 13),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Event title is required';
                      }
                      if (val.trim().length < 3) {
                        return 'Must be at least 3 characters';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 14),

                  // Category
                  _buildFieldLabel('Category *'),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: VendorColors.border),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedCategory,
                        isExpanded: true,
                        items: _categoryOptions.map((c) {
                          return DropdownMenuItem(
                            value: c,
                            child: Text(
                              c,
                              style: GoogleFonts.poppins(fontSize: 13),
                            ),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() => _selectedCategory = val);
                          }
                        },
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Short Summary
                  _buildFieldLabel('Short Summary *'),
                  TextFormField(
                    controller: _shortDescController,
                    decoration: _inputDecoration(hint: 'Short description'),
                    style: GoogleFonts.poppins(fontSize: 13),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Short summary is required';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 14),

                  // Detailed Description
                  _buildFieldLabel('Detailed Description *'),
                  TextFormField(
                    controller: _detailedDescController,
                    maxLines: 3,
                    decoration: _inputDecoration(hint: 'Detailed description'),
                    style: GoogleFonts.poppins(fontSize: 13),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Detailed description is required';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 20),

                  // Dates & Time
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildFieldLabel('Start Date *'),
                            _buildPickerPill(
                              label: startStr,
                              icon: Icons.calendar_month_outlined,
                              onTap: () => _pickDate(isStart: true),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildFieldLabel('End Date *'),
                            _buildPickerPill(
                              label: endStr,
                              icon: Icons.calendar_month_outlined,
                              onTap: () => _pickDate(isStart: false),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildFieldLabel('Start Time *'),
                            _buildPickerPill(
                              label: _startTime,
                              icon: Icons.access_time_rounded,
                              onTap: () => _pickTime(isStart: true),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildFieldLabel('End Time *'),
                            _buildPickerPill(
                              label: _endTime,
                              icon: Icons.access_time_rounded,
                              onTap: () => _pickTime(isStart: false),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Venue Format
                  _buildFieldLabel('Venue Format *'),
                  Wrap(
                    spacing: 8,
                    children: EventVenueType.values.map((vt) {
                      final isSelected = _venueType == vt;
                      return ChoiceChip(
                        label: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              vt.icon,
                              size: 14,
                              color: isSelected
                                  ? VendorColors.primaryOrange
                                  : VendorColors.secondaryText,
                            ),
                            const SizedBox(width: 6),
                            Text(vt.label),
                          ],
                        ),
                        selected: isSelected,
                        selectedColor: VendorColors.lightOrange,
                        backgroundColor: Colors.white,
                        side: BorderSide(
                          color: isSelected
                              ? VendorColors.primaryOrange
                              : VendorColors.border,
                        ),
                        labelStyle: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: isSelected
                              ? VendorColors.primaryOrange
                              : VendorColors.primaryText,
                        ),
                        onSelected: (val) {
                          if (val) setState(() => _venueType = vt);
                        },
                      );
                    }).toList(),
                  ),

                  if (_venueType.requiresPhysicalAddress) ...[
                    const SizedBox(height: 14),
                    _buildFieldLabel('Venue Name *'),
                    TextFormField(
                      controller: _venueNameController,
                      decoration: _inputDecoration(hint: 'Venue name'),
                      style: GoogleFonts.poppins(fontSize: 13),
                    ),
                    const SizedBox(height: 12),
                    _buildFieldLabel('Address *'),
                    TextFormField(
                      controller: _addressController,
                      decoration: _inputDecoration(hint: 'Address'),
                      style: GoogleFonts.poppins(fontSize: 13),
                    ),
                    const SizedBox(height: 12),
                    _buildFieldLabel('City *'),
                    TextFormField(
                      controller: _cityController,
                      decoration: _inputDecoration(hint: 'City'),
                      style: GoogleFonts.poppins(fontSize: 13),
                    ),
                  ],

                  const SizedBox(height: 20),

                  // Additional Details
                  _buildFieldLabel('Organizer / Agency Name'),
                  TextFormField(
                    controller: _organizerController,
                    decoration: _inputDecoration(hint: 'Organizer Name'),
                    style: GoogleFonts.poppins(fontSize: 13),
                  ),

                  const SizedBox(height: 12),
                  _buildFieldLabel('Age Guidance (Optional)'),
                  TextFormField(
                    controller: _ageGuidanceController,
                    decoration: _inputDecoration(hint: 'e.g. 18+'),
                    style: GoogleFonts.poppins(fontSize: 13),
                  ),

                  const SizedBox(height: 12),
                  _buildFieldLabel('Instructions & Guidelines (Optional)'),
                  TextFormField(
                    controller: _instructionsController,
                    maxLines: 2,
                    decoration: _inputDecoration(hint: 'Guidelines'),
                    style: GoogleFonts.poppins(fontSize: 13),
                  ),

                  const SizedBox(height: 28),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: FormBottomBar(
        primaryLabel: _saving ? 'Saving...' : 'Save changes',
        primaryIcon: Icons.check_circle_outline_rounded,
        onPrimary: _saveChanges,
        loading: _saving,
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: VendorColors.primaryText,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({required String hint}) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: VendorColors.border),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    );
  }

  Widget _buildPickerPill({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: VendorColors.border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: VendorColors.primaryText,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Icon(icon, size: 16, color: VendorColors.primaryOrange),
          ],
        ),
      ),
    );
  }
}
