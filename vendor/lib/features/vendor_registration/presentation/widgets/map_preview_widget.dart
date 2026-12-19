import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';

class MapPreviewWidget extends StatefulWidget {
  final double latitude;
  final double longitude;
  final String addressSummary;
  final ValueChanged<Offset>? onPinMoved;

  const MapPreviewWidget({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.addressSummary,
    this.onPinMoved,
  });

  @override
  State<MapPreviewWidget> createState() => _MapPreviewWidgetState();
}

class _MapPreviewWidgetState extends State<MapPreviewWidget> {
  double _zoomLevel = 1.0;
  Offset _pinOffset = Offset.zero;

  void _zoomIn() {
    setState(() {
      _zoomLevel = (_zoomLevel + 0.2).clamp(0.8, 1.8);
    });
  }

  void _zoomOut() {
    setState(() {
      _zoomLevel = (_zoomLevel - 0.2).clamp(0.8, 1.8);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 280,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: VendorColors.border, width: 1.4),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            // Interactive Mock Vector Map Canvas
            GestureDetector(
              onTapDown: (details) {
                final RenderBox box = context.findRenderObject() as RenderBox;
                final local = box.globalToLocal(details.globalPosition);
                setState(() {
                  _pinOffset = Offset(
                    (local.dx - box.size.width / 2).clamp(-100.0, 100.0),
                    (local.dy - box.size.height / 2).clamp(-70.0, 70.0),
                  );
                });
                widget.onPinMoved?.call(_pinOffset);
              },
              child: AnimatedScale(
                scale: _zoomLevel,
                duration: const Duration(milliseconds: 200),
                child: CustomPaint(
                  size: const Size(double.infinity, 280),
                  painter: _MockVectorMapPainter(),
                ),
              ),
            ),

            // Center Pin with Floating Glow & Pulsing Ring
            Center(
              child: Transform.translate(
                offset: _pinOffset,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Floating Address Tooltip
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      margin: const EdgeInsets.only(bottom: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Text(
                        widget.addressSummary.isNotEmpty
                            ? widget.addressSummary
                            : 'Business Location (Pin)',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),

                    // Location Pin Icon
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: VendorColors.primaryOrange.withValues(
                              alpha: 0.25,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.location_on_rounded,
                          size: 38,
                          color: VendorColors.primaryOrange,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Top Mock Coordinates Pill
            Positioned(
              top: 12,
              left: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: VendorColors.borderSubtle),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.gps_fixed_rounded,
                      size: 13,
                      color: VendorColors.primaryOrange,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '${widget.latitude.toStringAsFixed(4)}° N, ${widget.longitude.toStringAsFixed(4)}° E',
                      style: GoogleFonts.poppins(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: VendorColors.primaryText,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom Right Map Controls (Zoom In / Out)
            Positioned(
              right: 12,
              bottom: 12,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildControlBtn(icon: Icons.add_rounded, onTap: _zoomIn),
                  const SizedBox(height: 6),
                  _buildControlBtn(icon: Icons.remove_rounded, onTap: _zoomOut),
                ],
              ),
            ),

            // Bottom Tap Prompt
            Positioned(
              bottom: 12,
              left: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Tap anywhere on map to adjust pin position',
                  style: GoogleFonts.poppins(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w500,
                    color: VendorColors.secondaryText,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlBtn({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),
      elevation: 2,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: SizedBox(
          width: 36,
          height: 36,
          child: Icon(icon, size: 20, color: VendorColors.primaryText),
        ),
      ),
    );
  }
}

class _MockVectorMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = const Color(0xFFF3F4F6);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    // Green zone / park area
    final parkPaint = Paint()..color = const Color(0xFFE5F5E0);
    final parkPath = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(size.width * 0.05, 30, size.width * 0.35, 90),
          const Radius.circular(16),
        ),
      )
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            size.width * 0.65,
            size.height * 0.55,
            size.width * 0.3,
            80,
          ),
          const Radius.circular(14),
        ),
      );
    canvas.drawPath(parkPath, parkPaint);

    // Water channel / river
    final waterPaint = Paint()
      ..color = const Color(0xFFFFE5D0)
      ..strokeWidth = 14
      ..style = PaintingStyle.stroke;
    final waterPath = Path()
      ..moveTo(0, size.height * 0.8)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height * 0.95,
        size.width,
        size.height * 0.75,
      );
    canvas.drawPath(waterPath, waterPaint);

    // Major road lines (white with subtle border)
    final roadBorderPaint = Paint()
      ..color = const Color(0xFFE5E7EB)
      ..strokeWidth = 18
      ..style = PaintingStyle.stroke;

    final roadPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 14
      ..style = PaintingStyle.stroke;

    // Horizontal main avenue
    final hRoad = Path()
      ..moveTo(0, size.height * 0.42)
      ..lineTo(size.width, size.height * 0.42);
    canvas.drawPath(hRoad, roadBorderPaint);
    canvas.drawPath(hRoad, roadPaint);

    // Vertical main avenue
    final vRoad = Path()
      ..moveTo(size.width * 0.5, 0)
      ..lineTo(size.width * 0.5, size.height);
    canvas.drawPath(vRoad, roadBorderPaint);
    canvas.drawPath(vRoad, roadPaint);

    // Secondary diagonal road
    final dRoad = Path()
      ..moveTo(size.width * 0.15, size.height)
      ..lineTo(size.width * 0.85, 0);
    canvas.drawPath(dRoad, roadBorderPaint);
    canvas.drawPath(dRoad, roadPaint);

    // Subtle building block silhouettes
    final blockPaint = Paint()..color = const Color(0xFFE5E7EB);
    for (int i = 0; i < 5; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(size.width * 0.12 + i * 50, 140, 36, 26),
          const Radius.circular(4),
        ),
        blockPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
