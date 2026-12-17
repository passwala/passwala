import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:passwala_vendor/features/tours/data/models/vendor_tour.dart';
import 'package:passwala_vendor/features/tours/data/vendor_tour_store.dart';

VendorTour _tour({
  String id = 't1',
  String name = 'Jaipur weekend',
  DateTime? date,
  int totalSeats = 10,
  int adultPrice = 1500,
  int? childPrice = 800,
}) {
  return VendorTour(
    id: id,
    name: name,
    description: 'Heritage walk',
    startLocation: 'Delhi',
    destination: 'Jaipur',
    tourDate: date ?? DateTime(2027, 1, 10),
    durationDays: 2,
    adultPrice: adultPrice,
    childPrice: childPrice,
    totalSeats: totalSeats,
    createdAt: DateTime(2026, 12, 1),
  );
}

VendorTourBooking _booking(
  String id, {
  int adults = 1,
  int children = 0,
  int amount = 0,
}) {
  return VendorTourBooking(
    id: id,
    customerName: 'Customer $id',
    adults: adults,
    children: children,
    amount: amount,
    bookedAt: DateTime(2026, 12, 2),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    VendorTourStore.instance.clear();
  });

  test('a new tour starts with all seats available and no revenue', () {
    final t = _tour();
    expect(t.availableSeats, 10);
    expect(t.bookedSeats, 0);
    expect(t.revenue, 0);
    expect(t.isSoldOut, isFalse);
  });

  test('recording bookings reduces seats and adds revenue', () {
    final store = VendorTourStore.instance;
    expect(store.addTour(_tour()), isNull);

    final err = store.recordBooking(
      tourId: 't1',
      booking: _booking('b1', adults: 2, children: 1, amount: 3800),
    );
    expect(err, isNull);

    final t = store.findById('t1')!;
    expect(t.bookedSeats, 3);
    expect(t.availableSeats, 7);
    expect(t.revenue, 3800);
  });

  test('a booking larger than the seats left is refused', () {
    final store = VendorTourStore.instance;
    store.addTour(_tour(totalSeats: 2));

    final err = store.recordBooking(
      tourId: 't1',
      booking: _booking('b1', adults: 3, amount: 4500),
    );
    expect(err, 'Only 2 seats are left.');
    expect(store.findById('t1')!.bookings, isEmpty);
  });

  test('a sold-out tour refuses further bookings', () {
    final store = VendorTourStore.instance;
    store.addTour(_tour(totalSeats: 1));
    store.recordBooking(tourId: 't1', booking: _booking('b1', amount: 1500));

    expect(store.findById('t1')!.isSoldOut, isTrue);
    expect(
      store.recordBooking(tourId: 't1', booking: _booking('b2', amount: 1500)),
      'This tour is sold out.',
    );
  });

  test('children cannot book when the tour has no child price', () {
    final store = VendorTourStore.instance;
    store.addTour(_tour(childPrice: null));

    final err = store.recordBooking(
      tourId: 't1',
      booking: _booking('b1', adults: 1, children: 1, amount: 1500),
    );
    expect(err, isNotNull);
    expect(store.findById('t1')!.bookings, isEmpty);
  });

  test('cancelling a booking gives its seats back', () {
    final store = VendorTourStore.instance;
    store.addTour(_tour());
    store.recordBooking(
      tourId: 't1',
      booking: _booking('b1', adults: 4, amount: 6000),
    );

    store.cancelBooking(tourId: 't1', bookingId: 'b1');
    final t = store.findById('t1')!;
    expect(t.availableSeats, 10);
    expect(t.revenue, 0);
  });

  test('a duplicate tour name on the same date is refused', () {
    final store = VendorTourStore.instance;
    expect(store.addTour(_tour()), isNull);
    expect(
      store.addTour(_tour(id: 't2', name: '  JAIPUR WEEKEND ')),
      contains('already exists'),
    );
    // Same name on a different date is allowed.
    expect(store.addTour(_tour(id: 't3', date: DateTime(2027, 2, 1))), isNull);
    expect(store.tours.length, 2);
  });

  test('total seats cannot be reduced below seats already booked', () {
    final store = VendorTourStore.instance;
    store.addTour(_tour());
    store.recordBooking(
      tourId: 't1',
      booking: _booking('b1', adults: 5, amount: 7500),
    );

    final error = store.updateTour(
      store.findById('t1')!.copyWith(totalSeats: 4),
    );
    expect(error, contains('already booked'));
    expect(store.findById('t1')!.totalSeats, 10);
  });

  test('editing a tour keeps its bookings', () {
    final store = VendorTourStore.instance;
    store.addTour(_tour());
    store.recordBooking(tourId: 't1', booking: _booking('b1', amount: 1500));

    final current = store.findById('t1')!;
    expect(store.updateTour(current.copyWith(adultPrice: 1800)), isNull);
    final updated = store.findById('t1')!;
    expect(updated.adultPrice, 1800);
    expect(updated.bookings.length, 1);
  });

  test('deleting a tour removes it', () {
    final store = VendorTourStore.instance;
    store.addTour(_tour());
    store.deleteTour('t1');
    expect(store.findById('t1'), isNull);
  });

  test('tours and bookings survive a reload from local storage', () async {
    final store = VendorTourStore.instance;
    store.addTour(_tour());
    store.recordBooking(
      tourId: 't1',
      booking: _booking('b1', adults: 2, children: 1, amount: 3800),
    );
    // Saving to SharedPreferences is asynchronous.
    await Future<void>.delayed(const Duration(milliseconds: 50));

    await store.load();
    final t = store.findById('t1')!;
    expect(t.name, 'Jaipur weekend');
    expect(t.childPrice, 800);
    expect(t.bookings.length, 1);
    expect(t.bookings.first.seats, 3);
    expect(t.revenue, 3800);
    expect(t.availableSeats, 7);
  });
}
