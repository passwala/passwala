/// Passwala – Order Invoice Item Record
class InvoiceItemRecord {
  final String productName;
  final int quantity;
  final double unitPrice;
  final double? itemDiscount;

  const InvoiceItemRecord({
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    this.itemDiscount,
  });

  double get totalPrice => (unitPrice * quantity) - (itemDiscount ?? 0.0);
}

/// Passwala – Order Invoice Model
///
/// Encapsulates order breakdown and tax invoice preview for Screen 109.
/// Strictly non-fabricated: financial calculations rely on verified values only.
class OrderInvoiceModel {
  final String? orderReference;
  final String? shopName;
  final String? shopAddress;
  final String? shopGstin; // null if unverified
  final List<InvoiceItemRecord> items;
  final double? subtotal;
  final double? deliveryCharge;
  final double? applicableTax;
  final double? discount;
  final double? finalTotal;
  final String? paymentMethod;
  final String? paymentStatus;
  final DateTime? orderDate;

  const OrderInvoiceModel({
    this.orderReference,
    this.shopName,
    this.shopAddress,
    this.shopGstin,
    this.items = const [],
    this.subtotal,
    this.deliveryCharge,
    this.applicableTax,
    this.discount,
    this.finalTotal,
    this.paymentMethod,
    this.paymentStatus,
    this.orderDate,
  });

  bool get hasGenuineOrder =>
      orderReference != null &&
      orderReference!.trim().isNotEmpty &&
      items.isNotEmpty;
}
