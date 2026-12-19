import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/api/vendor_api.dart';
import '../../../../core/state/vendor_sync.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../onboarding/presentation/screens/vendor_welcome_screen.dart';

/// Deletes the business account after a WhatsApp code (Play Store rule:
/// an account made in the app can be deleted in the app).
class VendorDeleteAccountScreen extends StatefulWidget {
  const VendorDeleteAccountScreen({super.key});

  @override
  State<VendorDeleteAccountScreen> createState() =>
      _VendorDeleteAccountScreenState();
}

class _VendorDeleteAccountScreenState extends State<VendorDeleteAccountScreen> {
  static const _red = Color(0xFFDC2626);
  final _code = TextEditingController();
  bool _busy = false;
  String? _sentTo;
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final to = await VendorApi.instance.sendDeleteCode();
      if (mounted) setState(() => _sentTo = to);
    } on VendorApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    if (_code.text.length != 6) {
      setState(() => _error = 'Enter the 6 digit code.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await VendorApi.instance.deleteAccount(_code.text);
      VendorSync.instance.reset();
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const VendorWelcomeScreen()),
        (_) => false,
      );
      messenger.showSnackBar(
        const SnackBar(content: Text('Your business account was deleted.')),
      );
    } on VendorApiException catch (e) {
      if (mounted) {
        setState(() {
          _error = e.message;
          _busy = false;
        });
      }
    }
  }

  Widget _point(IconData icon, String text) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: _red),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: VendorColors.primaryText,
              height: 1.4,
            ),
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        title: Text(
          'Delete account',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: VendorColors.primaryText,
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFFECACA)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'This cannot be undone',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: _red,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _point(
                    Icons.storefront_outlined,
                    'Your shop, services and events are hidden from customers at once.',
                  ),
                  _point(
                    Icons.badge_outlined,
                    'Your business details, documents and payout details are deleted.',
                  ),
                  _point(
                    Icons.receipt_long_outlined,
                    'Customers keep the bills of orders they already placed.',
                  ),
                  _point(
                    Icons.logout_rounded,
                    'You are logged out on every phone.',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (_sentTo == null) ...[
              Text(
                'To confirm, we send a 6 digit code to your WhatsApp number.',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: VendorColors.secondaryText,
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  key: const Key('delete-send-code'),
                  onPressed: _busy ? null : _sendCode,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: VendorColors.primaryOrange,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    _busy ? 'Sending…' : 'Send code on WhatsApp',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ] else ...[
              Text(
                'Code sent to $_sentTo on WhatsApp.',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: VendorColors.secondaryText,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('delete-code-field'),
                controller: _code,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                maxLength: 6,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 8,
                ),
                decoration: const InputDecoration(
                  counterText: '',
                  hintText: '••••••',
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  key: const Key('delete-confirm'),
                  onPressed: _busy ? null : _delete,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _red,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    _busy ? 'Deleting…' : 'Delete my account',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              TextButton(
                onPressed: _busy ? null : _sendCode,
                child: const Text('Send a new code'),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(
                _error!,
                key: const Key('delete-error'),
                style: GoogleFonts.poppins(fontSize: 12.5, color: _red),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
