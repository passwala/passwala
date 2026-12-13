import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/app_colors.dart';
import '../services/api_service.dart';
import 'home_screen.dart';

/// Verifies an email with a 6 digit code sent by mail. The email is put on
/// the profile only once the code is right (also for a changed email).
///
/// With [isPhone], [email] is a new mobile number instead and the code comes
/// on WhatsApp; the number changes only once the OTP is right.
///
/// From Sign Up ([continueToHome]) it then sets [pendingPassword] and opens
/// Home. From Profile it closes and returns true when verified.
class EmailVerifyScreen extends StatefulWidget {
  final String email;
  final String? pendingPassword;
  final bool continueToHome;
  final bool isPhone;

  const EmailVerifyScreen({
    super.key,
    required this.email,
    this.pendingPassword,
    this.continueToHome = false,
    this.isPhone = false,
  });

  @override
  State<EmailVerifyScreen> createState() => _EmailVerifyScreenState();
}

class _EmailVerifyScreenState extends State<EmailVerifyScreen> {
  final _codeController = TextEditingController();
  final _api = ApiService();
  bool _sending = false;
  bool _verifying = false;
  String? _error;
  String? _info;
  int _resendIn = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _sendCode();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _codeController.dispose();
    super.dispose();
  }

  void _startCountdown() {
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

  Future<void> _sendCode() async {
    setState(() {
      _sending = true;
      _error = null;
    });
    final r = widget.isPhone
        ? await _api.sendPhoneChangeOtp(widget.email)
        : await _api.sendEmailCode(email: widget.email);
    if (!mounted) return;
    setState(() => _sending = false);
    if (r.ok && r.data['alreadyVerified'] == true) {
      await _done();
      return;
    }
    if (!r.ok) {
      setState(() => _error = r.error ?? 'Could not send the code.');
      if (r.status == 429) _startCountdown();
      return;
    }
    final devCode = (r.data['code'] ?? r.data['otp'])
        ?.toString(); // only from a local test server
    if (devCode != null) _codeController.text = devCode;
    setState(
      () => _info = widget.isPhone
          ? 'OTP sent. Check WhatsApp on the new number.'
          : 'Code sent. Check your inbox (and Spam folder).',
    );
    _startCountdown();
  }

  Future<void> _verify() async {
    final code = _codeController.text.trim();
    if (!RegExp(r'^\d{6}$').hasMatch(code)) {
      setState(
        () => _error = widget.isPhone
            ? 'Enter the 6 digit OTP from WhatsApp.'
            : 'Enter the 6 digit code from the email.',
      );
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _verifying = true;
      _error = null;
    });
    final r = widget.isPhone
        ? await _api.verifyPhoneChange(widget.email, code)
        : await _api.verifyEmailCode(code, email: widget.email);
    if (!mounted) return;
    if (!r.ok) {
      setState(() {
        _verifying = false;
        _error = r.error ?? 'Could not verify the code.';
      });
      return;
    }
    final password = widget.pendingPassword;
    if (password != null && password.isNotEmpty) {
      final p = await _api.setPassword(password);
      if (!mounted) return;
      if (!p.ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Email verified, but the password was not saved: ${p.error}. '
              'Set it in Profile → Set Password.',
            ),
          ),
        );
      }
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF16A34A),
        content: Text(
          widget.isPhone ? 'Mobile number changed ✓' : 'Email verified ✓',
        ),
      ),
    );
    await _done();
  }

  Future<void> _done() async {
    if (!mounted) return;
    if (widget.continueToHome) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (route) => false,
      );
    } else {
      Navigator.of(context).pop(true);
    }
  }

  void _skip() {
    if (widget.continueToHome) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (route) => false,
      );
    } else {
      Navigator.of(context).pop(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: !widget.continueToHome,
        title: Text(
          widget.isPhone ? 'Verify Mobile' : 'Verify Email',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 76,
                  height: 76,
                  decoration: const BoxDecoration(
                    color: AppColors.lightOrange,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    widget.isPhone
                        ? Icons.phonelink_lock_rounded
                        : Icons.mark_email_read_outlined,
                    color: AppColors.primary,
                    size: 38,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                widget.isPhone ? 'Check WhatsApp' : 'Check your email',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text.rich(
                TextSpan(
                  text: widget.isPhone
                      ? 'We sent a 6 digit OTP on WhatsApp to\n'
                      : 'We sent a 6 digit code to\n',
                  children: [
                    TextSpan(
                      text: widget.email,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 13.5,
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              TextField(
                key: const Key('email_code'),
                controller: _codeController,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                maxLength: 6,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onSubmitted: (_) => _verify(),
                style: GoogleFonts.poppins(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 10,
                ),
                decoration: InputDecoration(
                  counterText: '',
                  hintText: '••••••',
                  hintStyle: GoogleFonts.poppins(
                    fontSize: 26,
                    letterSpacing: 10,
                    color: AppColors.textMuted,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                      color: AppColors.primary,
                      width: 1.6,
                    ),
                  ),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 10),
                Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    color: Colors.red.shade700,
                  ),
                ),
              ] else if (_info != null) ...[
                const SizedBox(height: 10),
                Text(
                  _info!,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
              const SizedBox(height: 20),
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  key: const Key('email_verify_button'),
                  onPressed: _verifying || _sending ? null : _verify,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    _verifying
                        ? 'Verifying...'
                        : (widget.isPhone ? 'Verify Mobile' : 'Verify Email'),
                    style: GoogleFonts.poppins(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: _sending || _resendIn > 0 ? null : _sendCode,
                child: Text(
                  _sending
                      ? 'Sending...'
                      : _resendIn > 0
                      ? 'Resend code in ${_resendIn}s'
                      : 'Resend code',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w700,
                    color: _resendIn > 0 || _sending
                        ? AppColors.textMuted
                        : AppColors.primary,
                  ),
                ),
              ),
              TextButton(
                onPressed: _skip,
                child: Text(
                  widget.continueToHome ? 'Skip for now' : 'Later',
                  style: GoogleFonts.poppins(color: AppColors.textSecondary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
