import 'event_model.dart';

/// Passwala – Event Ticket Model
///
/// Encapsulates event pass and attendee registration details.
/// Strictly local session metadata for Screens 90–92.
class EventTicketModel {
  final String? id;
  final EventModel? event;
  final String? organizerName;
  final String? organizerContact;
  final String?
  ticketType; // e.g. 'General Admission', 'VIP Pass', 'Early Bird'
  final int ticketQuantity;
  final String? attendeeName;
  final String? attendeeEmail;
  final String? attendeePhone;
  final DateTime? issuedAt;
  final String status; // 'Upcoming', 'Past', 'Cancelled'
  final bool isPreview;

  const EventTicketModel({
    this.id,
    this.event,
    this.organizerName,
    this.organizerContact,
    this.ticketType = 'General Admission',
    this.ticketQuantity = 1,
    this.attendeeName,
    this.attendeeEmail,
    this.attendeePhone,
    this.issuedAt,
    this.status = 'Upcoming',
    this.isPreview = true,
  });

  EventTicketModel copyWith({
    String? id,
    EventModel? event,
    String? organizerName,
    String? organizerContact,
    String? ticketType,
    int? ticketQuantity,
    String? attendeeName,
    String? attendeeEmail,
    String? attendeePhone,
    DateTime? issuedAt,
    String? status,
    bool? isPreview,
  }) {
    return EventTicketModel(
      id: id ?? this.id,
      event: event ?? this.event,
      organizerName: organizerName ?? this.organizerName,
      organizerContact: organizerContact ?? this.organizerContact,
      ticketType: ticketType ?? this.ticketType,
      ticketQuantity: ticketQuantity ?? this.ticketQuantity,
      attendeeName: attendeeName ?? this.attendeeName,
      attendeeEmail: attendeeEmail ?? this.attendeeEmail,
      attendeePhone: attendeePhone ?? this.attendeePhone,
      issuedAt: issuedAt ?? this.issuedAt,
      status: status ?? this.status,
      isPreview: isPreview ?? this.isPreview,
    );
  }
}

/// Builds a pass from an event booking returned by the server.
EventTicketModel ticketFromBooking(Map<String, dynamic> b) {
  final e = b['event'] is Map
      ? EventModel.fromServer(Map<String, dynamic>.from(b['event'] as Map))
      : null;
  // Notes look like "Attendee: name, email, phone".
  final notes = b['notes']?.toString() ?? '';
  final parts = notes.startsWith('Attendee: ')
      ? notes.substring(10).split(', ')
      : const <String>[];
  final status = b['status']?.toString() ?? '';
  final starts = e?.startDateTime;
  return EventTicketModel(
    id: b['reference']?.toString(),
    event: e,
    organizerName: e?.organizerName,
    organizerContact: e?.organizerContact,
    ticketType: (e?.isFree ?? false) ? 'Free Pass' : 'General Admission',
    ticketQuantity: int.tryParse('${b['quantity'] ?? 1}') ?? 1,
    attendeeName: parts.isNotEmpty ? parts[0] : null,
    attendeeEmail: parts.length > 1 ? parts[1] : null,
    attendeePhone: parts.length > 2 ? parts[2] : null,
    issuedAt: DateTime.tryParse(b['created_at']?.toString() ?? '')?.toLocal(),
    status: status == 'cancelled'
        ? 'Cancelled'
        : (status == 'completed' ||
              (starts != null && starts.isBefore(DateTime.now())))
        ? 'Past'
        : 'Upcoming',
    isPreview: false,
  );
}

/// In-memory session store for user's event passes.
/// Empty by default to respect zero-fake-data policy.
class EventPassSession {
  static final List<EventTicketModel> passes = [];
}

/// What the ticket's QR code holds. The organiser's Passwala Business app
/// scans it at the entry (vendor API POST /tickets/check-in).
String ticketQrData(String bookingId) => 'PASSWALA-TICKET:$bookingId';
