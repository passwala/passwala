import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';

class AuthDivider extends StatelessWidget {
  final String text;

  const AuthDivider({super.key, this.text = 'or continue with'});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: Divider(color: VendorColors.border, thickness: 1),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(
            text,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: VendorColors.secondaryText,
            ),
          ),
        ),
        const Expanded(
          child: Divider(color: VendorColors.border, thickness: 1),
        ),
      ],
    );
  }
}
