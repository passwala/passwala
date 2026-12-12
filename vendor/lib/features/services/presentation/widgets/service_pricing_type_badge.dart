import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../data/models/vendor_service_draft.dart';

/// Reusable badge displaying the pricing model of a service.
class ServicePricingTypeBadge extends StatelessWidget {
  final ServicePricingType pricingType;

  const ServicePricingTypeBadge({
    super.key,
    required this.pricingType,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
      decoration: BoxDecoration(
        color: VendorColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: VendorColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            pricingType.icon,
            size: 13,
            color: VendorColors.secondaryText,
          ),
          const SizedBox(width: 4),
          Text(
            pricingType.label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: VendorColors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }
}
