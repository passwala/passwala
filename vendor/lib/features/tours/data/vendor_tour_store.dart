import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'models/vendor_tour.dart';

/// Local store of the vendor's tours and their bookings.
/// Saved on this phone (SharedPreferences) so it survives a restart. Nothing
/// is sample data, and nothing is synced to the server or the Passwala
/// customer app yet. Cleared on logout with the rest.
class VendorTourStore {
  static final VendorTourStore instance = VendorTourStore._internal();

  VendorTourStore._internal();

  final List<VendorTour> _tours = [];

  static const _prefsKey = 'vendor_tours_v1';

  List<VendorTour> get tours => List.unmodifiable(_tours);

  /// Loads saved tours. Call once at start-up, before the app runs.
  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefsKey);
      if (raw == null) return;
      final list = jsonDecode(raw) as List;
      _tours
        ..clear()
        ..addAll(
          list.map((t) => VendorTour.fromJson(t as Map<String, dynamic>)),
        );
    } catch (_) {
      // Unreadable saved data: start with an empty list rather than crash.
      _tours.clear();
    }
  }

  void _persist() {
    final encoded = jsonEncode(_tours.map((t) => t.toJson()).toList());
    SharedPreferences.getInstance()
        .then((prefs) => prefs.setString(_prefsKey, encoded))
        .catchError((_) => false);
  }

  VendorTour? findById(String id) {
    for (final t in _tours) {
      if (t.id == id) return t;
    }
    return null;
  }

  /// Adds a tour. Returns an error message, or null when saved.
  /// Blocks a second tour with the same name on the same date.
  String? addTour(VendorTour tour) {
    if (_isDuplicate(tour.name, tour.tourDate, exceptId: null)) {
      return 'A tour named "${tour.name}" already exists on that date.';
    }
    _tours.insert(0, tour);
    _persist();
    return null;
  }

  /// Replaces a tour by id. Returns an error message, or null when saved.
  String? updateTour(VendorTour tour) {
    final i = _tours.indexWhere((t) => t.id == tour.id);
    if (i == -1) return 'This tour no longer exists.';
    if (_isDuplicate(tour.name, tour.tourDate, exceptId: tour.id)) {
      return 'A tour named "${tour.name}" already exists on that date.';
    }
    if (tour.totalSeats < tour.bookedSeats) {
      return 'Total seats cannot be less than the ${tour.bookedSeats} '
          'seats already booked.';
    }
    _tours[i] = tour;
    _persist();
    return null;
  }

  void deleteTour(String id) {
    _tours.removeWhere((t) => t.id == id);
    _persist();
  }

  /// Records a booking and reduces the seats left. Prices are taken from the
  /// tour at the time of booking. Returns an error message, or null when saved.
  String? recordBooking({
    required String tourId,
    required VendorTourBooking booking,
  }) {
    final i = _tours.indexWhere((t) => t.id == tourId);
    if (i == -1) return 'This tour no longer exists.';
    final tour = _tours[i];
    if (!tour.isOpen) return 'Bookings are closed for this tour.';
    if (booking.seats < 1) return 'Book at least one seat.';
    if (booking.seats > tour.availableSeats) {
      return tour.availableSeats == 0
          ? 'This tour is sold out.'
          : 'Only ${tour.availableSeats} seats are left.';
    }
    if (booking.children > 0 && tour.childPrice == null) {
      return 'This tour has no child price, so only adults can book.';
    }
    _tours[i] = tour.copyWith(bookings: [...tour.bookings, booking]);
    _persist();
    return null;
  }

  /// Cancels a booking, which gives its seats back to the tour.
  void cancelBooking({required String tourId, required String bookingId}) {
    final i = _tours.indexWhere((t) => t.id == tourId);
    if (i == -1) return;
    final tour = _tours[i];
    _tours[i] = tour.copyWith(
      bookings: tour.bookings.where((b) => b.id != bookingId).toList(),
    );
    _persist();
  }

  /// Empties the store (logout / account delete).
  void clear() {
    _tours.clear();
    SharedPreferences.getInstance()
        .then((prefs) => prefs.remove(_prefsKey))
        .catchError((_) => false);
  }

  bool _isDuplicate(String name, DateTime date, {required String? exceptId}) {
    final key = name.trim().toLowerCase();
    return _tours.any(
      (t) =>
          t.id != exceptId &&
          t.name.trim().toLowerCase() == key &&
          t.tourDate.year == date.year &&
          t.tourDate.month == date.month &&
          t.tourDate.day == date.day,
    );
  }
}
