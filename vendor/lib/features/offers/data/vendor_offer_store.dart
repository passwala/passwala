import 'package:flutter/material.dart';
import 'models/vendor_coupon_code.dart';
import 'models/vendor_offer.dart';

/// In-memory store managing vendor promotional offers and coupon codes.
/// Initializes completely empty conforming to Passwala's Honest Data Policy.
class VendorOfferStore extends ChangeNotifier {
  VendorOfferStore._();
  static final VendorOfferStore instance = VendorOfferStore._();

  final List<VendorOffer> _offers = [];
  final List<VendorCouponCode> _coupons = [];

  List<VendorOffer> get offers => List.unmodifiable(_offers);
  List<VendorCouponCode> get coupons => List.unmodifiable(_coupons);

  // Derived counts
  int get totalOffersCount => _offers.length;

  int get draftOffersCount =>
      _offers.where((o) => o.status == OfferStatus.draft).length;

  int get scheduledOffersCount =>
      _offers.where((o) => o.status == OfferStatus.scheduled).length;

  int get activeOffersCount =>
      _offers.where((o) => o.status == OfferStatus.activePreview).length;

  int get pausedOffersCount =>
      _offers.where((o) => o.status == OfferStatus.paused).length;

  int get expiredOffersCount => _offers
      .where((o) => o.status == OfferStatus.expired || o.isExpired)
      .length;

  int get totalCouponsCount => _coupons.length;

  VendorOffer? getOfferById(String id) {
    try {
      return _offers.firstWhere((o) => o.id == id);
    } catch (_) {
      return null;
    }
  }

  VendorCouponCode? getCouponByCode(String code) {
    try {
      return _coupons.firstWhere(
        (c) => c.code.toUpperCase() == code.trim().toUpperCase(),
      );
    } catch (_) {
      return null;
    }
  }

  bool isCouponCodeUnique(String code, {String? excludeOfferId}) {
    final normalized = code.trim().toUpperCase();
    return !_coupons.any(
      (c) => c.code.toUpperCase() == normalized && c.offerId != excludeOfferId,
    );
  }

  /// Empties offers and coupons (logout / account delete).
  void clear() {
    _offers.clear();
    _coupons.clear();
  }

  void createOffer(VendorOffer offer) {
    _offers.insert(0, offer);

    if (offer.couponCode != null && offer.couponCode!.trim().isNotEmpty) {
      final code = offer.couponCode!.trim().toUpperCase();
      // Remove any prior coupon for this offer if any
      _coupons.removeWhere((c) => c.offerId == offer.id);

      _coupons.insert(
        0,
        VendorCouponCode(
          code: code,
          offerId: offer.id,
          offerTitle: offer.title,
          status: _mapOfferStatusToCoupon(offer.status),
          perCustomerLimit: null,
          totalLimit: offer.usageLimit,
          usedCount: 0,
          createdAt: offer.createdAt,
          expiresAt: offer.endDate,
        ),
      );
    }

    notifyListeners();
  }

  void updateOffer(VendorOffer updated) {
    final index = _offers.indexWhere((o) => o.id == updated.id);
    if (index != -1) {
      _offers[index] = updated;

      // Update or synchronize linked coupon code
      _coupons.removeWhere((c) => c.offerId == updated.id);
      if (updated.couponCode != null && updated.couponCode!.trim().isNotEmpty) {
        final code = updated.couponCode!.trim().toUpperCase();
        _coupons.insert(
          0,
          VendorCouponCode(
            code: code,
            offerId: updated.id,
            offerTitle: updated.title,
            status: _mapOfferStatusToCoupon(updated.status),
            perCustomerLimit: null,
            totalLimit: updated.usageLimit,
            usedCount: 0,
            createdAt: updated.createdAt,
            expiresAt: updated.endDate,
          ),
        );
      }

      notifyListeners();
    }
  }

  void deleteOffer(String id) {
    _offers.removeWhere((o) => o.id == id);
    _coupons.removeWhere((c) => c.offerId == id);
    notifyListeners();
  }

  void togglePauseOffer(String id) {
    final index = _offers.indexWhere((o) => o.id == id);
    if (index != -1) {
      final current = _offers[index];
      final newStatus = current.status == OfferStatus.paused
          ? OfferStatus.activePreview
          : OfferStatus.paused;

      _offers[index] = current.copyWith(
        status: newStatus,
        updatedAt: DateTime.now(),
      );

      // Also update linked coupon
      final cIndex = _coupons.indexWhere((c) => c.offerId == id);
      if (cIndex != -1) {
        _coupons[cIndex] = _coupons[cIndex].copyWith(
          status: _mapOfferStatusToCoupon(newStatus),
        );
      }

      notifyListeners();
    }
  }

  CouponStatus _mapOfferStatusToCoupon(OfferStatus status) {
    switch (status) {
      case OfferStatus.draft:
        return CouponStatus.draft;
      case OfferStatus.scheduled:
        return CouponStatus.scheduled;
      case OfferStatus.activePreview:
        return CouponStatus.activePreview;
      case OfferStatus.paused:
        return CouponStatus.paused;
      case OfferStatus.expired:
        return CouponStatus.expired;
    }
  }
}
