import 'package:flutter/material.dart';
import '../../../core/state/vendor_session.dart';
import '../../vendor_registration/data/models/vendor_registration_draft.dart';

/// In-memory store for active vendor profile draft and session preview state.
/// Ensures changes made during local preview edit workflows are reflected
/// across all preview screens without calling any external backend or API.
class VendorAccountStore extends ChangeNotifier {
  VendorAccountStore._();
  static final VendorAccountStore instance = VendorAccountStore._();

  VendorRegistrationDraft? _activeDraft;

  /// The logged-in vendor's details. Before any are known this is an empty
  /// draft (no made-up names or numbers), with the type picked at the start.
  VendorRegistrationDraft get activeDraft =>
      _activeDraft ??
      VendorRegistrationDraft(vendorType: VendorSession.instance.type);

  bool get hasExplicitDraft => _activeDraft != null;

  /// Drops the registration draft (logout / account delete).
  void clear() {
    _activeDraft = null;
  }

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
