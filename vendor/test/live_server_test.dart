// Runs the app's real server code (VendorApi + VendorSync) against a local
// copy of both Passwala servers, then checks the customer app side.
//
// Start the servers:  cd backend && SERVE=1 node test/e2e.mjs
// Run:  flutter test test/live_server_test.dart --dart-define=LIVE_E2E=true
//         --dart-define=VENDOR_API_URL=http://127.0.0.1:54342/api/vendor
// Skipped in a normal `flutter test`.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:passwala_vendor/core/api/vendor_api.dart';
import 'package:passwala_vendor/core/state/vendor_sync.dart';
import 'package:passwala_vendor/core/utils/id_validators.dart';
import 'package:passwala_vendor/features/appointments/data/vendor_appointment_store.dart';
import 'package:passwala_vendor/features/events/data/models/vendor_event_draft.dart';
import 'package:passwala_vendor/features/orders/data/models/vendor_order.dart';
import 'package:passwala_vendor/features/orders/data/vendor_order_store.dart';
import 'package:passwala_vendor/features/product_catalog/data/models/vendor_product_draft.dart';
import 'package:passwala_vendor/features/product_catalog/data/vendor_catalog_store.dart';
import 'package:passwala_vendor/features/services/data/models/vendor_service_draft.dart';
import 'package:passwala_vendor/features/ticket_orders/data/vendor_ticket_order_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _live = bool.fromEnvironment('LIVE_E2E');
const _customer = 'http://127.0.0.1:54343/api/app';

// 1x1 PNG.
final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
);

Future<Map<String, dynamic>> _c(
  String method,
  String path, {
  Map<String, dynamic>? body,
  String? token,
}) async {
  final req = http.Request(method, Uri.parse('$_customer$path'))
    ..headers['Content-Type'] = 'application/json';
  if (token != null) req.headers['Authorization'] = 'Bearer $token';
  if (body != null) req.body = jsonEncode(body);
  final res = await http.Response.fromStream(await http.Client().send(req));
  final data = jsonDecode(res.body) as Map<String, dynamic>;
  if (res.statusCode >= 300) {
    throw StateError('$method $path -> ${res.statusCode} ${res.body}');
  }
  return data;
}

