import 'package:flutter/material.dart';
import '../../../../core/theme/vendor_colors.dart';
import 'faq_item.dart';

enum SupportPriority {
  normal,
  urgent,
}

extension SupportPriorityExtension on SupportPriority {
  String get label {
    switch (this) {
      case SupportPriority.normal:
        return 'Normal';
      case SupportPriority.urgent:
        return 'Urgent (Priority)';
    }
  }

  Color get color {
    switch (this) {
      case SupportPriority.normal:
        return VendorColors.secondaryText;
      case SupportPriority.urgent:
        return const Color(0xFFDC2626);
    }
  }
}

enum TicketStatus {
  submittedPreview,
  underReviewPreview,
  resolvedPreview,
}

extension TicketStatusExtension on TicketStatus {
  String get label {
    switch (this) {
      case TicketStatus.submittedPreview:
        return 'Submitted (Preview)';
      case TicketStatus.underReviewPreview:
        return 'Under Review (Preview)';
      case TicketStatus.resolvedPreview:
        return 'Resolved (Preview)';
    }
  }

  Color get color {
    switch (this) {
      case TicketStatus.submittedPreview:
        return const Color(0xFF2563EB);
      case TicketStatus.underReviewPreview:
        return const Color(0xFFD97706);
      case TicketStatus.resolvedPreview:
        return VendorColors.success;
    }
  }

  Color get backgroundColor {
    switch (this) {
      case TicketStatus.submittedPreview:
        return const Color(0xFFEFF6FF);
      case TicketStatus.underReviewPreview:
        return const Color(0xFFFFFBEB);
      case TicketStatus.resolvedPreview:
        return VendorColors.successLight;
    }
  }

  IconData get icon {
    switch (this) {
      case TicketStatus.submittedPreview:
        return Icons.mark_email_read_rounded;
      case TicketStatus.underReviewPreview:
        return Icons.hourglass_top_rounded;
      case TicketStatus.resolvedPreview:
        return Icons.check_circle_outline_rounded;
    }
  }
}

class TicketTimelineEvent {
  final String id;
  final String timestamp;
  final String title;
  final String description;
  final bool isVendorAction;

  const TicketTimelineEvent({
    required this.id,
    required this.timestamp,
    required this.title,
    required this.description,
    this.isVendorAction = true,
  });
}

class VendorSupportTicket {
  final String id;
  final String ticketNumber;
  final FaqCategory category;
  final String subject;
  final String description;
  final SupportPriority priority;
  final TicketStatus status;
  final String createdAt;
  final String? attachmentPlaceholderName;
  final List<TicketTimelineEvent> timeline;

  const VendorSupportTicket({
    required this.id,
    required this.ticketNumber,
    required this.category,
    required this.subject,
    required this.description,
    required this.priority,
    required this.status,
    required this.createdAt,
    this.attachmentPlaceholderName,
    required this.timeline,
  });

  VendorSupportTicket copyWith({
    String? id,
    String? ticketNumber,
    FaqCategory? category,
    String? subject,
    String? description,
    SupportPriority? priority,
    TicketStatus? status,
    String? createdAt,
    String? attachmentPlaceholderName,
    List<TicketTimelineEvent>? timeline,
  }) {
    return VendorSupportTicket(
      id: id ?? this.id,
      ticketNumber: ticketNumber ?? this.ticketNumber,
      category: category ?? this.category,
      subject: subject ?? this.subject,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      attachmentPlaceholderName:
          attachmentPlaceholderName ?? this.attachmentPlaceholderName,
      timeline: timeline ?? this.timeline,
    );
  }
}
