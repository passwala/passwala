import 'package:flutter/material.dart';

enum EventDraftStatus {
  draft,
  scheduled,
  completed,
  cancelled,
}

extension EventDraftStatusExtension on EventDraftStatus {
  String get label {
    switch (this) {
      case EventDraftStatus.draft:
        return 'Draft Only';
      case EventDraftStatus.scheduled:
        return 'Scheduled';
      case EventDraftStatus.completed:
        return 'Completed';
      case EventDraftStatus.cancelled:
        return 'Cancelled';
    }
  }

  Color get color {
    switch (this) {
      case EventDraftStatus.draft:
        return const Color(0xFFD97706); // Amber
      case EventDraftStatus.scheduled:
        return const Color(0xFF2563EB); // Blue
      case EventDraftStatus.completed:
        return const Color(0xFF059669); // Emerald
      case EventDraftStatus.cancelled:
        return const Color(0xFF6B7280); // Gray
    }
  }

  IconData get icon {
    switch (this) {
      case EventDraftStatus.draft:
        return Icons.edit_note_rounded;
      case EventDraftStatus.scheduled:
        return Icons.event_available_rounded;
      case EventDraftStatus.completed:
        return Icons.check_circle_outline_rounded;
      case EventDraftStatus.cancelled:
        return Icons.cancel_outlined;
    }
  }
}

enum EventVenueType {
  indoor,
  outdoor,
  online,
  hybrid,
}

extension EventVenueTypeExtension on EventVenueType {
  String get label {
    switch (this) {
      case EventVenueType.indoor:
        return 'Indoor Venue';
      case EventVenueType.outdoor:
        return 'Outdoor Ground / Open Air';
      case EventVenueType.online:
        return 'Online / Virtual Stream';
      case EventVenueType.hybrid:
        return 'Hybrid (In-person & Online)';
    }
  }

  IconData get icon {
    switch (this) {
      case EventVenueType.indoor:
        return Icons.apartment_rounded;
      case EventVenueType.outdoor:
        return Icons.park_outlined;
      case EventVenueType.online:
        return Icons.laptop_chromebook_rounded;
      case EventVenueType.hybrid:
        return Icons.podcasts_rounded;
    }
  }

  bool get requiresPhysicalAddress =>
      this == EventVenueType.indoor ||
      this == EventVenueType.outdoor ||
      this == EventVenueType.hybrid;
}

class VendorTicketCategoryDraft {
  final String id;
  final String eventId;
  final String categoryName;
  final String? description;
  final double price;
  final DateTime? saleStartDate;
  final DateTime? saleEndDate;
  final int? capacity;
  final int? perCustomerLimit;

  const VendorTicketCategoryDraft({
    required this.id,
    required this.eventId,
    required this.categoryName,
    this.description,
    required this.price,
    this.saleStartDate,
    this.saleEndDate,
    this.capacity,
    this.perCustomerLimit,
  });

  VendorTicketCategoryDraft copyWith({
    String? id,
    String? eventId,
    String? categoryName,
    String? description,
    double? price,
    DateTime? saleStartDate,
    DateTime? saleEndDate,
    int? capacity,
    int? perCustomerLimit,
  }) {
    return VendorTicketCategoryDraft(
      id: id ?? this.id,
      eventId: eventId ?? this.eventId,
      categoryName: categoryName ?? this.categoryName,
      description: description ?? this.description,
      price: price ?? this.price,
      saleStartDate: saleStartDate ?? this.saleStartDate,
      saleEndDate: saleEndDate ?? this.saleEndDate,
      capacity: capacity ?? this.capacity,
      perCustomerLimit: perCustomerLimit ?? this.perCustomerLimit,
    );
  }
}

class VendorEventScheduleItem {
  final String id;
  final String eventId;
  final String sessionTitle;
  final String? description;
  final String startTime;
  final String endTime;
  final String? speakerOrPerformer;
  final String? stageOrArea;

  const VendorEventScheduleItem({
    required this.id,
    required this.eventId,
    required this.sessionTitle,
    this.description,
    required this.startTime,
    required this.endTime,
    this.speakerOrPerformer,
    this.stageOrArea,
  });

  VendorEventScheduleItem copyWith({
    String? id,
    String? eventId,
    String? sessionTitle,
    String? description,
    String? startTime,
    String? endTime,
    String? speakerOrPerformer,
    String? stageOrArea,
  }) {
    return VendorEventScheduleItem(
      id: id ?? this.id,
      eventId: eventId ?? this.eventId,
      sessionTitle: sessionTitle ?? this.sessionTitle,
      description: description ?? this.description,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      speakerOrPerformer: speakerOrPerformer ?? this.speakerOrPerformer,
      stageOrArea: stageOrArea ?? this.stageOrArea,
    );
  }
}

class VendorEventDraft {
  final String id;
  final String title;
  final String category;
  final String shortDescription;
  final String detailedDescription;
  final DateTime startDate;
  final DateTime endDate;
  final String startTime;
  final String endTime;
  final String timezone;
  final EventVenueType venueType;
  final String? venueName;
  final String? address;
  final String? city;
  final String? locationDescription;
  final String? organizerName;
  final String? eventInstructions;
  final String? ageGuidance;
  final String? contactDetails;
  final EventDraftStatus status;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const VendorEventDraft({
    required this.id,
    required this.title,
    required this.category,
    required this.shortDescription,
    required this.detailedDescription,
    required this.startDate,
    required this.endDate,
    required this.startTime,
    required this.endTime,
    this.timezone = 'IST (UTC+05:30)',
    required this.venueType,
    this.venueName,
    this.address,
    this.city,
    this.locationDescription,
    this.organizerName,
    this.eventInstructions,
    this.ageGuidance,
    this.contactDetails,
    this.status = EventDraftStatus.draft,
    required this.createdAt,
    this.updatedAt,
  });

  VendorEventDraft copyWith({
    String? id,
    String? title,
    String? category,
    String? shortDescription,
    String? detailedDescription,
    DateTime? startDate,
    DateTime? endDate,
    String? startTime,
    String? endTime,
    String? timezone,
    EventVenueType? venueType,
    String? venueName,
    String? address,
    String? city,
    String? locationDescription,
    String? organizerName,
    String? eventInstructions,
    String? ageGuidance,
    String? contactDetails,
    EventDraftStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return VendorEventDraft(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      shortDescription: shortDescription ?? this.shortDescription,
      detailedDescription: detailedDescription ?? this.detailedDescription,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      timezone: timezone ?? this.timezone,
      venueType: venueType ?? this.venueType,
      venueName: venueName ?? this.venueName,
      address: address ?? this.address,
      city: city ?? this.city,
      locationDescription: locationDescription ?? this.locationDescription,
      organizerName: organizerName ?? this.organizerName,
      eventInstructions: eventInstructions ?? this.eventInstructions,
      ageGuidance: ageGuidance ?? this.ageGuidance,
      contactDetails: contactDetails ?? this.contactDetails,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
