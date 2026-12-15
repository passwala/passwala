import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A place the user picked, from GPS or from a search.
class AppLocation {
  final String street; // e.g. 12, CG Road (empty for searches)
  final String area; // e.g. Navrangpura
  final String city; // e.g. Ahmedabad
  final String state; // e.g. Gujarat
  final String postalCode;
  final double? latitude;
  final double? longitude;
  final bool fromGps;

  const AppLocation({
    this.street = '',
    this.area = '',
    this.city = '',
    this.state = '',
    this.postalCode = '',
    this.latitude,
    this.longitude,
    this.fromGps = false,
  });

  bool get hasCoordinates => latitude != null && longitude != null;

  /// Short text for headers: "Navrangpura, Ahmedabad".
  String get label {
    final parts = <String>[
      if (area.isNotEmpty) area,
      if (city.isNotEmpty && city != area) city,
    ];
    if (parts.isEmpty && state.isNotEmpty) parts.add(state);
    return parts.join(', ');
  }

  /// Longer text for address forms.
  String get fullText => [
    if (area.isNotEmpty) area,
    if (city.isNotEmpty && city != area) city,
    if (state.isNotEmpty) state,
    if (postalCode.isNotEmpty) postalCode,
  ].join(', ');

  Map<String, dynamic> toJson() => {
    'street': street,
    'area': area,
    'city': city,
    'state': state,
    'postalCode': postalCode,
    'latitude': latitude,
    'longitude': longitude,
    'fromGps': fromGps,
  };

  factory AppLocation.fromJson(Map<String, dynamic> j) => AppLocation(
    street: j['street'] as String? ?? '',
    area: j['area'] as String? ?? '',
    city: j['city'] as String? ?? '',
    state: j['state'] as String? ?? '',
    postalCode: j['postalCode'] as String? ?? '',
    latitude: (j['latitude'] as num?)?.toDouble(),
    longitude: (j['longitude'] as num?)?.toDouble(),
    fromGps: j['fromGps'] as bool? ?? false,
  );

  factory AppLocation.fromPlacemark(
    Placemark p, {
    double? latitude,
    double? longitude,
    bool fromGps = false,
  }) {
    String pick(List<String?> options) => options
        .firstWhere((s) => s != null && s.trim().isNotEmpty, orElse: () => '')!
        .trim();
    return AppLocation(
      street: pick([p.street, p.thoroughfare, p.name]),
      area: pick([p.subLocality, p.thoroughfare, p.name]),
      city: pick([p.locality, p.subAdministrativeArea]),
      state: pick([p.administrativeArea]),
      postalCode: pick([p.postalCode]),
      latitude: latitude,
      longitude: longitude,
      fromGps: fromGps,
    );
  }
}

/// Why getting the current location failed.
enum LocationProblem { serviceOff, denied, deniedForever, timeout, failed }

class LocationResult {
  final AppLocation? location;
  final LocationProblem? problem;
  const LocationResult.ok(this.location) : problem = null;
  const LocationResult.fail(this.problem) : location = null;
  bool get ok => location != null;

  String get message => switch (problem) {
    LocationProblem.serviceOff =>
      (!kIsWeb && Platform.isIOS)
          ? 'Location Services are turned off. Please turn them on in iPhone Settings → Privacy & Security → Location Services.'
          : 'Location is turned off. Please turn on location (GPS) and try again.',
    LocationProblem.denied =>
      'Location permission is needed to find shops and services near you.',
    LocationProblem.deniedForever =>
      (!kIsWeb && Platform.isIOS)
          ? 'Location permission is blocked. Allow it in Settings → Passwala → Location.'
          : 'Location permission is blocked. Allow it in App Settings → Permissions → Location.',
    LocationProblem.timeout =>
      'Could not get your location in time. Move near a window or try again.',
    _ => 'Could not find your location. Please search for your area instead.',
  };
}

/// The app-wide selected location. Screens listen to it and update when it
/// changes. Saved on the phone so it is remembered after a restart.
class LocationService extends ChangeNotifier {
  LocationService._();
  static final LocationService instance = LocationService._();

  static const _prefsKey = 'selectedLocation';
  static const placeholder = 'Select your location';

  Geocoding? _geocoder;

  /// Created on first use, so a phone without address lookup cannot crash
  /// the screens that only read the saved location.
  Geocoding get _geocoding => _geocoder ??= Geocoding();
  AppLocation? _current;
  bool _loaded = false;
  bool _detecting = false;

  AppLocation? get current => _current;
  bool get hasLocation => _current != null;
  bool get isDetecting => _detecting;

