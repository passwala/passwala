import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/api/vendor_api.dart';
import '../../../../core/state/vendor_account.dart';
import '../../../../core/state/vendor_sync.dart';
import '../../../../core/theme/vendor_colors.dart';

/// Add another business under the same login. Your name, mobile number, email
/// and ID come from your first account; only the new business is asked.
class VendorAddBusinessScreen extends StatefulWidget {
  const VendorAddBusinessScreen({super.key});

  @override
  State<VendorAddBusinessScreen> createState() =>
      _VendorAddBusinessScreenState();
}

class _VendorAddBusinessScreenState extends State<VendorAddBusinessScreen> {
  String _type = 'shop';
  final _name = TextEditingController();
  final _address = TextEditingController();
  final _city = TextEditingController();
  final _state = TextEditingController();
  final _pin = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    _city.dispose();
    _state.dispose();
    _pin.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    final name = _name.text.trim();
    final address = _address.text.trim();
    final city = _city.text.trim();
    final pin = _pin.text.trim();
    if (name.length < 2) {
      setState(() => _error = 'Enter the business name.');
      return;
    }
    if (address.length < 5) {
      setState(
        () => _error = 'Enter the full address (shop no., building, street).',
      );
      return;
    }
    if (city.length < 2) {
      setState(() => _error = 'Enter the city.');
      return;
    }
    if (!RegExp(r'^[1-9][0-9]{5}$').hasMatch(pin)) {
      setState(() => _error = 'Enter a valid 6 digit PIN code.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final id = await VendorApi.instance.addBusiness(
        vendorType: _type,
        businessName: name,
        addressLine: address,
        city: city,
        state: _state.text.trim().isEmpty ? null : _state.text.trim(),
        pincode: pin,
      );
      final profile = await VendorApi.instance.switchAccount(id);
      if (!mounted) return;
      VendorSync.instance.reset();
      // Next: its photo and a submit, then it opens by admin approval or by
      // itself after the waiting time.
      openDashboardFor(context, profile);
    } on VendorApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'Could not add the business. Please try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  InputDecoration _dec(String label, {String? hint}) => InputDecoration(
    labelText: label,
    hintText: hint,
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: VendorColors.border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: VendorColors.border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(
        color: VendorColors.primaryOrange,
        width: 1.5,
      ),
    ),
  );

  Widget _typeChip(String value, IconData icon, String label) {
    final on = _type == value;
    return Expanded(
      child: InkWell(
        onTap: _busy ? null : () => setState(() => _type = value),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: on ? VendorColors.lightOrange : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: on ? VendorColors.primaryOrange : VendorColors.border,
              width: on ? 1.5 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: on
                    ? VendorColors.primaryOrange
                    : VendorColors.secondaryText,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: on
                      ? VendorColors.primaryOrange
                      : VendorColors.primaryText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: VendorColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: VendorColors.primaryText),
        title: Text(
          'Add another business',
          style: GoogleFonts.poppins(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: VendorColors.primaryText,
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          children: [
            Text(
              'Your name, mobile number, email and ID are taken from your first account. Only the new business is needed.',
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                color: VendorColors.secondaryText,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'What does it do?',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _typeChip('shop', Icons.storefront_rounded, 'Shop'),
                const SizedBox(width: 10),
                _typeChip('service', Icons.handyman_rounded, 'Service'),
                const SizedBox(width: 10),
                _typeChip('event', Icons.confirmation_number_rounded, 'Events'),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: _dec('Business name'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _address,
              maxLines: 2,
              decoration: _dec('Address', hint: 'Shop no., building, street'),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _city,
                    textCapitalization: TextCapitalization.words,
                    decoration: _dec('City'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _state,
                    textCapitalization: TextCapitalization.words,
                    decoration: _dec('State'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _pin,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(6),
              ],
              decoration: _dec('PIN code'),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: VendorColors.lightOrange,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'After this, add a photo and send it. Passwala checks it: an admin can approve it right away, or it opens by itself after about 30 minutes.',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: VendorColors.primaryText,
                  height: 1.4,
                ),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFFDC2626),
                ),
              ),
            ],
            const SizedBox(height: 18),
            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: _busy ? null : _create,
                style: ElevatedButton.styleFrom(
                  backgroundColor: VendorColors.primaryOrange,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: _busy
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        'Add business',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
