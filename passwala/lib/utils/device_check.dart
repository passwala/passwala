import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/app_colors.dart';

/// Login refused because the number is already logged in on another phone.
/// Asks the user; if they confirm, [retry] runs again with replaceOtherDevice.
/// Otherwise the original result is returned unchanged.
Future<Map<String, dynamic>> resolveDeviceConflict(
  BuildContext context,
  Map<String, dynamic> result,
  Future<Map<String, dynamic>> Function() retry,
) async {
  if (result['code'] != 'DEVICE_IN_USE') return result;

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(
        'Already logged in',
        style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
      ),
      content: Text(
        'This number is logged in on another phone. Continue here? '
        'That phone will be logged out.',
        style: GoogleFonts.poppins(fontSize: 14),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(
            'Cancel',
            style: GoogleFonts.poppins(color: AppColors.textSecondary),
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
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
  if (confirmed != true) return result;
  return retry();
}
