import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/api/vendor_api.dart';
import '../../../../core/state/vendor_sync.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../data/vendor_finance_store.dart';

/// Withdraw earnings to the business's own UPI ID. Returns true when asked.
Future<bool> showWithdrawSheet(BuildContext context) async {
  final done = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => const _WithdrawSheet(),
  );
  return done ?? false;
}

class _WithdrawSheet extends StatefulWidget {
  const _WithdrawSheet();

  @override
  State<_WithdrawSheet> createState() => _WithdrawSheetState();
}

class _WithdrawSheetState extends State<_WithdrawSheet> {
  final _amount = TextEditingController();
  final _upi = TextEditingController();
  bool _busy = false;
  bool _sent = false;
  String? _error;

  static final _upiRe = RegExp(r'^[a-zA-Z0-9._-]{2,64}@[a-zA-Z]{2,32}$');

  @override
  void dispose() {
    _amount.dispose();
    _upi.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final store = VendorFinanceStore.instance;
    final amount = double.tryParse(_amount.text.trim());
    final upi = _upi.text.trim();
    if (amount == null || amount <= 0) {
      setState(() => _error = 'Enter a valid amount.');
      return;
    }
    if (amount < store.minPayout) {
      setState(
        () => _error =
            'The smallest withdrawal is ₹${store.minPayout.toStringAsFixed(0)}.',
      );
      return;
    }
    if (amount > store.availableBalance) {
      setState(
        () => _error =
            'You only have ₹${store.availableBalance.toStringAsFixed(2)}.',
      );
      return;
    }
    if (!_upiRe.hasMatch(upi)) {
      setState(() => _error = 'Enter a valid UPI ID, like name@bank.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await VendorSync.instance.requestPayout(amount, upi);
      if (mounted) setState(() => _sent = true);
    } on VendorApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'Could not send the request. Please try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  InputDecoration _dec(String label, {String? prefix}) => InputDecoration(
    labelText: label,
    prefixText: prefix,
    filled: true,
    fillColor: const Color(0xFFFAFAFA),
    border: OutlineInputBorder(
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

  @override
  Widget build(BuildContext context) {
    final store = VendorFinanceStore.instance;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        22,
        20,
        22,
        MediaQuery.of(context).viewInsets.bottom + 22,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: _sent
              ? [
                  const Center(
                    child: Icon(
                      Icons.check_circle_rounded,
                      color: Color(0xFF059669),
                      size: 60,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: Text(
                      'Withdrawal requested',
                      style: GoogleFonts.poppins(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Center(
                    child: Text(
                      'Passwala sends the money to your UPI ID and marks it paid. You can follow it in the ledger.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 12.5,
                        color: VendorColors.secondaryText,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context, true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: VendorColors.primaryOrange,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text('Done'),
                    ),
                  ),
                ]
              : [
                  Text(
                    'Withdraw earnings',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Available ₹${store.availableBalance.toStringAsFixed(2)} · minimum ₹${store.minPayout.toStringAsFixed(0)} · no fee',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: VendorColors.secondaryText,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _amount,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'^\d{0,7}(\.\d{0,2})?'),
                      ),
                    ],
                    decoration: _dec('Amount', prefix: '₹ '),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _upi,
                    keyboardType: TextInputType.emailAddress,
                    autocorrect: false,
                    decoration: _dec('Your UPI ID (e.g. name@bank)'),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      _error!,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFFDC2626),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _busy ? null : _submit,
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
                              'Request withdrawal',
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                    ),
                  ),
                ],
        ),
      ),
    );
  }
}
