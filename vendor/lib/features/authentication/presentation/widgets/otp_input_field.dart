import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';

class OtpInputField extends StatefulWidget {
  final int length;
  final ValueChanged<String> onCompleted;
  final ValueChanged<String>? onChanged;
  final bool hasError;

  const OtpInputField({
    super.key,
    this.length = 6,
    required this.onCompleted,
    this.onChanged,
    this.hasError = false,
  });

  @override
  State<OtpInputField> createState() => OtpInputFieldState();
}

class OtpInputFieldState extends State<OtpInputField> {
  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _focusNodes;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(widget.length, (_) => TextEditingController());
    _focusNodes = List.generate(widget.length, (_) => FocusNode());
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  void clear() {
    for (final c in _controllers) {
      c.clear();
    }
    if (_focusNodes.isNotEmpty) {
      _focusNodes[0].requestFocus();
    }
  }

  String get otpCode => _controllers.map((c) => c.text).join();

  void _onDigitChanged(int index, String value) {
    // Check if pasted multiple digits
    if (value.length > 1) {
      final digits = value.replaceAll(RegExp(r'\D'), '');
      for (int i = 0; i < widget.length; i++) {
        if (i < digits.length) {
          _controllers[i].text = digits[i];
        } else {
          _controllers[i].clear();
        }
      }
      final filled = otpCode;
      widget.onChanged?.call(filled);
      if (filled.length == widget.length) {
        _focusNodes.last.unfocus();
        widget.onCompleted(filled);
      } else {
        final nextIdx = digits.length.clamp(0, widget.length - 1);
        _focusNodes[nextIdx].requestFocus();
      }
      return;
    }

    widget.onChanged?.call(otpCode);

    if (value.isNotEmpty) {
      if (index < widget.length - 1) {
        _focusNodes[index + 1].requestFocus();
      } else {
        _focusNodes[index].unfocus();
      }
    }

    if (otpCode.length == widget.length) {
      widget.onCompleted(otpCode);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(widget.length, (index) {
        final focusNode = _focusNodes[index];
        final controller = _controllers[index];

        return SizedBox(
          width: 46,
          height: 54,
          child: CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.backspace): () {
                if (controller.text.isEmpty && index > 0) {
                  _controllers[index - 1].clear();
                  _focusNodes[index - 1].requestFocus();
                  widget.onChanged?.call(otpCode);
                }
              },
            },
            child: Focus(
              onFocusChange: (_) => setState(() {}),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: widget.hasError
                        ? const Color(0xFFDC2626)
                        : focusNode.hasFocus
                        ? VendorColors.primaryOrange
                        : controller.text.isNotEmpty
                        ? VendorColors.primaryText
                        : VendorColors.border,
                    width: focusNode.hasFocus ? 2.0 : 1.2,
                  ),
                  boxShadow: focusNode.hasFocus
                      ? [
                          BoxShadow(
                            color: VendorColors.primaryOrange.withValues(
                              alpha: 0.15,
                            ),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: TextField(
                  controller: controller,
                  focusNode: focusNode,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: widget.hasError
                        ? const Color(0xFFDC2626)
                        : VendorColors.primaryText,
                  ),
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    counterText: '',
                    contentPadding: EdgeInsets.zero,
                  ),
                  onChanged: (val) => _onDigitChanged(index, val),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
