import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'api_service.dart';

/// Authentic Google Sign-In Service
/// Directly interfaces with Android Google Play Services
class GoogleAuthService {
  static final GoogleAuthService _instance = GoogleAuthService._internal();
  factory GoogleAuthService() => _instance;
  GoogleAuthService._internal();

  final GoogleSignIn _googleSignIn = GoogleSignIn(scopes: ['email', 'profile']);

  /// Performs authentic Google Sign-In using Android Google Play Services
  Future<Map<String, dynamic>> signInWithGoogle() async {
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
