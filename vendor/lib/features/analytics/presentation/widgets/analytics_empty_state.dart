import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import '../../../../core/widgets/empty_illustration.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';

class AnalyticsEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;

  const AnalyticsEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: VendorColors.border),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          EmptyIllustration(
            icon: icon,
            size: 130,
            accents: const [Icons.bar_chart_rounded, Icons.trending_up_rounded],
          ),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: VendorColors.primaryText,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 12.5,
              color: VendorColors.secondaryText,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
