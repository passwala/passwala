// Search, saved items, reviews and the Home bell against the local test backend:
//   SERVE=1 POSTGREST_BIN=... node backend/test/e2e.mjs
//   flutter test test/customer_fixes_test.dart --dart-define=API_BASE_URL=http://127.0.0.1:54332
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:passwala/controllers/saved_items_controller.dart';
import 'package:passwala/models/event_model.dart';
import 'package:passwala/screens/event_details_screen.dart';
import 'package:passwala/screens/bookings_screen.dart';
import 'package:passwala/screens/home_screen.dart';
import 'package:passwala/screens/notifications_screen.dart';
import 'package:passwala/screens/product_details_screen.dart';
import 'package:passwala/screens/product_listing_screen.dart';
import 'package:passwala/screens/search_results_screen.dart';
import 'package:passwala/screens/write_review_screen.dart';
import 'package:passwala/services/api_service.dart';
import 'package:passwala/services/cart_service.dart';

const _api = String.fromEnvironment('API_BASE_URL');
final _uuid = RegExp(r'^[0-9a-f-]{36}$');

Future<Map<String, dynamic>> _get(String path) async {
  final r = await http.get(Uri.parse('$_api/api/app$path'));
  return jsonDecode(r.body) as Map<String, dynamic>;
}

/// Logs the app in with a fresh account (WhatsApp OTP, mock provider).
Future<void> _login() async {
  final stamp = DateTime.now().millisecondsSinceEpoch % 100000000;
  final phone = '8${stamp.toString().padLeft(9, '0')}';
  final r = await http.post(
    Uri.parse('$_api/api/app/auth/send-otp'),
    headers: {
      'content-type': 'application/json',
      'x-forwarded-for': '10.8.${stamp % 200}.${stamp % 97}',
    },
    body: jsonEncode({'phone': phone, 'purpose': 'signup'}),
  );
  final otp = (jsonDecode(r.body) as Map)['otp'] as String;
  // A new number: create the account (Sign up), not log in.
  final ok = await ApiService().verifyOtp(
    phone,
    otp,
    fullName: 'Fix Tester',
    purpose: 'signup',
  );
  expect(ok['success'], isTrue, reason: '$ok');
}

