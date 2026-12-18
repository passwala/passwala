import 'package:flutter/material.dart';

import '../../../../core/widgets/vendor_category_card.dart';
import '../../../account/presentation/screens/vendor_account_screen.dart';
import '../../../vendor_registration/data/models/vendor_registration_draft.dart';
import '../screens/vendor_activity_screen.dart';
import '../screens/vendor_event_dashboard_screen.dart';
import '../screens/vendor_main_dashboard_screen.dart';
import '../screens/vendor_service_dashboard_screen.dart';
import '../screens/vendor_shop_dashboard_screen.dart';

/// Footer tabs: 0 Home, 1 Business, 2 Activity, 3 Profile.
///
/// Every tab page shows the same footer. Switching tabs replaces the pages
/// above Home, so the footer never disappears and Back returns to Home.
Future<void> openVendorTab(
  BuildContext context,
  int index,
  VendorRegistrationDraft draft,
) async {
  final nav = Navigator.of(context);
  if (index == 0) {
    nav.popUntil((route) => route.isFirst);
    return;
  }
  await nav.pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => vendorTabPage(index, draft)),
    (route) => route.isFirst,
  );
}

/// The page behind a footer tab.
Widget vendorTabPage(int index, VendorRegistrationDraft draft) {
  switch (index) {
    case 1:
      return vendorBusinessPage(draft);
    case 2:
      return VendorActivityScreen(draft: draft);
    case 3:
      return VendorAccountScreen(draft: draft);
    default:
      return VendorMainDashboardScreen(draft: draft);
  }
}

/// The "Business" tab: the hub of the vendor's own category.
Widget vendorBusinessPage(VendorRegistrationDraft draft) {
  switch (draft.vendorType) {
    case VendorCategoryType.retailShop:
      return VendorShopDashboardScreen(draft: draft);
    case VendorCategoryType.localServices:
      return VendorServiceDashboardScreen(draft: draft);
    case VendorCategoryType.eventOrganizer:
      return VendorEventDashboardScreen(draft: draft);
  }
}
