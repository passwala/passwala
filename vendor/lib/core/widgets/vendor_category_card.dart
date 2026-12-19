import 'package:flutter/material.dart' hide Text;
import '../i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/vendor_colors.dart';

enum VendorCategoryType { retailShop, localServices, eventOrganizer }

extension VendorCategoryTypeExtension on VendorCategoryType {
  String get title {
    switch (this) {
      case VendorCategoryType.retailShop:
        return 'Shop / Retail';
      case VendorCategoryType.localServices:
        return 'Home / Local Services';
      case VendorCategoryType.eventOrganizer:
        return 'Event Organizer';
    }
  }

  IconData get icon {
    switch (this) {
      case VendorCategoryType.retailShop:
        return Icons.storefront_rounded;
      case VendorCategoryType.localServices:
        return Icons.home_repair_service_rounded;
      case VendorCategoryType.eventOrganizer:
        return Icons.confirmation_number_rounded;
    }
  }
}

class VendorCategoryData {
  final VendorCategoryType type;
  final String title;
  final String subtitle;
  final String tag;
  final IconData icon;
  final Color iconColor;

  const VendorCategoryData({
    required this.type,
    required this.title,
    required this.subtitle,
    required this.tag,
    required this.icon,
    required this.iconColor,
  });

  static const List<VendorCategoryData> allCategories = [
    VendorCategoryData(
      type: VendorCategoryType.retailShop,
      title: 'Shop / Retail',
      subtitle: 'Sell products and manage orders.',
      tag: 'Products & Delivery',
      icon: Icons.storefront_rounded,
      iconColor: VendorColors.primaryOrange,
    ),
    VendorCategoryData(
      type: VendorCategoryType.localServices,
      title: 'Home / Local Services',
      subtitle: 'Offer services and manage appointments.',
      tag: 'On-Demand & Bookings',
      icon: Icons.home_repair_service_rounded,
      iconColor: Color(0xFF059669),
    ),
    VendorCategoryData(
      type: VendorCategoryType.eventOrganizer,
      title: 'Event Organizer',
      subtitle: 'Create events and manage ticket bookings.',
      tag: 'Tickets & Shows',
      icon: Icons.confirmation_number_rounded,
      iconColor: Color(0xFFEA580C),
    ),
  ];
}

class VendorCategoryCard extends StatefulWidget {
  final VendorCategoryData data;
  final bool isSelected;
  final VoidCallback onTap;

  const VendorCategoryCard({
    super.key,
    required this.data,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<VendorCategoryCard> createState() => _VendorCategoryCardState();
}

class _VendorCategoryCardState extends State<VendorCategoryCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isSelected = widget.isSelected;

    return AnimatedScale(
      scale: _isHovered ? 0.99 : 1.0,
      duration: const Duration(milliseconds: 120),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: isSelected
              ? VendorColors.lightOrange.withValues(alpha: 0.65)
              : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected
                ? VendorColors.primaryOrange
                : VendorColors.border,
            width: isSelected ? 2.0 : 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? VendorColors.primaryOrange.withValues(alpha: 0.14)
                  : Colors.black.withValues(alpha: 0.03),
              blurRadius: isSelected ? 16 : 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onHighlightChanged: (highlighted) {
              if (mounted) setState(() => _isHovered = highlighted);
            },
            onTap: widget.onTap,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Leading Category Icon Container
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? VendorColors.white
                          : widget.data.iconColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isSelected
                            ? VendorColors.primaryOrange.withValues(alpha: 0.25)
                            : Colors.transparent,
                      ),
                    ),
                    child: Icon(
                      widget.data.icon,
                      size: 26,
                      color: isSelected
                          ? VendorColors.primaryOrange
                          : widget.data.iconColor,
                    ),
                  ),
                  const SizedBox(width: 16),

                  // Middle Titles & Subtitles
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                widget.data.title,
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: VendorColors.primaryText,
                                  letterSpacing: -0.2,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.data.subtitle,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                            color: VendorColors.secondaryText,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.white
                                : VendorColors.surfaceSubtle,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            widget.data.tag,
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? VendorColors.primaryOrange
                                  : VendorColors.secondaryText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Trailing Selection Checkmark Indicator
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSelected
                          ? VendorColors.primaryOrange
                          : Colors.white,
                      border: Border.all(
                        color: isSelected
                            ? VendorColors.primaryOrange
                            : VendorColors.border,
                        width: 2,
                      ),
                    ),
                    child: isSelected
                        ? const Center(
                            child: Icon(
                              Icons.check_rounded,
                              size: 16,
                              color: Colors.white,
                            ),
                          )
                        : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
