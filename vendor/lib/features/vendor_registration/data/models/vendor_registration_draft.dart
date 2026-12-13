import 'package:flutter/material.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/vendor_category_card.dart';

enum OwnerRole { owner, founder, partner, authorizedRepresentative }

extension OwnerRoleExtension on OwnerRole {
  String get label {
    switch (this) {
      case OwnerRole.owner:
        return 'Owner';
      case OwnerRole.founder:
        return 'Founder';
      case OwnerRole.partner:
        return 'Partner';
      case OwnerRole.authorizedRepresentative:
        return 'Authorized Representative';
    }
  }
}

enum ShopType { physicalStore, onlineStore, both }

extension ShopTypeExtension on ShopType {
  String get label {
    switch (this) {
      case ShopType.physicalStore:
        return 'Physical Store';
      case ShopType.onlineStore:
        return 'Online Store';
      case ShopType.both:
        return 'Physical & Online (Both)';
    }
  }
}

enum ServiceBusinessType { individualProfessional, serviceCompany, teamAgency }

extension ServiceBusinessTypeExtension on ServiceBusinessType {
  String get label {
    switch (this) {
      case ServiceBusinessType.individualProfessional:
        return 'Individual Professional';
      case ServiceBusinessType.serviceCompany:
        return 'Service Company';
      case ServiceBusinessType.teamAgency:
        return 'Team / Agency';
    }
  }
}

enum OrganizerType { individualOrganizer, eventCompany, organization }

extension OrganizerTypeExtension on OrganizerType {
  String get label {
    switch (this) {
      case OrganizerType.individualOrganizer:
        return 'Individual Organizer';
      case OrganizerType.eventCompany:
        return 'Event Management Company';
      case OrganizerType.organization:
        return 'Institution / Organization';
    }
  }
}

enum AddressType { shopStore, office, homeBased, other }

extension AddressTypeExtension on AddressType {
  String get label {
    switch (this) {
      case AddressType.shopStore:
        return 'Shop / Store';
      case AddressType.office:
        return 'Commercial Office';
      case AddressType.homeBased:
        return 'Home-based Business';
      case AddressType.other:
        return 'Other Facility';
    }
  }
}

enum EventCoverageType { localCity, multipleCities, statewide, nationwide }

extension EventCoverageTypeExtension on EventCoverageType {
  String get label {
    switch (this) {
      case EventCoverageType.localCity:
        return 'Local City';
      case EventCoverageType.multipleCities:
        return 'Multiple Cities';
      case EventCoverageType.statewide:
        return 'Statewide';
      case EventCoverageType.nationwide:
        return 'Nationwide';
    }
  }
}

enum VendorVerificationStatus {
  draft,
  submitted,
  underReview,
  changesRequired,
  approved,
  rejected,
  suspended,
}

extension VendorVerificationStatusExtension on VendorVerificationStatus {
  String get label {
    switch (this) {
      case VendorVerificationStatus.draft:
        return 'Draft Incomplete';
      case VendorVerificationStatus.submitted:
        return 'Application Submitted';
      case VendorVerificationStatus.underReview:
        return 'Under Admin Review';
      case VendorVerificationStatus.changesRequired:
        return 'Action / Changes Required';
      case VendorVerificationStatus.approved:
        return 'Approved';
      case VendorVerificationStatus.rejected:
        return 'Application Rejected';
      case VendorVerificationStatus.suspended:
        return 'Account Suspended';
    }
  }

  Color get color {
    switch (this) {
      case VendorVerificationStatus.draft:
        return VendorColors.secondaryText;
      case VendorVerificationStatus.submitted:
        return const Color(0xFFFF6B00);
      case VendorVerificationStatus.underReview:
        return const Color(0xFFD97706);
      case VendorVerificationStatus.changesRequired:
        return VendorColors.primaryOrange;
      case VendorVerificationStatus.approved:
        return VendorColors.success;
      case VendorVerificationStatus.rejected:
      case VendorVerificationStatus.suspended:
        return const Color(0xFFDC2626);
    }
  }

