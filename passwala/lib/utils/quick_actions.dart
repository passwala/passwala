import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/api_service.dart';

/// Call, directions, share and report actions used on detail pages.
class QuickActions {
  QuickActions._();

  static void _snack(BuildContext context, String text, {bool error = false}) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.clearSnackBars();
    messenger?.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: error
            ? const Color(0xFFDC2626)
            : const Color(0xFF171717),
        content: Text(
          text,
          style: GoogleFonts.poppins(fontSize: 13, color: Colors.white),
        ),
      ),
    );
  }

  /// Opens the phone dialler with [phone] filled in.
  static Future<void> call(BuildContext context, String? phone) async {
    final digits = (phone ?? '').replaceAll(RegExp(r'[^0-9+]'), '');
    if (digits.isEmpty) {
      _snack(context, 'No phone number is listed.', error: true);
      return;
    }
    bool ok = false;
    if (!kIsWeb && Platform.isIOS) {
      try {
        ok = await launchUrl(Uri(scheme: 'tel', path: digits));
      } catch (_) {
        ok = false;
      }
    } else {
      ok = await launchUrl(Uri(scheme: 'tel', path: digits));
    }
    if (!ok && context.mounted) {
      _snack(context, 'Could not open the dialler. Number: $digits');
    }
  }

  /// Opens Google Maps (or any maps app) at the place.
  static Future<void> directions(
    BuildContext context, {
    double? latitude,
    double? longitude,
    String? address,
    String? name,
  }) async {
    final hasPoint = latitude != null && longitude != null;
    final query = hasPoint
        ? '$latitude,$longitude'
        : [
            name,
            address,
          ].whereType<String>().where((s) => s.trim().isNotEmpty).join(', ');
    if (query.trim().isEmpty) {
      _snack(context, 'No address is listed.', error: true);
      return;
    }
    final url = Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': query,
    });
    bool ok = false;
    if (!kIsWeb && Platform.isIOS) {
      try {
        ok = await launchUrl(url, mode: LaunchMode.externalApplication);
      } catch (_) {
        ok = false;
      }
    } else {
      ok = await launchUrl(url, mode: LaunchMode.externalApplication);
    }
    if (!ok && context.mounted) {
      _snack(context, 'Could not open maps.', error: true);
    }
  }

  /// Opens the phone's share sheet.
  static Future<void> share(String text) async {
    await SharePlus.instance.share(ShareParams(text: text));
  }

  /// Sends a report to the Passwala team as a support request.
  /// [messenger] is taken before the report sheet closes.
  static Future<void> report(
    ScaffoldMessengerState messenger, {
    required String what,
    required String reason,
  }) async {
    void show(String text, {bool error = false}) {
      messenger.clearSnackBars();
      messenger.showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: error
              ? const Color(0xFFDC2626)
              : const Color(0xFF171717),
          content: Text(
            text,
            style: GoogleFonts.poppins(fontSize: 13, color: Colors.white),
          ),
        ),
      );
    }

    final api = ApiService();
    if (!await api.hasServerSession()) {
      show('Please log in to send a report.', error: true);
      return;
    }
    final r = await api.createSupportTicket('Report: $what', 'Reason: $reason');
    show(
      r.ok
          ? 'Thank you. Your report about $what was sent to our team.'
          : (r.error ?? 'Could not send the report. Please try again.'),
      error: !r.ok,
    );
  }
}
