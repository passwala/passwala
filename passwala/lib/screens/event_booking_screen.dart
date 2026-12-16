import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../models/event_model.dart';
import '../models/event_ticket_model.dart';
import '../services/api_service.dart';
import 'event_eticket_screen.dart';
import '../widgets/app_bottom_nav.dart';

/// Passwala – Screen 44: Event Booking & Registration Preview Screen
///
/// Features:
/// 1. Header: "Event Registration" with back button
/// 2. Event Summary Card (Title, Category, Venue, City)
/// 3. Registration Form:
///    - Full Name (Required)
///    - Email Address (Required, formatted)
///    - Mobile Number (Required, 10 digits)
/// 4. Ticket Quantity Selector (Enabled conditionally when seats/pass limits exist)
/// 5. Price Summary Section (Displayed strictly when genuine pricing exists)
/// 6. Review Registration Details Preview
/// 7. Submit Action with Honest Disclaimer (Explaining backend booking is pending)
/// 8. Strict Rule: Never generates fake ticket IDs, QR codes, or payment confirmations
/// 9. Responsive Desktop Wrapper (> 600px)
class EventBookingScreen extends StatefulWidget {
  final EventModel event;
  final String location;

  const EventBookingScreen({
    super.key,
    required this.event,
    required this.location,
  });

  @override
  State<EventBookingScreen> createState() => _EventBookingScreenState();
}

