import 'models/vendor_service_draft.dart';
import 'models/vendor_service_schedule.dart';

/// In-memory state store for Home & Local Service provider service drafts.
/// Starts with an empty collection according to the honest data policy.
class VendorServiceStore {
  // Singleton pattern for session-wide state retention
  static final VendorServiceStore instance = VendorServiceStore._internal();

  VendorServiceStore._internal() {
    _services = []; // Strictly empty: no fabricated mock services
    _weeklySchedule = List.from(ServiceDaySchedule.defaultWeek());
    _availabilityPreferences = const VendorServiceAvailabilityPreferences();
  }

  late List<VendorServiceDraft> _services;
  late List<ServiceDaySchedule> _weeklySchedule;
  late VendorServiceAvailabilityPreferences _availabilityPreferences;

  List<VendorServiceDraft> get services => List.unmodifiable(_services);
  List<ServiceDaySchedule> get weeklySchedule =>
      List.unmodifiable(_weeklySchedule);
  VendorServiceAvailabilityPreferences get availabilityPreferences =>
      _availabilityPreferences;

  // Honest metrics derived strictly from actual local draft records (starts at 0)
  int get totalCount => _services.length;
  int get activeCount => _services.where((s) => s.isActiveDraft).length;
  int get inactiveCount => _services.where((s) => !s.isActiveDraft).length;
  int get categoriesCount =>
      _services.map((s) => s.categoryName.trim().toLowerCase()).toSet().length;

  static const List<String> defaultServiceCategories = [
    'Plumbing Services',
    'Electrician & Wiring',
    'Cleaning Services',
    'AC Repair & Service',
    'Painting & Polishing',
    'Carpentry & Woodwork',
    'Home Appliance Repair',
    'Pest Control',
    'Salon & Personal Care',
    'Other Local Services',
  ];

  VendorServiceDraft? findServiceById(String id) {
    final matches = _services.where((s) => s.id == id);
    return matches.isNotEmpty ? matches.first : null;
  }

  void addService(VendorServiceDraft service) {
    _services.add(service);
  }

  void updateService(VendorServiceDraft updated) {
    final index = _services.indexWhere((s) => s.id == updated.id);
    if (index != -1) {
      _services[index] = updated;
    }
  }

  void deleteService(String id) {
    _services.removeWhere((s) => s.id == id);
  }

  void updateServicePricing(
    String id, {
    required ServicePricingType pricingType,
    double? priceAmount,
    String? pricingNotes,
    int? minimumDurationHours,
  }) {
    final index = _services.indexWhere((s) => s.id == id);
    if (index != -1) {
      final s = _services[index];
      _services[index] = s.copyWith(
        pricingType: pricingType,
        priceAmount: priceAmount,
        setPriceNull: priceAmount == null,
        pricingNotes: pricingNotes,
        minimumDurationHours: minimumDurationHours,
        updatedAt: DateTime.now(),
      );
    }
  }

  void updateSchedule(
    List<ServiceDaySchedule> newSchedule,
    VendorServiceAvailabilityPreferences newPrefs,
  ) {
    _weeklySchedule = List.from(newSchedule);
    _availabilityPreferences = newPrefs;
  }

  /// Replaces everything with the list from the server.
  void replaceAll(List<VendorServiceDraft> items) {
    _services = List.of(items);
  }

  /// Adds or replaces one item (matched by id).
  void upsert(VendorServiceDraft item) {
    final i = _services.indexWhere((x) => x.id == item.id);
    if (i == -1) {
      _services.insert(0, item);
    } else {
      _services[i] = item;
    }
  }
}
