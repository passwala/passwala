/// One date of a multi-day or tour event. Single events have none.
class VendorEventDate {
  final String id;
  final String eventId;
  final DateTime startsAt;
  final DateTime? endsAt;
  final String venue;
  final String city;

  const VendorEventDate({
    required this.id,
    required this.eventId,
    required this.startsAt,
    this.endsAt,
    this.venue = '',
    this.city = '',
  });
}
