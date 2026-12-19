import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/api/vendor_api.dart';
import '../../../../core/state/vendor_account.dart';
import '../../../../core/state/vendor_sync.dart';
import '../../../../core/widgets/photo_picker.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/form_section.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../vendor_registration/data/models/vendor_registration_draft.dart';
import '../../data/models/vendor_event_draft.dart';
import '../../data/vendor_event_store.dart';

/// SCREEN 57 – CREATE EVENT
/// Draft authoring screen for new festival, stage, or workshop gatherings.
class VendorCreateEventScreen extends StatefulWidget {
  final VendorRegistrationDraft? draft;

  const VendorCreateEventScreen({super.key, this.draft});

  @override
  State<VendorCreateEventScreen> createState() =>
      _VendorCreateEventScreenState();
}

class _VendorCreateEventScreenState extends State<VendorCreateEventScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _shortDescController = TextEditingController();
  final TextEditingController _detailedDescController = TextEditingController();
  final TextEditingController _venueNameController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _locationDescController = TextEditingController();
  final TextEditingController _organizerController = TextEditingController();
  final TextEditingController _instructionsController = TextEditingController();
  final TextEditingController _ageGuidanceController = TextEditingController();
  final TextEditingController _contactController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _seatsController = TextEditingController();

  List<String> _categoryOptions = VendorEventStore.defaultEventCategories;
  String? _photo;
  bool _saving = false;

  String _selectedCategory = VendorEventStore.defaultEventCategories.first;
  EventVenueType _venueType = EventVenueType.indoor;

  DateTime _startDate = DateTime.now().add(const Duration(days: 7));
  DateTime _endDate = DateTime.now().add(const Duration(days: 7));
  String _startTime = '06:00 PM';
  String _endTime = '10:00 PM';
  static const String _timezone = 'IST (UTC+05:30)';

  @override
  void initState() {
    super.initState();
    if (widget.draft != null) {
      _organizerController.text = widget.draft!.businessName;
      _contactController.text = widget.draft!.businessContactMobile.isNotEmpty
          ? widget.draft!.businessContactMobile
          : widget.draft!.businessContactEmail;
    }
    // The city is the vendor's own city from their profile. The draft's
    // default ("Ahmedabad") is not used, so a vendor in another city does not
    // get Ahmedabad by mistake.
    final profileCity = VendorApi.instance.profile?.city?.trim() ?? '';
    _cityController.text = profileCity.isNotEmpty
        ? profileCity
        : VendorSync.instance.shopCity.trim();
    VendorSync.instance
        .categoryNames('event', VendorEventStore.defaultEventCategories)
        .then((names) {
          if (!mounted) return;
          setState(() {
            _categoryOptions = names;
            if (!names.contains(_selectedCategory)) {
              _selectedCategory = names.first;
            }
          });
        });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _shortDescController.dispose();
    _detailedDescController.dispose();
    _venueNameController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _priceController.dispose();
    _seatsController.dispose();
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
      firstDate: now,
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

  bool get _hasInvalidTimeOrder {
    if (_startDate.isAtSameMomentAs(_endDate)) {
      final st = _parseTime(_startTime);
      final et = _parseTime(_endTime);
      final stMin = st.hour * 60 + st.minute;
      final etMin = et.hour * 60 + et.minute;
      return etMin <= stMin;
    }
    return false;
  }

  Future<void> _saveDraft() async {
    if (_saving) return;
    if (!_formKey.currentState!.validate()) return;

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

    if (_hasInvalidTimeOrder) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'For same-day events, end time must be later than start time.',
            style: GoogleFonts.poppins(color: Colors.white),
          ),
          backgroundColor: const Color(0xFFDC2626),
        ),
      );
      return;
    }

    final newEvent = VendorEventDraft(
      id: 'EVT-${DateTime.now().millisecondsSinceEpoch}',
      title: _titleController.text.trim(),
      category: _selectedCategory,
      shortDescription: _shortDescController.text.trim(),
      detailedDescription: _detailedDescController.text.trim(),
      startDate: _startDate,
      endDate: _endDate,
      startTime: _startTime,
      endTime: _endTime,
      timezone: _timezone,
      venueType: _venueType,
      venueName: _venueType.requiresPhysicalAddress
          ? _venueNameController.text.trim()
          : null,
      address: _venueType.requiresPhysicalAddress
          ? _addressController.text.trim()
          : null,
      city: _cityController.text.trim(),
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
      status: EventDraftStatus.draft,
      createdAt: DateTime.now(),
    );

    setState(() => _saving = true);
    try {
      await VendorSync.instance.saveEvent(
        newEvent,
        isNew: true,
        ticketPrice: double.tryParse(_priceController.text.trim()) ?? 0,
        totalSeats: int.tryParse(_seatsController.text.trim()),
        photo: _photo,
      );
      if (!mounted) return;
      showVendorMessage(
        context,
        '"${newEvent.title}" is live. Customers can book tickets now.',
        error: false,
      );
      Navigator.of(context).pop(true);
    } on VendorApiException catch (e) {
      if (mounted) showVendorMessage(context, e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final startStr =
        '${_startDate.day.toString().padLeft(2, '0')}/${_startDate.month.toString().padLeft(2, '0')}/${_startDate.year}';
    final endStr =
        '${_endDate.day.toString().padLeft(2, '0')}/${_endDate.month.toString().padLeft(2, '0')}/${_endDate.year}';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: formPageColor,
        title: Text(
          'Create event',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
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
                          Icons.draw_outlined,
                          size: 18,
                          color: VendorColors.secondaryText,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Your event shows in the Passwala app as soon as you save it.',
                            style: GoogleFonts.poppins(
                              fontSize: 11.5,
                              color: VendorColors.secondaryText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Section 1: Basic Information
                  _buildSectionHeader(
                    '1. Basic Event Information',
                    Icons.info_outline_rounded,
                  ),
                  const SizedBox(height: 10),

                  // Event Title
                  _buildFieldLabel('Event Title *'),
                  TextFormField(
                    controller: _titleController,
                    decoration: _inputDecoration(hint: 'Name of your event'),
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

                  // Event Category
                  _buildFieldLabel('Event Category *'),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: VendorColors.border),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _categoryOptions.contains(_selectedCategory)
                            ? _selectedCategory
                            : _categoryOptions.first,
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

                  // Short Description
                  _buildFieldLabel('Short Summary * (One line overview)'),
                  TextFormField(
                    controller: _shortDescController,
                    decoration: _inputDecoration(
                      hint:
                          'e.g. A celebration of local indie artists and acoustic sets.',
                    ),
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
                  _buildFieldLabel('Detailed Event Description *'),
                  TextFormField(
                    controller: _detailedDescController,
                    maxLines: 3,
                    decoration: _inputDecoration(
                      hint:
                          'Provide full details about performers, atmosphere, entry rules, etc.',
                    ),
                    style: GoogleFonts.poppins(fontSize: 13),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Detailed description is required';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 22),

                  // Section 2: Date & Time
                  _buildSectionHeader(
                    '2. Date & Timing Schedule',
                    Icons.calendar_today_outlined,
                  ),
                  const SizedBox(height: 10),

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
                          'End time must be later than start time for same-day events',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFFDC2626),
                          ),
                        ),
                      ],
                    ),
                  ],

                  const SizedBox(height: 8),
                  Text(
                    'Timezone: $_timezone',
                    style: GoogleFonts.poppins(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: VendorColors.secondaryText,
                    ),
                  ),

                  const SizedBox(height: 22),

                  // Section 3: Venue Information
                  _buildSectionHeader(
                    '3. Venue & Format',
                    Icons.place_outlined,
                  ),
                  const SizedBox(height: 10),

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
                    _buildFieldLabel('Venue / Ground Name *'),
                    TextFormField(
                      controller: _venueNameController,
                      decoration: _inputDecoration(
                        hint: 'e.g. Royal Palms Arena / Balewadi Stadium',
                      ),
                      style: GoogleFonts.poppins(fontSize: 13),
                      validator: (val) {
                        if (_venueType.requiresPhysicalAddress &&
                            (val == null || val.trim().isEmpty)) {
                          return 'Venue name is required';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 12),
                    _buildFieldLabel('Street Address *'),
                    TextFormField(
                      controller: _addressController,
                      decoration: _inputDecoration(
                        hint: 'e.g. Survey No. 45, North Main Road',
                      ),
                      style: GoogleFonts.poppins(fontSize: 13),
                      validator: (val) {
                        if (_venueType.requiresPhysicalAddress &&
                            (val == null || val.trim().isEmpty)) {
                          return 'Address is required';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 12),
                    _buildFieldLabel('City *'),
                    TextFormField(
                      controller: _cityController,
                      decoration: _inputDecoration(hint: 'e.g. Pune'),
                      style: GoogleFonts.poppins(fontSize: 13),
                      validator: (val) => (val ?? '').trim().length < 2
                          ? 'City is required'
                          : null,
                    ),
                  ] else ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: VendorColors.surfaceSubtle,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: VendorColors.border),
                      ),
                      child: Text(
                        'Online events need no venue address. Share the joining link with ticket holders.',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: VendorColors.secondaryText,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildFieldLabel('City (customers near here see it) *'),
                    TextFormField(
                      controller: _cityController,
                      decoration: _inputDecoration(hint: 'e.g. Pune'),
                      style: GoogleFonts.poppins(fontSize: 13),
                      validator: (val) => (val ?? '').trim().length < 2
                          ? 'City is required'
                          : null,
                    ),
                  ],

                  const SizedBox(height: 22),

                  // Tickets & photo
                  _buildSectionHeader(
                    'Tickets & photo',
                    Icons.confirmation_number_outlined,
                  ),
                  const SizedBox(height: 10),
                  _buildFieldLabel('Event poster / photo'),
                  InkWell(
                    onTap: () async {
                      final path = await pickVendorPhoto(
                        context,
                        title: 'Event photo',
                      );
                      if (path != null) setState(() => _photo = path);
                    },
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      height: (_photo ?? '').isNotEmpty ? 170 : 90,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: VendorColors.border),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: (_photo ?? '').isNotEmpty
                          ? LocalPhoto(path: _photo!)
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.add_photo_alternate_outlined,
                                  color: VendorColors.primaryOrange,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  'Add poster',
                                  style: GoogleFonts.poppins(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: VendorColors.primaryOrange,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildFieldLabel('Ticket price (₹)'),
                            TextFormField(
                              controller: _priceController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              decoration: _inputDecoration(hint: '0 = free'),
                              style: GoogleFonts.poppins(fontSize: 13),
                              validator: (val) {
                                final t = (val ?? '').trim();
                                if (t.isEmpty) return null;
                                final n = double.tryParse(t);
                                return n == null || n < 0 || n > 100000
                                    ? 'Enter a valid price'
                                    : null;
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildFieldLabel('Total seats'),
                            TextFormField(
                              controller: _seatsController,
                              keyboardType: TextInputType.number,
                              decoration: _inputDecoration(
                                hint: 'Empty = no limit',
                              ),
                              style: GoogleFonts.poppins(fontSize: 13),
                              validator: (val) {
                                final t = (val ?? '').trim();
                                if (t.isEmpty) return null;
                                final n = int.tryParse(t);
                                return n == null || n < 1 || n > 100000
                                    ? 'Enter 1 or more'
                                    : null;
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 22),

                  // Section 4: Additional Details
                  _buildSectionHeader(
                    '4. Organizer & Entry Guidelines',
                    Icons.shield_outlined,
                  ),
                  const SizedBox(height: 10),

                  _buildFieldLabel('Organizer / Brand Name'),
                  TextFormField(
                    controller: _organizerController,
                    decoration: _inputDecoration(hint: 'Who is organising it'),
                    style: GoogleFonts.poppins(fontSize: 13),
                  ),

                  const SizedBox(height: 12),
                  _buildFieldLabel('Age Guidance / Restrictions (Optional)'),
                  TextFormField(
                    controller: _ageGuidanceController,
                    decoration: _inputDecoration(
                      hint: 'e.g. 18+ Only, Family Friendly, All Ages Welcome',
                    ),
                    style: GoogleFonts.poppins(fontSize: 13),
                  ),

                  const SizedBox(height: 12),
                  _buildFieldLabel(
                    'Event Instructions & Guidelines (Optional)',
                  ),
                  TextFormField(
                    controller: _instructionsController,
                    maxLines: 2,
                    decoration: _inputDecoration(
                      hint:
                          'e.g. Gates open 1 hour before start. Outside food prohibited.',
                    ),
                    style: GoogleFonts.poppins(fontSize: 13),
                  ),

                  const SizedBox(height: 12),
                  _buildFieldLabel('Inquiry Contact Mobile or Email'),
                  TextFormField(
                    controller: _contactController,
                    decoration: _inputDecoration(
                      hint: 'Email or 10-digit mobile number',
                    ),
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
        primaryLabel: _saving ? 'Publishing...' : 'Publish event',
        primaryIcon: Icons.check_circle_outline_rounded,
        onPrimary: _saveDraft,
        loading: _saving,
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return FormSectionHeader(title: title, icon: icon);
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
