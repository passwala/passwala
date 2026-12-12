/// Passwala – Ride Trip Summary Model
///
/// Encapsulates completed trip summary and rating data for Screen 108.
/// Strictly non-fabricated: accepts genuine ride data only.
class RideTripSummaryModel {
  final String? rideReference;
  final String pickupLocation;
  final String destinationLocation;
  final String? driverName;
  final double? driverRating;
  final String? vehicleModel;
  final String? vehiclePlate;
  final double? distanceKm;
  final int? durationMinutes;
  final double? baseFare;
  final double? distanceFare;
  final double? taxes;
  final double? totalFare;
  final String? paymentMethod;
  final String rideStatus; // e.g. 'Completed'
  final DateTime? completedAt;

  const RideTripSummaryModel({
    this.rideReference,
    required this.pickupLocation,
    required this.destinationLocation,
    this.driverName,
    this.driverRating,
    this.vehicleModel,
    this.vehiclePlate,
    this.distanceKm,
    this.durationMinutes,
    this.baseFare,
    this.distanceFare,
    this.taxes,
    this.totalFare,
    this.paymentMethod,
    this.rideStatus = 'Completed',
    this.completedAt,
  });

  bool get hasGenuineData =>
      rideReference != null &&
      rideReference!.trim().isNotEmpty &&
      totalFare != null &&
      totalFare! > 0;
}
