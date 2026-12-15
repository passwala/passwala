// Draws the Android launcher icons from the Passwala P-pin mark:
//   flutter test test/launcher_icon_test.dart --dart-define=ICON_RES=<android res folder>
// Without ICON_RES it only checks that the icon builds.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:passwala_vendor/core/widgets/shop_mark_glyph.dart';

const _res = String.fromEnvironment('ICON_RES');
// iPhone icon: --dart-define=IOS_ICON=<path to a 1024 px png>
const _iosIcon = String.fromEnvironment('IOS_ICON');

const _densities = {
  'mdpi': 1.0,
  'hdpi': 1.5,
  'xhdpi': 2.0,
  'xxhdpi': 3.0,
  'xxxhdpi': 4.0,
};

const _orange = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFFFF8A24), Color(0xFFFF5A00)],
);

/// Legacy icon (48dp): orange rounded square, white P.
Widget _legacy() => Container(
  width: 48,
  height: 48,
  decoration: BoxDecoration(
    gradient: _orange,
    borderRadius: BorderRadius.circular(12),
  ),
  padding: const EdgeInsets.all(8),
  child: _p(),
);

/// Adaptive foreground (108dp, content inside the 66dp safe circle).
Widget _foreground() => SizedBox(
  width: 108,
  height: 108,
  child: Padding(padding: const EdgeInsets.all(30), child: _p()),
);

Widget _p() => const FittedBox(child: ShopMarkGlyph(size: 100));

Future<void> _render(
  WidgetTester tester,
  Widget child,
  double dp,
  String Function(String density) pathFor,
) async {
  final key = GlobalKey();
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Align(
        alignment: Alignment.topLeft,
        child: RepaintBoundary(key: key, child: child),
      ),
    ),
  );
  await tester.runAsync(() async {
    for (final e in find.byType(Image).evaluate()) {
      await precacheImage((e.widget as Image).image, e);
    }
  });
  await tester.pump();
  expect(tester.takeException(), isNull);
  if (_res.isEmpty) return;
  final boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  for (final d in _densities.entries) {
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: d.value);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      File(pathFor(d.key))
        ..createSync(recursive: true)
        ..writeAsBytesSync(png!.buffer.asUint8List());
    });
  }
}

void main() {
  testWidgets('legacy launcher icon', (tester) async {
    await _render(
      tester,
      _legacy(),
      48,
      (d) => '$_res/mipmap-$d/ic_launcher.png',
    );
  });

  testWidgets('iPhone icon (square, iOS rounds the corners)', (tester) async {
    final key = GlobalKey();
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          child: RepaintBoundary(
            key: key,
            child: Container(
              width: 256,
              height: 256,
              decoration: const BoxDecoration(gradient: _orange),
              padding: const EdgeInsets.all(48),
              child: _p(),
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    if (_iosIcon.isEmpty) return;
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 4);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      File(_iosIcon)
        ..createSync(recursive: true)
        ..writeAsBytesSync(png!.buffer.asUint8List());
    });
  });

  testWidgets('adaptive foreground', (tester) async {
    await _render(
      tester,
      _foreground(),
      108,
      (d) => '$_res/mipmap-$d/ic_launcher_foreground.png',
    );
  });
}
