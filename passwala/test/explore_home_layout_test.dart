// Explore keeps its search bar on screen while scrolling, and Home's
// shortcuts are different from its "Explore Services" grid.
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:passwala/screens/explore_screen.dart';
import 'package:passwala/screens/home_screen.dart';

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

  testWidgets('Explore search bar stays visible after scrolling', (
    tester,
  ) async {
    await phone(tester);
    await tester.pumpWidget(const MaterialApp(home: ExploreScreen()));
    await tester.pump(const Duration(milliseconds: 500));

    final search = find.text('Search shops, services, events...');
    expect(search, findsOneWidget);
    final topBefore = tester.getTopLeft(search).dy;

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -1500));
    await tester.pump(const Duration(milliseconds: 500));

    expect(search, findsOneWidget);
    final topAfter = tester.getTopLeft(search).dy;
    expect(topAfter, greaterThanOrEqualTo(0));
    expect(
      topAfter,
      lessThan(topBefore),
      reason: 'the bar moves up to the top and stays there',
    );
    expect(tester.getRect(search).bottom, lessThan(140));

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 75));
  });

  testWidgets('Home shows personal shortcuts, not a second services list', (
    tester,
  ) async {
    await phone(tester);
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    await tester.pump(const Duration(milliseconds: 500));
    if (find.text('Select Your Location').evaluate().isNotEmpty) {
      await tester.tapAt(const Offset(180, 60));
      await tester.pumpAndSettle(const Duration(milliseconds: 300));
    }
    final shortcuts = find.text('Your Shortcuts');
    await tester.scrollUntilVisible(
      shortcuts,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Discover More'), findsNothing);
    expect(find.text('My Tickets'), findsNothing);
    for (final t in ['My Bookings', 'Saved', 'Wallet']) {
      expect(find.text(t), findsWidgets, reason: t);
    }

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 75));
  });
}
