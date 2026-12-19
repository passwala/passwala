import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/form_section.dart';
import '../../../../core/widgets/photo_picker.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../data/models/vendor_tour.dart';
import '../../data/vendor_tour_store.dart';

/// Create a tour (tour == null) or edit one. Saves only through
/// [VendorTourStore], and pops with true once the store has saved it.
class VendorTourFormScreen extends StatefulWidget {
  final VendorTour? tour;

  const VendorTourFormScreen({super.key, this.tour});

  @override
  State<VendorTourFormScreen> createState() => _VendorTourFormScreenState();
}

class _VendorTourFormScreenState extends State<VendorTourFormScreen> {
  static const int _maxPhotos = 6;

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _description;
  late final TextEditingController _from;
  late final TextEditingController _to;
  late final TextEditingController _duration;
  late final TextEditingController _adultPrice;
  late final TextEditingController _childPrice;
  late final TextEditingController _seats;

  late DateTime? _date;
  late List<String> _photos;
  late bool _isOpen;
  bool _childPricing = false;

  bool get _isEdit => widget.tour != null;

  @override
  void initState() {
    super.initState();
    final t = widget.tour;
    _name = TextEditingController(text: t?.name ?? '');
    _description = TextEditingController(text: t?.description ?? '');
    _from = TextEditingController(text: t?.startLocation ?? '');
    _to = TextEditingController(text: t?.destination ?? '');
    _duration = TextEditingController(text: '${t?.durationDays ?? 1}');
    _adultPrice = TextEditingController(
      text: t == null ? '' : '${t.adultPrice}',
    );
    _childPricing = t?.childPrice != null;
    _childPrice = TextEditingController(
      text: t?.childPrice == null ? '' : '${t!.childPrice}',
    );
    _seats = TextEditingController(text: t == null ? '' : '${t.totalSeats}');
    _date = t?.tourDate;
    _photos = List.of(t?.imagePaths ?? const []);
    _isOpen = t?.isOpen ?? true;
  }