  Color get backgroundColor {
    switch (this) {
      case VendorVerificationStatus.draft:
        return VendorColors.surfaceSubtle;
      case VendorVerificationStatus.submitted:
        return const Color(0xFFFFF1E6);
      case VendorVerificationStatus.underReview:
        return const Color(0xFFFFF8F2);
      case VendorVerificationStatus.changesRequired:
        return VendorColors.lightOrange;
      case VendorVerificationStatus.approved:
        return VendorColors.successLight;
      case VendorVerificationStatus.rejected:
      case VendorVerificationStatus.suspended:
        return const Color(0xFFFEF2F2);
    }
  }

  IconData get icon {
    switch (this) {
      case VendorVerificationStatus.draft:
        return Icons.edit_note_rounded;
      case VendorVerificationStatus.submitted:
        return Icons.mark_email_read_rounded;
      case VendorVerificationStatus.underReview:
        return Icons.hourglass_top_rounded;
      case VendorVerificationStatus.changesRequired:
        return Icons.assignment_late_rounded;
      case VendorVerificationStatus.approved:
        return Icons.verified_rounded;
      case VendorVerificationStatus.rejected:
        return Icons.cancel_rounded;
      case VendorVerificationStatus.suspended:
        return Icons.block_rounded;
    }
  }
}

class DaySchedule {
  final String dayName;
  final bool isOpen;
  final String openingTime;
  final String closingTime;
  final bool is24Hours;

  const DaySchedule({
    required this.dayName,
    this.isOpen = true,
    this.openingTime = '09:00 AM',
    this.closingTime = '08:00 PM',
    this.is24Hours = false,
  });

  DaySchedule copyWith({
    String? dayName,
    bool? isOpen,
    String? openingTime,
    String? closingTime,
    bool? is24Hours,
  }) {
    return DaySchedule(
      dayName: dayName ?? this.dayName,
      isOpen: isOpen ?? this.isOpen,
      openingTime: openingTime ?? this.openingTime,
      closingTime: closingTime ?? this.closingTime,
      is24Hours: is24Hours ?? this.is24Hours,
    );
  }

  static List<DaySchedule> defaultWeek() {
    return const [
      DaySchedule(
        dayName: 'Monday',
        isOpen: true,
        openingTime: '09:00 AM',
        closingTime: '08:00 PM',
      ),
      DaySchedule(
        dayName: 'Tuesday',
        isOpen: true,
        openingTime: '09:00 AM',
        closingTime: '08:00 PM',
      ),
      DaySchedule(
        dayName: 'Wednesday',
        isOpen: true,
        openingTime: '09:00 AM',
        closingTime: '08:00 PM',
      ),
      DaySchedule(
        dayName: 'Thursday',
        isOpen: true,
        openingTime: '09:00 AM',
        closingTime: '08:00 PM',
      ),
      DaySchedule(
        dayName: 'Friday',
        isOpen: true,
        openingTime: '09:00 AM',
        closingTime: '08:00 PM',
      ),
      DaySchedule(
        dayName: 'Saturday',
        isOpen: true,
        openingTime: '09:00 AM',
        closingTime: '09:00 PM',
      ),
      DaySchedule(
        dayName: 'Sunday',
        isOpen: false,
        openingTime: '10:00 AM',
        closingTime: '06:00 PM',
      ),
    ];
  }
}

class VendorRegistrationDraft {
  // Screen 11: Vendor Type
  VendorCategoryType vendorType;

  // Screen 12: Business Category
  String businessCategory;
  String? customBusinessCategory;

  // Screen 13: Owner Details
  String ownerLegalName;
  String? ownerDisplayName;
  String ownerMobile;
  String ownerEmail;
  String? alternateMobile;
  OwnerRole ownerRole;

  // Screen 14: Business Information
  String businessName;
  String? businessDisplayName;
  String businessDescription;
  String? businessLogoPreview;
  String? establishmentYear;

  // Vendor-Specific Details
  ShopType? shopType;
  String? productSpecialization;

  ServiceBusinessType? serviceBusinessType;
  String? primaryServiceDescription;

  OrganizerType? organizerType;
  String? eventSpecialization;

