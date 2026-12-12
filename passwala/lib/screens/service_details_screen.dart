import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../controllers/saved_items_controller.dart';
import 'service_booking_screen.dart';
import 'service_listing_screen.dart';
import 'service_review_screen.dart';
import 'shop_details_screen.dart';

/// Passwala – Screen 26: Service Details Screen
///
/// Features:
/// 1. Large Provider Cover Section:
///    - Actual image or warm Apple-style vector placeholder
///    - Floating back button, local favourite toggle, share button, and report overflow menu
/// 2. Provider Basic Information:
///    - Provider name, category pill, verified badge, and verified ratings
///    - Live availability status pill
/// 3. Quick Action Buttons:
///    - Call Provider (enabled only when phone exists)
///    - Get Directions (enabled only when address exists)
///    - Share Provider
/// 4. About Provider Section:
///    - Genuine description or clean fallback
/// 5. Services Offered:
///    - Chips list of specific services or clean fallback
/// 6. Pricing Details:
///    - Starting price and price unit (only when supplied)
/// 7. Working Hours & Location:
///    - Available schedule & address (no fake map tiles)
/// 8. Customer Reviews Section:
///    - Reusable review cards or "No reviews available yet."
/// 9. Report Provider Bottom Sheet:
///    - Frontend reporting options with confirmation feedback
/// 10. Fixed Bottom Action Area:
///    - "Book Service" primary button with transparent pending-backend modal
/// 11. Responsive Desktop Wrapper (> 600px)
class ServiceDetailsScreen extends StatefulWidget {
  final ServiceProvider provider;
  final List<ShopReview>? reviews;
  final VoidCallback? onHomeTap;
  final VoidCallback? onExploreTap;
  final VoidCallback? onBookingsTap;
  final VoidCallback? onProfileTap;

  const ServiceDetailsScreen({
    super.key,
    required this.provider,
    this.reviews,
    this.onHomeTap,
    this.onExploreTap,
    this.onBookingsTap,
    this.onProfileTap,
  });

  @override
  State<ServiceDetailsScreen> createState() => _ServiceDetailsScreenState();
}

class _ServiceDetailsScreenState extends State<ServiceDetailsScreen> {
  late bool _isFavourite;

  @override
  void initState() {
    super.initState();
    _isFavourite =
        SavedItemsController.instance.isServiceSaved(widget.provider.id) ||
        widget.provider.isFavourite;
  }

  void _toggleFavourite() {
    SavedItemsController.instance.toggleService(widget.provider);
    setState(() {
      _isFavourite = SavedItemsController.instance.isServiceSaved(
        widget.provider.id,
      );
    });

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isFavourite
              ? '${widget.provider.name} saved to favourites'
              : '${widget.provider.name} removed from favourites',
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF171717),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _handleShare() {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.share_outlined, color: Colors.white, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Sharing "${widget.provider.name}"...',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF171717),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _handleCall() {
    final phone = widget.provider.contactPhone;
    if (phone == null || phone.trim().isEmpty) return;

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.call_outlined, color: Colors.white, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Dialling $phone...',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF171717),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _handleDirections() {
    final address = widget.provider.address;
    if (address == null || address.trim().isEmpty) return;

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(
              Icons.directions_outlined,
              color: Colors.white,
              size: 18,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Navigating to ${widget.provider.name}...',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF171717),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showReportSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) =>
          _ReportProviderBottomSheet(providerName: widget.provider.name),
    );
  }

