import 'package:flutter/material.dart';

/// Keeps text from growing past 120% when a phone's font size is set to
/// "Large": at 130-160% most screens run out of room and overflow (yellow and
/// black stripes) on 5-6 inch phones. Everything up to 120% is respected.
const double kMaxTextScale = 1.2;

Widget clampTextScale(BuildContext context, Widget? child) {
  return MediaQuery.withClampedTextScaling(
    minScaleFactor: 1.0,
    maxScaleFactor: kMaxTextScale,
    child: child ?? const SizedBox.shrink(),
  );
}

/// True on a short screen or with a bigger font: screens that normally fill the
/// height switch to scrolling so nothing is cut off.
bool needsScroll(BuildContext context, {double shorterThan = 700}) {
  final size = MediaQuery.sizeOf(context);
  return size.height < shorterThan ||
      MediaQuery.textScalerOf(context).scale(10) > 11;
}

/// Height of a grid tile that grows with the phone's font size, so its text
/// always fits (a fixed width : height ratio cut the text off on some phones).
double tileHeight(BuildContext context, double base) =>
    base * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, kMaxTextScale);
