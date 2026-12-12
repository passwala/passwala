/// Passwala – Saved Address Model
///
/// Encapsulates user address metadata for deliveries and local service appointments.
class AddressItem {
  final String id;
  final String label;
  final String category; // 'Home', 'Work', 'Other'
  final String fullAddress;
  final String landmark;
  final String city;
  final String state;
  final String postalCode;
  final bool isDefault;
  final String? fullName;
  final String? mobileNumber;
  final String? houseFlat;
  final String? streetArea;
  final double? latitude;
  final double? longitude;

  const AddressItem({
    required this.id,
    required this.label,
    required this.category,
    required this.fullAddress,
    required this.landmark,
    required this.city,
    required this.state,
    required this.postalCode,
    this.isDefault = false,
    this.fullName,
    this.mobileNumber,
    this.houseFlat,
    this.streetArea,
    this.latitude,
    this.longitude,
  });

  /// From GET /api/app/me/addresses.
  factory AddressItem.fromServer(Map<String, dynamic> a) {
    String v(String k) => a[k]?.toString() ?? '';
    final label = v('label').isEmpty ? 'Other' : v('label');
    return AddressItem(
      id: v('id'),
      label: label,
      category: label,
      fullAddress: v('full_address'),
      landmark: v('landmark'),
      city: v('city'),
      state: v('state'),
      postalCode: v('postal_code'),
      isDefault: a['is_default'] == true,
      fullName: a['full_name']?.toString(),
      mobileNumber: a['mobile_number']?.toString(),
      houseFlat: a['house_flat']?.toString(),
      streetArea: a['street_area']?.toString(),
      latitude: (a['latitude'] as num?)?.toDouble(),
      longitude: (a['longitude'] as num?)?.toDouble(),
    );
  }

  /// Body for POST / PATCH /api/app/me/addresses.
  Map<String, dynamic> toServer() => {
    'label': const ['Home', 'Work', 'Other'].contains(category)
        ? category
        : 'Other',
    'fullAddress': fullAddress,
    'landmark': landmark,
    'city': city,
    'state': state,
    'postalCode': postalCode,
    'fullName': fullName,
    'mobileNumber': mobileNumber,
    'houseFlat': houseFlat,
    'streetArea': streetArea,
    'isDefault': isDefault,
    'latitude': ?latitude,
    'longitude': ?longitude,
  };

  AddressItem copyWith({
    String? id,
    String? label,
    String? category,
    String? fullAddress,
    String? landmark,
    String? city,
    String? state,
    String? postalCode,
    bool? isDefault,
    String? fullName,
    String? mobileNumber,
    String? houseFlat,
    String? streetArea,
    double? latitude,
    double? longitude,
  }) {
    return AddressItem(
      id: id ?? this.id,
      label: label ?? this.label,
      category: category ?? this.category,
      fullAddress: fullAddress ?? this.fullAddress,
      landmark: landmark ?? this.landmark,
      city: city ?? this.city,
      state: state ?? this.state,
      postalCode: postalCode ?? this.postalCode,
      isDefault: isDefault ?? this.isDefault,
      fullName: fullName ?? this.fullName,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      houseFlat: houseFlat ?? this.houseFlat,
      streetArea: streetArea ?? this.streetArea,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }
}

/// In-memory session store for saved addresses.
class SavedAddressSession {
  static final List<AddressItem> addresses = [];
}
