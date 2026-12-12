import 'package:flutter/material.dart';
import '../../../../core/theme/vendor_colors.dart';

/// Coupon code lifecycle status.
enum CouponStatus {
  draft,
  scheduled,
  activePreview,
  paused,
  expired,
}

extension CouponStatusExtension on CouponStatus {
  String get label {
    switch (this) {
      case CouponStatus.draft:
        return 'Draft';
      case CouponStatus.scheduled:
        return 'Scheduled';
      case CouponStatus.activePreview:
        return 'Active Preview';
      case CouponStatus.paused:
        return 'Paused';
      case CouponStatus.expired:
        return 'Expired';
    }
  }

  Color get color {
    switch (this) {
      case CouponStatus.draft:
        return const Color(0xFF6B7280);
      case CouponStatus.scheduled:
        return const Color(0xFF2563EB);
      case CouponStatus.activePreview:
        return VendorColors.success;
      case CouponStatus.paused:
        return VendorColors.warning;
      case CouponStatus.expired:
        return const Color(0xFF9E9E9E);
    }
  }

  Color get backgroundColor {
    switch (this) {
      case CouponStatus.draft:
        return const Color(0xFFF3F4F6);
      case CouponStatus.scheduled:
        return VendorColors.infoLight;
      case CouponStatus.activePreview:
        return VendorColors.successLight;
      case CouponStatus.paused:
        return VendorColors.warningLight;
      case CouponStatus.expired:
        return const Color(0xFFEEEEEE);
    }
  }
}

/// Represents a promo or coupon code linked to an offer draft.
class VendorCouponCode {
  final String code;
  final String offerId;
  final String offerTitle;
  final CouponStatus status;
  final int? perCustomerLimit;
  final int? totalLimit;
  final int usedCount;
  final DateTime createdAt;
  final DateTime? expiresAt;

  const VendorCouponCode({
    required this.code,
    required this.offerId,
    required this.offerTitle,
    required this.status,
    this.perCustomerLimit,
    this.totalLimit,
    this.usedCount = 0,
    required this.createdAt,
    this.expiresAt,
  });

  bool get isExpired => expiresAt != null && DateTime.now().isAfter(expiresAt!);

  VendorCouponCode copyWith({
    String? code,
    String? offerId,
    String? offerTitle,
    CouponStatus? status,
    int? perCustomerLimit,
    int? totalLimit,
    int? usedCount,
    DateTime? createdAt,
    DateTime? expiresAt,
  }) {
    return VendorCouponCode(
      code: code ?? this.code,
      offerId: offerId ?? this.offerId,
      offerTitle: offerTitle ?? this.offerTitle,
      status: status ?? this.status,
      perCustomerLimit: perCustomerLimit ?? this.perCustomerLimit,
      totalLimit: totalLimit ?? this.totalLimit,
      usedCount: usedCount ?? this.usedCount,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
    );
  }
}
