import 'package:flutter/material.dart' hide Text;
import '../i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';

import '../api/vendor_api.dart';
import '../theme/vendor_colors.dart';

/// Runs a login. If the account is already logged in on another phone, asks
/// the vendor; on "Continue here" it runs again and that phone is logged out.
/// Any other error, or "Cancel", is rethrown as it was.
Future<T> loginWithDeviceCheck<T>(
  BuildContext context,
  Future<T> Function({required bool replaceOtherDevice}) attempt,
) async {
  try {
    return await attempt(replaceOtherDevice: false);
  } on VendorApiException catch (e) {
    if (e.code != 'DEVICE_IN_USE' || !context.mounted) rethrow;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Already logged in',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
        content: Text(
          'This business account is logged in on another phone. Continue '
          'here? That phone will be logged out.',
          style: GoogleFonts.poppins(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(color: VendorColors.secondaryText),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: VendorColors.primaryOrange,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              'Continue here',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) rethrow;
    return attempt(replaceOtherDevice: true);
  }
}
