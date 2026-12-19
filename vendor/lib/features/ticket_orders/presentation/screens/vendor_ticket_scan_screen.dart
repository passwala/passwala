import 'dart:async';

import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../../core/api/vendor_api.dart';
import '../../../../core/theme/vendor_colors.dart';

/// Event entry gate: scan the QR code on the customer's Passwala ticket (or
/// type its Booking ID). The server lets each ticket in only once.
class VendorTicketScanScreen extends StatefulWidget {
  const VendorTicketScanScreen({super.key});

  /// Tests turn the camera off (there is no camera in a widget test).
  static bool useCamera = true;

  @override
  State<VendorTicketScanScreen> createState() => _VendorTicketScanScreenState();
}

enum _Outcome { allowed, used, cancelled, notFound, error }

class _ScanResult {
  final _Outcome outcome;
  final String message;
  final Map<String, dynamic> ticket;
  const _ScanResult(this.outcome, this.message, [this.ticket = const {}]);
}

class _VendorTicketScanScreenState extends State<VendorTicketScanScreen> {
  MobileScannerController? _camera;
  final _codeCtrl = TextEditingController();
  bool _busy = false;
  _ScanResult? _result;
  int _admitted = 0;
  String? _lastCode;
  DateTime _lastAt = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  void initState() {
    super.initState();
    if (VendorTicketScanScreen.useCamera) {
      _camera = MobileScannerController(
        detectionSpeed: DetectionSpeed.noDuplicates,
        formats: const [BarcodeFormat.qrCode],
      );
    }
  }

  @override
  void dispose() {
    _camera?.dispose();
    _codeCtrl.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    final raw = capture.barcodes
        .map((b) => b.rawValue)
        .whereType<String>()
        .firstWhere((v) => v.trim().isNotEmpty, orElse: () => '');
    if (raw.isEmpty || _busy || _result != null) return;
    // The camera sees the same code many times a second: once is enough.
    final now = DateTime.now();
    if (raw == _lastCode && now.difference(_lastAt).inSeconds < 3) return;
    _lastCode = raw;
    _lastAt = now;
    _check(raw);
  }

  Future<void> _check(String code) async {
    final text = code.trim();
    if (text.isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    _ScanResult result;
    try {
      final ticket = await VendorApi.instance.checkInTicket(text);
      result = _ScanResult(_Outcome.allowed, 'Entry allowed', ticket);
      _admitted++;
      HapticFeedback.mediumImpact();
    } on VendorApiException catch (e) {
      final ticket = e.data['ticket'] is Map
          ? Map<String, dynamic>.from(e.data['ticket'] as Map)
          : const <String, dynamic>{};
      final outcome = switch (e.code) {
        'ALREADY_USED' => _Outcome.used,
        'CANCELLED' => _Outcome.cancelled,
        'NOT_FOUND' => _Outcome.notFound,
        _ => e.status == 400 ? _Outcome.notFound : _Outcome.error,
      };
      result = _ScanResult(outcome, e.message, ticket);
      HapticFeedback.heavyImpact();
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _result = result;
    });
  }

  void _scanNext() {
    setState(() {
      _result = null;
      _codeCtrl.clear();
    });
  }

