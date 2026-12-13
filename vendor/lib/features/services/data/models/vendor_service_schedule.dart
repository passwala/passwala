import 'vendor_service_draft.dart';

class ServiceDaySchedule {
  final String dayName;
  final bool isOpen;
  final String openingTime;
  final String closingTime;

  const ServiceDaySchedule({
    required this.dayName,
    this.isOpen = true,
    this.openingTime = '09:00 AM',
    this.closingTime = '07:00 PM',
  });

  ServiceDaySchedule copyWith({
    String? dayName,
    bool? isOpen,
    String? openingTime,
    String? closingTime,
  }) {
    return ServiceDaySchedule(
      dayName: dayName ?? this.dayName,
      isOpen: isOpen ?? this.isOpen,
      openingTime: openingTime ?? this.openingTime,
      closingTime: closingTime ?? this.closingTime,
    );
  }

  static List<ServiceDaySchedule> defaultWeek() {
    return const [
      ServiceDaySchedule(
        dayName: 'Monday',
        isOpen: true,
        openingTime: '09:00 AM',
        closingTime: '07:00 PM',
      ),
      ServiceDaySchedule(
        dayName: 'Tuesday',
        isOpen: true,
        openingTime: '09:00 AM',
        closingTime: '07:00 PM',
      ),
      ServiceDaySchedule(
        dayName: 'Wednesday',
        isOpen: true,
        openingTime: '09:00 AM',
        closingTime: '07:00 PM',
      ),
      ServiceDaySchedule(
        dayName: 'Thursday',
        isOpen: true,
        openingTime: '09:00 AM',
        closingTime: '07:00 PM',
      ),
      ServiceDaySchedule(
        dayName: 'Friday',
        isOpen: true,
        openingTime: '09:00 AM',
        closingTime: '07:00 PM',
      ),
      ServiceDaySchedule(
        dayName: 'Saturday',
        isOpen: true,
        openingTime: '09:00 AM',
        closingTime: '08:00 PM',
      ),
      ServiceDaySchedule(
        dayName: 'Sunday',
        isOpen: false,
        openingTime: '10:00 AM',
        closingTime: '04:00 PM',
      ),
    ];
  }
}

class VendorServiceAvailabilityPreferences {
  final bool acceptInquiries;
  final ServiceLocationType locationPreference;
  final String? serviceAreaReference;
  final int? advanceNoticeHours;
  final int? maxDailyCapacity;

  const VendorServiceAvailabilityPreferences({
    this.acceptInquiries = true,
    this.locationPreference = ServiceLocationType.atCustomerLocation,
    this.serviceAreaReference,
    this.advanceNoticeHours = 2,
    this.maxDailyCapacity = 6,
  });

  VendorServiceAvailabilityPreferences copyWith({
    bool? acceptInquiries,
    ServiceLocationType? locationPreference,
    String? serviceAreaReference,
    int? advanceNoticeHours,
    int? maxDailyCapacity,
  }) {
    return VendorServiceAvailabilityPreferences(
      acceptInquiries: acceptInquiries ?? this.acceptInquiries,
      locationPreference: locationPreference ?? this.locationPreference,
      serviceAreaReference: serviceAreaReference ?? this.serviceAreaReference,
      advanceNoticeHours: advanceNoticeHours ?? this.advanceNoticeHours,
      maxDailyCapacity: maxDailyCapacity ?? this.maxDailyCapacity,
    );
  }
}
