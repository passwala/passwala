import 'package:flutter/material.dart';
import '../../../../core/theme/vendor_colors.dart';

/// Status of a customer pre-sales or service inquiry.
enum InquiryStatus {
  newInquiry,
  inProgress,
  resolved,
  closed,
}

extension InquiryStatusExtension on InquiryStatus {
  String get label {
    switch (this) {
      case InquiryStatus.newInquiry:
        return 'New';
      case InquiryStatus.inProgress:
        return 'In Progress';
      case InquiryStatus.resolved:
        return 'Resolved';
      case InquiryStatus.closed:
        return 'Closed';
    }
  }

  Color get color {
    switch (this) {
      case InquiryStatus.newInquiry:
        return VendorColors.primaryOrange;
      case InquiryStatus.inProgress:
        return const Color(0xFF2563EB);
      case InquiryStatus.resolved:
        return VendorColors.success;
      case InquiryStatus.closed:
        return const Color(0xFF6B7280);
    }
  }

  Color get backgroundColor {
    switch (this) {
      case InquiryStatus.newInquiry:
        return VendorColors.lightOrange;
      case InquiryStatus.inProgress:
        return VendorColors.infoLight;
      case InquiryStatus.resolved:
        return VendorColors.successLight;
      case InquiryStatus.closed:
        return const Color(0xFFF3F4F6);
    }
  }
}

/// Priority tier of customer inquiry.
enum InquiryPriority {
  normal,
  high,
  urgent,
}

extension InquiryPriorityExtension on InquiryPriority {
  String get label {
    switch (this) {
      case InquiryPriority.normal:
        return 'Normal';
      case InquiryPriority.high:
        return 'High';
      case InquiryPriority.urgent:
        return 'Urgent';
    }
  }

  Color get color {
    switch (this) {
      case InquiryPriority.normal:
        return const Color(0xFF6B7280);
      case InquiryPriority.high:
        return VendorColors.warning;
      case InquiryPriority.urgent:
        return const Color(0xFFDC2626);
    }
  }
}

/// Represents a customer question, lead, or support request.
class VendorInquiry {
  final String id;
  final String customerName;
  final String subject;
  final String category;
  final String message;
  final DateTime createdAt;
  final InquiryStatus status;
  final InquiryPriority priority;
  final String? resolutionNotes;
  final String? assignedTo;

  const VendorInquiry({
    required this.id,
    required this.customerName,
    required this.subject,
    required this.category,
    required this.message,
    required this.createdAt,
    this.status = InquiryStatus.newInquiry,
    this.priority = InquiryPriority.normal,
    this.resolutionNotes,
    this.assignedTo,
  });

  VendorInquiry copyWith({
    String? id,
    String? customerName,
    String? subject,
    String? category,
    String? message,
    DateTime? createdAt,
    InquiryStatus? status,
    InquiryPriority? priority,
    String? resolutionNotes,
    String? assignedTo,
  }) {
    return VendorInquiry(
      id: id ?? this.id,
      customerName: customerName ?? this.customerName,
      subject: subject ?? this.subject,
      category: category ?? this.category,
      message: message ?? this.message,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      resolutionNotes: resolutionNotes ?? this.resolutionNotes,
      assignedTo: assignedTo ?? this.assignedTo,
    );
  }
}