  @override
  void dispose() {
    for (final c in [
      _name,
      _description,
      _from,
      _to,
      _duration,
      _adultPrice,
      _childPrice,
      _seats,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _addPhoto() async {
    if (_photos.length >= _maxPhotos) {
      _snack('You can add up to $_maxPhotos photos.');
      return;
    }
    final path = await pickVendorPhoto(context, title: 'Add tour photo');
    if (path != null && mounted) setState(() => _photos.add(path));
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(msg, style: GoogleFonts.poppins(fontSize: 12.5)),
      ),
    );
  }

  int? _parseInt(String s) => int.tryParse(s.trim());

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    if (_date == null) {
      _snack('Pick the tour date.');
      return;
    }

    final adult = _parseInt(_adultPrice.text)!;
    final child = _childPricing ? _parseInt(_childPrice.text) : null;
    final seats = _parseInt(_seats.text)!;

    final tour = VendorTour(
      id: widget.tour?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      name: _name.text.trim(),
      description: _description.text.trim(),
      startLocation: _from.text.trim(),
      destination: _to.text.trim(),
      tourDate: _date!,
      durationDays: _parseInt(_duration.text)!,
      adultPrice: adult,
      childPrice: child,
      totalSeats: seats,
      imagePaths: _photos,
      isOpen: _isOpen,
      bookings: widget.tour?.bookings ?? const [],
      createdAt: widget.tour?.createdAt ?? DateTime.now(),
    );

    final error = _isEdit
        ? VendorTourStore.instance.updateTour(tour)
        : VendorTourStore.instance.addTour(tour);
    if (error != null) {
      _snack(error);
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: formPageColor,
      appBar: AppBar(
        title: Text(
          _isEdit ? 'Edit tour' : 'New tour',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
      ),
      body: AppBackground(
        showAmbientGlow: false,
        child: Form(
          key: _formKey,
          child: ResponsiveLayout(
            scrollable: false,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: ListView(
              children: [
                FormSectionCard(
                  icon: Icons.tour_rounded,
                  title: 'Tour details',
                  children: [
                    _label('Tour name *'),
                    TextFormField(
                      controller: _name,
                      decoration: _decoration('e.g. Jaipur heritage weekend'),
                      style: GoogleFonts.poppins(fontSize: 13),
                      validator: (v) => (v == null || v.trim().length < 3)
                          ? 'Enter a name of at least 3 characters'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    _label('Description *'),
                    TextFormField(
                      controller: _description,
                      minLines: 3,
                      maxLines: 6,
                      decoration: _decoration('What the tour covers'),
                      style: GoogleFonts.poppins(fontSize: 13),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Add a short description'
                          : null,
                    ),
                  ],
                ),
                FormSectionCard(
                  icon: Icons.route_rounded,
                  title: 'Route & schedule',
                  children: [
                    _label('Starting location *'),
                    TextFormField(
                      controller: _from,
                      decoration: _decoration('Pickup point'),
                      style: GoogleFonts.poppins(fontSize: 13),
                      validator: _required('Enter the starting location'),
                    ),
                    const SizedBox(height: 14),
                    _label('Destination *'),
                    TextFormField(
                      controller: _to,
                      decoration: _decoration('Where the tour goes'),
                      style: GoogleFonts.poppins(fontSize: 13),
                      validator: _required('Enter the destination'),
                    ),
                    const SizedBox(height: 14),
                    _label('Tour date *'),
                    InkWell(
                      onTap: _pickDate,
                      borderRadius: BorderRadius.circular(10),
                      child: _fakeField(
                        _date == null ? 'Pick a date' : formatTourDate(_date!),
                        Icons.calendar_month_outlined,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _label('Duration (days) *'),
                    TextFormField(
                      controller: _duration,
                      keyboardType: TextInputType.number,
                      decoration: _decoration('1'),
                      style: GoogleFonts.poppins(fontSize: 13),
                      validator: (v) {
                        final n = _parseInt(v ?? '');
                        if (n == null || n < 1 || n > 365) {
                          return 'Enter 1 to 365 days';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
                FormSectionCard(
                  icon: Icons.payments_rounded,
                  title: 'Pricing & seats',
                  children: [
                    _label('Adult price per person (₹) *'),
                    TextFormField(
                      controller: _adultPrice,
                      keyboardType: TextInputType.number,
                      decoration: _decoration('e.g. 1500'),
                      style: GoogleFonts.poppins(fontSize: 13),
                      validator: (v) {
                        final n = _parseInt(v ?? '');
                        if (n == null || n < 0) return 'Enter a valid price';
                        return null;
                      },
                    ),
                    const SizedBox(height: 6),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeThumbColor: VendorColors.primaryOrange,
                      title: Text(
                        'Offer a child price',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      value: _childPricing,
                      onChanged: (v) => setState(() => _childPricing = v),
                    ),
                    if (_childPricing) ...[
                      _label('Child price per person (₹) *'),
                      TextFormField(
                        controller: _childPrice,
                        keyboardType: TextInputType.number,
                        decoration: _decoration('e.g. 800'),
                        style: GoogleFonts.poppins(fontSize: 13),
                        validator: (v) {
                          final n = _parseInt(v ?? '');
                          if (n == null || n < 0) {
                            return 'Enter a valid child price';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                    ],
                    _label('Total seat capacity *'),
                    TextFormField(
                      controller: _seats,
                      keyboardType: TextInputType.number,
                      decoration: _decoration('e.g. 30'),
                      style: GoogleFonts.poppins(fontSize: 13),
                      validator: (v) {
                        final n = _parseInt(v ?? '');
                        if (n == null || n < 1) return 'Enter at least 1 seat';
                        final booked = widget.tour?.bookedSeats ?? 0;
                        if (n < booked) {
                          return '$booked seats are already booked';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 6),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeThumbColor: VendorColors.primaryOrange,
                      title: Text(
                        'Open for booking',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      value: _isOpen,
                      onChanged: (v) => setState(() => _isOpen = v),
                    ),
                  ],
                ),
                FormSectionCard(
                  icon: Icons.photo_library_rounded,
                  title: 'Tour photos',
                  subtitle: 'Up to $_maxPhotos photos',
                  children: [
                    SizedBox(
                      height: 96,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          InkWell(
                            onTap: _addPhoto,
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              width: 96,
                              height: 96,
                              margin: const EdgeInsets.only(right: 10),
                              decoration: BoxDecoration(
                                color: VendorColors.lightOrange,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: VendorColors.primaryOrange,
                                ),
                              ),
                              child: const Icon(
                                Icons.add_a_photo_outlined,
                                color: VendorColors.primaryOrange,
                              ),
                            ),
                          ),
                          for (var i = 0; i < _photos.length; i++)
                            _photoThumb(i),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: FormBottomBar(
        primaryLabel: _isEdit ? 'Save changes' : 'Create tour',
        primaryIcon: Icons.check_rounded,
        onPrimary: _save,
      ),
    );
  }

  Widget _photoThumb(int i) {
    return Stack(
      children: [
        Container(
          width: 96,
          height: 96,
          margin: const EdgeInsets.only(right: 10),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
          child: LocalPhoto(path: _photos[i], width: 96, height: 96),
        ),
        Positioned(
          top: 2,
          right: 12,
          child: GestureDetector(
            onTap: () => setState(() => _photos.removeAt(i)),
            child: const CircleAvatar(
              radius: 11,
              backgroundColor: Colors.black54,
              child: Icon(Icons.close, size: 14, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  String? Function(String?) _required(String message) {
    return (v) => (v == null || v.trim().isEmpty) ? message : null;
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: GoogleFonts.poppins(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: VendorColors.primaryText,
        ),
      ),
    );
  }

  Widget _fakeField(String text, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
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
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: VendorColors.primaryText,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Icon(icon, size: 18, color: VendorColors.primaryOrange),
        ],
      ),
    );
  }

  InputDecoration _decoration(String hint) {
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
}
