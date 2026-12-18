import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../constants/app_colors.dart';
import '../utils/format.dart';
import '../services/api_service.dart';

/// Bottom sheets for Passwala Pay: add money and send money.
/// Both return true when the wallet changed, so the caller can reload it.
Future<bool> showAddMoneySheet(BuildContext context) async {
  final changed = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    isDismissible: false,
    enableDrag: false, // a swipe must not drop a payment in progress
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    builder: (_) => const _AddMoneySheet(),
  );
  return changed ?? false;
}

Future<bool> showSendMoneySheet(BuildContext context) async {
  final changed = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    builder: (_) => const _SendMoneySheet(),
  );
  return changed ?? false;
}

TextStyle _t(double size, FontWeight w, [Color? c]) =>
    GoogleFonts.poppins(fontSize: size, fontWeight: w, color: c ?? const Color(0xFF171717));

Widget _sheetFrame(BuildContext context, String title, List<Widget> children) {
  return Padding(
    padding: EdgeInsets.fromLTRB(
      22,
      18,
      22,
      MediaQuery.of(context).viewInsets.bottom + 22,
    ),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE0E0E0),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(title, style: _t(18, FontWeight.w800)),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    ),
  );
}

Widget _primaryButton(String label, VoidCallback? onTap, {bool busy = false}) {
  return SizedBox(
    width: double.infinity,
    height: 50,
    child: ElevatedButton(
      onPressed: busy ? null : onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      child: busy
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
            )
          : Text(label, style: _t(14, FontWeight.w700, Colors.white)),
    ),
  );
}

InputDecoration _field(String label, {String? prefix, String? hint}) =>
    InputDecoration(
      labelText: label,
      hintText: hint,
      prefixText: prefix,
      filled: true,
      fillColor: const Color(0xFFFAFAFA),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFEDEDED)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFEDEDED)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
    );

double? _amountOf(String text) {
  final v = double.tryParse(text.trim());
  if (v == null || v <= 0) return null;
  if ((v * 100 - (v * 100).round()).abs() > 1e-6) return null; // 2 decimals
  return v;
}

String _newKey() {
  final r = Random.secure();
  return List.generate(20, (_) => r.nextInt(36).toRadixString(36)).join();
}

// ---------------------------------------------------------------------------
//  Add money
// ---------------------------------------------------------------------------
class _AddMoneySheet extends StatefulWidget {
  const _AddMoneySheet();

  @override
  State<_AddMoneySheet> createState() => _AddMoneySheetState();
}

class _AddMoneySheetState extends State<_AddMoneySheet> {
  final _amount = TextEditingController();
  final _utr = TextEditingController();
  bool _upi = false; // own UPI: pay in a UPI app, then send the UTR
  bool _utrSent = false;
  String _payable = ''; // exact amount to pay (own UPI adds paise)
  final _api = ApiService();
  // One key per amount: tapping twice (or retrying after a bad network) gives
  // the same payment instead of a second one.
  String _key = _newKey();
  String? _keyAmount;

  bool _busy = false;
  String? _error;
  String? _paymentId; // set once a payment exists and we are waiting for it
  String _waitingText = '';
  bool _done = false;
  bool _closing = false;
  Timer? _poll;
  int _polls = 0;

