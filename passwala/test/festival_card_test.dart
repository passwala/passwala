// The festival greeting on Home: shows on festival days with the
// customer's first name, can be closed for the day, and fits small phones.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:passwala/services/api_service.dart';
import 'package:passwala/widgets/festival_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _shotDir = String.fromEnvironment('SHOT_DIR');

void main() {
  // Widget tests block real HTTP by default; this test runs its own server.
  setUpAll(() => HttpOverrides.global = null);

  late HttpServer server;
  var festivals = <Map<String, dynamic>>[];
  var calls = 0;

  setUp(() async {
    calls = 0;
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((req) async {
      calls++;
      req.response.headers.contentType = ContentType.json;
      if (req.uri.path == '/api/app/festivals/today') {
        req.response.write(
          jsonEncode({
            'success': true,
            'today': '2027-10-29',
            'festivals': festivals,
          }),
        );
      } else {
        req.response.statusCode = 404;
        req.response.write('{}');
      }
      await req.response.close();
    });
    ApiService().setBaseUrl('http://127.0.0.1:${server.port}');
    FlutterSecureStorage.setMockInitialValues({});
  });

  tearDown(() => server.close(force: true));

  Map<String, dynamic> festival(String theme, {String? message, String? art}) =>
      {
        'id': 'f-$theme',
        'name': 'Diwali',
        'greeting': 'Happy Diwali',
        'message':
            message ??
            'May the festival of lights bring joy and prosperity to your home.',
        'emoji': '🪔',
        'theme': theme,
        'art': art,
      };

  Future<void> show(WidgetTester tester, {double width = 360}) async {
    tester.view.physicalSize = Size(width * 3, 800 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: const Color(0xFFFFF7F0),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: RepaintBoundary(
              key: const Key('shot'),
              child: Column(
                children: const [FestivalGreetingCard(), Text('Services')],
              ),
            ),
          ),
        ),
      ),
    );
    // Real HTTP needs real time.
    for (
      var i = 0;
      i < 20 && find.text('PASSWALA WISHES YOU').evaluate().isEmpty;
      i++
    ) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }
    await tester.pump(const Duration(milliseconds: 600));
  }

  Future<void> shot(WidgetTester tester, String name) async {
    if (_shotDir.isEmpty) return;
    final boundary =
        tester.renderObject(find.byKey(const Key('shot')))
            as RenderRepaintBoundary;
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 2);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$_shotDir/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  }

  testWidgets('greets the customer by first name on a festival day', (
    tester,
  ) async {
    festivals = [festival('marigold', art: 'diwali')];
    SharedPreferences.setMockInitialValues({
      'currentUser': jsonEncode({'id': 'u1', 'displayName': 'Karan Dave'}),
    });
    await show(tester);
    expect(find.text('Happy Diwali, Karan!'), findsOneWidget);
    expect(find.textContaining('festival of lights'), findsOneWidget);
    expect(
      find.image(const AssetImage('assets/festivals/diwali.png')),
      findsOneWidget,
      reason: 'the picture picked in the admin panel',
    );
    expect(find.text('🪔'), findsNothing, reason: 'picture replaces the emoji');
    expect(tester.takeException(), isNull);
    await shot(tester, 'festival_marigold');
  });

  testWidgets('closed card stays closed for the rest of the day', (
    tester,
  ) async {
    festivals = [festival('rose')];
    SharedPreferences.setMockInitialValues({});
    await show(tester);
    expect(
      find.text('Happy Diwali!'),
      findsOneWidget,
      reason: 'no name when logged out',
    );
    await tester.tap(find.byTooltip('Close'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('PASSWALA WISHES YOU'), findsNothing);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('festival_closed_f-rose_2027-10-29'), isTrue);

    // Home opened again the same day: still closed.
    await tester.pumpWidget(const SizedBox());
    await show(tester);
    expect(calls, 2);
    expect(find.text('PASSWALA WISHES YOU'), findsNothing);
  });

  testWidgets('no festival today: nothing shows', (tester) async {
    festivals = [];
    SharedPreferences.setMockInitialValues({});
    await show(tester);
    expect(calls, 1);
    expect(find.text('PASSWALA WISHES YOU'), findsNothing);
    expect(find.text('Services'), findsOneWidget);
  });

  testWidgets('every colour fits a small phone with a long message', (
    tester,
  ) async {
    for (final theme in FestivalTheme.all.keys) {
      festivals = [
        festival(
          theme,
          message:
              'Wishing you and your family a very happy, healthy and prosperous festival filled with light, sweets and smiles.',
        ),
      ];
      SharedPreferences.setMockInitialValues({
        'currentUser': jsonEncode({
          'displayName': 'Shubhalakshmi Venkataraman',
        }),
      });
      await tester.pumpWidget(const SizedBox());
      await show(tester, width: 320);
      expect(find.text('PASSWALA WISHES YOU'), findsOneWidget, reason: theme);
      expect(tester.takeException(), isNull, reason: theme);
      await shot(tester, 'festival_320_$theme');
    }
  });

  testWidgets('every festival picture shows on a small phone', (tester) async {
    final keys =
        Directory('assets/festivals')
            .listSync()
            .map((f) => f.uri.pathSegments.last)
            .where((n) => n.endsWith('.png'))
            .map((n) => n.replaceAll('.png', ''))
            .toList()
          ..sort();
    expect(keys.length, 20);
    final themes = FestivalTheme.all.keys.toList();
    for (var i = 0; i < keys.length; i++) {
      festivals = [
        festival(
          themes[i % themes.length],
          art: keys[i],
          message:
              'Wishing you and your family a very happy, healthy and prosperous festival filled with light, sweets and smiles.',
        ),
      ];
      SharedPreferences.setMockInitialValues({
        'currentUser': jsonEncode({
          'displayName': 'Shubhalakshmi Venkataraman',
        }),
      });
      await tester.pumpWidget(const SizedBox());
      await show(tester, width: 320);
      final image = AssetImage('assets/festivals/${keys[i]}.png');
      expect(find.image(image), findsOneWidget, reason: keys[i]);
      expect(tester.takeException(), isNull, reason: keys[i]);
      if (_shotDir.isNotEmpty) {
        await tester.runAsync(
          () => precacheImage(image, tester.element(find.byType(Scaffold))),
        );
        await tester.pump();
        await shot(tester, 'art_${keys[i]}');
      }
    }
  });
}
