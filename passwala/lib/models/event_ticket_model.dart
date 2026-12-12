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

/// In-memory session store for user's event passes.
/// Empty by default to respect zero-fake-data policy.
class EventPassSession {
  static final List<EventTicketModel> passes = [];
}