  String _time(String? iso) {
    final t = DateTime.tryParse(iso ?? '')?.toLocal();
    if (t == null) return '';
    final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m ${t.hour < 12 ? 'AM' : 'PM'}, ${t.day}/${t.month}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: VendorColors.surfaceSubtle,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        title: Text(
          'Scan tickets',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: VendorColors.primaryText,
          ),
        ),
        actions: [
          Container(
            key: const Key('scan-admitted-count'),
            margin: const EdgeInsets.only(right: 14),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: VendorColors.successLight,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.how_to_reg_rounded,
                  size: 16,
                  color: VendorColors.success,
                ),
                const SizedBox(width: 4),
                Text(
                  '$_admitted in',
                  style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: VendorColors.success,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            _buildCamera(),
            const SizedBox(height: 16),
            if (_result != null) _buildResult(_result!) else _buildHint(),
            const SizedBox(height: 16),
            _buildManualEntry(),
          ],
        ),
      ),
    );
  }

  Widget _buildCamera() {
    return AspectRatio(
      aspectRatio: 1,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (_camera != null)
              MobileScanner(
                controller: _camera!,
                onDetect: _onDetect,
                errorBuilder: (context, error) => _cameraMessage(
                  Icons.no_photography_rounded,
                  'Camera is not available. Allow camera access in phone Settings, or type the Booking ID below.',
                ),
              )
            else
              _cameraMessage(
                Icons.qr_code_scanner_rounded,
                'Point the camera at the ticket QR code.',
              ),
            // Orange corner frame.
            IgnorePointer(
              child: Padding(
                padding: const EdgeInsets.all(36),
                child: CustomPaint(painter: _FramePainter()),
              ),
            ),
            if (_busy)
              Container(
                color: Colors.black38,
                child: const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
              ),
            if (_camera != null)
              Positioned(
                right: 12,
                bottom: 12,
                child: Material(
                  color: Colors.black45,
                  shape: const CircleBorder(),
                  child: IconButton(
                    tooltip: 'Torch',
                    onPressed: () async {
                      try {
                        await _camera?.toggleTorch();
                      } catch (_) {}
                    },
                    icon: const Icon(
                      Icons.flashlight_on_rounded,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _cameraMessage(IconData icon, String text) {
    return Container(
      color: const Color(0xFF1F1F1F),
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.white70, size: 48),
          const SizedBox(height: 12),
          Text(
            text,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(fontSize: 13, color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _buildHint() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: VendorColors.border),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: VendorColors.primaryOrange,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Ask the customer to open My Bookings › Show ticket QR in the Passwala app. Each ticket works once.',
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                color: VendorColors.secondaryText,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResult(_ScanResult r) {
    final allowed = r.outcome == _Outcome.allowed;
    final color = allowed ? VendorColors.success : const Color(0xFFDC2626);
    final light = allowed ? VendorColors.successLight : const Color(0xFFFEE2E2);
    final icon = switch (r.outcome) {
      _Outcome.allowed => Icons.check_circle_rounded,
      _Outcome.used => Icons.replay_circle_filled_rounded,
      _Outcome.cancelled => Icons.cancel_rounded,
      _Outcome.notFound => Icons.help_rounded,
      _Outcome.error => Icons.wifi_off_rounded,
    };
    final title = switch (r.outcome) {
      _Outcome.allowed => 'Entry allowed',
      _Outcome.used => 'Already used',
      _Outcome.cancelled => 'Ticket cancelled',
      _Outcome.notFound => 'Not a valid ticket',
      _Outcome.error => 'Could not check',
    };
    final t = r.ticket;
    final qty = t['quantity'];
    return Container(
      key: Key('scan-result-${r.outcome.name}'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: light,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: color,
                      ),
                    ),
                    if (!allowed)
                      Text(
                        r.outcome == _Outcome.used && t['checkedInAt'] != null
                            ? 'Scanned at ${_time(t['checkedInAt']?.toString())}. Do not allow entry again.'
                            : r.message,
                        style: GoogleFonts.poppins(
                          fontSize: 12.5,
                          color: VendorColors.primaryText,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (t.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  _row(Icons.person_rounded, 'Name', '${t['customerName']}'),
                  _row(
                    Icons.confirmation_number_rounded,
                    'Tickets',
                    qty == null
                        ? '-'
                        : '$qty ${qty == 1 ? 'person' : 'people'}',
                  ),
                  _row(Icons.event_rounded, 'Event', '${t['eventTitle']}'),
                  _row(Icons.tag_rounded, 'Booking ID', '${t['reference']}'),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              key: const Key('scan-next'),
              onPressed: _scanNext,
              icon: const Icon(Icons.qr_code_scanner_rounded),
              label: Text(
                'Scan next ticket',
                style: GoogleFonts.poppins(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: VendorColors.primaryOrange,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 17, color: VendorColors.primaryOrange),
          const SizedBox(width: 8),
          SizedBox(
            width: 84,
            child: Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: VendorColors.secondaryText,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: VendorColors.primaryText,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildManualEntry() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: VendorColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'QR not scanning? Type the Booking ID',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: VendorColors.primaryText,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: const Key('scan-code-field'),
                  controller: _codeCtrl,
                  textCapitalization: TextCapitalization.characters,
                  enabled: !_busy,
                  decoration: InputDecoration(
                    hintText: 'e.g. PW-7K2Q9X',
                    isDense: true,
                    filled: true,
                    fillColor: VendorColors.surfaceSubtle,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onSubmitted: _check,
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 46,
                child: ElevatedButton(
                  key: const Key('scan-code-check'),
                  onPressed: _busy ? null : () => _check(_codeCtrl.text),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: VendorColors.primaryOrange,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Check'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FramePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = VendorColors.primaryOrange
      ..strokeWidth = 5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    const l = 34.0;
    final w = size.width, h = size.height;
    for (final (x, y, dx, dy) in [
      (0.0, 0.0, 1.0, 1.0),
      (w, 0.0, -1.0, 1.0),
      (0.0, h, 1.0, -1.0),
      (w, h, -1.0, -1.0),
    ]) {
      canvas.drawLine(Offset(x, y), Offset(x + dx * l, y), p);
      canvas.drawLine(Offset(x, y), Offset(x, y + dy * l), p);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