  // Screen 15: Contact Information
  String businessContactMobile;
  String businessContactEmail;
  String? whatsappNumber;
  String? website;
  String? instagram;
  String? facebook;

  // Screen 16: Business Address
  AddressType addressType;
  String buildingName;
  String? unitNumber;
  String streetRoad;
  String areaLocality;
  String? landmark;
  String city;
  String state;
  String pinCode;
  String country;
  bool useSameAsOwnerAddress;

  // Screen 17: Map Location
  double mapLatitude;
  double mapLongitude;
  bool mapLocationConfirmed;
  String mapLocationPreviewLabel;

  // Screen 18: Working Hours
  List<DaySchedule> weeklySchedule;
  bool isSameHoursEveryDay;
  bool isOpen24Hours;

  // Screen 19: Service Area
  bool localDeliveryAvailable;
  bool storePickupAvailable;
  int deliveryRadiusKm;

  int serviceRadiusKm;
  List<String> serviceLocalities;
  int maxTravelDistanceKm;

  EventCoverageType eventCoverageType;
  String primaryCity;
  List<String> coveredCities;

  // Batch 05: Document Verification Attributes (Screens 21–25) - UI Mock State Only
  String businessProofType;
  String? businessProofFileName;
  bool isBusinessProofUploaded;

  String identityProofType;
  String? identityProofFileName;
  bool isIdentityProofUploaded;

  String payoutMethod; // 'Bank Transfer' or 'UPI' (Preference indicator only)
  bool isPayoutConfigured; // Demo preference marked

  VendorVerificationStatus verificationStatus;
  String? submissionDate;

  // Sign-up identity details. Only the last 4 Aadhaar digits are kept.
  String? gstNumber;
  String? licenceNumber;
  String? aadhaarLast4;

  VendorRegistrationDraft({
    this.vendorType = VendorCategoryType.retailShop,
    this.businessCategory = '',
    this.customBusinessCategory,
    this.ownerLegalName = '',
    this.ownerDisplayName,
    this.ownerMobile = '',
    this.ownerEmail = '',
    this.alternateMobile,
    this.ownerRole = OwnerRole.owner,
    this.businessName = '',
    this.businessDisplayName,
    this.businessDescription = '',
    this.businessLogoPreview,
    this.establishmentYear,
    this.shopType = ShopType.physicalStore,
    this.productSpecialization,
    this.serviceBusinessType = ServiceBusinessType.individualProfessional,
    this.primaryServiceDescription,
    this.organizerType = OrganizerType.individualOrganizer,
    this.eventSpecialization,
    this.businessContactMobile = '',
    this.businessContactEmail = '',
    this.whatsappNumber,
    this.website,
    this.instagram,
    this.facebook,
    // Address defaults
    this.addressType = AddressType.shopStore,
    this.buildingName = '',
    this.unitNumber,
    this.streetRoad = '',
    this.areaLocality = '',
    this.landmark,
    this.city = 'Ahmedabad',
    this.state = 'Gujarat',
    this.pinCode = '',
    this.country = 'India',
    this.useSameAsOwnerAddress = false,
    // Map defaults
    this.mapLatitude = 23.0225,
    this.mapLongitude = 72.5714,
    this.mapLocationConfirmed = false,
    this.mapLocationPreviewLabel = 'Ahmedabad City Center',
    // Working hours defaults
    List<DaySchedule>? weeklySchedule,
    this.isSameHoursEveryDay = false,
    this.isOpen24Hours = false,
    // Service area defaults
    this.localDeliveryAvailable = true,
    this.storePickupAvailable = true,
    this.deliveryRadiusKm = 5,
    this.serviceRadiusKm = 15,
    List<String>? serviceLocalities,
    this.maxTravelDistanceKm = 20,
    this.eventCoverageType = EventCoverageType.localCity,
    this.primaryCity = 'Ahmedabad',
    List<String>? coveredCities,
    // Batch 05 Verification Defaults
    this.businessProofType = 'Shop & Establishment Certificate',
    this.businessProofFileName,
    this.isBusinessProofUploaded = false,
    this.identityProofType = 'PAN Card',
    this.identityProofFileName,
    this.isIdentityProofUploaded = false,
    this.payoutMethod = 'Bank Transfer',
    this.isPayoutConfigured = false,
    this.verificationStatus = VendorVerificationStatus.draft,
    this.submissionDate,
    this.gstNumber,
    this.licenceNumber,
    this.aadhaarLast4,
  }) : weeklySchedule = weeklySchedule ?? DaySchedule.defaultWeek(),
       serviceLocalities =
           serviceLocalities ??
           ['Satellite', 'Navrangpura', 'Bodakdev', 'Vastrapur', 'SG Highway'],
       coveredCities =
           coveredCities ?? ['Ahmedabad', 'Gandhinagar', 'Vadodara', 'Surat'];

