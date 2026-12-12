import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../widgets/custom_button.dart';

class RidesScreen extends StatefulWidget {
  const RidesScreen({super.key});

  @override
  State<RidesScreen> createState() => _RidesScreenState();
}

class _RidesScreenState extends State<RidesScreen> {
  int _selectedCategoryIndex = 0;
  int _selectedVehicleIndex = 0;

  final List<Map<String, dynamic>> _rideCategories = const [
    {'title': 'Bike', 'icon': Icons.two_wheeler_rounded},
    {'title': 'Auto', 'icon': Icons.electric_rickshaw_rounded},
    {'title': 'Car', 'icon': Icons.directions_car_filled_rounded},
    {'title': 'Cab', 'icon': Icons.local_taxi_rounded},
  ];

  final List<Map<String, dynamic>> _vehicles = const [
    {
      'title': 'Bike Ride',
      'subtitle': 'Fast & Affordable',
      'rate': '₹5.5/km',
      'icon': Icons.two_wheeler_rounded,
    },
    {
      'title': 'Auto Ride',
      'subtitle': 'Comfortable & Safe',
      'rate': '₹6.5/km',
      'icon': Icons.electric_rickshaw_rounded,
    },
    {
      'title': 'Car Ride',
      'subtitle': 'Premium Ride',
      'rate': '₹10/km',
      'icon': Icons.directions_car_filled_rounded,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: AppColors.textPrimary,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Rides',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Location
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_rounded,
                        size: 16,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Ahmedabad, Gujarat',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const Icon(
                        Icons.keyboard_arrow_down,
                        size: 16,
                        color: AppColors.textSecondary,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Search: Where to?
                  Container(
                    height: 48,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFAFAFA),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.search_rounded,
                          color: AppColors.textMuted,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Where to?',
                            style: GoogleFonts.poppins(
                              fontSize: 13.5,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.tune_rounded,
                          color: AppColors.textMuted,
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Ride Type Pills: Bike, Auto, Car, Cab
                  Row(
                    children: List.generate(_rideCategories.length, (index) {
                      final isSelected = _selectedCategoryIndex == index;
                      final item = _rideCategories[index];
                      return Expanded(
                        child: GestureDetector(
                          onTap: () =>
                              setState(() => _selectedCategoryIndex = index),
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            height: 38,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primary
                                  : const Color(0xFFF5F5F5),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  item['icon'] as IconData,
                                  size: 16,
                                  color: isSelected
                                      ? Colors.white
                                      : AppColors.textSecondary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  item['title'] as String,
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: isSelected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: isSelected
                                        ? Colors.white
                                        : AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 16),

                  // Pure Vector Map Canvas (Zero Blurry Images!)
                  Container(
                    height: 190,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F5F5),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: Stack(
                        children: [
                          CustomPaint(
                            size: const Size(double.infinity, 190),
                            painter: _VectorMapPainter(),
                          ),
                          // Origin Pill: "Your Location"
                          Positioned(
                            top: 20,
                            left: 20,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: 6,
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF171717),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Your Location',
                                    style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          // Destination Pin Pill: "Ahmedabad"
                          Positioned(
                            bottom: 24,
                            right: 48,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: 6,
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.location_on_rounded,
                                    size: 14,
                                    color: AppColors.primary,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Ahmedabad',
                                    style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          // GPS Location Target Button
                          Positioned(
                            bottom: 14,
                            right: 14,
                            child: Container(
                              width: 32,
                              height: 32,
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.my_location_rounded,
                                size: 18,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Vehicles List
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _vehicles.length,
                    separatorBuilder: (context, idx) =>
                        const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final v = _vehicles[index];
                      final isSelected = _selectedVehicleIndex == index;
                      return GestureDetector(
                        onTap: () =>
                            setState(() => _selectedVehicleIndex = index),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.border,
                              width: isSelected ? 1.5 : 1.0,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(
                                    alpha: 0.1,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  v['icon'] as IconData,
                                  color: AppColors.primary,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      v['title'] as String,
                                      style: GoogleFonts.poppins(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    Text(
                                      v['subtitle'] as String,
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                v['rate'] as String,
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Icon(
                                isSelected
                                    ? Icons.radio_button_checked
                                    : Icons.radio_button_off,
                                size: 20,
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.textMuted,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),

          // Bottom Action: Book Ride
          Padding(
            padding: const EdgeInsets.all(16),
            child: CustomButton(
              text: 'Book Ride',
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Booking ${_vehicles[_selectedVehicleIndex]['title']}...',
                    ),
                    backgroundColor: AppColors.primary,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _VectorMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Road Grid Lines
    final roadPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 6.0
      ..style = PaintingStyle.stroke;

    final roadThin = Paint()
      ..color = const Color(0xFFEDEDED)
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke;

    // Background Map Roads
    canvas.drawLine(Offset(0, h * 0.3), Offset(w, h * 0.45), roadPaint);
    canvas.drawLine(Offset(0, h * 0.7), Offset(w, h * 0.6), roadPaint);
    canvas.drawLine(Offset(w * 0.25, 0), Offset(w * 0.3, h), roadPaint);
    canvas.drawLine(Offset(w * 0.7, 0), Offset(w * 0.65, h), roadPaint);

    canvas.drawLine(Offset(0, h * 0.5), Offset(w, h * 0.5), roadThin);
    canvas.drawLine(Offset(w * 0.5, 0), Offset(w * 0.5, h), roadThin);

    // Active Orange Route Path
    final routePaint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 4.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    final route = Path();
    route.moveTo(w * 0.2, h * 0.35);
    route.quadraticBezierTo(w * 0.45, h * 0.45, w * 0.52, h * 0.62);
    route.quadraticBezierTo(w * 0.58, h * 0.75, w * 0.78, h * 0.72);
    canvas.drawPath(route, routePaint);

    // Start Dot
    final startPaint = Paint()..color = const Color(0xFF171717);
    canvas.drawCircle(Offset(w * 0.2, h * 0.35), 6, startPaint);
    canvas.drawCircle(
      Offset(w * 0.2, h * 0.35),
      2.5,
      Paint()..color = Colors.white,
    );

    // End Dot
    final endPaint = Paint()..color = AppColors.primary;
    canvas.drawCircle(Offset(w * 0.78, h * 0.72), 7, endPaint);
    canvas.drawCircle(
      Offset(w * 0.78, h * 0.72),
      3,
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