  void _handleBookService() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ServiceBookingScreen(
          provider: widget.provider,
          onHomeTap: widget.onHomeTap,
          onExploreTap: widget.onExploreTap,
          onBookingsTap: widget.onBookingsTap,
          onProfileTap: widget.onProfileTap,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth > 600;

        Widget content = Scaffold(
          backgroundColor: const Color(0xFFFAFAFA),
          body: Stack(
            children: [
              // Scrollable Content
              Positioned.fill(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: 110),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. Cover Section
                      _buildCoverSection(),

                      // 2. Provider Basic Information
                      _buildBasicInfoSection(),

                      const SizedBox(height: 16),

                      // 3. Quick Action Buttons
                      _buildQuickActionButtons(),

                      const SizedBox(height: 16),

                      // 4. About Provider Section
                      _buildAboutSection(),

                      const SizedBox(height: 16),

                      // 5. Services Offered
                      _buildServicesSection(),

                      const SizedBox(height: 16),

                      // 6. Pricing Details
                      _buildPricingSection(),

                      const SizedBox(height: 16),

                      // 7. Working Hours & Location
                      _buildWorkingHoursAndLocationSection(),

                      const SizedBox(height: 16),

                      // 8. Customer Reviews Section
                      _buildReviewsSection(),

                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),

              // 10. Fixed Bottom Action Area
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: _buildBottomActionArea(),
              ),
            ],
          ),
        );

        if (isDesktop) {
          return Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 480),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: const Color(0xFFEDEDED)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: content,
            ),
          );
        }

        return content;
      },
    );
  }

  // ==========================================
  // 1. COVER SECTION
  // ==========================================

  Widget _buildCoverSection() {
    final hasImage =
        widget.provider.imageUrl != null &&
        widget.provider.imageUrl!.trim().isNotEmpty;

    return Stack(
      children: [
        // Cover Image or Warm Placeholder
        Container(
          width: double.infinity,
          height: 280,
          color: const Color(0xFFF5F5F5),
          child: hasImage
              ? Image.network(
                  widget.provider.imageUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (ctx, err, st) => _buildCoverPlaceholder(),
                )
              : _buildCoverPlaceholder(),
        ),

        // Gradient overlay
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.45),
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.5),
                ],
                stops: const [0.0, 0.4, 1.0],
              ),
            ),
          ),
        ),

        // Floating Top Bar
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  _buildFloatingButton(
                    icon: Icons.arrow_back_ios_new_rounded,
                    onTap: () => Navigator.of(context).maybePop(),
                  ),
                  const Spacer(),
                  _buildFloatingButton(
                    icon: _isFavourite
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    iconColor: _isFavourite
                        ? const Color(0xFFEF4444)
                        : Colors.white,
                    onTap: _toggleFavourite,
                  ),
                  const SizedBox(width: 10),
                  _buildFloatingButton(
                    icon: Icons.share_outlined,
                    onTap: _handleShare,
                  ),
                  const SizedBox(width: 10),
                  _buildMoreMenuButton(),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCoverPlaceholder() {
    return Container(
      color: AppColors.lightOrange.withValues(alpha: 0.6),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.3),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Center(
                child: Icon(
                  Icons.handyman_outlined,
                  size: 36,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              widget.provider.serviceCategory,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingButton({
    required IconData icon,
    Color iconColor = Colors.white,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.35),
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.25),
              width: 1,
            ),
          ),
          child: Icon(icon, size: 20, color: iconColor),
        ),
      ),
    );
  }

  Widget _buildMoreMenuButton() {
    return PopupMenuButton<String>(
      onSelected: (val) {
        if (val == 'share') {
          _handleShare();
        } else if (val == 'report') {
          _showReportSheet();
        }
      },
      elevation: 6,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      offset: const Offset(0, 48),
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'share',
          child: Row(
            children: [
              const Icon(
                Icons.share_outlined,
                size: 18,
                color: Color(0xFF171717),
              ),
              const SizedBox(width: 12),
              Text(
                'Share Provider',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF171717),
                ),
              ),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'report',
          child: Row(
            children: [
              const Icon(
                Icons.flag_outlined,
                size: 18,
                color: Color(0xFFEF4444),
              ),
              const SizedBox(width: 12),
              Text(
                'Report Provider',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFFEF4444),
                ),
              ),
            ],
          ),
        ),
      ],
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.35),
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.25),
            width: 1,
          ),
        ),
        child: const Icon(
          Icons.more_vert_rounded,
          size: 20,
          color: Colors.white,
        ),
      ),
    );
  }

  // ==========================================
  // 2. BASIC INFO SECTION
  // ==========================================

  Widget _buildBasicInfoSection() {
    final hasRating = widget.provider.rating != null;
    final hasDistance =
        widget.provider.distance != null &&
        widget.provider.distance!.trim().isNotEmpty;
    final hasAvailability = widget.provider.isAvailable != null;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFEDEDED), width: 1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Category pill, Verified badge & Availability
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.lightOrange,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  widget.provider.serviceCategory,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),

              if (widget.provider.isVerified) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF1E6),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.verified_rounded,
                        size: 14,
                        color: Color(0xFFFF6B00),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Verified Pro',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF9A3412),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const Spacer(),

              if (hasAvailability)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: widget.provider.isAvailable!
                        ? const Color(0xFFECFDF5)
                        : const Color(0xFFFEF2F2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: widget.provider.isAvailable!
                              ? const Color(0xFF10B981)
                              : const Color(0xFFEF4444),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        widget.provider.isAvailable!
                            ? 'Available'
                            : 'Unavailable',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: widget.provider.isAvailable!
                              ? const Color(0xFF047857)
                              : const Color(0xFFB91C1C),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),

          const SizedBox(height: 12),

          // Provider Name
          Text(
            widget.provider.name,
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF171717),
              height: 1.25,
            ),
          ),

          const SizedBox(height: 8),

          // Rating & Distance Row
          Row(
            children: [
              if (hasRating) ...[
                const Icon(
                  Icons.star_rounded,
                  size: 18,
                  color: Color(0xFFFFB800),
                ),
                const SizedBox(width: 4),
                Text(
                  widget.provider.rating!.toStringAsFixed(1),
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF171717),
                  ),
                ),
                if (widget.provider.reviewCount != null) ...[
                  const SizedBox(width: 4),
                  Text(
                    '(${widget.provider.reviewCount} verified reviews)',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: const Color(0xFF6B6B6B),
                    ),
                  ),
                ],
              ],
              if (hasRating && hasDistance) ...[
                const SizedBox(width: 10),
                const Text('•', style: TextStyle(color: Color(0xFFD4D4D4))),
                const SizedBox(width: 10),
              ],
              if (hasDistance) ...[
                const Icon(
                  Icons.location_on_outlined,
                  size: 14,
                  color: Color(0xFF6B6B6B),
                ),
                const SizedBox(width: 4),
                Text(
                  widget.provider.distance!,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: const Color(0xFF6B6B6B),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  // ==========================================
  // 3. QUICK ACTION BUTTONS
  // ==========================================

  Widget _buildQuickActionButtons() {
    final hasPhone =
        widget.provider.contactPhone != null &&
        widget.provider.contactPhone!.trim().isNotEmpty;
    final hasAddress =
        widget.provider.address != null &&
        widget.provider.address!.trim().isNotEmpty;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: _buildActionButton(
              icon: Icons.call_outlined,
              label: 'Call Pro',
              isEnabled: hasPhone,
              onTap: hasPhone ? _handleCall : null,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildActionButton(
              icon: Icons.directions_outlined,
              label: 'Directions',
              isEnabled: hasAddress,
              onTap: hasAddress ? _handleDirections : null,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildActionButton(
              icon: Icons.share_outlined,
              label: 'Share',
              isEnabled: true,
              onTap: _handleShare,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required bool isEnabled,
    VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isEnabled ? onTap : null,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: isEnabled ? Colors.white : const Color(0xFFFAFAFA),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isEnabled
                  ? const Color(0xFFEDEDED)
                  : const Color(0xFFEDEDED),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 20,
                color: isEnabled ? AppColors.primary : const Color(0xFFB0B0B0),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isEnabled
                      ? const Color(0xFF171717)
                      : const Color(0xFFB0B0B0),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // 4. ABOUT PROVIDER SECTION
  // ==========================================

  Widget _buildAboutSection() {
    final hasDescription =
        widget.provider.description != null &&
        widget.provider.description!.trim().isNotEmpty;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFEDEDED)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.person_outline_rounded,
                  size: 18,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'About Provider',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF171717),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              hasDescription
                  ? widget.provider.description!
                  : 'Provider description is not available yet.',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: hasDescription
                    ? const Color(0xFF333333)
                    : const Color(0xFF6B6B6B),
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // 5. SERVICES OFFERED
  // ==========================================

  Widget _buildServicesSection() {
    final services = widget.provider.servicesOffered;
    final hasServices = services != null && services.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFEDEDED)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.build_circle_outlined,
                  size: 18,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Services Offered',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF171717),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (hasServices)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: services.map((s) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFAFAFA),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFEDEDED)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.check_circle_rounded,
                          size: 14,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          s,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF171717),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              )
            else
              Text(
                'Service list will be available soon.',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF6B6B6B),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // 6. PRICING SECTION
  // ==========================================

  Widget _buildPricingSection() {
    final hasPrice = widget.provider.startingPrice != null;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFEDEDED)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.payments_outlined,
                  size: 18,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Pricing & Rate Card',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF171717),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (hasPrice)
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    'Starting from ',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF6B6B6B),
                    ),
                  ),
                  Text(
                    '₹${widget.provider.startingPrice!.toStringAsFixed(0)}',
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF171717),
                    ),
                  ),
                  if (widget.provider.priceUnit != null) ...[
                    Text(
                      ' / ${widget.provider.priceUnit}',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF6B6B6B),
                      ),
                    ),
                  ],
                ],
              )
            else
              Text(
                'Pricing details are available upon consultation.',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF6B6B6B),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // 7. WORKING HOURS & LOCATION
  // ==========================================

  Widget _buildWorkingHoursAndLocationSection() {
    final hasHours =
        widget.provider.workingHours != null &&
        widget.provider.workingHours!.isNotEmpty;
    final hasAddress =
        widget.provider.address != null && widget.provider.address!.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFEDEDED)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hours
            Row(
              children: [
                const Icon(
                  Icons.schedule_rounded,
                  size: 18,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Working Hours',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF171717),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              hasHours
                  ? widget.provider.workingHours!
                  : 'Working hours are available upon request.',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: hasHours
                    ? const Color(0xFF333333)
                    : const Color(0xFF6B6B6B),
              ),
            ),

            const SizedBox(height: 14),
            const Divider(height: 1, color: Color(0xFFEDEDED)),
            const SizedBox(height: 14),

            // Location
            Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 18,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Service Area & Address',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF171717),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              hasAddress
                  ? widget.provider.address!
                  : 'Service area will be confirmed based on your location.',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: hasAddress
                    ? const Color(0xFF333333)
                    : const Color(0xFF6B6B6B),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // 8. CUSTOMER REVIEWS SECTION
  // ==========================================

  Widget _buildReviewsSection() {
    final reviews = widget.reviews;
    final hasReviews = reviews != null && reviews.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFEDEDED)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.rate_review_outlined,
                  size: 18,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Customer Reviews',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF171717),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (hasReviews)
              ...reviews.map((r) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFAFAFA),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              r.customerName,
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const Spacer(),
                            Row(
                              children: [
                                const Icon(
                                  Icons.star_rounded,
                                  size: 14,
                                  color: Color(0xFFFFB800),
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  r.rating.toStringAsFixed(1),
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          r.reviewText,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: const Color(0xFF555555),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              })
            else
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFFFAFAFA),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.chat_bubble_outline_rounded,
                      size: 28,
                      color: Color(0xFFB0B0B0),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'No reviews available yet.',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF171717),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Be the first to share your experience once you book.',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: const Color(0xFF6B6B6B),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ServiceReviewScreen(
                        providerName: widget.provider.name,
                        providerCategory: widget.provider.serviceCategory,
                      ),
                    ),
                  );
                },
                icon: const Icon(
                  Icons.rate_review_outlined,
                  size: 16,
                  color: AppColors.primary,
                ),
                label: Text(
                  'Rate this Service Professional',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.primary),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // 10. FIXED BOTTOM ACTION AREA
  // ==========================================

  Widget _buildBottomActionArea() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(
          top: BorderSide(color: Color(0xFFEDEDED), width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: _handleBookService,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Text(
              'Book Service',
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.2,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ==========================================
// REPORT PROVIDER BOTTOM SHEET
// ==========================================

class _ReportProviderBottomSheet extends StatefulWidget {
  final String providerName;

  const _ReportProviderBottomSheet({required this.providerName});

  @override
  State<_ReportProviderBottomSheet> createState() =>
      _ReportProviderBottomSheetState();
}

class _ReportProviderBottomSheetState
    extends State<_ReportProviderBottomSheet> {
  int _selectedReasonIndex = -1;

  final List<String> _reasons = const [
    'Incorrect contact or service details',
    'Provider unreachable or no response',
    'Unprofessional or suspicious conduct',
    'Fake listing or identity fraud',
    'Other issue',
  ];

  void _submitReport() {
    if (_selectedReasonIndex == -1) return;

    Navigator.of(context).pop();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Thank you. We have received your feedback regarding ${widget.providerName}.',
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF171717),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFEDEDED),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Report Provider',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF171717),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Help us maintain verified local services for ${widget.providerName}.',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF6B6B6B),
              ),
            ),
            const SizedBox(height: 18),
            ...List.generate(_reasons.length, (index) {
              final isSelected = _selectedReasonIndex == index;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: InkWell(
                  onTap: () {
                    setState(() {
                      _selectedReasonIndex = index;
                    });
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.lightOrange.withValues(alpha: 0.5)
                          : const Color(0xFFFAFAFA),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primary
                            : const Color(0xFFEDEDED),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isSelected
                              ? Icons.radio_button_checked_rounded
                              : Icons.radio_button_off_rounded,
                          size: 18,
                          color: isSelected
                              ? AppColors.primary
                              : const Color(0xFF6B6B6B),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _reasons[index],
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              color: isSelected
                                  ? const Color(0xFF171717)
                                  : const Color(0xFF333333),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _selectedReasonIndex != -1 ? _submitReport : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: const Color(0xFFEDEDED),
                  disabledForegroundColor: const Color(0xFF9E9E9E),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Submit Report',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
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
