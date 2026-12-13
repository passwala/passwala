import '../widgets/vendor_category_card.dart';

/// What the vendor picked on the first screen (shop, services or events).
/// Login and sign-up use it to shape the account and dashboard.
class VendorSession {
  VendorSession._();
  static final VendorSession instance = VendorSession._();

  VendorCategoryType? selectedType;

  VendorCategoryType get type => selectedType ?? VendorCategoryType.retailShop;
}

extension VendorTypeWording on VendorCategoryType {
  /// One word for chips: Shop, Services, Events.
  String get shortName {
    switch (this) {
      case VendorCategoryType.retailShop:
        return 'Shop';
      case VendorCategoryType.localServices:
        return 'Services';
      case VendorCategoryType.eventOrganizer:
        return 'Events';
    }
  }

  String get businessNameLabel {
    switch (this) {
      case VendorCategoryType.retailShop:
        return 'Shop name';
      case VendorCategoryType.localServices:
        return 'Business / service name';
      case VendorCategoryType.eventOrganizer:
        return 'Organiser / company name';
    }
  }

  String get businessNameHint {
    switch (this) {
      case VendorCategoryType.retailShop:
        return 'e.g. Shree Krishna General Store';
      case VendorCategoryType.localServices:
        return 'e.g. Patel AC Repair';
      case VendorCategoryType.eventOrganizer:
        return 'e.g. Rangtaali Events';
    }
  }

  String get licenceLabel {
    switch (this) {
      case VendorCategoryType.retailShop:
        return 'Shop / trade licence number';
      case VendorCategoryType.localServices:
        return 'Licence / registration number';
      case VendorCategoryType.eventOrganizer:
        return 'Event licence / permission number';
    }
  }

  /// The main "add" action on the dashboard.
  String get addLabel {
    switch (this) {
      case VendorCategoryType.retailShop:
        return 'Add your shop';
      case VendorCategoryType.localServices:
        return 'Add a service';
      case VendorCategoryType.eventOrganizer:
        return 'Create an event';
    }
  }

  String get addHint {
    switch (this) {
      case VendorCategoryType.retailShop:
        return 'Address, timings and category, so customers can find you';
      case VendorCategoryType.localServices:
        return 'What you do, your price and where you go';
      case VendorCategoryType.eventOrganizer:
        return 'Date, venue and tickets for your next event';
    }
  }

  String get tagline {
    switch (this) {
      case VendorCategoryType.retailShop:
        return 'Grocery, pharmacy, fashion, electronics';
      case VendorCategoryType.localServices:
        return 'Plumber, salon, AC repair, tutor';
      case VendorCategoryType.eventOrganizer:
        return 'Concerts, workshops, garba nights';
    }
  }
}