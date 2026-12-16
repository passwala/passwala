import 'models/vendor_attendee.dart';

/// In-memory state store for Event Attendees and Entry Check-in records.
/// Strictly follows honest data policy: starts with an empty collection.
class VendorAttendeeStore {
  static final VendorAttendeeStore instance = VendorAttendeeStore._internal();

  VendorAttendeeStore._internal() {
    _attendees = []; // Strictly empty: zero fabricated attendees
  }

  late List<VendorAttendee> _attendees;

  List<VendorAttendee> get attendees => List.unmodifiable(_attendees);

  // Honest metrics derived strictly from actual local records (starts at 0)
  int get totalAttendeesCount => _attendees.length;
  int get checkedInCount => _attendees
      .where((a) => a.checkInStatus == AttendeeCheckInStatus.checkedIn)
      .length;
  int get notCheckedInCount => _attendees
      .where((a) => a.checkInStatus == AttendeeCheckInStatus.notCheckedIn)
      .length;
  int get cancelledCount => _attendees
      .where((a) => a.checkInStatus == AttendeeCheckInStatus.cancelled)
      .length;

  VendorAttendee? findAttendeeById(String id) {
    final matches = _attendees.where((a) => a.id == id);
    return matches.isNotEmpty ? matches.first : null;
  }

  List<VendorAttendee> getAttendeesForEvent(String eventId) {
    return _attendees.where((a) => a.eventId == eventId).toList();
  }

  List<VendorAttendee> getAttendeesForOrder(String orderId) {
    return _attendees.where((a) => a.orderId == orderId).toList();
  }

  /// Empties all attendees (logout / account delete).
  void clear() {
    _attendees = [];
  }

  void addAttendee(VendorAttendee attendee) {
    _attendees.add(attendee);
  }

  bool checkInAttendee(String id, {String? gateOrEntryName, String? notes}) {
    final index = _attendees.indexWhere((a) => a.id == id);
    if (index != -1) {
      final current = _attendees[index];
      // Prevent duplicate check-in or checking in cancelled passes
      if (current.checkInStatus == AttendeeCheckInStatus.checkedIn ||
          current.checkInStatus == AttendeeCheckInStatus.cancelled) {
        return false;
      }

      _attendees[index] = current.copyWith(
        checkInStatus: AttendeeCheckInStatus.checkedIn,
        checkInTimestamp: DateTime.now(),
        gateOrEntryName: gateOrEntryName ?? current.gateOrEntryName ?? 'Gate A',
        internalNotes: notes ?? current.internalNotes,
        updatedAt: DateTime.now(),
      );
      return true;
    }
    return false;
  }
}
