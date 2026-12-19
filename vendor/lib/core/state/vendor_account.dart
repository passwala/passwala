import 'package:flutter/material.dart' hide Text;
import '../i18n/app_i18n.dart';
import '../../features/vendor_registration/data/city_centres.dart';

import '../../features/account/data/vendor_account_store.dart';
import '../../features/approval/presentation/screens/vendor_approval_wait_screen.dart';
import '../../features/approval/presentation/screens/vendor_complete_profile_screen.dart';
import '../../features/dashboard/presentation/screens/vendor_main_dashboard_screen.dart';
import '../../features/vendor_registration/data/models/vendor_registration_draft.dart';
import '../api/vendor_api.dart';
import '../widgets/vendor_category_card.dart';
import 'vendor_session.dart';

/// Server type ("shop" | "service" | "event") ↔ app type.
VendorCategoryType vendorTypeFromServer(String t) {
  switch (t) {
    case 'service':
      return VendorCategoryType.localServices;
    case 'event':
      return VendorCategoryType.eventOrganizer;
    default:
      return VendorCategoryType.retailShop;
  }
}

String vendorTypeToServer(VendorCategoryType t) {
  switch (t) {
    case VendorCategoryType.retailShop:
      return 'shop';
    case VendorCategoryType.localServices:
      return 'service';
    case VendorCategoryType.eventOrganizer:
      return 'event';
  }
}

/// The logged-in account as the draft the screens already use.
VendorRegistrationDraft draftFromProfile(
  VendorProfile p, {
  VendorRegistrationDraft? base,
}) {
  final type = vendorTypeFromServer(p.vendorType);
  final d = base ?? VendorRegistrationDraft();
  final draft = d.copyWith(
    vendorType: type,
    ownerLegalName: p.name,
    ownerMobile: p.phone,
    ownerEmail: p.email ?? '',
    businessName: p.businessName,
    businessContactMobile: d.businessContactMobile.isNotEmpty
        ? d.businessContactMobile
        : p.phone,
    businessContactEmail: d.businessContactEmail.isNotEmpty
        ? d.businessContactEmail
        : (p.email ?? ''),
    gstNumber: p.gstNumber,
    licenceNumber: p.licenceNumber,
    aadhaarLast4: p.aadhaarLast4,
    streetRoad: p.addressLine ?? d.streetRoad,
    city: p.city ?? d.city,
    state: p.state ?? d.state,
    pinCode: p.pincode ?? d.pinCode,
  );
  // The server has no map pin, so a pin that was not confirmed on this
  // device starts at the profile's city, not at the default city.
  final centre = cityCentre(draft.city);
  if (centre != null && !draft.mapLocationConfirmed) {
    return draft.copyWith(
      mapLatitude: centre.$1,
      mapLongitude: centre.$2,
      mapLocationPreviewLabel: draft.city,
    );
  }
  return draft;
}

/// Where a logged-in vendor belongs: the profile steps until it is 100% and
/// sent, the waiting screen until Passwala approves it, then the dashboard.
Widget vendorHomeFor(VendorProfile profile, VendorRegistrationDraft draft) {
  // Home opens only with a 100% profile, also for accounts approved before
  // the profile steps existed.
  if (profile.profilePercent < 100) return const VendorCompleteProfileScreen();
  if (profile.isApproved) return VendorMainDashboardScreen(draft: draft);
  if (profile.isWaiting) return const VendorApprovalWaitScreen();
  return const VendorCompleteProfileScreen();
}

/// After a login or sign-up: opens the right screen (see [vendorHomeFor]) and
/// clears the screens behind it.
void openDashboardFor(BuildContext context, VendorProfile profile) {
  VendorSession.instance.selectedType = vendorTypeFromServer(
    profile.vendorType,
  );
  final draft = draftFromProfile(profile);
  VendorAccountStore.instance.updateDraft(draft);
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => vendorHomeFor(profile, draft)),
    (route) => false,
  );
}

/// Shows a short message at the bottom of the screen.
void showVendorMessage(BuildContext context, String text, {bool error = true}) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: error
            ? const Color(0xFFB91C1C)
            : const Color(0xFF15803D),
        content: Text(text),
      ),
    );
}

/// Runs a server step behind a small "please wait" dialog. Shows the
/// server's message and returns false when it fails.
Future<bool> runOnServer(
  BuildContext context,
  Future<void> Function() action,
) async {
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const PopScope(
      canPop: false,
      child: Center(child: CircularProgressIndicator()),
    ),
  );
  try {
    await action();
    if (context.mounted) Navigator.of(context, rootNavigator: true).pop();
    return true;
  } on VendorApiException catch (e) {
    if (context.mounted) {
      Navigator.of(context, rootNavigator: true).pop();
      showVendorMessage(context, e.message);
    }
    return false;
  }
}

/// Short order number for screens: the first 8 letters of the server id.
String shortOrderId(String id) =>
    id.length > 8 ? id.substring(0, 8).toUpperCase() : id.toUpperCase();