void main() {
  test(
    'vendor app: sign up, shop, product, service, event, orders',
    () async {
      SharedPreferences.setMockInitialValues({});
      FlutterSecureStorage.setMockInitialValues({});
      final api = VendorApi.instance;
      final sync = VendorSync.instance;
      final phone = '98${DateTime.now().millisecondsSinceEpoch % 100000000}'
          .padRight(10, '7')
          .substring(0, 10);

      // ---- sign up with WhatsApp OTP (test server returns the code)
      String aadhaar() {
        for (var d = 0; d <= 9; d++) {
          final n = '23456789012$d';
          if (IdValidators.verhoeffValid(n)) return n;
        }
        throw StateError('none');
      }

      final reg = {
        'fullName': 'Karan Patel',
        'businessName': 'Patel Kirana Store',
        'vendorType': 'retailShop',
        'gstNumber': '27AAPFU0939F1ZV',
        'aadhaarNumber': aadhaar(),
        'acceptedTerms': true,
        'address': {
          'addressLine': 'Shop 4, Sahjanand Complex, CG Road',
          'city': 'Ahmedabad',
          'state': 'Gujarat',
          'pincode': '380009',
        },
      };
      final otpRes = await http.post(
        Uri.parse('${VendorApi.baseUrl}/auth/send-otp'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'phone': phone,
          'purpose': 'register',
          'registration': reg,
        }),
      );
      final otp = jsonDecode(otpRes.body)['otp'] as String;
      final profile = await api.verifyOtp(phone, otp, registration: reg);
      expect(profile.businessName, 'Patel Kirana Store');
      expect(profile.vendorType, 'shop');
      expect(api.isLoggedIn, isTrue);
      expect(profile.city, 'Ahmedabad');
      expect(profile.pincode, '380009');

      // ---- address change from the profile
      final moved0 = await api.updateProfile({
        'address': {
          'addressLine': '12 Law Garden Road',
          'city': 'Ahmedabad',
          'pincode': '380006',
        },
      });
      expect(moved0.addressLine, '12 Law Garden Road');
      expect(moved0.pincode, '380006');
      expect(moved0.state, isNull);

      // ---- email / mobile change only after the code to the new one
      final newEmail = 'v$phone@example.com';
      final sent = await api.sendEmailCode(email: newEmail);
      await api.refreshProfile();
      expect(api.profile!.email, isNot(newEmail)); // not yet
      await expectLater(
        api.verifyEmailCode(
          '000000' == sent['code'] ? '111111' : '000000',
          email: newEmail,
        ),
        throwsA(isA<VendorApiException>()),
      );
      final changed = await api.verifyEmailCode(
        '${sent['code']}',
        email: newEmail,
      );
      expect(changed.email, newEmail);
      expect(changed.emailVerified, isTrue);
      await expectLater(
        api.updateProfile({'email': 'other$phone@example.com'}),
        throwsA(isA<VendorApiException>()),
      );
      final newPhone = '7${phone.substring(1)}';
      final otp2 = await api.sendPhoneChangeOtp(newPhone);
      await api.refreshProfile();
      expect(api.profile!.phone, phone); // not yet
      final moved = await api.verifyPhoneChange(newPhone, '${otp2['otp']}');
      expect(moved.phone, newPhone);

      // ---- 100% profile, sent to Passwala, opens by itself (3 s on the test server)
      expect(api.profile!.approvalState, 'incomplete');
      expect(api.profile!.missingSteps, ['address', 'photo']);
      await expectLater(sync.categories('shop'), throwsA(anything));
      await api.updateProfile({
        'address': {
          'addressLine': '12 Law Garden Road',
          'city': 'Ahmedabad',
          'state': 'Gujarat',
          'pincode': '380006',
        },
      });
      final logo = File('${Directory.systemTemp.path}/pw_logo.png')
        ..writeAsBytesSync(_png);
      final full = await api.updateProfile({
        'photoUrl': await api.uploadPhoto(logo.path),
      });
      expect(full.profilePercent, 100);
      expect(full.photoUrl, startsWith('http'));
      final waiting = await api.submitProfile();
      expect(waiting.approvalState, 'pending');
      expect(waiting.autoApproveAt, isNotNull);
      await Future<void>.delayed(const Duration(seconds: 4));
      final open = await api.refreshProfile();
      expect(open.approvalState, 'approved');
      expect(open.approvedBy, 'auto');
      // ---- shop with a photo
      await sync.loadAll();
      expect(sync.lastError, isNull);
      expect(sync.hasShop, isFalse);
      final photo = File('${Directory.systemTemp.path}/pw_shop.png')
        ..writeAsBytesSync(_png);
      final shopCats = await sync.categories('shop');
      final grocery = shopCats.firstWhere((c) => c['name'] == 'Grocery');
      await sync.saveShop({
        'name': 'Patel Kirana Store',
        'categoryId': grocery['id'],
        'phone': phone,
        'address': '12 Station Road, Navrangpura',
        'city': 'Ahmedabad',
        'opensAt': '09:00',
        'closesAt': '21:30',
        'deliveryFee': 20,
        'imageUrl': photo.path,
        'isActive': true,
      });
      expect(sync.hasShop, isTrue);
      expect('${sync.shop!['image_url']}', startsWith('http'));

      // ---- product
      final now = DateTime.now();
      final dal = await sync.saveProduct(
        VendorProductDraft(
          id: 'local',
          productName: 'Toor Dal 1kg',
          description: 'Unpolished',
          categoryName: 'Grocery',
          sellingPrice: 145,
          mrp: 160,
          unit: ProductUnit.kg,
          createdAt: now,
          updatedAt: now,
        ),
        isNew: true,
      );
      expect(dal.id, isNot('local'));
      expect(VendorCatalogStore.instance.totalCount, 1);
      await sync.saveProduct(dal.copyWith(sellingPrice: 139));

      // ---- service and event
      final svc = await sync.saveService(
        VendorServiceDraft(
          id: 'local',
          serviceName: 'Home delivery setup',
          categoryName: 'Electrician',
          shortDescription: 'Fan and light fitting',
          priceAmount: 299,
          serviceDurationMinutes: 60,
          createdAt: now,
          updatedAt: now,
        ),
        city: 'Ahmedabad',
        isNew: true,
      );
      expect(sync.cityForService(svc.id), 'Ahmedabad');
      final day = now.add(const Duration(days: 5));
      final ev = await sync.saveEvent(
        VendorEventDraft(
          id: 'local',
          title: 'Diwali Mela',
          category: 'Festival',
          shortDescription: 'Food and games',
          detailedDescription: 'Evening fair',
          startDate: day,
          endDate: day,
          startTime: '06:00 PM',
          endTime: '10:00 PM',
          venueType: EventVenueType.outdoor,
          venueName: 'Society Ground',
          address: 'Navrangpura',
          city: 'Ahmedabad',
          createdAt: now,
        ),
        isNew: true,
        ticketPrice: 50,
        totalSeats: 100,
      );
      expect(ev.id, isNot('local'));

      // ---- customer app sees it all
      await _c('GET', '/shops/${sync.shop!['id']}');
      final seen = await _c('GET', '/search?q=Toor');
      expect(jsonEncode(seen), contains('Toor Dal 1kg'));
      expect(jsonEncode(seen), contains('139'));
      await _c('GET', '/services/${svc.id}');
      await _c('GET', '/events/${ev.id}');

      // ---- customer orders
      final cPhone = '91${DateTime.now().millisecondsSinceEpoch % 100000000}'
          .padRight(10, '3')
          .substring(0, 10);
      final cOtp = (await _c(
        'POST',
        '/auth/send-otp',
        body: {'phone': cPhone},
      ))['otp'];
      final cToken =
          (await _c(
                'POST',
                '/auth/verify-otp',
                body: {
                  'phone': cPhone,
                  'otp': cOtp,
                  'fullName': 'Asha Customer',
                },
              ))['token']
              as String;
      final addr = await _c(
        'POST',
        '/me/addresses',
        token: cToken,
        body: {
          'fullAddress': '5 Shanti Nagar',
          'city': 'Ahmedabad',
          'postalCode': '380009',
        },
      );
      final addressId = '${(addr['address'] as Map)['id']}';
      await _c(
        'POST',
        '/bookings',
        token: cToken,
        body: {
          'kind': 'shop_order',
          'shopId': sync.shop!['id'],
          'addressId': addressId,
          'items': [
            {'productId': dal.id, 'quantity': 2},
          ],
        },
      );
      await _c(
        'POST',
        '/bookings',
        token: cToken,
        body: {
          'kind': 'service',
          'serviceId': svc.id,
          'addressId': addressId,
          'scheduledAt': now
              .add(const Duration(days: 1))
              .toUtc()
              .toIso8601String(),
        },
      );
      await _c(
        'POST',
        '/bookings',
        token: cToken,
        body: {'kind': 'event', 'eventId': ev.id, 'quantity': 2},
      );

      // ---- vendor app sees and moves them
      await sync.loadAll();
      expect(sync.lastError, isNull);
      final orders = VendorOrderStore.instance.orders;
      expect(orders, hasLength(1));
      expect(orders.first.customerName, 'Asha Customer');
      // The customer server creates bookings as 'confirmed'.
      expect(orders.first.status, OrderStatus.accepted);
      expect(VendorAppointmentStore.instance.appointments, hasLength(1));
      expect(VendorTicketOrderStore.instance.orders, hasLength(1));
      expect(sync.stats['ordersToday'], greaterThanOrEqualTo(3));

      final orderId = orders.first.id;
      await sync.setOrderStatus(orderId, 'in_progress');
      expect(
        VendorOrderStore.instance.getOrderById(orderId)!.status,
        OrderStatus.preparing,
      );
      await sync.setOrderStatus(orderId, 'completed');
      expect(
        VendorOrderStore.instance.getOrderById(orderId)!.status,
        OrderStatus.completed,
      );
      await sync.setOrderStatus(
        VendorTicketOrderStore.instance.orders.first.id,
        'cancelled',
        reason: 'Event moved',
      );

      // A wrong move gives the server's message.
      await expectLater(
        sync.setOrderStatus(orderId, 'confirmed'),
        throwsA(isA<VendorApiException>()),
      );

      final booking = await _c('GET', '/bookings/$orderId', token: cToken);
      expect(jsonEncode(booking), contains('completed'));
      final notes = await _c('GET', '/notifications', token: cToken);
      expect(jsonEncode(notes).toLowerCase(), contains('patel kirana store'));

      // ---- delete product, close shop: customer app stops showing them
      await sync.deleteProduct(dal.id);
      final after = await _c('GET', '/search?q=Toor');
      expect(jsonEncode(after), isNot(contains(dal.id)));

      await api.logout();
      expect(api.isLoggedIn, isFalse);
    },
    skip: _live ? false : 'needs local servers (see top of file)',
    timeout: const Timeout(Duration(minutes: 3)),
  );
}
