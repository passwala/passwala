import 'dart:async';

import 'package:flutter/material.dart' hide Text;
import '../i18n/app_i18n.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../api/vendor_api.dart';
import '../theme/vendor_colors.dart';

/// Sends a 6 digit code to a NEW email or mobile number and checks it.
/// The account changes only when the code is right; returns true then.
Future<bool> verifyNewContact(
  BuildContext context, {
  required String target,
  required bool isPhone,
}) async {
  final ok = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    isDismissible: false,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _VerifyCodeSheet(target: target, isPhone: isPhone),
  );
  return ok == true;
}

class _VerifyCodeSheet extends StatefulWidget {
  final String target;
  final bool isPhone;

  const _VerifyCodeSheet({required this.target, required this.isPhone});

  @override
  State<_VerifyCodeSheet> createState() => _VerifyCodeSheetState();
}

class _VerifyCodeSheetState extends State<_VerifyCodeSheet> {
  final _code = TextEditingController();
  final _api = VendorApi.instance;
  bool _sending = false;
  bool _verifying = false;
  String? _error;
  String? _info;
  int _resendIn = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _send();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    super.dispose();
  }

  void _countdown() {
    _timer?.cancel();
    setState(() => _resendIn = 60);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted || _resendIn <= 1) {
        t.cancel();
        if (mounted) setState(() => _resendIn = 0);
        return;
      }
      setState(() => _resendIn--);
    });
  }

  Future<void> _send() async {
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final r = widget.isPhone
          ? await _api.sendPhoneChangeOtp(widget.target)
          : await _api.sendEmailCode(email: widget.target);
      final dev = (r['code'] ?? r['otp'])?.toString(); // local test server only
      if (dev != null) _code.text = dev;
      if (!mounted) return;
      setState(
        () => _info = widget.isPhone
            ? 'OTP sent on WhatsApp.'
            : 'Code sent. Check inbox and Spam.',
      );
      _countdown();
    } on VendorApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
      if (e.status == 429) _countdown();
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _verify() async {
    final code = _code.text.trim();
    if (!RegExp(r'^\d{6}$').hasMatch(code)) {
      setState(() => _error = 'Enter the 6 digit code.');
      return;
    }
    setState(() {
      _verifying = true;
      _error = null;
    });
    try {
      if (widget.isPhone) {
        await _api.verifyPhoneChange(widget.target, code);
      } else {
        await _api.verifyEmailCode(code, email: widget.target);
      }
      if (mounted) Navigator.of(context).pop(true);
    } on VendorApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _verifying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final shown = widget.isPhone ? '+91 ${widget.target}' : widget.target;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        22,
        18,
        22,
        MediaQuery.of(context).viewInsets.bottom + 22,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 58,
              height: 58,
              decoration: const BoxDecoration(
                color: VendorColors.lightOrange,
                shape: BoxShape.circle,
              ),
              child: Icon(
                widget.isPhone
                    ? Icons.phonelink_lock_rounded
                    : Icons.mark_email_read_outlined,
                color: VendorColors.primaryOrange,
                size: 28,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            widget.isPhone ? 'Verify new mobile' : 'Verify new email',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text.rich(
            TextSpan(
              text: widget.isPhone
                  ? 'Enter the WhatsApp OTP sent to\n'
                  : 'Enter the code mailed to\n',
              children: [
                TextSpan(
                  text: shown,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: VendorColors.secondaryText,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'It changes on your account only after this.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 11.5,
              color: VendorColors.secondaryText,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            key: const Key('change_code'),
            controller: _code,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            maxLength: 6,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onSubmitted: (_) => _verify(),
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              letterSpacing: 10,
            ),
            decoration: const InputDecoration(
              counterText: '',
              hintText: '••••••',
            ),
          ),
          if (_error != null || _info != null) ...[
            const SizedBox(height: 8),
            Text(
              _error ?? _info!,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                color: _error != null
                    ? const Color(0xFFB91C1C)
                    : VendorColors.secondaryText,
              ),
            ),
          ],
          const SizedBox(height: 16),
          SizedBox(
            height: 50,
            child: ElevatedButton(
              key: const Key('change_verify'),
              onPressed: _verifying || _sending ? null : _verify,
              child: Text(_verifying ? 'Verifying...' : 'Verify'),
            ),
          ),
          Row(
            children: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancel'),
              ),
              const Spacer(),
              TextButton(
                onPressed: _sending || _resendIn > 0 ? null : _send,
                child: Text(
                  _sending
                      ? 'Sending...'
                      : _resendIn > 0
                      ? 'Resend in ${_resendIn}s'
                      : 'Resend code',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
