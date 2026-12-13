import 'models/vendor_order.dart';

/// In-memory state store for customer orders.
/// Strictly starts empty with 0 orders according to the honest data policy.
/// Real orders will arrive in future backend integrations.
class VendorOrderStore {
  // Singleton pattern for session-wide state retention
  static final VendorOrderStore instance = VendorOrderStore._internal();

  VendorOrderStore._internal() {
    _orders = []; // Strictly empty: no fabricated mock orders
  }

  late List<VendorOrder> _orders;

  List<VendorOrder> get orders => List.unmodifiable(_orders);

  // Honest metric getters derived from actual local records (initially all 0)
  int get totalCount => _orders.length;
  int get newOrdersCount =>
      _orders.where((o) => o.status == OrderStatus.newOrder).length;
  int get acceptedCount =>
      _orders.where((o) => o.status == OrderStatus.accepted).length;
  int get preparingCount =>
      _orders.where((o) => o.status == OrderStatus.preparing).length;
  int get readyCount =>
      _orders.where((o) => o.status == OrderStatus.ready).length;
  int get completedCount =>
      _orders.where((o) => o.status == OrderStatus.completed).length;
  int get cancelledCount =>
      _orders.where((o) => o.status == OrderStatus.cancelled).length;

  VendorOrder? getOrderById(String id) {
    final matches = _orders.where((o) => o.id == id);
    return matches.isNotEmpty ? matches.first : null;
  }

  // Preview-only in-memory status mutators for local UI verification
  void updateOrderStatus(
    String id,
    OrderStatus newStatus, {
    String? reason,
    String? notes,
  }) {
    final index = _orders.indexWhere((o) => o.id == id);
    if (index != -1) {
      _orders[index] = _orders[index].copyWith(
        status: newStatus,
        rejectionReason: reason,
        vendorNotes: notes,
        updatedAt: DateTime.now(),
      );
    }
  }

  void updatePreparationDetails(
    String id, {
    required OrderPreparationStatus prepStatus,
    String? prepNotes,
    int? estimatedMinutes,
    List<VendorOrderItem>? updatedItems,
  }) {
    final index = _orders.indexWhere((o) => o.id == id);
    if (index != -1) {
      _orders[index] = _orders[index].copyWith(
        preparationStatus: prepStatus,
        preparationNotes: prepNotes,
        estimatedPrepMinutes: estimatedMinutes,
        items: updatedItems,
        status: prepStatus == OrderPreparationStatus.ready
            ? OrderStatus.ready
            : _orders[index].status,
        updatedAt: DateTime.now(),
      );
    }
  }

  void recordHandover(String id, {String? handoverNotes}) {
    final index = _orders.indexWhere((o) => o.id == id);
    if (index != -1) {
      _orders[index] = _orders[index].copyWith(
        status: OrderStatus.completed,
        handoverNotes: handoverNotes,
        updatedAt: DateTime.now(),
      );
    }
  }

  /// Replaces everything with the list from the server.
  void replaceAll(List<VendorOrder> items) {
    _orders = List.of(items);
  }

  /// Adds or replaces one item (matched by id).
  void upsert(VendorOrder item) {
    final i = _orders.indexWhere((x) => x.id == item.id);
    if (i == -1) {
      _orders.insert(0, item);
    } else {
      _orders[i] = item;
    }
  }
}
