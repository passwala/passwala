// Every main page shows the same bottom bar, and deleting the account needs
// the code sent to the user's WhatsApp.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:passwala/screens/account_deactivation_screen.dart';
import 'package:passwala/screens/bookings_screen.dart';
import 'package:passwala/screens/events_screen.dart';
import 'package:passwala/screens/explore_screen.dart';
import 'package:passwala/screens/help_support_screen.dart';
import 'package:passwala/screens/home_screen.dart';
import 'package:passwala/screens/notifications_screen.dart';
import 'package:passwala/screens/profile_screen.dart';
import 'package:passwala/screens/saved_items_screen.dart';
import 'package:passwala/screens/services_screen.dart';
import 'package:passwala/screens/settings_screen.dart';
import 'package:passwala/screens/wallet_screen.dart';
import 'package:passwala/services/api_service.dart';
import 'package:passwala/widgets/app_bottom_nav.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({'hasSeenOnboarding': true});
    FlutterSecureStorage.setMockInitialValues({});
  });

  Future<void> phone(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  final pages = <String, (Widget, AppTab?)>{
    'Home': (const HomeScreen(), AppTab.home),
    'Explore': (const ExploreScreen(), AppTab.explore),
    'Bookings': (const BookingsScreen(), AppTab.bookings),
    'Profile': (const ProfileScreen(), AppTab.profile),
    'Services': (const ServicesScreen(), AppTab.explore),
    'Events': (const EventsScreen(), AppTab.explore),
    'Saved': (const SavedItemsScreen(), AppTab.profile),
    'Wallet': (const WalletScreen(), AppTab.profile),
    'Settings': (const SettingsScreen(), AppTab.profile),
    'Help': (const HelpSupportScreen(), AppTab.profile),
    'Notifications': (const NotificationsScreen(), null),
  };

  for (final entry in pages.entries) {
    testWidgets('${entry.key} page has the same bottom bar', (tester) async {
      await phone(tester);
      await tester.pumpWidget(MaterialApp(home: entry.value.$1));
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(AppBottomNav), findsOneWidget);
      final nav = tester.widget<AppBottomNav>(find.byType(AppBottomNav));
      expect(nav.current, entry.value.$2);
      for (final label in ['Home', 'Explore', 'Bookings', 'Profile']) {
        expect(
          find.descendant(
            of: find.byType(AppBottomNav),
            matching: find.text(label),
          ),
          findsOneWidget,
        );
      }
      // The bar sits at the very bottom of the screen on every page.
      final rect = tester.getRect(find.byType(AppBottomNav));
      expect(rect.bottom, closeTo(780, 1));
      expect(rect.height, closeTo(68, 1));

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 75));
    });
  }

  testWidgets('bottom bar Home goes back to the first page', (tester) async {
    await phone(tester);
    final key = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: key,
        home: const Scaffold(body: Text('first page')),
      ),
    );
    key.currentState!.push(
      MaterialPageRoute(builder: (_) => const SettingsScreen()),
    );
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(SettingsScreen), findsOneWidget);

    await tester.tap(find.byKey(const Key('nav-home')));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('first page'), findsOneWidget);
    expect(find.byType(SettingsScreen), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 75));
  });

  group('delete account needs the WhatsApp code', () {
    late HttpServer server;
    final calls = <String>[];
    var deleted = false;

    setUpAll(() async {
      HttpOverrides.global = null;
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((req) async {
        final body = await utf8.decoder.bind(req).join();
        calls.add('${req.method} ${req.uri.path} $body');
        req.response.headers.contentType = ContentType.json;
        if (req.uri.path == '/api/app/me/delete/send-code') {
          req.response.write(
            jsonEncode({
              'success': true,
              'via': 'whatsapp',
              'to': '+91 98******10',
              'expiresInSeconds': 300,
            }),
          );
        } else if (req.method == 'DELETE' && req.uri.path == '/api/app/me') {
          final otp = (jsonDecode(body) as Map)['otp'];
          if (otp == '123456') {
            deleted = true;
            req.response.write(jsonEncode({'success': true}));
          } else {
            req.response.statusCode = 400;
            req.response.write(
              jsonEncode({'error': 'Incorrect code. Please try again.'}),
            );
          }
        } else {
          req.response.write(jsonEncode({'success': true}));
        }
        await req.response.close();
      });
      ApiService().setBaseUrl('http://127.0.0.1:${server.port}');
    });

    tearDownAll(() => server.close(force: true));

    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 10; i++) {
        await tester.runAsync(
          () => Future.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    testWidgets('wrong code keeps the account, right code deletes it', (
      tester,
    ) async {
      await phone(tester);
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: Center(child: DeleteAccountCodeSheet())),
        ),
      );
      await settle(tester);

      expect(calls.first, startsWith('POST /api/app/me/delete/send-code'));
      expect(
        find.text('Code sent on WhatsApp to +91 98******10'),
        findsOneWidget,
      );

      await tester.enterText(
        find.byKey(const Key('delete-code-field')),
        '111111',
      );
      await tester.tap(find.byKey(const Key('delete-code-confirm')));
      await settle(tester);
      expect(deleted, isFalse);
      expect(find.text('Incorrect code. Please try again.'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('delete-code-field')),
        '123456',
      );
      await tester.tap(find.byKey(const Key('delete-code-confirm')));
      await settle(tester);
      expect(deleted, isTrue);
      expect(calls.where((c) => c.startsWith('DELETE /api/app/me')).length, 2);

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 75));
    });
  });
}
