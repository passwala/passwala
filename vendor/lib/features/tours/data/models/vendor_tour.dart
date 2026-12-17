/// One customer booking on a tour. Seats and amount are fixed when recorded
/// so later price edits never change what a customer already paid.
class VendorTourBooking {
  final String id;
  final String customerName;
  final String? phone;
  final int adults;
  final int children;
  final int amount;
  final DateTime bookedAt;

  const VendorTourBooking({
    required this.id,
    required this.customerName,
    this.phone,
    required this.adults,
    required this.children,
    required this.amount,
    required this.bookedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'customerName': customerName,
    'phone': phone,
    'adults': adults,
    'children': children,
    'amount': amount,
    'bookedAt': bookedAt.toIso8601String(),
  };

  factory VendorTourBooking.fromJson(Map<String, dynamic> j) {
    return VendorTourBooking(
      id: j['id'] as String,
      customerName: j['customerName'] as String,
      phone: j['phone'] as String?,
      adults: (j['adults'] as num).toInt(),
      children: (j['children'] as num).toInt(),
      amount: (j['amount'] as num).toInt(),
      bookedAt: DateTime.parse(j['bookedAt'] as String),
    );
  }

  int get seats => adults + children;
}

/// A tour the vendor runs: route, date, per-person pricing and seat capacity.
/// Seats left = total seats minus seats in recorded bookings.
class VendorTour {
  final String id;
  final String name;
  final String description;
  final String startLocation;
  final String destination;
  final DateTime tourDate;
  final int durationDays;

  /// Price per adult in rupees.
  final int adultPrice;

  /// Price per child in rupees. Null when the tour has no child pricing.
  final int? childPrice;
  final int totalSeats;
  final List<String> imagePaths;
  final bool isOpen;
  final List<VendorTourBooking> bookings;
  final DateTime createdAt;

  const VendorTour({
    required this.id,
    required this.name,
    required this.description,
    required this.startLocation,
    required this.destination,
    required this.tourDate,
    required this.durationDays,
    required this.adultPrice,
    this.childPrice,
    required this.totalSeats,
    this.imagePaths = const [],
    this.isOpen = true,
    this.bookings = const [],
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'startLocation': startLocation,
    'destination': destination,
    'tourDate': tourDate.toIso8601String(),
    'durationDays': durationDays,
    'adultPrice': adultPrice,
    'childPrice': childPrice,
    'totalSeats': totalSeats,
    'imagePaths': imagePaths,
    'isOpen': isOpen,
    'bookings': bookings.map((b) => b.toJson()).toList(),
    'createdAt': createdAt.toIso8601String(),
  };

  factory VendorTour.fromJson(Map<String, dynamic> j) {
    return VendorTour(
      id: j['id'] as String,
      name: j['name'] as String,
      description: j['description'] as String,
      startLocation: j['startLocation'] as String,
      destination: j['destination'] as String,
      tourDate: DateTime.parse(j['tourDate'] as String),
      durationDays: (j['durationDays'] as num).toInt(),
      adultPrice: (j['adultPrice'] as num).toInt(),
      childPrice: (j['childPrice'] as num?)?.toInt(),
      totalSeats: (j['totalSeats'] as num).toInt(),
      imagePaths: List<String>.from(j['imagePaths'] as List? ?? const []),
      isOpen: j['isOpen'] as bool? ?? true,
      bookings: (j['bookings'] as List? ?? const [])
          .map((b) => VendorTourBooking.fromJson(b as Map<String, dynamic>))
          .toList(),
      createdAt: DateTime.parse(j['createdAt'] as String),
    );
  }

  int get bookedSeats => bookings.fold(0, (sum, b) => sum + b.seats);

  int get availableSeats {
    final left = totalSeats - bookedSeats;
    return left < 0 ? 0 : left;
  }

  int get revenue => bookings.fold(0, (sum, b) => sum + b.amount);

  bool get isSoldOut => availableSeats == 0;

  VendorTour copyWith({
    String? name,
    String? description,
    String? startLocation,
    String? destination,
    DateTime? tourDate,
    int? durationDays,
    int? adultPrice,
    int? childPrice,
    bool clearChildPrice = false,
    int? totalSeats,
    List<String>? imagePaths,
    bool? isOpen,
    List<VendorTourBooking>? bookings,
  }) {
    return VendorTour(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      startLocation: startLocation ?? this.startLocation,
      destination: destination ?? this.destination,
      tourDate: tourDate ?? this.tourDate,
      durationDays: durationDays ?? this.durationDays,
      adultPrice: adultPrice ?? this.adultPrice,
      childPrice: clearChildPrice ? null : (childPrice ?? this.childPrice),
      totalSeats: totalSeats ?? this.totalSeats,
      imagePaths: imagePaths ?? this.imagePaths,
      isOpen: isOpen ?? this.isOpen,
      bookings: bookings ?? this.bookings,
      createdAt: createdAt,
    );
  }
}

String formatTourDate(DateTime d) => '${d.day}/${d.month}/${d.year}';