  String get fullAddress {
    final parts = [
      if (unitNumber != null && unitNumber!.isNotEmpty) unitNumber,
      if (buildingName.isNotEmpty) buildingName,
      if (streetRoad.isNotEmpty) streetRoad,
      if (areaLocality.isNotEmpty) areaLocality,
      if (landmark != null && landmark!.isNotEmpty) 'Near $landmark',
      if (city.isNotEmpty) city,
      if (state.isNotEmpty) state,
      if (pinCode.isNotEmpty) pinCode,
      if (country.isNotEmpty) country,
    ];
    return parts.join(', ');
  }

  VendorRegistrationDraft copyWith({
    VendorCategoryType? vendorType,
    String? businessCategory,
    String? customBusinessCategory,
    String? ownerLegalName,
    String? ownerDisplayName,
    String? ownerMobile,
    String? ownerEmail,
    String? alternateMobile,
    OwnerRole? ownerRole,
    String? businessName,
    String? businessDisplayName,
    String? businessDescription,
    String? businessLogoPreview,
    String? establishmentYear,
    ShopType? shopType,
    String? productSpecialization,
    ServiceBusinessType? serviceBusinessType,
    String? primaryServiceDescription,
    OrganizerType? organizerType,
    String? eventSpecialization,
    String? businessContactMobile,
    String? businessContactEmail,
    String? whatsappNumber,
    String? website,
    String? instagram,
    String? facebook,
    AddressType? addressType,
    String? buildingName,
    String? unitNumber,
    String? streetRoad,
    String? areaLocality,
    String? landmark,
    String? city,
    String? state,
    String? pinCode,
    String? country,
    bool? useSameAsOwnerAddress,
    double? mapLatitude,
    double? mapLongitude,
    bool? mapLocationConfirmed,
    String? mapLocationPreviewLabel,
    List<DaySchedule>? weeklySchedule,
    bool? isSameHoursEveryDay,
    bool? isOpen24Hours,
    bool? localDeliveryAvailable,
    bool? storePickupAvailable,
    int? deliveryRadiusKm,
    int? serviceRadiusKm,
    List<String>? serviceLocalities,
    int? maxTravelDistanceKm,
    EventCoverageType? eventCoverageType,
    String? primaryCity,
    List<String>? coveredCities,
    String? businessProofType,
    String? businessProofFileName,
    bool? isBusinessProofUploaded,
    String? identityProofType,
    String? identityProofFileName,
    bool? isIdentityProofUploaded,
    String? payoutMethod,
    bool? isPayoutConfigured,
    VendorVerificationStatus? verificationStatus,
    String? submissionDate,
    String? gstNumber,
    String? licenceNumber,
    String? aadhaarLast4,
  }) {
    return VendorRegistrationDraft(
      vendorType: vendorType ?? this.vendorType,
      businessCategory: businessCategory ?? this.businessCategory,
      customBusinessCategory:
          customBusinessCategory ?? this.customBusinessCategory,
      ownerLegalName: ownerLegalName ?? this.ownerLegalName,
      ownerDisplayName: ownerDisplayName ?? this.ownerDisplayName,
      ownerMobile: ownerMobile ?? this.ownerMobile,
      ownerEmail: ownerEmail ?? this.ownerEmail,
      alternateMobile: alternateMobile ?? this.alternateMobile,
      ownerRole: ownerRole ?? this.ownerRole,
      businessName: businessName ?? this.businessName,
      businessDisplayName: businessDisplayName ?? this.businessDisplayName,
      businessDescription: businessDescription ?? this.businessDescription,
      businessLogoPreview: businessLogoPreview ?? this.businessLogoPreview,
      establishmentYear: establishmentYear ?? this.establishmentYear,
      shopType: shopType ?? this.shopType,
      productSpecialization:
          productSpecialization ?? this.productSpecialization,
      serviceBusinessType: serviceBusinessType ?? this.serviceBusinessType,
      primaryServiceDescription:
          primaryServiceDescription ?? this.primaryServiceDescription,
      organizerType: organizerType ?? this.organizerType,
      eventSpecialization: eventSpecialization ?? this.eventSpecialization,
      businessContactMobile:
          businessContactMobile ?? this.businessContactMobile,
      businessContactEmail: businessContactEmail ?? this.businessContactEmail,
      whatsappNumber: whatsappNumber ?? this.whatsappNumber,
      website: website ?? this.website,
      instagram: instagram ?? this.instagram,
      facebook: facebook ?? this.facebook,
      addressType: addressType ?? this.addressType,
      buildingName: buildingName ?? this.buildingName,
      unitNumber: unitNumber ?? this.unitNumber,
      streetRoad: streetRoad ?? this.streetRoad,
      areaLocality: areaLocality ?? this.areaLocality,
      landmark: landmark ?? this.landmark,
      city: city ?? this.city,
      state: state ?? this.state,
      pinCode: pinCode ?? this.pinCode,
      country: country ?? this.country,
      useSameAsOwnerAddress:
          useSameAsOwnerAddress ?? this.useSameAsOwnerAddress,
      mapLatitude: mapLatitude ?? this.mapLatitude,
      mapLongitude: mapLongitude ?? this.mapLongitude,
      mapLocationConfirmed: mapLocationConfirmed ?? this.mapLocationConfirmed,
      mapLocationPreviewLabel:
          mapLocationPreviewLabel ?? this.mapLocationPreviewLabel,
      weeklySchedule: weeklySchedule ?? this.weeklySchedule,
      isSameHoursEveryDay: isSameHoursEveryDay ?? this.isSameHoursEveryDay,
      isOpen24Hours: isOpen24Hours ?? this.isOpen24Hours,
      localDeliveryAvailable:
          localDeliveryAvailable ?? this.localDeliveryAvailable,
      storePickupAvailable: storePickupAvailable ?? this.storePickupAvailable,
      deliveryRadiusKm: deliveryRadiusKm ?? this.deliveryRadiusKm,
      serviceRadiusKm: serviceRadiusKm ?? this.serviceRadiusKm,
      serviceLocalities: serviceLocalities ?? this.serviceLocalities,
      maxTravelDistanceKm: maxTravelDistanceKm ?? this.maxTravelDistanceKm,
      eventCoverageType: eventCoverageType ?? this.eventCoverageType,
      primaryCity: primaryCity ?? this.primaryCity,
      coveredCities: coveredCities ?? this.coveredCities,
      businessProofType: businessProofType ?? this.businessProofType,
      businessProofFileName:
          businessProofFileName ?? this.businessProofFileName,
      isBusinessProofUploaded:
          isBusinessProofUploaded ?? this.isBusinessProofUploaded,
      identityProofType: identityProofType ?? this.identityProofType,
      identityProofFileName:
          identityProofFileName ?? this.identityProofFileName,
      isIdentityProofUploaded:
          isIdentityProofUploaded ?? this.isIdentityProofUploaded,
      payoutMethod: payoutMethod ?? this.payoutMethod,
      isPayoutConfigured: isPayoutConfigured ?? this.isPayoutConfigured,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      submissionDate: submissionDate ?? this.submissionDate,
      gstNumber: gstNumber ?? this.gstNumber,
      licenceNumber: licenceNumber ?? this.licenceNumber,
      aadhaarLast4: aadhaarLast4 ?? this.aadhaarLast4,
    );
  }
}
