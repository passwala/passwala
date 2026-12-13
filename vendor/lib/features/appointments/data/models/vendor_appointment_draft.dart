import 'package:flutter/material.dart';

enum AppointmentStatus {
  pending,
  confirmed,
  inProgress,
  completed,
  cancelled,
  rejected,
}

extension AppointmentStatusExtension on AppointmentStatus {
  String get label {
    switch (this) {
      case AppointmentStatus.pending:
        return 'Pending Request';
      case AppointmentStatus.confirmed:
        return 'Confirmed';
      case AppointmentStatus.inProgress:
        return 'In Progress';
      case AppointmentStatus.completed:
        return 'Completed';
      case AppointmentStatus.cancelled:
        return 'Cancelled';
      case AppointmentStatus.rejected:
        return 'Rejected';
    }
  }

  Color get color {
    switch (this) {
      case AppointmentStatus.pending:
        return const Color(0xFFD97706); // Amber
      case AppointmentStatus.confirmed:
        return const Color(0xFFFF6B00); // Blue
      case AppointmentStatus.inProgress:
        return const Color(0xFFEA580C); // Purple
      case AppointmentStatus.completed:
        return const Color(0xFF059669); // Emerald
      case AppointmentStatus.cancelled:
        return const Color(0xFF6B7280); // Gray
      case AppointmentStatus.rejected:
        return const Color(0xFFDC2626); // Red
    }
  }

  IconData get icon {
    switch (this) {
      case AppointmentStatus.pending:
        return Icons.hourglass_top_rounded;
      case AppointmentStatus.confirmed:
        return Icons.event_available_rounded;
      case AppointmentStatus.inProgress:
        return Icons.play_circle_outline_rounded;
      case AppointmentStatus.completed:
        return Icons.check_circle_outline_rounded;
      case AppointmentStatus.cancelled:
        return Icons.cancel_outlined;
      case AppointmentStatus.rejected:
        return Icons.highlight_off_rounded;
    }
  }
}

enum AppointmentRejectionReason {
  serviceUnavailable,
  timeNotAvailable,
  outsideServiceArea,
  operationalIssue,
  other,
}

extension AppointmentRejectionReasonExtension on AppointmentRejectionReason {
  String get label {
    switch (this) {
      case AppointmentRejectionReason.serviceUnavailable:
        return 'Service Unavailable';
      case AppointmentRejectionReason.timeNotAvailable:
        return 'Time Slot Not Available';
      case AppointmentRejectionReason.outsideServiceArea:
        return 'Outside Service Area';
      case AppointmentRejectionReason.operationalIssue:
        return 'Operational / Equipment Issue';
      case AppointmentRejectionReason.other:
        return 'Other Reason';
    }
  }
}

class AppointmentServiceDetails {
  final String serviceId;
  final String serviceTitle;
  final String categoryName;
  final double? pricingAmount;
  final String? pricingTypeLabel;
  final int? durationMinutes;

  const AppointmentServiceDetails({
    required this.serviceId,
    required this.serviceTitle,
    required this.categoryName,
    this.pricingAmount,
    this.pricingTypeLabel,
    this.durationMinutes,
  });
}

class AppointmentCustomerDetails {
  final String customerName;
  final String customerPhone;
  final String serviceAddress;
  final String? specialInstructions;

  const AppointmentCustomerDetails({
    required this.customerName,
    required this.customerPhone,
    required this.serviceAddress,
    this.specialInstructions,
  });
}

class AppointmentTimelineEvent {
  final String title;
  final String description;
  final DateTime timestamp;
  final IconData icon;

  const AppointmentTimelineEvent({
    required this.title,
    required this.description,
    required this.timestamp,
    required this.icon,
  });
}

class VendorAppointmentDraft {
  final String id;
  final String appointmentReference;
  final AppointmentStatus status;
  final AppointmentServiceDetails serviceDetails;
  final AppointmentCustomerDetails customerDetails;
  final DateTime appointmentDate;
  final String timeSlot;
  final double? totalPrice;
  final String? paymentStatus;
  final String? vendorNotes;
  final String? rejectionReason;
  final List<AppointmentTimelineEvent> timeline;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const VendorAppointmentDraft({
    required this.id,
    required this.appointmentReference,
    required this.status,
    required this.serviceDetails,
    required this.customerDetails,
    required this.appointmentDate,
    required this.timeSlot,
    this.totalPrice,
    this.paymentStatus,
    this.vendorNotes,
    this.rejectionReason,
    this.timeline = const [],
    required this.createdAt,
    this.updatedAt,
  });

  VendorAppointmentDraft copyWith({
    String? id,
    String? appointmentReference,
    AppointmentStatus? status,
    AppointmentServiceDetails? serviceDetails,
    AppointmentCustomerDetails? customerDetails,
    DateTime? appointmentDate,
    String? timeSlot,
    double? totalPrice,
    String? paymentStatus,
    String? vendorNotes,
    String? rejectionReason,
    List<AppointmentTimelineEvent>? timeline,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return VendorAppointmentDraft(
      id: id ?? this.id,
      appointmentReference: appointmentReference ?? this.appointmentReference,
      status: status ?? this.status,
      serviceDetails: serviceDetails ?? this.serviceDetails,
      customerDetails: customerDetails ?? this.customerDetails,
      appointmentDate: appointmentDate ?? this.appointmentDate,
      timeSlot: timeSlot ?? this.timeSlot,
      totalPrice: totalPrice ?? this.totalPrice,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      vendorNotes: vendorNotes ?? this.vendorNotes,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      timeline: timeline ?? this.timeline,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
