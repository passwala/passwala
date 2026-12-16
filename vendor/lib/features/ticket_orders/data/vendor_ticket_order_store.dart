import 'package:flutter/material.dart';
import 'models/vendor_ticket_order.dart';

/// In-memory state store for Event Ticket Orders.
/// Strictly follows honest data policy: starts with an empty collection.
class VendorTicketOrderStore {
  static final VendorTicketOrderStore instance =
      VendorTicketOrderStore._internal();

  VendorTicketOrderStore._internal() {
    _orders = []; // Strictly empty: zero fabricated orders
  }

  late List<VendorTicketOrder> _orders;

  /// Empties ticket orders (logout / account delete).
  void clear() {
    _orders = [];
  }

  List<VendorTicketOrder> get orders => List.unmodifiable(_orders);

  // Honest metrics derived strictly from actual local orders (starts at 0)
  int get totalOrdersCount => _orders.length;
  int get confirmedOrdersCount =>
      _orders.where((o) => o.status == TicketOrderStatus.confirmed).length;
  int get pendingOrdersCount =>
      _orders.where((o) => o.status == TicketOrderStatus.pending).length;
  int get cancelledOrdersCount =>
      _orders.where((o) => o.status == TicketOrderStatus.cancelled).length;
  int get refundedOrdersCount =>
      _orders.where((o) => o.status == TicketOrderStatus.refunded).length;

  VendorTicketOrder? findOrderById(String id) {
    final matches = _orders.where((o) => o.id == id);
    return matches.isNotEmpty ? matches.first : null;
  }

  List<VendorTicketOrder> getOrdersForEvent(String eventId) {
    return _orders.where((o) => o.eventId == eventId).toList();
  }

  void addOrder(VendorTicketOrder order) {
    _orders.add(order);
  }

  void cancelOrderPreview(String id, {required String reason, String? notes}) {
    final index = _orders.indexWhere((o) => o.id == id);
    if (index != -1) {
      final current = _orders[index];
      final newTimeline = List<TicketOrderTimelineEvent>.from(current.timeline);
      newTimeline.add(
        TicketOrderTimelineEvent(
          title: 'Order Cancelled',
          description: 'Reason: $reason. ${notes ?? ""}'.trim(),
          timestamp: DateTime.now(),
          icon: Icons.cancel_outlined,
        ),
      );

      _orders[index] = current.copyWith(
        status: TicketOrderStatus.cancelled,
        cancellationReason: reason,
        internalNotes: notes ?? current.internalNotes,
        timeline: newTimeline,
        updatedAt: DateTime.now(),
      );
    }
  }

  void refundOrderPreview(String id, {required String reason, String? notes}) {
    final index = _orders.indexWhere((o) => o.id == id);
    if (index != -1) {
      final current = _orders[index];
      final newTimeline = List<TicketOrderTimelineEvent>.from(current.timeline);
      newTimeline.add(
        TicketOrderTimelineEvent(
          title: 'Refund Recorded',
          description: 'Reason: $reason. ${notes ?? ""}'.trim(),
          timestamp: DateTime.now(),
          icon: Icons.replay_rounded,
        ),
      );

      _orders[index] = current.copyWith(
        status: TicketOrderStatus.refunded,
        refundReason: reason,
        internalNotes: notes ?? current.internalNotes,
        timeline: newTimeline,
        updatedAt: DateTime.now(),
      );
    }
  }

  /// Replaces everything with the list from the server.
  void replaceAll(List<VendorTicketOrder> items) {
    _orders = List.of(items);
  }

  /// Adds or replaces one item (matched by id).
  void upsert(VendorTicketOrder item) {
    final i = _orders.indexWhere((x) => x.id == item.id);
    if (i == -1) {
      _orders.insert(0, item);
    } else {
      _orders[i] = item;
    }
  }
}
