/// Passwala – Service Appointment Model
///
/// Encapsulates service bookings and appointments for Screen 111.
/// Strictly non-fabricated: empty default collection to prevent synthetic appointments.
class ServiceAppointmentModel {
  final String id;
  final String serviceName;
  final String serviceCategory;
  final String providerName;
  final String? providerPhone;
  final DateTime appointmentDate;
  final String appointmentTime;
  final String status; // 'Upcoming', 'Completed', 'Cancelled'
  final String? location;
  final double? price;
  final String? notes;

  const ServiceAppointmentModel({
    required this.id,
    required this.serviceName,
    required this.serviceCategory,
    required this.providerName,
    this.providerPhone,
    required this.appointmentDate,
    required this.appointmentTime,
    this.status = 'Upcoming',
    this.location,
    this.price,
    this.notes,
  });

  ServiceAppointmentModel copyWith({
    String? id,
    String? serviceName,
    String? serviceCategory,
    String? providerName,
    String? providerPhone,
    DateTime? appointmentDate,
    String? appointmentTime,
    String? status,
    String? location,
    double? price,
    String? notes,
  }) {
    return ServiceAppointmentModel(
      id: id ?? this.id,
      serviceName: serviceName ?? this.serviceName,
      serviceCategory: serviceCategory ?? this.serviceCategory,
      providerName: providerName ?? this.providerName,
      providerPhone: providerPhone ?? this.providerPhone,
      appointmentDate: appointmentDate ?? this.appointmentDate,
      appointmentTime: appointmentTime ?? this.appointmentTime,
      status: status ?? this.status,
      location: location ?? this.location,
      price: price ?? this.price,
      notes: notes ?? this.notes,
    );
  }
}

/// In-memory session store for service appointments.
/// Strictly empty by default to prevent fabricated appointment records.
class ServiceAppointmentSession {
  static final List<ServiceAppointmentModel> appointments = [];
}