class _EventBookingScreenState extends State<EventBookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _phoneCtrl = TextEditingController();

  int _ticketQuantity = 1;
  String? _ticketId;
  String? _eventDateId;

  /// Up to 5 per booking, never more than the seats left.
  int get _maxTickets {
    final left = _selectedTicket?.availableSeats ?? widget.event.availableSeats;
    return left == null ? 5 : left.clamp(1, 5);
  }

  EventTicketOption? get _selectedTicket {
    for (final t in widget.event.tickets) {
      if (t.id == _ticketId) return t;
    }
    return null;
  }

  /// Price of one ticket: the chosen ticket type, else the event's price.
  double get _unitPrice => _selectedTicket?.price ?? widget.event.price ?? 0;

  String _formatDate(DateTime d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.day)}/${two(d.month)}/${d.year}  ${two(d.hour)}:${two(d.minute)}';
  }

  String? _validationError;
  bool _isBooking = false;

  @override
  void initState() {
    super.initState();
    _ticketId = widget.event.tickets
        .where((t) => !t.soldOut)
        .map((t) => t.id)
        .firstOrNull;
    if (widget.event.dates.isNotEmpty) {
      _eventDateId = widget.event.dates.first.id;
    }
    _prefillFromProfile();
  }

  /// Fill the attendee form with the signed-in user's details.
  Future<void> _prefillFromProfile() async {
    final user = await ApiService().getCurrentUser();
    if (user == null || !mounted) return;
    String v(String k) => user[k]?.toString() ?? '';
    setState(() {
      if (_nameCtrl.text.isEmpty) _nameCtrl.text = v('displayName');
      if (_emailCtrl.text.isEmpty && v('email') != 'null') {
        _emailCtrl.text = v('email');
      }
      if (_phoneCtrl.text.isEmpty) {
        final digits = v('phoneNumber').replaceAll(RegExp(r'\D'), '');
        _phoneCtrl.text = digits.length > 10
            ? digits.substring(digits.length - 10)
            : digits;
      }
    });
  }

  Future<void> _bookOnServer(String name, String email, String phone) async {
    setState(() => _isBooking = true);
    final r = await ApiService().createBooking({
      'kind': 'event',
      'eventId': widget.event.id,
      'quantity': _ticketQuantity,
      'ticketId': ?_ticketId,
      'eventDateId': ?_eventDateId,
      'notes': 'Attendee: $name, $email, $phone',
    });
    if (!mounted) return;
    setState(() => _isBooking = false);
    if (!r.ok) {
      setState(() => _validationError = r.error);
      return;
    }
    final booking = r.data['booking'] as Map<String, dynamic>;
    final pass = EventTicketModel(
      id: booking['reference']?.toString(),
      event: widget.event,
      organizerName: widget.event.organizerName,
      organizerContact: widget.event.organizerContact,
      ticketType: widget.event.isFree ? 'Free Pass' : 'General Admission',
      ticketQuantity: _ticketQuantity,
      attendeeName: name,
      attendeeEmail: email,
      attendeePhone: phone,
      issuedAt: DateTime.now(),
      status: 'Upcoming',
      isPreview: false,
    );
    // Booked: go back to Home and say where the ticket is.
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    nav.popUntil((route) => route.isFirst);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF16A34A),
        duration: const Duration(seconds: 6),
        content: Text(
          'Ticket booked! Booking ID ${pass.id ?? '-'}. See it in My Bookings.',
          style: GoogleFonts.poppins(fontSize: 12.5, color: Colors.white),
        ),
        action: SnackBarAction(
          label: 'VIEW',
          textColor: Colors.white,
          onPressed: () => nav.push(
            MaterialPageRoute(builder: (_) => EventETicketScreen(ticket: pass)),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    final name = _nameCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    final phone = _phoneCtrl.text.trim();

    if (name.isEmpty) {
      setState(
        () => _validationError = 'Please enter your full attendee name.',
      );
      return;
    }

    if (email.isEmpty || !email.contains('@') || !email.contains('.')) {
      setState(() => _validationError = 'Please enter a valid email address.');
      return;
    }

    if (phone.isEmpty || phone.length < 10) {
      setState(
        () => _validationError = 'Please enter a valid 10-digit mobile number.',
      );
      return;
    }

    setState(() => _validationError = null);

    if (_isBooking) return;
    final eventId = widget.event.id ?? '';
    if (RegExp(r'^[0-9a-f-]{36}$').hasMatch(eventId)) {
      ApiService().hasServerSession().then((loggedIn) {
        if (!mounted) return;
        if (loggedIn) {
          _bookOnServer(name, email, phone);
        } else {
          setState(
            () => _validationError = 'Please log in with WhatsApp to book.',
          );
        }
      });
      return;
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        contentPadding: const EdgeInsets.all(24),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                color: AppColors.lightOrange,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.info_outline_rounded,
                color: AppColors.primary,
                size: 34,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Not available online',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'This event is not listed on Passwala, so it cannot be booked here.\n\nNo ticket was issued and no payment was taken.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.confirmation_number_outlined, size: 18),
                label: Text(
                  'Close',
                  style: GoogleFonts.poppins(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                onPressed: () => Navigator.pop(ctx),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: OutlinedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  'Back to Passwala Home',
                  style: GoogleFonts.poppins(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final isDesktop = mediaQuery.size.width > 600;

    Widget body = Scaffold(
      bottomNavigationBar: const AppBottomNav(current: AppTab.bookings),
      backgroundColor: Colors.white,
      appBar: AppBar(
      automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        
        title: Text(
          'Event Registration',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
            letterSpacing: -0.3,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildEventSummaryCard(),
                      const SizedBox(height: 16),
                      if (_validationError != null)
                        _buildValidationErrorBanner(),
                      _buildRegistrationForm(),
                      const SizedBox(height: 16),
                      if (widget.event.dates.isNotEmpty) ...[
                        _buildDatePicker(),
                        const SizedBox(height: 16),
                      ],
                      if (widget.event.tickets.isNotEmpty) ...[
                        _buildTicketPicker(),
                        const SizedBox(height: 16),
                      ],
                      _buildQuantitySelector(),
                      const SizedBox(height: 16),
                      _buildPriceSummary(),
                      const SizedBox(height: 16),
                      _buildReviewSummaryCard(),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
            _buildBottomActionBar(),
          ],
        ),
      ),
    );

    if (!isDesktop) return body;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Center(
        child: Container(
          width: 410,
          height: 870,
          margin: const EdgeInsets.symmetric(vertical: 24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(38),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 36,
                offset: const Offset(0, 16),
              ),
            ],
            border: Border.all(color: const Color(0xFFEDEDED), width: 8),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(30),
            child: body,
          ),
        ),
      ),
    );
  }

  // 1. EVENT SUMMARY
  Widget _buildEventSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.lightBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
              color: AppColors.lightOrange,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.event_seat_rounded,
              color: AppColors.primary,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    widget.event.category,
                    style: GoogleFonts.poppins(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  widget.event.title,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.event.venue ?? widget.location,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildValidationErrorBanner() {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFECACA)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: AppColors.error,
            size: 18,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _validationError!,
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.error,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 2. REGISTRATION FORM
  Widget _buildRegistrationForm() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Attendee Information',
            style: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _nameCtrl,
            onChanged: (_) {
              if (_validationError != null) {
                setState(() => _validationError = null);
              }
            },
            decoration: InputDecoration(
              labelText: 'Full Name *',
              labelStyle: GoogleFonts.poppins(
                fontSize: 12.5,
                color: AppColors.textSecondary,
              ),
              prefixIcon: const Icon(
                Icons.person_outline_rounded,
                size: 20,
                color: AppColors.primary,
              ),
              filled: true,
              fillColor: AppColors.inputBg,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                  color: AppColors.primary,
                  width: 1.5,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            onChanged: (_) {
              if (_validationError != null) {
                setState(() => _validationError = null);
              }
            },
            decoration: InputDecoration(
              labelText: 'Email Address *',
              labelStyle: GoogleFonts.poppins(
                fontSize: 12.5,
                color: AppColors.textSecondary,
              ),
              prefixIcon: const Icon(
                Icons.email_outlined,
                size: 20,
                color: AppColors.primary,
              ),
              filled: true,
              fillColor: AppColors.inputBg,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                  color: AppColors.primary,
                  width: 1.5,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _phoneCtrl,
            keyboardType: TextInputType.phone,
            onChanged: (_) {
              if (_validationError != null) {
                setState(() => _validationError = null);
              }
            },
            decoration: InputDecoration(
              labelText: 'Mobile Number *',
              labelStyle: GoogleFonts.poppins(
                fontSize: 12.5,
                color: AppColors.textSecondary,
              ),
              prefixIcon: const Icon(
                Icons.phone_outlined,
                size: 20,
                color: AppColors.primary,
              ),
              filled: true,
              fillColor: AppColors.inputBg,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                  color: AppColors.primary,
                  width: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 3. QUANTITY SELECTOR
  Widget _choiceCard(String title, List<Widget> chips) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.lightBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: chips),
        ],
      ),
    );
  }

  Widget _buildTicketPicker() {
    return _choiceCard('Choose ticket', [
      for (final t in widget.event.tickets)
        ChoiceChip(
          label: Text(
            '${t.name} · ₹${t.price.toStringAsFixed(0)}'
            '${t.soldOut ? ' · Sold out' : (t.availableSeats != null ? ' · ${t.availableSeats} left' : '')}',
            style: GoogleFonts.poppins(fontSize: 12.5),
          ),
          selected: _ticketId == t.id,
          onSelected: t.soldOut
              ? null
              : (_) => setState(() {
                  _ticketId = t.id;
                  if (_ticketQuantity > _maxTickets) _ticketQuantity = _maxTickets;
                }),
        ),
    ]);
  }

  Widget _buildDatePicker() {
    return _choiceCard('Choose date', [
      for (final d in widget.event.dates)
        ChoiceChip(
          label: Text(
            '${_formatDate(d.startsAt)}'
            '${d.city != null && d.city!.isNotEmpty ? ' · ${d.city}' : ''}',
            style: GoogleFonts.poppins(fontSize: 12.5),
          ),
          selected: _eventDateId == d.id,
          onSelected: (_) => setState(() => _eventDateId = d.id),
        ),
    ]);
  }

  Widget _buildQuantitySelector() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Attendee Passes',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline_rounded),
                    color: _ticketQuantity > 1
                        ? AppColors.primary
                        : AppColors.textMuted,
                    onPressed: _ticketQuantity > 1
                        ? () => setState(() => _ticketQuantity--)
                        : null,
                  ),
                  Text(
                    '$_ticketQuantity',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline_rounded),
                    color: _ticketQuantity < _maxTickets
                        ? AppColors.primary
                        : AppColors.textMuted,
                    onPressed: _ticketQuantity < _maxTickets
                        ? () => setState(() => _ticketQuantity++)
                        : null,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Seats are confirmed when you book. If the event is full, you will see a message.',
            style: GoogleFonts.poppins(
              fontSize: 11.5,
              color: AppColors.textSecondary,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }

  // 4. PRICE SUMMARY
  Widget _buildPriceSummary() {
    final hasPrice = _selectedTicket != null || widget.event.price != null;
    final isFree =
        widget.event.isFree ||
        (widget.event.price != null && widget.event.price == 0);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.lightBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Pricing Summary',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                isFree
                    ? 'Free'
                    : (hasPrice
                          ? '₹${(_unitPrice * _ticketQuantity).toStringAsFixed(0)}'
                          : 'To be confirmed'),
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            isFree
                ? 'This event has no registration or ticket fee.'
                : (hasPrice
                      ? '${_selectedTicket?.name ?? 'Base price'}: ₹${_unitPrice.toStringAsFixed(0)} × $_ticketQuantity.'
                      : 'The organiser has not set a ticket price yet.'),
            style: GoogleFonts.poppins(
              fontSize: 11.5,
              color: AppColors.textSecondary,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }

  // 5. REVIEW SUMMARY CARD
  Widget _buildReviewSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Before you book',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Your booking ID is shown after booking and saved in My Bookings. Pay at the venue unless the organiser says otherwise. You can cancel from My Bookings before the event starts.',
            style: GoogleFonts.poppins(
              fontSize: 11.5,
              color: AppColors.textSecondary,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }

  // 6. BOTTOM ACTION BAR
  Widget _buildBottomActionBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: AppColors.borderLight, width: 1.2),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: _handleSubmit,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    'Confirm Booking',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.arrow_forward_rounded,
                  size: 18,
                  color: Colors.white,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