  /// Header text, or "Select your location" when nothing is chosen yet.
  String get label {
    final l = _current?.label ?? '';
    return l.isEmpty ? placeholder : l;
  }

  String? get city =>
      (_current?.city.isNotEmpty ?? false) ? _current!.city : null;

  Future<void> load() async {
    if (_loaded) return;
    _loaded = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefsKey);
      if (raw != null) {
        _current = AppLocation.fromJson(
          jsonDecode(raw) as Map<String, dynamic>,
        );
        notifyListeners();
      }
    } catch (_) {
      // A broken saved value is ignored; the user can pick again.
    }
  }

  Future<void> set(AppLocation location) async {
    _current = location;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, jsonEncode(location.toJson()));
  }

  /// True when location permission was already given (no dialog shown).
  Future<bool> hasPermission() async {
    final p = await Geolocator.checkPermission();
    return p == LocationPermission.always || p == LocationPermission.whileInUse;
  }

  /// Asks for permission if needed, reads GPS and turns it into an address.
  /// On success the result also becomes the app's selected location.
  Future<LocationResult> detect({bool save = true}) async {
    if (_detecting) return const LocationResult.fail(LocationProblem.failed);
    _detecting = true;
    notifyListeners();
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return const LocationResult.fail(LocationProblem.serviceOff);
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        return const LocationResult.fail(LocationProblem.deniedForever);
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.unableToDetermine) {
        return const LocationResult.fail(LocationProblem.denied);
      }

      Position? position;
      try {
        position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 20),
          ),
        );
      } on TimeoutException {
        position = await Geolocator.getLastKnownPosition();
        if (position == null) {
          return const LocationResult.fail(LocationProblem.timeout);
        }
      }

      final location = await fromCoordinates(
        position.latitude,
        position.longitude,
        fromGps: true,
      );
      if (save) await set(location);
      return LocationResult.ok(location);
    } catch (e) {
      debugPrint('Location detect failed: $e');
      return const LocationResult.fail(LocationProblem.failed);
    } finally {
      _detecting = false;
      notifyListeners();
    }
  }

  /// Address for a point. Falls back to just the coordinates' city-less
  /// location when the phone cannot look up addresses.
  Future<AppLocation> fromCoordinates(
    double lat,
    double lng, {
    bool fromGps = false,
  }) async {
    try {
      final marks = await _geocoding
          .placemarkFromCoordinates(lat, lng)
          .timeout(const Duration(seconds: 15));
      if (marks.isNotEmpty) {
        return AppLocation.fromPlacemark(
          marks.first,
          latitude: lat,
          longitude: lng,
          fromGps: fromGps,
        );
      }
    } catch (e) {
      debugPrint('Reverse geocoding failed: $e');
    }
    return AppLocation(
      area: 'Current location',
      latitude: lat,
      longitude: lng,
      fromGps: fromGps,
    );
  }

  /// Finds a typed area, city or pincode. Returns null when nothing matches.
  Future<AppLocation?> search(String query) async {
    final q = query.trim();
    if (q.isEmpty) return null;
    try {
      final points = await _geocoding
          .locationFromAddress(q.contains('India') ? q : '$q, India')
          .timeout(const Duration(seconds: 15));
      if (points.isEmpty) return null;
      final found = await fromCoordinates(
        points.first.latitude,
        points.first.longitude,
      );
      // Keep what the user typed if the lookup gave no area name.
      if (found.area.isEmpty || found.area == 'Current location') {
        return AppLocation(
          area: _titleCase(q),
          city: found.city,
          state: found.state,
          postalCode: found.postalCode,
          latitude: found.latitude,
          longitude: found.longitude,
        );
      }
      return found;
    } catch (e) {
      debugPrint('Location search failed: $e');
      return null;
    }
  }

  /// Distance in km from the selected location, or null if unknown.
  double? distanceKmTo(double? lat, double? lng) {
    final c = _current;
    if (c == null || !c.hasCoordinates || lat == null || lng == null) {
      return null;
    }
    return Geolocator.distanceBetween(c.latitude!, c.longitude!, lat, lng) /
        1000;
  }

  static String formatKm(double km) =>
      km < 1 ? '${(km * 1000).round()} m' : '${km.toStringAsFixed(1)} km';

  Future<void> openLocationSettings() => Geolocator.openLocationSettings();
  Future<void> openAppSettings() => Geolocator.openAppSettings();

  static String _titleCase(String s) => s
      .split(RegExp(r'\s+'))
      .map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1))
      .join(' ');
}
