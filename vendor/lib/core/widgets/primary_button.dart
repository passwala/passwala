import 'package:flutter/material.dart' hide Text;
import '../i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/vendor_colors.dart';

enum ButtonVariant { primary, secondary, outline, text }

class PrimaryButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final ButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final double? width;
  final double height;
  final double borderRadius;

  const PrimaryButton({
    super.key,
    required this.text,
    this.onPressed,
    this.variant = ButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.width = double.infinity,
    this.height = 54,
    this.borderRadius = 14,
  });

  @override
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final bool isEnabled = widget.onPressed != null && !widget.isLoading;

    Color textColor;
    BoxDecoration decoration;

    switch (widget.variant) {
      case ButtonVariant.primary:
        textColor = Colors.white;
        decoration = BoxDecoration(
          gradient: isEnabled
              ? VendorColors.primaryGradient
              : LinearGradient(
                  colors: [
                    VendorColors.primaryOrange.withValues(alpha: 0.4),
                    VendorColors.secondaryOrange.withValues(alpha: 0.4),
                  ],
                ),
          borderRadius: BorderRadius.circular(widget.borderRadius),
          boxShadow: isEnabled && !_isPressed
              ? [
                  BoxShadow(
                    color: VendorColors.primaryOrange.withValues(alpha: 0.28),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        );
        break;

      case ButtonVariant.secondary:
        textColor = VendorColors.primaryOrange;
        decoration = BoxDecoration(
          color: VendorColors.lightOrange,
          borderRadius: BorderRadius.circular(widget.borderRadius),
        );
        break;

      case ButtonVariant.outline:
        textColor = VendorColors.primaryText;
        decoration = BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(widget.borderRadius),
          border: Border.all(color: VendorColors.border, width: 1.2),
        );
        break;

      case ButtonVariant.text:
        textColor = VendorColors.primaryOrange;
        decoration = const BoxDecoration(color: Colors.transparent);
        break;
    }

    return AnimatedScale(
      scale: _isPressed && isEnabled ? 0.98 : 1.0,
      duration: const Duration(milliseconds: 100),
      child: Container(
        width: widget.width,
        height: widget.height,
        decoration: decoration,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            onHighlightChanged: (highlighted) {
              if (mounted) {
                setState(() => _isPressed = highlighted);
              }
            },
            onTap: isEnabled ? widget.onPressed : null,
            child: Center(
              child: widget.isLoading
                  ? SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        valueColor: AlwaysStoppedAnimation<Color>(textColor),
                      ),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (widget.icon != null) ...[
                          Icon(widget.icon, size: 20, color: textColor),
                          const SizedBox(width: 8),
                        ],
                        Flexible(
                          child: Text(
                            widget.text,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.2,
                              color: textColor,
                            ),
                          ),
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
