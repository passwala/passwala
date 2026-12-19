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
import 'vendor_tour_form_screen.dart';

/// Tour details: photos, route, prices, seats and the booking list.
/// Every number is computed from [VendorTourStore], so a recorded booking or
/// a cancellation updates seats and revenue at once.
class VendorTourDetailsScreen extends StatefulWidget {
  final String tourId;

  const VendorTourDetailsScreen({super.key, required this.tourId});

  @override
  State<VendorTourDetailsScreen> createState() =>
      _VendorTourDetailsScreenState();
}

class _VendorTourDetailsScreenState extends State<VendorTourDetailsScreen> {
  void _refresh() {
    if (mounted) setState(() {});
  }

  Future<void> _edit(VendorTour tour) async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => VendorTourFormScreen(tour: tour)));
    _refresh();
  }

  Future<void> _delete(VendorTour tour) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Delete tour?',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
        content: Text(
          '"${tour.name}" and its ${tour.bookings.length} booking record(s) '
          'will be removed.',
          style: GoogleFonts.poppins(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: VendorColors.warning,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    VendorTourStore.instance.deleteTour(tour.id);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _recordBooking(VendorTour tour) async {
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _RecordBookingSheet(tourId: tour.id),
    );
    _refresh();
  }

  Future<void> _cancelBooking(VendorTour tour, VendorTourBooking b) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Cancel booking?',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
        content: Text(
          '${b.customerName}\'s ${b.seats} seat(s) will go back to the tour.',
          style: GoogleFonts.poppins(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: VendorColors.warning,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Cancel booking'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    VendorTourStore.instance.cancelBooking(tourId: tour.id, bookingId: b.id);
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final tour = VendorTourStore.instance.findById(widget.tourId);
    if (tour == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: Text(
            'This tour no longer exists.',
            style: GoogleFonts.poppins(color: VendorColors.secondaryText),
          ),
        ),
      );
    }

    final canBook = tour.isOpen && !tour.isSoldOut;
    final bookings = tour.bookings.reversed.toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          tour.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit tour',
            onPressed: () => _edit(tour),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded),
            tooltip: 'Delete tour',
            onPressed: () => _delete(tour),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: AppBackground(
        showAmbientGlow: false,
        child: ResponsiveLayout(
          scrollable: false,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: ListView(
            children: [
              if (tour.imagePaths.isNotEmpty) ...[
                SizedBox(
                  height: 180,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: tour.imagePaths.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (_, i) => ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: LocalPhoto(
                        path: tour.imagePaths[i],
                        width: 260,
                        height: 180,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
              ],
              _card('Route & schedule', Icons.route_rounded, [
                _row('From', tour.startLocation),
                _row('To', tour.destination),
                _row('Date', formatTourDate(tour.tourDate)),
                _row(
                  'Duration',
                  '${tour.durationDays} day${tour.durationDays == 1 ? '' : 's'}',
                ),
                _row('Bookings', tour.isOpen ? 'Open' : 'Closed'),
                const SizedBox(height: 8),
                Text(
                  tour.description,
                  style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    color: VendorColors.secondaryText,
                  ),
                ),
              ]),
              _card('Seats & pricing', Icons.event_seat_rounded, [
                _row('Adult price', '₹${tour.adultPrice} per person'),
                _row(
                  'Child price',
                  tour.childPrice == null
                      ? 'Not offered'
                      : '₹${tour.childPrice} per child',
                ),
                _row('Total seats', '${tour.totalSeats}'),
                _row('Booked seats', '${tour.bookedSeats}'),
                _row('Seats left', '${tour.availableSeats}'),
                _row('Revenue', '₹${tour.revenue}'),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: tour.totalSeats == 0
                        ? 0
                        : tour.bookedSeats / tour.totalSeats,
                    minHeight: 8,
                    color: VendorColors.primaryOrange,
                    backgroundColor: VendorColors.lightOrange,
                  ),
                ),
              ]),
              _card(
                'Bookings (${tour.bookings.length})',
                Icons.confirmation_number_rounded,
                bookings.isEmpty
                    ? [
                        Text(
                          'No bookings recorded yet.',
                          style: GoogleFonts.poppins(
                            fontSize: 12.5,
                            color: VendorColors.secondaryText,
                          ),
                        ),
                      ]
                    : [for (final b in bookings) _bookingTile(tour, b)],
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: FormBottomBar(
        primaryLabel: !tour.isOpen
            ? 'Bookings closed'
            : tour.isSoldOut
            ? 'Sold out'
            : 'Record booking',
        primaryIcon: Icons.add_rounded,
        onPrimary: canBook ? () => _recordBooking(tour) : null,
      ),
    );
  }

  Widget _card(String title, IconData icon, List<Widget> children) {
    return FormSectionCard(icon: icon, title: title, children: children);
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: VendorColors.secondaryText,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: VendorColors.primaryText,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bookingTile(VendorTour tour, VendorTourBooking b) {
    final parts = [
      if (b.adults > 0) '${b.adults} adult${b.adults == 1 ? '' : 's'}',
      if (b.children > 0) '${b.children} child${b.children == 1 ? '' : 'ren'}',
    ];
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: VendorColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  b.customerName,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: VendorColors.primaryText,
                  ),
                ),
                Text(
                  '${parts.join(', ')}${b.phone == null ? '' : ' • ${b.phone}'}',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: VendorColors.secondaryText,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '₹${b.amount}',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: VendorColors.primaryOrange,
            ),
          ),
          IconButton(
            tooltip: 'Cancel booking',
            icon: const Icon(Icons.close_rounded, size: 18),
            onPressed: () => _cancelBooking(tour, b),
          ),
        ],
      ),
    );
  }
}

