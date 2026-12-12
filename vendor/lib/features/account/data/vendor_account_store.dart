import 'package:flutter/material.dart';
import '../../vendor_registration/data/models/vendor_registration_draft.dart';

/// In-memory store for active vendor profile draft and session preview state.
/// Ensures changes made during local preview edit workflows are reflected
/// across all preview screens without calling any external backend or API.
class VendorAccountStore extends ChangeNotifier {
  VendorAccountStore._();
  static final VendorAccountStore instance = VendorAccountStore._();

  VendorRegistrationDraft? _activeDraft;

  VendorRegistrationDraft get activeDraft =>
      _activeDraft ??
      VendorRegistrationDraft(
        ownerLegalName: 'Karan Shah',
        ownerDisplayName: 'Karan',
        ownerMobile: '9876543210',
        ownerEmail: 'karan@example.com',
        businessName: 'Passwala Partner Store',
        businessCategory: 'Retail Shop',
        city: 'Ahmedabad',
        state: 'Gujarat',
      );

  bool get hasExplicitDraft => _activeDraft != null;

  void updateDraft(VendorRegistrationDraft draft) {
    _activeDraft = draft;
    notifyListeners();
  }

  void updatePersonalProfile({
    required String ownerLegalName,
    String? ownerDisplayName,
    required String ownerEmail,
    required String ownerMobile,
    String? alternateMobile,
    required OwnerRole ownerRole,
  }) {
    final current = activeDraft;
    _activeDraft = current.copyWith(
      ownerLegalName: ownerLegalName,
      ownerDisplayName: ownerDisplayName,
      ownerEmail: ownerEmail,
      ownerMobile: ownerMobile,
      alternateMobile: alternateMobile,
      ownerRole: ownerRole,
    );
    notifyListeners();
  }
}
