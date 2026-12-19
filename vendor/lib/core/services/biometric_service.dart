import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';

/// Fingerprint / face / screen-lock check for the app lock.
class BiometricService {
  BiometricService._();
  static final BiometricService instance = BiometricService._();

  final LocalAuthentication _auth = LocalAuthentication();

  /// True when the phone has a fingerprint, face or screen lock set up.
  Future<bool> isAvailable() async {
    try {
      return await _auth.isDeviceSupported();
    } catch (e) {
      debugPrint('biometric: isAvailable failed: $e');
      return false;
    }
  }

  /// Shows the system prompt. Falls back to the phone's PIN / pattern when
  /// no fingerprint is enrolled, so the vendor is never locked out.
  Future<bool> authenticate(String reason) async {
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        persistAcrossBackgrounding: true,
      );
    } catch (e) {
      debugPrint('biometric: authenticate failed: $e');
      return false;
    }
  }
}
