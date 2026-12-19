import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import '../../../../core/widgets/app_text_scale.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/state/vendor_session.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/passwala_mark.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/vendor_category_card.dart';
import 'vendor_get_started_screen.dart';

/// SCREEN 02 – VENDOR WELCOME SCREEN
/// First choice: does this vendor run a shop, offer services or host events?
class VendorWelcomeScreen extends StatefulWidget {
  const VendorWelcomeScreen({super.key});

  @override
  State<VendorWelcomeScreen> createState() => _VendorWelcomeScreenState();
}

class _VendorWelcomeScreenState extends State<VendorWelcomeScreen> {
  VendorCategoryType? _picked = VendorSession.instance.selectedType;

  static const _style = {
    VendorCategoryType.retailShop: (
      Icons.storefront_rounded,
      Color(0xFFFF6B00),
      Color(0xFFFFF1E6),
    ),
    VendorCategoryType.localServices: (
      Icons.handyman_rounded,
      Color(0xFF0E9F6E),
      Color(0xFFE7F8F1),
    ),
    VendorCategoryType.eventOrganizer: (
      Icons.celebration_rounded,
      Color(0xFF7C3AED),
      Color(0xFFF3EEFF),
    ),
  };

  void _continue() {
    final picked = _picked;
    if (picked == null) return;
    VendorSession.instance.selectedType = picked;
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const VendorGetStartedScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: ResponsiveLayout(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compactIos =
                  needsScroll(context, shorterThan: 640) ||
                  constraints.maxHeight < 620;
              final content = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: compactIos ? MainAxisSize.min : MainAxisSize.max,
                children: [
                  const SizedBox(height: 18),
                  const Row(
                    children: [
                      PasswalaMark(size: 40),
                      SizedBox(width: 10),
                      PasswalaWordmark(fontSize: 18, stacked: false),
                    ],
                  ),
                  if (compactIos)
                    const SizedBox(height: 18)
                  else
                    const Spacer(),
                  Text.rich(
                    TextSpan(
                      text: 'What do you\n',
                      children: [
                        TextSpan(
                          text: 'want to sell?',
                          style: GoogleFonts.poppins(
                            color: VendorColors.primaryOrange,
                          ),
                        ),
                      ],
                    ),
                    style: GoogleFonts.poppins(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      height: 1.15,
                      letterSpacing: -0.6,
                      color: VendorColors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Pick one. We will set up the app for your kind of business.',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      height: 1.45,
                      color: VendorColors.secondaryText,
                    ),
                  ),
                  const SizedBox(height: 22),
                  for (final type in VendorCategoryType.values) ...[
                    _TypeCard(
                      type: type,
                      icon: _style[type]!.$1,
                      color: _style[type]!.$2,
                      tint: _style[type]!.$3,
                      selected: _picked == type,
                      onTap: () => setState(() => _picked = type),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (compactIos)
                    const SizedBox(height: 12)
                  else
                    const Spacer(flex: 2),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: _picked == null ? null : _continue,
                      style: ElevatedButton.styleFrom(
                        disabledBackgroundColor: VendorColors.lightOrange,
                        disabledForegroundColor: VendorColors.primaryOrange,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _picked == null
                                ? 'Choose one to continue'
                                : 'Continue as ${_picked!.shortName}',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (_picked != null) ...[
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward_rounded, size: 20),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              );
              if (compactIos) {
                return SingleChildScrollView(child: content);
              }
              return content;
            },
          ),
        ),
      ),
    );
  }
}

class _TypeCard extends StatelessWidget {
  final VendorCategoryType type;
  final IconData icon;
  final Color color;
  final Color tint;
  final bool selected;
  final VoidCallback onTap;

  const _TypeCard({
    required this.type,
    required this.icon,
    required this.color,
    required this.tint,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: selected ? tint : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: selected ? color : VendorColors.border,
          width: selected ? 2 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: selected ? color : tint,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    icon,
                    color: selected ? Colors.white : color,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        type.shortName,
                        style: GoogleFonts.poppins(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w700,
                          color: VendorColors.primaryText,
                        ),
                      ),
                      Text(
                        type.tagline,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: VendorColors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: selected ? color : Colors.transparent,
                    border: Border.all(
                      color: selected ? color : VendorColors.border,
                      width: 2,
                    ),
                  ),
                  child: selected
                      ? const Icon(
                          Icons.check_rounded,
                          size: 15,
                          color: Colors.white,
                        )
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
