import 'package:flutter/material.dart';

enum TransactionType {
  orderEarnings,
  eventTicketEarnings,
  serviceEarnings,
  refund,
  platformFee,
  payout,
}

extension TransactionTypeExtension on TransactionType {
  String get label {
    switch (this) {
      case TransactionType.orderEarnings:
        return 'Retail Order Earnings';
      case TransactionType.eventTicketEarnings:
        return 'Event Ticket Earnings';
      case TransactionType.serviceEarnings:
        return 'Service Booking Earnings';
      case TransactionType.refund:
        return 'Customer Refund';
      case TransactionType.platformFee:
        return 'Platform Commission';
      case TransactionType.payout:
        return 'Bank Payout Transfer';
    }
  }

  bool get isCredit {
    switch (this) {
      case TransactionType.orderEarnings:
      case TransactionType.eventTicketEarnings:
      case TransactionType.serviceEarnings:
        return true;
      case TransactionType.refund:
      case TransactionType.platformFee:
      case TransactionType.payout:
        return false;
    }
  }

  IconData get icon {
    switch (this) {
      case TransactionType.orderEarnings:
        return Icons.shopping_bag_outlined;
      case TransactionType.eventTicketEarnings:
        return Icons.confirmation_number_outlined;
      case TransactionType.serviceEarnings:
        return Icons.handyman_outlined;
      case TransactionType.refund:
        return Icons.replay_rounded;
      case TransactionType.platformFee:
        return Icons.percent_rounded;
      case TransactionType.payout:
        return Icons.account_balance_outlined;
    }
  }
}

enum TransactionStatus {
  pending,
  completed,
  processing,
  failed,
}

extension TransactionStatusExtension on TransactionStatus {
  String get label {
    switch (this) {
      case TransactionStatus.pending:
        return 'Pending Settlement';
      case TransactionStatus.completed:
        return 'Completed';
      case TransactionStatus.processing:
        return 'Processing';
      case TransactionStatus.failed:
        return 'Failed';
    }
  }

  Color get color {
    switch (this) {
      case TransactionStatus.pending:
        return const Color(0xFFD97706); // Amber
      case TransactionStatus.completed:
        return const Color(0xFF059669); // Emerald
      case TransactionStatus.processing:
        return const Color(0xFFFF6B00); // Blue
      case TransactionStatus.failed:
        return const Color(0xFFDC2626); // Red
    }
  }
}

class TransactionTimelineEvent {
  final String title;
  final String description;
  final DateTime timestamp;
  final IconData icon;

  const TransactionTimelineEvent({
    required this.title,
    required this.description,
    required this.timestamp,
    required this.icon,
  });
}

class VendorTransaction {
  final String id;
  final String referenceId;
  final TransactionType type;
  final TransactionStatus status;
  final double amount;
  final DateTime timestamp;
  final String? relatedReference;
  final String? notes;
  final List<TransactionTimelineEvent> timeline;

  const VendorTransaction({
    required this.id,
    required this.referenceId,
    required this.type,
    required this.status,
    required this.amount,
    required this.timestamp,
    this.relatedReference,
    this.notes,
    this.timeline = const [],
  });

  VendorTransaction copyWith({
    String? id,
    String? referenceId,
    TransactionType? type,
    TransactionStatus? status,
    double? amount,
    DateTime? timestamp,
    String? relatedReference,
    String? notes,
    List<TransactionTimelineEvent>? timeline,
  }) {
    return VendorTransaction(
      id: id ?? this.id,
      referenceId: referenceId ?? this.referenceId,
      type: type ?? this.type,
      status: status ?? this.status,
      amount: amount ?? this.amount,
      timestamp: timestamp ?? this.timestamp,
      relatedReference: relatedReference ?? this.relatedReference,
      notes: notes ?? this.notes,
      timeline: timeline ?? this.timeline,
    );
  }
}
