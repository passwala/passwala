import 'package:flutter/material.dart';
import '../../../../core/widgets/awning.dart';
import '../../../../core/widgets/shop_mark_glyph.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/state/vendor_session.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/vendor_category_card.dart';
import '../../../../core/widgets/passwala_mark.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../authentication/presentation/screens/vendor_login_screen.dart';
import '../../../authentication/presentation/screens/vendor_phone_login_screen.dart';
import '../../../authentication/presentation/screens/vendor_registration_screen.dart';

/// SCREEN 05 – VENDOR GET STARTED SCREEN
/// Orange hero with the shop illustration, then the ways to log in.
class VendorGetStartedScreen extends StatelessWidget {
  const VendorGetStartedScreen({super.key});

  void _push(BuildContext context, Widget page) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    final type = VendorSession.instance.type;
    return Scaffold(
      backgroundColor: Colors.white,
      body: ResponsiveLayout(
        padding: EdgeInsets.zero,
        scrollable: false,
        child: Column(
          children: [
            // Hero
            Expanded(
              flex: 8,
              child: ClipPath(
                clipper: const ScallopClipper(scallop: 44, depth: 16),
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFFFF8A24), Color(0xFFFF5A00)],
                    ),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        right: -60,
                        top: top - 20,
                        child: Opacity(
                          opacity: 0.10,
                          child: ShopMarkGlyph(size: 230),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(24, top + 16, 24, 38),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                PasswalaMark(size: 40, inverted: true),
                                SizedBox(width: 10),
                                PasswalaWordmark(
                                  fontSize: 18,
                                  onOrange: true,
                                  stacked: false,
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            Expanded(
                              child: Center(
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(28),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(
                                          alpha: 0.15,
                                        ),
                                        blurRadius: 30,
                                        offset: const Offset(0, 14),
                                      ),
                                    ],
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: Image.asset(
                                    'assets/images/vendor_welcome_illustration.jpg',
                                    fit: BoxFit.cover,
                                    cacheWidth: 900,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Text + actions
            Expanded(
              flex: 12,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 18, 24, 12),
                  child: Column(
                    children: [
                      _TypeChip(type: type),
                      const SizedBox(height: 12),
                      Text.rich(
                        TextSpan(
                          text: 'Sell more in your ',
                          children: [
                            TextSpan(
                              text: 'neighbourhood',
                              style: GoogleFonts.poppins(
                                color: VendorColors.primaryOrange,
                              ),
                            ),
                          ],
                        ),
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                          color: VendorColors.primaryText,
                        ),
                      ),
                      const Spacer(),
                      const Row(
                        children: [
                          _Perk(
                            icon: Icons.near_me_rounded,
                            text: 'Customers\nnearby',
                          ),
                          _Perk(
                            icon: Icons.notifications_active_rounded,
                            text: 'Instant\norder alerts',
                          ),
                          _Perk(
                            icon: Icons.bar_chart_rounded,
                            text: 'Daily sales\nat a glance',
                          ),
                        ],
                      ),
                      const Spacer(),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton.icon(
                          onPressed: () =>
                              _push(context, const VendorPhoneLoginScreen()),
                          icon: const Icon(
                            Icons.phone_iphone_rounded,
                            size: 20,
                          ),
                          label: Text(
                            'Login with phone',
                            style: GoogleFonts.poppins(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: OutlinedButton.icon(
                          onPressed: () =>
                              _push(context, const VendorLoginScreen()),
                          icon: const Icon(
                            Icons.alternate_email_rounded,
                            size: 20,
                          ),
                          label: Text(
                            'Login with email',
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(
                              color: VendorColors.primaryOrange,
                              width: 1.4,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Expanded(
                            child: Divider(color: VendorColors.border),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Text(
                              'New to Passwala?',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: VendorColors.secondaryText,
                              ),
                            ),
                          ),
                          const Expanded(
                            child: Divider(color: VendorColors.border),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: FilledButton.icon(
                          onPressed: () =>
                              _push(context, const VendorRegistrationScreen()),
                          icon: const Icon(
                            Icons.person_add_alt_1_rounded,
                            size: 20,
                          ),
                          label: Text(
                            'Create account',
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          style: FilledButton.styleFrom(
                            backgroundColor: VendorColors.lightOrange,
                            foregroundColor: VendorColors.primaryOrange,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                        ),
                      ),
                    ],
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

/// "Selling: Shop  ·  Change" pill under the hero.
class _TypeChip extends StatelessWidget {
  final VendorCategoryType type;

  const _TypeChip({required this.type});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(6, 5, 6, 5),
      decoration: BoxDecoration(
        color: VendorColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: VendorColors.lightOrange),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: const BoxDecoration(
              color: VendorColors.primaryOrange,
              shape: BoxShape.circle,
            ),
            child: Icon(type.icon, size: 14, color: Colors.white),
          ),
          const SizedBox(width: 8),
          Text(
            'Selling: ${type.shortName}',
            style: GoogleFonts.poppins(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: VendorColors.primaryText,
            ),
          ),
          const SizedBox(width: 6),
          GestureDetector(
            onTap: () => Navigator.of(context).maybePop(),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Change',
                style: GoogleFonts.poppins(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: VendorColors.primaryOrange,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Perk extends StatelessWidget {
  final IconData icon;
  final String text;

  const _Perk({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: VendorColors.lightOrange,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, size: 21, color: VendorColors.primaryOrange),
          ),
          const SizedBox(height: 6),
          Text(
            text,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 11,
              height: 1.3,
              color: VendorColors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }
}
