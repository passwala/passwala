import 'dart:io';
import 'package:flutter/foundation.dart';

class AppConstants {
  static const String appName = 'Passwala';
  static const String appTagline = 'Near You • For Everything';
  static const String appSubtitle = 'Your Life Made Easier';

  // Online backend: the backend/ folder of this project, deployed on Render
  // (service name passwala-app-api in backend/render.yaml).
  static const String productionBaseUrl =
      'https://passwala-app-api.onrender.com';

  // Build-time override, e.g. to test against the server on your PC:
  //   flutter build apk --release --dart-define=API_BASE_URL=http://192.168.1.5:5050
  static const String _overrideBaseUrl = String.fromEnvironment('API_BASE_URL');

  static String get defaultBaseUrl {
    if (_overrideBaseUrl.isNotEmpty) return _overrideBaseUrl;
    if (kReleaseMode) return productionBaseUrl;
    try {
      if (Platform.isAndroid) {
        return 'http://10.0.2.2:5050';
      }
    } catch (_) {}
    return 'http://localhost:5050';
  }
}
