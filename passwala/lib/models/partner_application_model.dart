/// Passwala – Partner Application Model
///
/// Frontend session model for partner onboarding (Screens 75–79).
/// Purely in-memory; no backend or database transmission.
class PartnerApplicationModel {
  final String
  partnerType; // 'Shop / Retail Business', 'Home / Local Service Provider', 'Event Organizer'
  final String businessName;
  final String ownerName;
  final String businessDescription;
  final String businessCategory;
  final String businessEmail;
  final String contactMobile;
  final String addressLine1;
  final String? addressLine2;
  final String areaLocality;
  final String city;
  final String state;
  final String pinCode;
  final String? website;
  final String? alternateEmail;
  final String? openingHours;

  const PartnerApplicationModel({
    this.partnerType = '',
    this.businessName = '',
    this.ownerName = '',
    this.businessDescription = '',
    this.businessCategory = '',
    this.businessEmail = '',
    this.contactMobile = '',
    this.addressLine1 = '',
    this.addressLine2,
    this.areaLocality = '',
    this.city = '',
    this.state = '',
    this.pinCode = '',
    this.website,
    this.alternateEmail,
    this.openingHours,
  });

  bool get hasPartnerType => partnerType.isNotEmpty;

  PartnerApplicationModel copyWith({
    String? partnerType,
    String? businessName,
    String? ownerName,
    String? businessDescription,
    String? businessCategory,
    String? businessEmail,
    String? contactMobile,
    String? addressLine1,
    String? addressLine2,
    String? areaLocality,
    String? city,
    String? state,
    String? pinCode,
    String? website,
    String? alternateEmail,
    String? openingHours,
  }) {
    return PartnerApplicationModel(
      partnerType: partnerType ?? this.partnerType,
      businessName: businessName ?? this.businessName,
      ownerName: ownerName ?? this.ownerName,
      businessDescription: businessDescription ?? this.businessDescription,
      businessCategory: businessCategory ?? this.businessCategory,
      businessEmail: businessEmail ?? this.businessEmail,
      contactMobile: contactMobile ?? this.contactMobile,
      addressLine1: addressLine1 ?? this.addressLine1,
      addressLine2: addressLine2 ?? this.addressLine2,
      areaLocality: areaLocality ?? this.areaLocality,
      city: city ?? this.city,
      state: state ?? this.state,
      pinCode: pinCode ?? this.pinCode,
      website: website ?? this.website,
      alternateEmail: alternateEmail ?? this.alternateEmail,
      openingHours: openingHours ?? this.openingHours,
    );
  }
}
