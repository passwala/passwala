import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../data/models/vendor_service_draft.dart';
import 'service_draft_status_badge.dart';
import 'service_pricing_type_badge.dart';

/// Comprehensive preview card detailing a service's full specifications.
class ServicePreviewCard extends StatelessWidget {
  final VendorServiceDraft service;

  const ServicePreviewCard({super.key, required this.service});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: VendorColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  service.categoryName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: VendorColors.secondaryText,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ServiceDraftStatusBadge(status: service.draftStatus),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            service.serviceName,
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: VendorColors.primaryText,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                service.formattedPrice,
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: VendorColors.primaryOrange,
                ),
              ),
              const SizedBox(width: 8),
              ServicePricingTypeBadge(pricingType: service.pricingType),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            service.shortDescription,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: VendorColors.secondaryText,
              height: 1.4,
            ),
          ),
          if (service.detailedDescription != null &&
              service.detailedDescription!.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Divider(height: 1, color: VendorColors.borderSubtle),
            const SizedBox(height: 12),
            Text(
              'Detailed Scope',
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: VendorColors.primaryText,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              service.detailedDescription!,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: VendorColors.secondaryText,
                height: 1.4,
              ),
            ),
          ],
          const SizedBox(height: 12),
          const Divider(height: 1, color: VendorColors.borderSubtle),
          const SizedBox(height: 12),
          _buildInfoRow(
            service.serviceLocationType.icon,
            'Location Delivery',
            service.serviceLocationType.label,
          ),
          if (service.serviceDurationMinutes != null) ...[
            const SizedBox(height: 8),
            _buildInfoRow(
              Icons.schedule_rounded,
              'Estimated Duration',
              '${service.serviceDurationMinutes} minutes',
            ),
          ],
          if (service.inclusions != null && service.inclusions!.isNotEmpty) ...[
            const SizedBox(height: 8),
            _buildInfoRow(
              Icons.check_circle_outline_rounded,
              'Inclusions',
              service.inclusions!,
            ),
          ],
          if (service.exclusions != null && service.exclusions!.isNotEmpty) ...[
            const SizedBox(height: 8),
            _buildInfoRow(
              Icons.remove_circle_outline_rounded,
              'Exclusions',
              service.exclusions!,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: VendorColors.secondaryText),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: TextSpan(
              text: '$label: ',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: VendorColors.primaryText,
              ),
              children: [
                TextSpan(
                  text: value,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: VendorColors.secondaryText,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
