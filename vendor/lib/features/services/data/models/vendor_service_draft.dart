import 'package:flutter/material.dart';

enum ServicePricingType {
  fixedPrice,
  startingFrom,
  hourlyRate,
  customQuote,
}

extension ServicePricingTypeExtension on ServicePricingType {
  String get label {
    switch (this) {
      case ServicePricingType.fixedPrice:
        return 'Fixed Price';
      case ServicePricingType.startingFrom:
        return 'Starting From';
      case ServicePricingType.hourlyRate:
        return 'Hourly Rate';
      case ServicePricingType.customQuote:
        return 'Custom Quote';
    }
  }

  String get description {
    switch (this) {
      case ServicePricingType.fixedPrice:
        return 'Flat fee for standard service scope';
      case ServicePricingType.startingFrom:
        return 'Base rate that increases with complexity or size';
      case ServicePricingType.hourlyRate:
        return 'Billed per hour of active labor';
      case ServicePricingType.customQuote:
        return 'Quote provided after initial inspection';
    }
  }

  bool get requiresPrice => this != ServicePricingType.customQuote;

  IconData get icon {
    switch (this) {
      case ServicePricingType.fixedPrice:
        return Icons.attach_money_rounded;
      case ServicePricingType.startingFrom:
        return Icons.trending_up_rounded;
      case ServicePricingType.hourlyRate:
        return Icons.timer_outlined;
      case ServicePricingType.customQuote:
        return Icons.request_quote_outlined;
    }
  }
}

enum ServiceLocationType {
  atCustomerLocation,
  atBusinessLocation,
  both,
}

extension ServiceLocationTypeExtension on ServiceLocationType {
  String get label {
    switch (this) {
      case ServiceLocationType.atCustomerLocation:
        return 'At Customer Location (Doorstep)';
      case ServiceLocationType.atBusinessLocation:
        return 'At Business / Workshop';
      case ServiceLocationType.both:
        return 'Both (Doorstep & Workshop)';
    }
  }

  IconData get icon {
    switch (this) {
      case ServiceLocationType.atCustomerLocation:
        return Icons.home_repair_service_rounded;
      case ServiceLocationType.atBusinessLocation:
        return Icons.storefront_rounded;
      case ServiceLocationType.both:
        return Icons.swap_horiz_rounded;
    }
  }
}

enum ServiceDraftStatus {
  active,
  inactive,
}

extension ServiceDraftStatusExtension on ServiceDraftStatus {
  String get label {
    switch (this) {
      case ServiceDraftStatus.active:
        return 'Active Draft';
      case ServiceDraftStatus.inactive:
        return 'Inactive Draft';
    }
  }

  Color get color {
    switch (this) {
      case ServiceDraftStatus.active:
        return const Color(0xFF059669);
      case ServiceDraftStatus.inactive:
        return const Color(0xFF6B7280);
    }
  }

  Color get backgroundColor {
    switch (this) {
      case ServiceDraftStatus.active:
        return const Color(0xFFECFDF5);
      case ServiceDraftStatus.inactive:
        return const Color(0xFFF3F4F6);
    }
  }
}

class VendorServiceDraft {
  final String id;
  final String serviceName;
  final String categoryName;
  final String shortDescription;
  final String? detailedDescription;
  final int? serviceDurationMinutes;
  final ServiceLocationType serviceLocationType;
  final ServicePricingType pricingType;
  final double? priceAmount;
  final String? pricingNotes;
  final int? minimumDurationHours;
  final String? preparationRequirements;
  final String? inclusions;
  final String? exclusions;
  final String? mockImageName;
  final bool isActiveDraft;
  final DateTime createdAt;
  final DateTime updatedAt;

  const VendorServiceDraft({
    required this.id,
    required this.serviceName,
    required this.categoryName,
    required this.shortDescription,
    this.detailedDescription,
    this.serviceDurationMinutes,
    this.serviceLocationType = ServiceLocationType.atCustomerLocation,
    this.pricingType = ServicePricingType.fixedPrice,
    this.priceAmount,
    this.pricingNotes,
    this.minimumDurationHours,
    this.preparationRequirements,
    this.inclusions,
    this.exclusions,
    this.mockImageName,
    this.isActiveDraft = true,
    required this.createdAt,
    required this.updatedAt,
  });

  ServiceDraftStatus get draftStatus =>
      isActiveDraft ? ServiceDraftStatus.active : ServiceDraftStatus.inactive;

  String get formattedPrice {
    if (pricingType == ServicePricingType.customQuote) {
      return 'Custom Quote';
    }
    if (priceAmount != null && priceAmount! > 0) {
      final formattedNum = priceAmount!.truncateToDouble() == priceAmount!
          ? priceAmount!.toInt().toString()
          : priceAmount!.toStringAsFixed(2);
      switch (pricingType) {
        case ServicePricingType.fixedPrice:
          return '₹$formattedNum';
        case ServicePricingType.startingFrom:
          return 'From ₹$formattedNum';
        case ServicePricingType.hourlyRate:
          return '₹$formattedNum / hr';
        case ServicePricingType.customQuote:
          return 'Custom Quote';
      }
    }
    return 'Price on Request';
  }

  VendorServiceDraft copyWith({
    String? id,
    String? serviceName,
    String? categoryName,
    String? shortDescription,
    String? detailedDescription,
    int? serviceDurationMinutes,
    bool setDurationNull = false,
    ServiceLocationType? serviceLocationType,
    ServicePricingType? pricingType,
    double? priceAmount,
    bool setPriceNull = false,
    String? pricingNotes,
    int? minimumDurationHours,
    String? preparationRequirements,
    String? inclusions,
    String? exclusions,
    String? mockImageName,
    bool? isActiveDraft,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return VendorServiceDraft(
      id: id ?? this.id,
      serviceName: serviceName ?? this.serviceName,
      categoryName: categoryName ?? this.categoryName,
      shortDescription: shortDescription ?? this.shortDescription,
      detailedDescription: detailedDescription ?? this.detailedDescription,
      serviceDurationMinutes: setDurationNull
          ? null
          : (serviceDurationMinutes ?? this.serviceDurationMinutes),
      serviceLocationType: serviceLocationType ?? this.serviceLocationType,
      pricingType: pricingType ?? this.pricingType,
      priceAmount: setPriceNull ? null : (priceAmount ?? this.priceAmount),
      pricingNotes: pricingNotes ?? this.pricingNotes,
      minimumDurationHours: minimumDurationHours ?? this.minimumDurationHours,
      preparationRequirements:
          preparationRequirements ?? this.preparationRequirements,
      inclusions: inclusions ?? this.inclusions,
      exclusions: exclusions ?? this.exclusions,
      mockImageName: mockImageName ?? this.mockImageName,
      isActiveDraft: isActiveDraft ?? this.isActiveDraft,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
