import 'models/vendor_event_date.dart';
import 'models/vendor_event_draft.dart';

/// In-memory state store for Event Organizer event drafts, ticket categories, and agendas.
/// Strictly follows honest data policy: starts with an empty collection.
class VendorEventStore {
  static final VendorEventStore instance = VendorEventStore._internal();

  VendorEventStore._internal() {
    _events = [];
    _ticketCategories = [];
    _scheduleItems = [];
    _eventDates = [];
  }

  late List<VendorEventDraft> _events;
  late List<VendorEventDate> _eventDates;
  late List<VendorTicketCategoryDraft> _ticketCategories;
  late List<VendorEventScheduleItem> _scheduleItems;

  List<VendorEventDraft> get events => List.unmodifiable(_events);
  List<VendorTicketCategoryDraft> get ticketCategories =>
      List.unmodifiable(_ticketCategories);
  List<VendorEventScheduleItem> get scheduleItems =>
      List.unmodifiable(_scheduleItems);

  static const List<String> defaultEventCategories = [
    'Concerts',
    'Cultural Events',
    'Workshops',
    'Sports Events',
    'Exhibitions',
    'Education',
    'Comedy',
    'Festivals',
    'Community Events',
    'Other',
  ];

  // Honest metrics derived strictly from actual local records (starts at 0)
  int get totalEventsCount => _events.length;
  int get draftEventsCount =>
      _events.where((e) => e.status == EventDraftStatus.draft).length;
  int get scheduledEventsCount =>
      _events.where((e) => e.status == EventDraftStatus.scheduled).length;
  int get completedEventsCount =>
      _events.where((e) => e.status == EventDraftStatus.completed).length;
  int get cancelledEventsCount =>
      _events.where((e) => e.status == EventDraftStatus.cancelled).length;

  VendorEventDraft? findEventById(String id) {
    final matches = _events.where((e) => e.id == id);
    return matches.isNotEmpty ? matches.first : null;
  }

  void addEvent(VendorEventDraft event) {
    _events.add(event);
  }

  void updateEvent(VendorEventDraft updated) {
    final index = _events.indexWhere((e) => e.id == updated.id);
    if (index != -1) {
      _events[index] = updated;
    }
  }

  void deleteEvent(String id) {
    _events.removeWhere((e) => e.id == id);
    // Cascade deletion of associated ticket categories and schedule items
    _ticketCategories.removeWhere((tc) => tc.eventId == id);
    _scheduleItems.removeWhere((si) => si.eventId == id);
    _eventDates.removeWhere((d) => d.eventId == id);
  }

  // Ticket Categories CRUD
  List<VendorTicketCategoryDraft> getTicketCategoriesForEvent(String eventId) {
    return _ticketCategories.where((tc) => tc.eventId == eventId).toList();
  }

  List<VendorEventDate> datesFor(String eventId) {
    return _eventDates.where((d) => d.eventId == eventId).toList();
  }

  /// Replaces all dates of one event (used after a server sync).
  void replaceDates(String eventId, List<VendorEventDate> dates) {
    _eventDates.removeWhere((d) => d.eventId == eventId);
    _eventDates.addAll(dates);
  }

  /// Replaces all ticket types of one event (used after a server sync).
  void replaceTicketCategories(
    String eventId,
    List<VendorTicketCategoryDraft> categories,
  ) {
    _ticketCategories.removeWhere((tc) => tc.eventId == eventId);
    _ticketCategories.addAll(categories);
  }

  void addTicketCategory(VendorTicketCategoryDraft category) {
    _ticketCategories.add(category);
  }

  void updateTicketCategory(VendorTicketCategoryDraft updated) {
    final index = _ticketCategories.indexWhere((tc) => tc.id == updated.id);
    if (index != -1) {
      _ticketCategories[index] = updated;
    }
  }

  void deleteTicketCategory(String id) {
    _ticketCategories.removeWhere((tc) => tc.id == id);
  }

  // Event Schedule Agenda Items CRUD
  List<VendorEventScheduleItem> getScheduleItemsForEvent(String eventId) {
    return _scheduleItems.where((si) => si.eventId == eventId).toList();
  }

  void addScheduleItem(VendorEventScheduleItem item) {
    _scheduleItems.add(item);
  }

  void updateScheduleItem(VendorEventScheduleItem updated) {
    final index = _scheduleItems.indexWhere((si) => si.id == updated.id);
    if (index != -1) {
      _scheduleItems[index] = updated;
    }
  }

  void deleteScheduleItem(String id) {
    _scheduleItems.removeWhere((si) => si.id == id);
  }

  /// Replaces everything with the list from the server.
  /// Empties events, ticket categories and schedule (logout / account delete).
  void clear() {
    _events = [];
    _ticketCategories = [];
    _scheduleItems = [];
    _eventDates = [];
  }

  void replaceAll(List<VendorEventDraft> items) {
    _events = List.of(items);
  }

  /// Adds or replaces one item (matched by id).
  void upsert(VendorEventDraft item) {
    final i = _events.indexWhere((x) => x.id == item.id);
    if (i == -1) {
      _events.insert(0, item);
    } else {
      _events[i] = item;
    }
  }
}
