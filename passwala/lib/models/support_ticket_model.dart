/// Passwala – Support Ticket Model
///
/// Encapsulates customer service inquiries and support requests for Screen 113.
/// Strictly empty by default to ensure zero fabricated support records.
class SupportTicketModel {
  final String ticketId;
  final String subject;
  final String
  category; // 'Orders', 'Payments', 'Rides', 'Services', 'Events & Movies', 'Account', 'Other'
  final String description;
  final String status; // 'Open', 'In Progress', 'Resolved'
  final DateTime createdAt;
  final DateTime? lastUpdated;

  const SupportTicketModel({
    required this.ticketId,
    required this.subject,
    required this.category,
    required this.description,
    this.status = 'Open',
    required this.createdAt,
    this.lastUpdated,
  });
}

/// In-memory session store for customer support tickets.
/// Strictly empty by default.
class SupportTicketSession {
  static final List<SupportTicketModel> tickets = [];
}
