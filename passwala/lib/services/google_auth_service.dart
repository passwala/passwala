import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'api_service.dart';

/// Authentic Google Sign-In Service
/// Directly interfaces with Android Google Play Services / iOS GIDSignIn.
class GoogleAuthService {
  static final GoogleAuthService _instance = GoogleAuthService._internal();
  factory GoogleAuthService() => _instance;
  GoogleAuthService._internal();

  // Optional iOS OAuth client ID passed via --dart-define=IOS_GOOGLE_CLIENT_ID=...
  // Without an iOS client ID, calling google_sign_in on iOS throws a fatal
  // native NSInvalidArgumentException in GIDSignIn.
  static const String _iosClientId = String.fromEnvironment(
    'IOS_GOOGLE_CLIENT_ID',
  );
  static const String _iosServerClientId = String.fromEnvironment(
    'IOS_GOOGLE_SERVER_CLIENT_ID',
  );

  static bool get isConfiguredForCurrentPlatform =>
      kIsWeb || !Platform.isIOS || _iosClientId.isNotEmpty;

  late final GoogleSignIn _googleSignIn = (!kIsWeb &&
          Platform.isIOS &&
          _iosClientId.isNotEmpty)
      ? GoogleSignIn(
          scopes: ['email', 'profile'],
          clientId: _iosClientId,
          serverClientId:
              _iosServerClientId.isNotEmpty ? _iosServerClientId : null,
        )
      : GoogleSignIn(scopes: ['email', 'profile']);

  /// Performs authentic Google Sign-In using native Google Sign-In SDK.
  Future<Map<String, dynamic>> signInWithGoogle() async {
    if (!isConfiguredForCurrentPlatform) {
      return {
        'success': false,
        'canceled': false,
        'notConfigured': true,
        'error': 'Google Sign-In is not configured for iOS yet.',
      };
    }
    try {
      // Disconnect or sign out previous cached session to always show real account picker
      try {
        await _googleSignIn.signOut();
      } catch (_) {}

      final GoogleSignInAccount? account = await _googleSignIn.signIn();

      if (account == null) {
        // User closed or canceled the Google account picker
        return {'success': false, 'canceled': true};
      }

      final String displayName = account.displayName?.trim().isNotEmpty == true
          ? account.displayName!.trim()
          : account.email.split('@')[0];
      final String email = account.email.trim();
      final String photoUrl = account.photoUrl ?? '';
      final String id = account.id;

      final userPayload = {
        'id': 'google_$id',
        'displayName': displayName,
        'email': email,
        'photoURL': photoUrl,
        'authProvider': 'google',
        'role': 'BUYER',
      };

      await ApiService().saveUserSession(userPayload);

      return {'success': true, 'user': userPayload};
    } catch (e) {
      debugPrint('Google Sign-In Native SDK error: $e');
      return {'success': false, 'canceled': false, 'error': e.toString()};
    }
  }

  /// Sign out from Google
  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
    } catch (_) {}
  }
}
