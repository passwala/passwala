import 'package:flutter/material.dart' as m;
import 'package:flutter/widgets.dart';
import '../../features/settings/data/models/vendor_security_settings.dart';
import '../../features/settings/data/vendor_settings_store.dart';
import 'translations.dart';

/// Text in the language the vendor picked (English, Hindi or Gujarati).
///
/// Use `tr('...')` for plain strings. Every `Text(...)` in the app goes through
/// [Text] below, which translates the string when a translation exists and
/// shows the English original otherwise.
String tr(String english, [AppLanguage? language]) {
  final lang = language ?? VendorSettingsStore.instance.language;
  if (lang == AppLanguage.english || english.isEmpty) return english;
  final i = lang == AppLanguage.hindi ? 0 : 1;
  final exact = kTranslations[english];
  if (exact != null) return exact[i];

  // "Label (3)", "Label: value", "Label · more": translate the label part.
  final m = RegExp(r'^(.*?)(\s*(?:\(|:|·|•|-\s).*)$').firstMatch(english);
  if (m != null) {
    final head = kTranslations[m.group(1)!.trim()];
    if (head != null) return '${head[i]}${m.group(2)}';
  }
  // "Label *" (required field marker).
  if (english.endsWith(' *')) {
    final head = kTranslations[english.substring(0, english.length - 2)];
    if (head != null) return '${head[i]} *';
  }
  return english;
}

/// Tells every [Text] below it to redraw when the language changes.
class LanguageScope extends InheritedWidget {
  const LanguageScope({super.key, required this.language, required super.child});

  final AppLanguage language;

  static AppLanguage of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LanguageScope>()?.language ??
      VendorSettingsStore.instance.language;

  @override
  bool updateShouldNotify(LanguageScope old) => old.language != language;
}

/// Drop-in replacement for Flutter's [m.Text] that translates its string.
class Text extends StatelessWidget {
  const Text(
    this.data, {
    super.key,
    this.style,
    this.strutStyle,
    this.textAlign,
    this.textDirection,
    this.locale,
    this.softWrap,
    this.overflow,
    this.textScaler,
    this.maxLines,
    this.semanticsLabel,
    this.textWidthBasis,
    this.textHeightBehavior,
    this.selectionColor,
  });

  final String data;
  final TextStyle? style;
  final StrutStyle? strutStyle;
  final TextAlign? textAlign;
  final TextDirection? textDirection;
  final Locale? locale;
  final bool? softWrap;
  final TextOverflow? overflow;
  final TextScaler? textScaler;
  final int? maxLines;
  final String? semanticsLabel;
  final TextWidthBasis? textWidthBasis;
  final TextHeightBehavior? textHeightBehavior;
  final Color? selectionColor;

  /// Rich text is passed through unchanged.
  static Widget rich(
    InlineSpan textSpan, {
    Key? key,
    TextStyle? style,
    TextAlign? textAlign,
    TextOverflow? overflow,
    int? maxLines,
    bool? softWrap,
  }) => m.Text.rich(
    textSpan,
    key: key,
    style: style,
    textAlign: textAlign,
    overflow: overflow,
    maxLines: maxLines,
    softWrap: softWrap,
  );

  @override
  Widget build(BuildContext context) {
    return m.Text(
      tr(data, LanguageScope.of(context)),
      style: style,
      strutStyle: strutStyle,
      textAlign: textAlign,
      textDirection: textDirection,
      locale: locale,
      softWrap: softWrap,
      overflow: overflow,
      textScaler: textScaler,
      maxLines: maxLines,
      semanticsLabel: semanticsLabel,
      textWidthBasis: textWidthBasis,
      textHeightBehavior: textHeightBehavior,
      selectionColor: selectionColor,
    );
  }
}
