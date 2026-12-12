import 'package:flutter/material.dart';

/// Vehicle type enumeration for Passwala Rides
enum RideVehicleType { bike, auto, car }

/// Vehicle information specification
class RideVehicleOption {
  final RideVehicleType type;
  final String title;
  final String subtitle;
  final String capacity;
  final double ratePerKm;
  final IconData icon;
  final String description;

  const RideVehicleOption({
    required this.type,
    required this.title,
    required this.subtitle,
    required this.capacity,
    required this.ratePerKm,
    required this.icon,
    required this.description,
  });

  String get rateDisplay =>
      '₹${ratePerKm.toStringAsFixed(ratePerKm.truncateToDouble() == ratePerKm ? 0 : 1)}/km';

  static const List<RideVehicleOption> availableVehicles = [
    RideVehicleOption(
      type: RideVehicleType.bike,
      title: 'Bike',
      subtitle: 'Fast & Affordable single-seat commute',
      capacity: '1 Passenger',
      ratePerKm: 5.5,
      icon: Icons.two_wheeler_rounded,
      description:
          'Ideal for beating peak traffic swiftly with transparent provisional rates.',
    ),
    RideVehicleOption(
      type: RideVehicleType.auto,
      title: 'Auto',
      subtitle: 'Comfortable & Pocket-friendly city travel',
      capacity: 'Up to 3 Passengers',
      ratePerKm: 6.5,
      icon: Icons.electric_rickshaw_rounded,
      description:
          'Spacious three-wheeler travel for daily neighbourhood and cross-town trips.',
    ),
    RideVehicleOption(
      type: RideVehicleType.car,
      title: 'Car',
      subtitle: 'Premium & Air-conditioned comfort',
      capacity: 'Up to 4 Passengers',
      ratePerKm: 10.0,
      icon: Icons.directions_car_filled_rounded,
      description:
          'Relaxed private car ride with ample luggage room and climate control.',
    ),
  ];

  static RideVehicleOption getOption(RideVehicleType type) {
    return availableVehicles.firstWhere(
      (v) => v.type == type,
      orElse: () => availableVehicles[0],
    );
  }
}

/// Ride Booking Request Data Model (In-memory frontend data transfer)
class RideBookingModel {
  final String pickupLocation;
  final String destinationLocation;
  final List<String> stops;
  final RideVehicleType selectedVehicle;
  final int passengerCount;
  final String paymentPreference; // 'Cash' or 'UPI'
  final String passengerName;
  final String passengerPhone;
  final String? bookingNotes;
  final double? estimatedDistance; // null until genuine map integration
  final double? estimatedFare; // null until genuine distance calculation
  final String? bookingReference; // null until genuine backend booking
  final String? bookingStatus; // e.g. 'Requested', 'Finding Driver', etc.
  final DateTime createdAt;

  RideBookingModel({
    required this.pickupLocation,
    required this.destinationLocation,
    this.stops = const [],
    this.selectedVehicle = RideVehicleType.bike,
    this.passengerCount = 1,
    this.paymentPreference = 'Cash',
    this.passengerName = '',
    this.passengerPhone = '',
    this.bookingNotes,
    this.estimatedDistance,
    this.estimatedFare,
    this.bookingReference,
    this.bookingStatus,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  RideVehicleOption get vehicleOption =>
      RideVehicleOption.getOption(selectedVehicle);

  RideBookingModel copyWith({
    String? pickupLocation,
    String? destinationLocation,
    List<String>? stops,
    RideVehicleType? selectedVehicle,
    int? passengerCount,
    String? paymentPreference,
    String? passengerName,
    String? passengerPhone,
    String? bookingNotes,
    double? estimatedDistance,
    double? estimatedFare,
    String? bookingReference,
    String? bookingStatus,
    DateTime? createdAt,
  }) {
    return RideBookingModel(
      pickupLocation: pickupLocation ?? this.pickupLocation,
      destinationLocation: destinationLocation ?? this.destinationLocation,
      stops: stops ?? this.stops,
      selectedVehicle: selectedVehicle ?? this.selectedVehicle,
      passengerCount: passengerCount ?? this.passengerCount,
      paymentPreference: paymentPreference ?? this.paymentPreference,
      passengerName: passengerName ?? this.passengerName,
      passengerPhone: passengerPhone ?? this.passengerPhone,
      bookingNotes: bookingNotes ?? this.bookingNotes,
      estimatedDistance: estimatedDistance ?? this.estimatedDistance,
      estimatedFare: estimatedFare ?? this.estimatedFare,
      bookingReference: bookingReference ?? this.bookingReference,
      bookingStatus: bookingStatus ?? this.bookingStatus,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