Future<void> _settle(WidgetTester tester, bool Function() done) async {
  await tester.runAsync(() async {
    for (var i = 0; i < 80 && !done(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 150));
      await tester.pump();
    }
  });
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  setUpAll(() => HttpOverrides.global = null);
  setUp(() {
    SharedPreferences.setMockInitialValues({'hasSeenOnboarding': true});
    FlutterSecureStorage.setMockInitialValues({});
  });

  Future<void> phone(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  testWidgets('search finds server products, and they go to the cart with '
      'their shop', (tester) async {
    await phone(tester);
    await tester.runAsync(_login);
    CartService.instance.clear();

    await tester.pumpWidget(
      const MaterialApp(home: SearchResultsScreen(query: 'rice')),
    );
    await _settle(
      tester,
      () => find.text('Basmati Rice').evaluate().isNotEmpty,
    );
    expect(find.text('Basmati Rice'), findsWidgets);
    expect(find.textContaining('No results'), findsNothing);

    await tester.tap(find.text('Basmati Rice').first);
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.byType(ProductDetailsScreen), findsOneWidget);
    await tester.tap(find.text('Add to Cart'));
    await tester.pump(const Duration(milliseconds: 300));

    final items = CartService.instance.items;
    expect(items, hasLength(1));
    expect(
      _uuid.hasMatch(items.first.shop?.id ?? ''),
      isTrue,
      reason: 'the cart item must know its shop, or checkout cannot order',
    );
  });

  testWidgets('a saved product stays saved on the server', (tester) async {
    await tester.runAsync(() async {
      await _login();
      final shops = (await _get('/shops'))['shops'] as List;
      final detail = await _get('/shops/${shops.first['id']}');
      final product = ProductItem.fromServer(
        Map<String, dynamic>.from((detail['products'] as List).first),
      );
      final saved = SavedItemsController.instance;
      saved.resetLocal();

      saved.toggleProduct(product);
      await Future<void>.delayed(const Duration(milliseconds: 800));
      saved.resetLocal(); // like closing the app
      expect(saved.isProductSaved(product.id), isFalse);
      await saved.loadFromServer();
      expect(saved.isProductSaved(product.id), isTrue);
      expect(saved.shopForProduct(product.id)?.id, shops.first['id']);

      saved.toggleProduct(product); // un-save
      await Future<void>.delayed(const Duration(milliseconds: 800));
      saved.resetLocal();
      await saved.loadFromServer();
      expect(saved.isProductSaved(product.id), isFalse);
    });
  });

  testWidgets('a written review is published', (tester) async {
    await phone(tester);
    late String shopId;
    await tester.runAsync(() async {
      await _login();
      shopId = ((await _get('/shops'))['shops'] as List).first['id'] as String;
    });
    bool? popped;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                popped = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => WriteReviewScreen(
                      targetName: 'Test shop',
                      targetId: shopId,
                    ),
                  ),
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    final text = 'Fresh stock and quick billing ${DateTime.now().millisecond}';
    await tester.enterText(find.byType(TextField).last, text);
    await tester.pump();
    await tester.ensureVisible(find.text('Publish Review'));
    await tester.tap(find.text('Publish Review'));
    await _settle(tester, () => popped != null);
    expect(popped, isTrue);

    final reviews = await tester.runAsync(
      () => _get('/reviews?targetType=shop&targetId=$shopId'),
    );
    expect(
      (reviews!['reviews'] as List).any((r) => r['comment'] == text),
      isTrue,
    );
  });

  testWidgets('the Home bell opens notifications', (tester) async {
    await phone(tester);
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    await tester.pump(const Duration(milliseconds: 500));
    // Close the location sheet if it opened.
    if (find.text('Select Your Location').evaluate().isNotEmpty) {
      await tester.tapAt(const Offset(180, 60));
      await tester.pumpAndSettle(const Duration(milliseconds: 300));
    }
    await tester.tap(find.byIcon(Icons.notifications_none_rounded).first);
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(find.byType(NotificationsScreen), findsOneWidget);
    // Let the network timeouts of the opened screens run out.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 75));
  });

  testWidgets('booking an event goes Home, shows in My Bookings and takes '
      'the seats', (tester) async {
    await phone(tester);
    late Map<String, dynamic> raw;
    await tester.runAsync(() async {
      await _login();
      final events = (await _get('/events'))['events'] as List;
      raw = Map<String, dynamic>.from(
        events.firstWhere((e) => (e['available_seats'] ?? 0) > 2) as Map,
      );
    });
    final before = raw['available_seats'] as int;
    final event = EventModel.fromServer(raw);

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      EventDetailsScreen(event: event, location: 'Ahmedabad'),
                ),
              ),
              child: const Text('HOME'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('HOME'));
    await _settle(tester, () => false); // let the event refresh
    await tester.ensureVisible(find.text('Register / Book Tickets'));
    await tester.tap(find.text('Register / Book Tickets'));
    await _settle(tester, () => false); // profile prefill
    final email = find.widgetWithText(TextField, 'Email Address *');
    await tester.enterText(email, 'ticket.tester@example.com');
    await tester.ensureVisible(find.text('Confirm Booking'));
    await tester.tap(find.text('Confirm Booking'));
    await _settle(
      tester,
      () => find.textContaining('Ticket booked').evaluate().isNotEmpty,
    );
    expect(find.textContaining('Ticket booked'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1)); // page closes
    expect(
      find.byType(EventDetailsScreen),
      findsNothing,
      reason: 'after booking the app goes back Home',
    );

    final after = await tester.runAsync(() => _get('/events/${raw['id']}'));
    expect(after!['event']['available_seats'], before - 1);

    await tester.pumpWidget(const MaterialApp(home: BookingsScreen()));
    await _settle(tester, () => find.text(event.title).evaluate().isNotEmpty);
    expect(find.text(event.title), findsWidgets);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 75));
  });
}
