import 'package:flutter/material.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/vendor_category_card.dart';

/// Supported promotional discount structures.
enum OfferType {
  percentageDiscount,
  fixedDiscount,
  buyOneGetOne,
  specialPackage,
}

extension OfferTypeExtension on OfferType {
  String get label {
    switch (this) {
      case OfferType.percentageDiscount:
        return 'Percentage Discount';
      case OfferType.fixedDiscount:
        return 'Fixed Amount Discount';
      case OfferType.buyOneGetOne:
        return 'Buy One Get One (BOGO)';
      case OfferType.specialPackage:
        return 'Special Package / Bundle';
    }
  }

  String get shortLabel {
    switch (this) {
      case OfferType.percentageDiscount:
        return '% Off';
      case OfferType.fixedDiscount:
        return 'Flat ₹ Off';
      case OfferType.buyOneGetOne:
        return 'BOGO';
      case OfferType.specialPackage:
        return 'Bundle';
    }
  }

  IconData get icon {
    switch (this) {
      case OfferType.percentageDiscount:
        return Icons.percent_rounded;
      case OfferType.fixedDiscount:
        return Icons.currency_rupee_rounded;
      case OfferType.buyOneGetOne:
        return Icons.shopping_bag_outlined;
      case OfferType.specialPackage:
        return Icons.card_giftcard_rounded;
    }
  }
}

/// Local lifecycle status of an offer draft.
enum OfferStatus {
  draft,
  scheduled,
  activePreview,
  paused,
  expired,
}

extension OfferStatusExtension on OfferStatus {
  String get label {
    switch (this) {
      case OfferStatus.draft:
        return 'Draft';
      case OfferStatus.scheduled:
        return 'Scheduled';
      case OfferStatus.activePreview:
        return 'Active Preview';
      case OfferStatus.paused:
        return 'Paused';
      case OfferStatus.expired:
        return 'Expired';
    }
  }

  Color get color {
    switch (this) {
      case OfferStatus.draft:
        return const Color(0xFF6B7280);
      case OfferStatus.scheduled:
        return const Color(0xFF2563EB);
      case OfferStatus.activePreview:
        return VendorColors.success;
      case OfferStatus.paused:
        return VendorColors.warning;
      case OfferStatus.expired:
        return const Color(0xFF9E9E9E);
    }
  }

  Color get backgroundColor {
    switch (this) {
      case OfferStatus.draft:
        return const Color(0xFFF3F4F6);
      case OfferStatus.scheduled:
        return VendorColors.infoLight;
      case OfferStatus.activePreview:
        return VendorColors.successLight;
      case OfferStatus.paused:
        return VendorColors.warningLight;
      case OfferStatus.expired:
        return const Color(0xFFEEEEEE);
    }
  }
}

/// Represents an offer or promotion draft configured by the vendor.
class VendorOffer {
  final String id;
  final String title;
  final String description;
  final OfferType offerType;
  final double? discountValue;
  final double? minimumOrderValue;
  final double? maximumDiscountCap;
  final VendorCategoryType? applicableCategory;
  final DateTime startDate;
  final DateTime endDate;
  final int? usageLimit;
  final int usedCount;
  final String termsAndConditions;
  final String? couponCode;
  final OfferStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  const VendorOffer({
    required this.id,
    required this.title,
    required this.description,
    required this.offerType,
    this.discountValue,
    this.minimumOrderValue,
    this.maximumDiscountCap,
    this.applicableCategory,
    required this.startDate,
    required this.endDate,
    this.usageLimit,
    this.usedCount = 0,
    required this.termsAndConditions,
    this.couponCode,
    this.status = OfferStatus.draft,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isExpired => DateTime.now().isAfter(endDate);

  String get formattedDiscount {
    switch (offerType) {
      case OfferType.percentageDiscount:
        final val = discountValue ?? 0;
        return '${val % 1 == 0 ? val.toInt() : val.toStringAsFixed(1)}% OFF';
      case OfferType.fixedDiscount:
        final val = discountValue ?? 0;
        return '₹${val % 1 == 0 ? val.toInt() : val.toStringAsFixed(2)} OFF';
      case OfferType.buyOneGetOne:
        return 'Buy 1 Get 1 Free';
      case OfferType.specialPackage:
        return 'Special Bundle Deal';
    }
  }

  VendorOffer copyWith({
    String? id,
    String? title,
    String? description,
    OfferType? offerType,
    double? discountValue,
    double? minimumOrderValue,
    double? maximumDiscountCap,
    VendorCategoryType? applicableCategory,
    DateTime? startDate,
    DateTime? endDate,
    int? usageLimit,
    int? usedCount,
    String? termsAndConditions,
    String? couponCode,
    OfferStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return VendorOffer(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      offerType: offerType ?? this.offerType,
      discountValue: discountValue ?? this.discountValue,
      minimumOrderValue: minimumOrderValue ?? this.minimumOrderValue,
      maximumDiscountCap: maximumDiscountCap ?? this.maximumDiscountCap,
      applicableCategory: applicableCategory ?? this.applicableCategory,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      usageLimit: usageLimit ?? this.usageLimit,
      usedCount: usedCount ?? this.usedCount,
      termsAndConditions: termsAndConditions ?? this.termsAndConditions,
      couponCode: couponCode ?? this.couponCode,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