  @override
  void dispose() {
    _poll?.cancel();
    _amount.dispose();
    _utr.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    final amount = _amountOf(_amount.text);
    if (amount == null) {
      setState(() => _error = 'Enter a valid amount.');
      return;
    }
    if (_keyAmount != _amount.text.trim()) {
      _key = _newKey();
      _keyAmount = _amount.text.trim();
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final r = await _api.startTopup(amount, _key);
    if (!mounted) return;
    if (!r.ok) {
      setState(() {
        _busy = false;
        _error = r.error ?? 'Could not start the payment.';
      });
      return;
    }
    final payment = Map<String, dynamic>.from(r.data['payment'] as Map);
    final id = payment['id'].toString();
    final status = payment['status']?.toString();
    if (status == 'succeeded') return _finish(true);
    if (status == 'failed' || status == 'cancelled' || status == 'expired') {
      // An old attempt with this key ended: use a fresh key next time.
      _key = _newKey();
      setState(() {
        _busy = false;
        _error = 'That payment did not go through. Please try again.';
      });
      return;
    }

    if (payment['connector'] == 'sandbox') {
      final p = await _api.sandboxPay(id);
      if (!mounted) return;
      if (p.ok) return _finish(true);
      setState(() {
        _busy = false;
        _error = p.error ?? 'Test payment failed.';
      });
      return;
    }

    final url = payment['redirect_url']?.toString();
    final uri = url == null ? null : Uri.tryParse(url);
    var opened = false;
    try {
      opened = uri != null &&
          await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
    if (!mounted) return;
    if (payment['connector'] == 'upi') {
      _payable = Fmt.toDouble(payment['amount']).toStringAsFixed(2);
      // Even if no UPI app opened, the user may pay by other means and send the UTR.
      setState(() {
        _busy = false;
        _upi = true;
        _paymentId = id;
        _utrSent = payment['status'] == 'processing';
        _waitingText = opened
            ? 'Pay exactly ₹$_payable in your UPI app. Your wallet is credited automatically once the bank confirms. If it takes long, enter the 12 digit UTR below.'
            : 'No UPI app opened. Pay exactly ₹$_payable to the Passwala UPI ID with any UPI app. Your wallet is credited automatically once the bank confirms.';
      });
      _startPolling();
      return;
    }
    if (!opened) {
      setState(() {
        _busy = false;
        _error = 'Could not open the payment page.';
      });
      return;
    }
    setState(() {
      _busy = false;
      _paymentId = id;
      _waitingText = 'Complete the payment in your browser or UPI app. '
          'We will add the money as soon as it succeeds.';
    });
    _startPolling();
  }

  void _startPolling() {
    _polls = 0;
    _poll?.cancel();
    _poll = Timer.periodic(const Duration(seconds: 3), (_) => _check());
  }

  Future<void> _sendUtr() async {
    final utr = _utr.text.replaceAll(RegExp(r'\s'), '');
    if (!RegExp(r'^\d{12}$').hasMatch(utr)) {
      setState(() => _error = 'Enter the 12 digit UTR number.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final r = await _api.submitUtr(_paymentId!, utr);
    if (!mounted) return;
    if (!r.ok) {
      setState(() {
        _busy = false;
        _error = r.error ?? 'Could not send the UTR.';
      });
      return;
    }
    setState(() {
      _busy = false;
      _utrSent = true;
      _waitingText = 'Thanks! We are checking your payment. The money is added to your wallet once it is verified. You can close this: you will get a notification.';
    });
    _startPolling();
  }

  Future<void> _check() async {
    final id = _paymentId;
    if (id == null || _closing) return;
    if (++_polls > 200) {
      _poll?.cancel();
      if (mounted) {
        setState(() => _waitingText =
            'Still waiting. If you paid, the money will show in your wallet shortly. You can close this.');
      }
      return;
    }
    final r = await _api.getPayment(id);
    if (!mounted || !r.ok) return;
    final status = (r.data['payment'] as Map?)?['status']?.toString();
    if (status == 'succeeded') {
      _finish(true);
    } else if (status == 'failed' || status == 'cancelled' || status == 'expired') {
      _poll?.cancel();
      setState(() {
        _paymentId = null;
        _upi = false;
        _utrSent = false;
        _key = _newKey();
        _error = 'The payment was not completed.';
      });
    }
  }

  void _finish(bool ok) {
    _poll?.cancel();
    setState(() {
      _busy = false;
      _done = ok;
      _paymentId = null;
    });
  }

  Future<void> _cancel() async {
    _closing = true;
    _poll?.cancel();
    final id = _paymentId;
    if (id != null) {
      // If it was already paid the server keeps it, and the wallet is credited.
      await _api.cancelPayment(id);
    }
    if (mounted) Navigator.pop(context, false);
  }

  @override
  Widget build(BuildContext context) {
    if (_done) {
      return _sheetFrame(context, 'Money added', [
        const Center(
          child: Icon(Icons.check_circle_rounded, color: Color(0xFF16A34A), size: 64),
        ),
        const SizedBox(height: 12),
        Center(
          child: Text(
            '₹${_payable.isEmpty ? _amount.text.trim() : _payable} is now in your Passwala wallet.',
            textAlign: TextAlign.center,
            style: _t(13, FontWeight.w500, const Color(0xFF6B6B6B)),
          ),
        ),
        const SizedBox(height: 20),
        _primaryButton('Done', () => Navigator.pop(context, true)),
      ]);
    }
    if (_paymentId != null && _upi && !_utrSent) {
      return _sheetFrame(context, 'Enter UTR number', [
        Text(
          _waitingText,
          style: _t(12.5, FontWeight.w500, const Color(0xFF6B6B6B)),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _utr,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(12)],
          decoration: _field('UTR / reference number', hint: '12 digits'),
        ),
        if (_error != null) ...[
          const SizedBox(height: 8),
          Text(_error!, style: _t(12, FontWeight.w600, const Color(0xFFDC2626))),
        ],
        const SizedBox(height: 16),
        _primaryButton('Submit UTR', _sendUtr, busy: _busy),
        const SizedBox(height: 8),
        TextButton(
          onPressed: _cancel,
          child: Text('I did not pay: cancel', style: _t(13, FontWeight.w600, const Color(0xFF6B6B6B))),
        ),
      ]);
    }
    if (_paymentId != null) {
      return _sheetFrame(context, _upi ? 'Verifying payment' : 'Waiting for payment', [
        const Center(child: CircularProgressIndicator(color: AppColors.primary)),
        const SizedBox(height: 16),
        Text(
          _waitingText,
          textAlign: TextAlign.center,
          style: _t(12.5, FontWeight.w500, const Color(0xFF6B6B6B)),
        ),
        const SizedBox(height: 18),
        OutlinedButton(
          // After the UTR is sent the payment cannot be cancelled: just close.
          onPressed: _utrSent
              ? () {
                  _closing = true;
                  _poll?.cancel();
                  Navigator.pop(context, false);
                }
              : _cancel,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(46),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          child: Text(_utrSent ? 'Close' : 'Cancel payment', style: _t(13, FontWeight.w700)),
        ),
      ]);
    }
    return _sheetFrame(context, 'Add money to wallet', [
      TextField(
        controller: _amount,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d{0,6}(\.\d{0,2})?'))],
        decoration: _field('Amount', prefix: '₹ '),
        onChanged: (_) => setState(() => _error = null),
      ),
      const SizedBox(height: 12),
      Wrap(
        spacing: 8,
        children: [
          for (final v in const [100, 500, 1000, 2000])
            ActionChip(
              label: Text('+₹$v', style: _t(12, FontWeight.w700, AppColors.primary)),
              backgroundColor: const Color(0xFFFFF1E6),
              side: BorderSide.none,
              onPressed: () => setState(() {
                final cur = _amountOf(_amount.text) ?? 0;
                _amount.text = (cur + v).toStringAsFixed(cur == cur.roundToDouble() ? 0 : 2);
                _error = null;
              }),
            ),
        ],
      ),
      if (_error != null) ...[
        const SizedBox(height: 10),
        Text(_error!, style: _t(12, FontWeight.w600, const Color(0xFFDC2626))),
      ],
      const SizedBox(height: 18),
      _primaryButton('Add money', _start, busy: _busy),
      const SizedBox(height: 8),
      TextButton(
        onPressed: _busy ? null : () => Navigator.pop(context, false),
        child: Text('Close', style: _t(13, FontWeight.w600, const Color(0xFF6B6B6B))),
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
//  Send money
// ---------------------------------------------------------------------------
class _SendMoneySheet extends StatefulWidget {
  const _SendMoneySheet();

  @override
  State<_SendMoneySheet> createState() => _SendMoneySheetState();
}

class _SendMoneySheetState extends State<_SendMoneySheet> {
  final _phone = TextEditingController();
  final _amount = TextEditingController();
  final _note = TextEditingController();
  final _api = ApiService();

  bool _busy = false;
  String? _error;
  String? _receiverName; // masked name once the number was checked
  String? _checkedPhone;
  String? _sentTo;
  double? _sentAmount;

  @override
  void dispose() {
    _phone.dispose();
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _lookup() async {
    final phone = _phone.text.trim();
    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(phone)) {
      setState(() => _error = 'Enter a valid 10 digit mobile number.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final r = await _api.lookupReceiver(phone);
    if (!mounted) return;
    if (!r.ok) {
      setState(() {
        _busy = false;
        _receiverName = null;
        _error = r.error ?? 'Could not check this number.';
      });
      return;
    }
    setState(() {
      _busy = false;
      _checkedPhone = phone;
      _receiverName = (r.data['receiver'] as Map?)?['name']?.toString();
    });
  }

  Future<void> _send() async {
    final amount = _amountOf(_amount.text);
    if (amount == null) {
      setState(() => _error = 'Enter a valid amount.');
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Send ₹${amount.toStringAsFixed(2)}?', style: _t(16, FontWeight.w800)),
        content: Text(
          'To $_receiverName (${_checkedPhone!.substring(0, 2)}******${_checkedPhone!.substring(8)}). This cannot be undone.',
          style: _t(12.5, FontWeight.w500, const Color(0xFF6B6B6B)),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Send')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final note = _note.text.trim();
    final r = await _api.sendMoney(_checkedPhone!, amount, note.isEmpty ? null : note);
    if (!mounted) return;
    if (!r.ok) {
      setState(() {
        _busy = false;
        _error = r.error ?? 'Could not send the money.';
      });
      return;
    }
    setState(() {
      _busy = false;
      _sentTo = _receiverName;
      _sentAmount = amount;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_sentTo != null) {
      return _sheetFrame(context, 'Money sent', [
        const Center(
          child: Icon(Icons.check_circle_rounded, color: Color(0xFF16A34A), size: 64),
        ),
        const SizedBox(height: 12),
        Center(
          child: Text(
            '₹${_sentAmount!.toStringAsFixed(2)} sent to $_sentTo.',
            textAlign: TextAlign.center,
            style: _t(13, FontWeight.w500, const Color(0xFF6B6B6B)),
          ),
        ),
        const SizedBox(height: 20),
        _primaryButton('Done', () => Navigator.pop(context, true)),
      ]);
    }
    return _sheetFrame(context, 'Send money', [
      TextField(
        controller: _phone,
        enabled: _receiverName == null,
        keyboardType: TextInputType.phone,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(10)],
        decoration: _field("Receiver's mobile number", prefix: '+91 '),
      ),
      if (_receiverName == null) ...[
        if (_error != null) ...[
          const SizedBox(height: 10),
          Text(_error!, style: _t(12, FontWeight.w600, const Color(0xFFDC2626))),
        ],
        const SizedBox(height: 16),
        _primaryButton('Check number', _lookup, busy: _busy),
      ] else ...[
        const SizedBox(height: 10),
        Row(
          children: [
            const Icon(Icons.verified_user_rounded, color: Color(0xFF16A34A), size: 18),
            const SizedBox(width: 6),
            Text('Passwala user: $_receiverName', style: _t(12.5, FontWeight.w700)),
            const Spacer(),
            TextButton(
              onPressed: () => setState(() {
                _receiverName = null;
                _checkedPhone = null;
              }),
              child: const Text('Change'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _amount,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d{0,5}(\.\d{0,2})?'))],
          decoration: _field('Amount', prefix: '₹ '),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _note,
          maxLength: 80,
          decoration: _field('Note (optional)'),
        ),
        if (_error != null) ...[
          const SizedBox(height: 4),
          Text(_error!, style: _t(12, FontWeight.w600, const Color(0xFFDC2626))),
        ],
        const SizedBox(height: 14),
        _primaryButton('Send money', _send, busy: _busy),
      ],
    ]);
  }
}