/// Bottom sheet that records one booking. Price and seats are checked against
/// the tour by [VendorTourStore.recordBooking]; this sheet only shows the
/// result and keeps itself open on error.
class _RecordBookingSheet extends StatefulWidget {
  final String tourId;

  const _RecordBookingSheet({required this.tourId});

  @override
  State<_RecordBookingSheet> createState() => _RecordBookingSheetState();
}

class _RecordBookingSheetState extends State<_RecordBookingSheet> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _adults = TextEditingController(text: '1');
  final _children = TextEditingController(text: '0');
  String? _error;

  @override
  void initState() {
    super.initState();
    _adults.addListener(() => setState(() {}));
    _children.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _adults.dispose();
    _children.dispose();
    super.dispose();
  }

  int _n(TextEditingController c) => int.tryParse(c.text.trim()) ?? 0;

  void _submit() {
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;
    final tour = VendorTourStore.instance.findById(widget.tourId);
    if (tour == null) {
      setState(() => _error = 'This tour no longer exists.');
      return;
    }
    final adults = _n(_adults);
    final children = _n(_children);
    final error = VendorTourStore.instance.recordBooking(
      tourId: widget.tourId,
      booking: VendorTourBooking(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        customerName: _name.text.trim(),
        phone: _phone.text.trim().isEmpty ? null : _phone.text.trim(),
        adults: adults,
        children: children,
        amount: adults * tour.adultPrice + children * (tour.childPrice ?? 0),
        bookedAt: DateTime.now(),
      ),
    );
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final tour = VendorTourStore.instance.findById(widget.tourId);
    final adults = _n(_adults);
    final children = _n(_children);
    final amount = tour == null
        ? 0
        : adults * tour.adultPrice + children * (tour.childPrice ?? 0);

    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 16,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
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
                'Record booking',
                style: GoogleFonts.poppins(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: VendorColors.primaryText,
                ),
              ),
              if (tour != null)
                Text(
                  '${tour.availableSeats} seat(s) left',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: VendorColors.secondaryText,
                  ),
                ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _name,
                decoration: _decoration('Customer name *'),
                style: GoogleFonts.poppins(fontSize: 13),
                validator: (v) => (v == null || v.trim().length < 2)
                    ? 'Enter the customer name'
                    : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: _decoration('Phone (optional)'),
                style: GoogleFonts.poppins(fontSize: 13),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _adults,
                      keyboardType: TextInputType.number,
                      decoration: _decoration('Adults *'),
                      style: GoogleFonts.poppins(fontSize: 13),
                      validator: (v) {
                        final n = int.tryParse((v ?? '').trim());
                        return (n == null || n < 0) ? 'Invalid' : null;
                      },
                    ),
                  ),
                  if (tour?.childPrice != null) ...[
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _children,
                        keyboardType: TextInputType.number,
                        decoration: _decoration('Children'),
                        style: GoogleFonts.poppins(fontSize: 13),
                        validator: (v) {
                          final n = int.tryParse((v ?? '').trim());
                          return (n == null || n < 0) ? 'Invalid' : null;
                        },
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: VendorColors.lightOrange,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Seats: ${adults + children}   •   Amount: ₹$amount',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: VendorColors.primaryOrange,
                  ),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 10),
                Text(
                  _error!,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: VendorColors.warning,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: VendorColors.primaryOrange,
                  ),
                  onPressed: _submit,
                  child: Text(
                    'Save booking',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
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
