import 'package:flutter/material.dart';
import 'models/faq_item.dart';
import 'models/vendor_support_ticket.dart';

/// In-memory store for vendor support requests and FAQ search indexing.
/// Strictly conforms to Passwala's Honest Data Policy:
/// Starts with zero fake tickets, zero simulated support-agent replies, zero assumed resolution SLAs.
class VendorSupportStore extends ChangeNotifier {
  VendorSupportStore._();
  static final VendorSupportStore instance = VendorSupportStore._();

  final List<VendorSupportTicket> _tickets = [];
  final List<FaqItem> _faqs = FaqItem.getDefaultFaqs();

  List<VendorSupportTicket> get tickets => List.unmodifiable(_tickets);
  List<FaqItem> get faqs => List.unmodifiable(_faqs);

  int get totalTicketsCount => _tickets.length;
  int get activeTicketsCount =>
      _tickets.where((t) => t.status != TicketStatus.resolvedPreview).length;

  VendorSupportTicket? getTicketById(String id) {
    try {
      return _tickets.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  VendorSupportTicket createTicketPreview({
    required FaqCategory category,
    required String subject,
    required String description,
    required SupportPriority priority,
    String? attachmentPlaceholderName,
  }) {
    final now = DateTime.now();
    final timeStr =
        '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year} at ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    final ticketNumber =
        'TKT-${now.millisecondsSinceEpoch.toString().substring(7)}';

    final initialEvent = TicketTimelineEvent(
      id: 'EV-${now.millisecondsSinceEpoch}',
      timestamp: timeStr,
      title: 'Ticket Logged',
      description: 'Support request draft registered in local memory session.',
      isVendorAction: true,
    );

    final newTicket = VendorSupportTicket(
      id: 'REQ-${now.millisecondsSinceEpoch}',
      ticketNumber: ticketNumber,
      category: category,
      subject: subject,
      description: description,
      priority: priority,
      status: TicketStatus.submittedPreview,
      createdAt: timeStr,
      attachmentPlaceholderName: attachmentPlaceholderName,
      timeline: [initialEvent],
    );

    _tickets.insert(0, newTicket);
    notifyListeners();
    return newTicket;
  }

  /// Empties support tickets (logout / account delete). FAQs stay.
  void clear() {
    _tickets.clear();
  }

  void addTimelineNote({required String ticketId, required String noteText}) {
    final index = _tickets.indexWhere((t) => t.id == ticketId);
    if (index != -1) {
      final now = DateTime.now();
      final timeStr =
          '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year} at ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

      final newEvent = TicketTimelineEvent(
        id: 'EV-${now.millisecondsSinceEpoch}',
        timestamp: timeStr,
        title: 'Vendor Note Added',
        description: noteText,
        isVendorAction: true,
      );

      final updatedTimeline = List<TicketTimelineEvent>.from(
        _tickets[index].timeline,
      )..add(newEvent);

      _tickets[index] = _tickets[index].copyWith(timeline: updatedTimeline);
      notifyListeners();
    }
  }
}
