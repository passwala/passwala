// Location: GPS + address lookup are replaced by fakes, so these tests run
// without a phone. The shops test needs the local test backend:
//   SERVE=1 POSTGREST_BIN=... node backend/test/e2e.mjs
//   flutter test test/location_test.dart --dart-define=API_BASE_URL=http://127.0.0.1:54332
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geocoding_platform_interface/geocoding_platform_interface.dart';
import 'package:geolocator_platform_interface/geolocator_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:passwala/screens/add_edit_address_screen.dart';
import 'package:passwala/screens/nearby_shops_screen.dart';
import 'package:passwala/services/location_service.dart';
import 'package:passwala/widgets/location_picker_sheet.dart';

// Near CG Road, Ahmedabad (City Mart in the starter data is ~250 m away).
const _here = (23.0290, 72.5570);

class FakeGeolocator extends GeolocatorPlatform
    with MockPlatformInterfaceMixin {
  bool serviceOn = true;
  LocationPermission permission = LocationPermission.denied;
  LocationPermission onRequest = LocationPermission.whileInUse;
  int requests = 0;

  @override
  Future<bool> isLocationServiceEnabled() async => serviceOn;
  @override
  Future<LocationPermission> checkPermission() async => permission;
  @override
  Future<LocationPermission> requestPermission() async {
    requests++;
    return permission = onRequest;
  }

  @override
  Future<Position> getCurrentPosition({
    LocationSettings? locationSettings,
  }) async => Position(
    latitude: _here.$1,
    longitude: _here.$2,
    timestamp: DateTime.now(),
    accuracy: 5,
    altitude: 0,
    altitudeAccuracy: 0,
    heading: 0,
    headingAccuracy: 0,
    speed: 0,
    speedAccuracy: 0,
  );
}

class FakeGeocoding extends Geocoding with MockPlatformInterfaceMixin {
  FakeGeocoding(super.params) : super.implementation();

  @override
  Future<List<Placemark>> placemarkFromCoordinates(
    double latitude,
    double longitude, {
    Locale? locale,
  }) async {
    if (latitude > 21.5) {
      return const [
        Placemark(
          street: '12, CG Road',
          subLocality: 'Navrangpura',
          locality: 'Ahmedabad',
          administrativeArea: 'Gujarat',
          postalCode: '380009',
        ),
      ];
    }
    return const [
      Placemark(
        subLocality: 'Adajan',
        locality: 'Surat',
        administrativeArea: 'Gujarat',
        postalCode: '395009',
      ),
    ];
  }

  @override
  Future<List<Location>> locationFromAddress(
    String address, {
    Locale? locale,
  }) async {
    if (address.toLowerCase().startsWith('surat')) {
      return [
        Location(latitude: 21.19, longitude: 72.79, timestamp: DateTime.now()),
      ];
    }
    return [];
  }
}

class FakeGeocodingFactory extends GeocodingPlatformFactory
    with MockPlatformInterfaceMixin {
  @override
  Geocoding createGeocoding(GeocodingCreationParams params) =>
      FakeGeocoding(params);
}

late FakeGeolocator gps;

Widget _app(Widget child) => MaterialApp(home: child);

void main() {
  setUpAll(() {
    GeocodingPlatformFactory.instance = FakeGeocodingFactory();
    HttpOverrides.global = null; // real HTTP to the local test backend
  });

  setUp(() async {
    gps = FakeGeolocator();
    GeolocatorPlatform.instance = gps;
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });

  test('GPS: asks permission, finds area and remembers it', () async {
    final s = LocationService.instance;
    final r = await s.detect();
    expect(r.ok, isTrue);
    expect(gps.requests, 1);
    expect(s.label, 'Navrangpura, Ahmedabad');
    expect(s.current!.postalCode, '380009');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('selectedLocation'), contains('Navrangpura'));
    final km = s.distanceKmTo(23.0270, 72.5585)!;
    expect(km, inInclusiveRange(0.1, 0.5));
    expect(LocationService.formatKm(km), endsWith(' m'));
  });

  test('GPS problems give clear messages', () async {
    final s = LocationService.instance;
    gps.serviceOn = false;
    var r = await s.detect();
    expect(r.problem, LocationProblem.serviceOff);
    gps.serviceOn = true;
    gps.onRequest = LocationPermission.denied;
    r = await s.detect();
    expect(r.problem, LocationProblem.denied);
    gps.permission = LocationPermission.deniedForever;
    r = await s.detect();
    expect(r.problem, LocationProblem.deniedForever);
    expect(r.message, contains('App Settings'));
  });

  testWidgets('Picker: current location and city search', (tester) async {
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (c) => TextButton(
            onPressed: () => showLocationPicker(c),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('use_current_location')));
    await tester.pumpAndSettle();
    expect(find.text('Select Your Location'), findsNothing); // closed
    expect(LocationService.instance.label, 'Navrangpura, Ahmedabad');

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Surat'));
    await tester.pumpAndSettle();
    expect(LocationService.instance.label, 'Adajan, Surat');

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('location_search')), 'zzzz');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.textContaining('Could not find "zzzz"'), findsOneWidget);
  });

  testWidgets('Address form fills from GPS', (tester) async {
    gps.permission = LocationPermission.whileInUse;
    await tester.pumpWidget(_app(const AddEditAddressScreen()));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('address_use_location')));
    await tester.tap(find.byKey(const Key('address_use_location')));
    await tester.pumpAndSettle();
    expect(find.text('12, CG Road, Navrangpura'), findsOneWidget);
    expect(find.text('Ahmedabad'), findsOneWidget);
    expect(find.text('Gujarat'), findsOneWidget);
    expect(find.text('380009'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Shops show distance, nearest first', (tester) async {
    tester.view.physicalSize = const Size(360 * 3, 780 * 3); // small phone
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    gps.permission = LocationPermission.whileInUse;
    await LocationService.instance.detect();
    await tester.runAsync(() async {
      await tester.pumpWidget(_app(const NearbyShopsScreen()));
      for (
        var i = 0;
        i < 40 && find.textContaining(RegExp(r'\d (m|km)$')).evaluate().isEmpty;
        i++
      ) {
        await Future<void>.delayed(const Duration(milliseconds: 250));
        await tester.pump();
      }
    });
    await tester.pump();
    final distances = find.textContaining(RegExp(r'\d (m|km)$'));
    expect(distances, findsWidgets);
    expect(find.text('Navrangpura, Ahmedabad'), findsWidgets);
    final first = tester.getTopLeft(find.text('City Mart Supermarket')).dy;
    final far = tester.getTopLeft(find.text('Fresh Bake House')).dy;
    expect(first, lessThan(far)); // City Mart is closest
    expect(tester.takeException(), isNull);
  });

  testWidgets('In Surat: no Ahmedabad shops, clear message', (tester) async {
    tester.view.physicalSize = const Size(360 * 3, 780 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final surat = await LocationService.instance.search('Surat');
    await LocationService.instance.set(surat!);
    expect(LocationService.instance.label, 'Adajan, Surat');
    await tester.runAsync(() async {
      await tester.pumpWidget(_app(const NearbyShopsScreen()));
      for (
        var i = 0;
        i < 40 && find.textContaining('No Passwala shops').evaluate().isEmpty;
        i++
      ) {
        await Future<void>.delayed(const Duration(milliseconds: 250));
        await tester.pump();
      }
    });
    await tester.pump();
    expect(find.text('City Mart Supermarket'), findsNothing);
    expect(
      find.textContaining('No Passwala shops within 15 km of Adajan, Surat'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
