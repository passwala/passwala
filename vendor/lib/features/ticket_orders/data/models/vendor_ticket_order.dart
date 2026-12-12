import 'package:flutter/material.dart';

enum TicketOrderStatus {
  pending,
  confirmed,
  cancelled,
  refunded,
}

extension TicketOrderStatusExtension on TicketOrderStatus {
  String get label {
    switch (this) {
      case TicketOrderStatus.pending:
        return 'Pending';
      case TicketOrderStatus.confirmed:
        return 'Confirmed';
      case TicketOrderStatus.cancelled:
        return 'Cancelled';
      case TicketOrderStatus.refunded:
        return 'Refunded';
    }
  }

  Color get color {
    switch (this) {
      case TicketOrderStatus.pending:
        return const Color(0xFFD97706); // Amber
      case TicketOrderStatus.confirmed:
        return const Color(0xFF059669); // Emerald
      case TicketOrderStatus.cancelled:
        return const Color(0xFF6B7280); // Gray
      case TicketOrderStatus.refunded:
        return const Color(0xFFDC2626); // Red
    }
  }

  IconData get icon {
    switch (this) {
      case TicketOrderStatus.pending:
        return Icons.hourglass_top_rounded;
      case TicketOrderStatus.confirmed:
        return Icons.check_circle_outline_rounded;
      case TicketOrderStatus.cancelled:
        return Icons.cancel_outlined;
      case TicketOrderStatus.refunded:
        return Icons.replay_rounded;
    }
  }
}

class TicketOrderTimelineEvent {
  final String title;
  final String description;
  final DateTime timestamp;
  final IconData icon;

  const TicketOrderTimelineEvent({
    required this.title,
    required this.description,
    required this.timestamp,
    required this.icon,
  });
}

class VendorTicketOrder {
  final String id;
  final String orderReference;
  final String eventId;
  final String eventTitle;
  final String ticketCategoryId;
  final String ticketCategoryName;
  final int quantity;
  final double unitPrice;
  final double totalAmount;
  final TicketOrderStatus status;
  final String customerName;
  final String customerPhone;
  final String? customerEmail;
  final String paymentStatus;
  final String? cancellationReason;
  final String? refundReason;
  final String? internalNotes;
  final List<TicketOrderTimelineEvent> timeline;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const VendorTicketOrder({
    required this.id,
    required this.orderReference,
    required this.eventId,
    required this.eventTitle,
    required this.ticketCategoryId,
    required this.ticketCategoryName,
    required this.quantity,
    required this.unitPrice,
    required this.totalAmount,
    this.status = TicketOrderStatus.confirmed,
    required this.customerName,
    required this.customerPhone,
    this.customerEmail,
    this.paymentStatus = 'Paid (Local Preview)',
    this.cancellationReason,
    this.refundReason,
    this.internalNotes,
    this.timeline = const [],
    required this.createdAt,
    this.updatedAt,
  });

  VendorTicketOrder copyWith({
    String? id,
    String? orderReference,
    String? eventId,
    String? eventTitle,
    String? ticketCategoryId,
    String? ticketCategoryName,
    int? quantity,
    double? unitPrice,
    double? totalAmount,
    TicketOrderStatus? status,
    String? customerName,
    String? customerPhone,
    String? customerEmail,
    String? paymentStatus,
    String? cancellationReason,
    String? refundReason,
    String? internalNotes,
    List<TicketOrderTimelineEvent>? timeline,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return VendorTicketOrder(
      id: id ?? this.id,
      orderReference: orderReference ?? this.orderReference,
      eventId: eventId ?? this.eventId,
      eventTitle: eventTitle ?? this.eventTitle,
      ticketCategoryId: ticketCategoryId ?? this.ticketCategoryId,
      ticketCategoryName: ticketCategoryName ?? this.ticketCategoryName,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      totalAmount: totalAmount ?? this.totalAmount,
      status: status ?? this.status,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      customerEmail: customerEmail ?? this.customerEmail,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      cancellationReason: cancellationReason ?? this.cancellationReason,
      refundReason: refundReason ?? this.refundReason,
      internalNotes: internalNotes ?? this.internalNotes,
      timeline: timeline ?? this.timeline,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
