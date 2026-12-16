// Regression: an event (with its ticket types and schedule) created by one
// vendor account must not show up for the next account on the same phone.
import 'package:flutter_test/flutter_test.dart';

import 'package:passwala_vendor/core/state/vendor_sync.dart';
import 'package:passwala_vendor/features/events/data/models/vendor_event_draft.dart';
import 'package:passwala_vendor/features/events/data/vendor_event_store.dart';

void main() {
  test('reset clears ticket types and schedule left by the last account', () {
    final store = VendorEventStore.instance;
    store.addTicketCategory(const VendorTicketCategoryDraft(
      id: 't1',
      eventId: 'e1',
      categoryName: 'VIP',
      price: 100,
    ));
    store.addScheduleItem(const VendorEventScheduleItem(
      id: 's1',
      eventId: 'e1',
      sessionTitle: 'Opening',
      startTime: '10:00',
      endTime: '11:00',
    ));
    expect(store.ticketCategories, isNotEmpty);
    expect(store.scheduleItems, isNotEmpty);

    VendorSync.instance.reset();

    expect(store.events, isEmpty);
    expect(store.ticketCategories, isEmpty);
    expect(store.scheduleItems, isEmpty);
  });
}
