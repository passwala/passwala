import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:passwala_vendor/features/tours/data/models/vendor_tour.dart';
import 'package:passwala_vendor/features/tours/data/vendor_tour_store.dart';
import 'package:passwala_vendor/features/tours/presentation/screens/vendor_tour_details_screen.dart';
import 'package:passwala_vendor/features/tours/presentation/screens/vendor_tours_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Small phone with a gesture-bar inset, so bottom content must clear it.
Widget _phone(Widget home) {
  return MediaQuery(
    data: const MediaQueryData(
      size: Size(360, 640),
      padding: EdgeInsets.only(bottom: 24),
      viewPadding: EdgeInsets.only(bottom: 24),
    ),
    child: MaterialApp(home: home),
  );
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    VendorTourStore.instance.clear();
  });

  testWidgets('tour list with many tours lays out without errors', (
    tester,
  ) async {
    final store = VendorTourStore.instance;
    for (var i = 0; i < 12; i++) {
      store.addTour(
        VendorTour(
          id: 'id$i',
          name: 'Tour number $i with a fairly long name',
          description: 'Desc',
          startLocation: 'Delhi',
          destination: 'Jaipur',
          tourDate: DateTime(2027, 1, i + 1),
          durationDays: 2,
          adultPrice: 1500,
          totalSeats: 20,
          createdAt: DateTime(2026, 12, 1),
        ),
      );
    }

    await tester.pumpWidget(_phone(const VendorToursScreen()));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Tours'), findsWidgets);
    // The list scrolls: the last card is reachable.
    await tester.scrollUntilVisible(
      find.textContaining('Tour number 0 '),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('tour details keeps the booking action reachable', (
    tester,
  ) async {
    final store = VendorTourStore.instance;
    store.addTour(
      VendorTour(
        id: 't1',
        name: 'Jaipur weekend',
        description: 'A long description. ' * 20,
        startLocation: 'Delhi',
        destination: 'Jaipur',
        tourDate: DateTime(2027, 1, 10),
        durationDays: 2,
        adultPrice: 1500,
        childPrice: 800,
        totalSeats: 30,
        createdAt: DateTime(2026, 12, 1),
      ),
    );

    await tester.pumpWidget(
      _phone(const VendorTourDetailsScreen(tourId: 't1')),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Record booking'), findsOneWidget);
    expect(find.text('Seats & pricing'), findsOneWidget);
  });
}
