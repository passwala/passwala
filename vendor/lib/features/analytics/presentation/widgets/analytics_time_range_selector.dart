import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../data/models/analytics_filter.dart';

class AnalyticsTimeRangeSelector extends StatelessWidget {
  final AnalyticsTimeRange selectedRange;
  final ValueChanged<AnalyticsTimeRange> onRangeChanged;

  const AnalyticsTimeRangeSelector({
    super.key,
    required this.selectedRange,
    required this.onRangeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: AnalyticsTimeRange.values.map((range) {
          final isSelected = selectedRange == range;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(range.label),
              selected: isSelected,
              selectedColor: VendorColors.lightOrange,
              backgroundColor: Colors.white,
              side: BorderSide(
                color: isSelected
                    ? VendorColors.primaryOrange
                    : VendorColors.border,
              ),
              labelStyle: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected
                    ? VendorColors.primaryOrange
                    : VendorColors.secondaryText,
              ),
              onSelected: (val) {
                if (val) onRangeChanged(range);
              },
            ),
          );
        }).toList(),
      ),
    );
  }
}
