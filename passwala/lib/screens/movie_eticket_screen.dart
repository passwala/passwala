import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../models/movie_booking_model.dart';
import 'theatre_details_screen.dart';
import 'home_screen.dart';

/// Screen 88 – Movie E-Ticket Preview
///
/// Features:
/// 1. Premium digital cinema ticket layout with perforation and cutout notches.
/// 2. Movie poster placeholder, title, genre, language, certification.
/// 3. Cinema theatre, screen hall, date, and showtime details.
/// 4. Selected seats display.
/// 5. Food & beverage items preview list if selected.
/// 6. Prominent and unmistakable label: "TICKET PREVIEW – NOT VALID FOR ENTRY".
/// 7. Non-scannable barcode/QR placeholder with clear explanation.
/// 8. Navigation to Screen 89 (Theatre Details).
/// 9. Responsive desktop container wrapper (> 600px).
class MovieETicketScreen extends StatelessWidget {
  final MovieBookingModel booking;

  const MovieETicketScreen({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 600;

    final movie = booking.movie;
    final movieTitle = movie?.title ?? 'Cinema Experience';
    final genre = movie?.genre ?? 'Cinema';
    final language = movie?.language ?? 'Hindi / English';
    final cert = movie?.certification ?? 'UA';
    final theatreName = booking.theatreName ?? 'Cinema Partner Multiplex';
    final theatreLocation =
        booking.theatreLocation ?? 'Cinema Partner Location';
    final showtime = booking.showtime ?? '07:30 PM';
    final showDate = booking.showDate ?? 'Today';
    final screenType = booking.screenType ?? 'Audi 1 (Preview)';

    final seatCodes = booking.selectedSeats.map((s) => s.seatCode).join(', ');
    final seatsCount = booking.selectedSeats.length;

    final Widget content = Scaffold(
      backgroundColor: const Color(0xFF171717), // Dark cinema backdrop
      appBar: AppBar(
        backgroundColor: const Color(0xFF171717),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.white,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Digital E-Ticket Preview',
              style: GoogleFonts.poppins(
                fontSize: 16.5,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            Text(
              'Non-Functional Demo',
              style: GoogleFonts.poppins(
                fontSize: 11,
                color: const Color(0xFF9E9E9E),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Return Home',
            icon: const Icon(Icons.home_outlined, color: Colors.white),
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const HomeScreen()),
                (route) => false,
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          children: [
            // Prominent Non-Admission Warning Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFFECACA)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    color: Color(0xFFDC2626),
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'TICKET PREVIEW – NOT VALID FOR ENTRY\nNo live booking exists. This screen previews ticket design only.',
                      style: GoogleFonts.poppins(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF991B1B),
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Premium Digital Ticket Card
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Upper Ticket Section (Movie & Screen Info)
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Poster Thumbnail Placeholder
                            Container(
                              width: 64,
                              height: 84,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF1E6),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(0xFFFFD8BF),
                                ),
                              ),
                              child: const Icon(
                                Icons.movie_outlined,
                                color: AppColors.primary,
                                size: 30,
                              ),
                            ),
                            const SizedBox(width: 14),

                            // Movie Title & Details
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    movieTitle,
                                    style: GoogleFonts.poppins(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w800,
                                      color: const Color(0xFF171717),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '$genre • $language',
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      color: const Color(0xFF6B6B6B),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF5F5F5),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      cert,
                                      style: GoogleFonts.poppins(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF404040),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 18),
                        const Divider(height: 1, color: Color(0xFFEDEDED)),
                        const SizedBox(height: 16),

                        // Theatre & Screen Info Grid
                        Row(
                          children: [
                            Expanded(
                              child: _buildTicketInfoCol(
                                'THEATRE',
                                '$theatreName ($theatreLocation)',
                              ),
                            ),
                            Expanded(
                              child: _buildTicketInfoCol('SCREEN', screenType),
                            ),
                          ],
                        ),

                        const SizedBox(height: 14),

                        Row(
                          children: [
                            Expanded(
                              child: _buildTicketInfoCol('DATE', showDate),
                            ),
                            Expanded(
                              child: _buildTicketInfoCol('TIME', showtime),
                            ),
                          ],
                        ),

                        const SizedBox(height: 14),

                        Row(
                          children: [
                            Expanded(
                              child: _buildTicketInfoCol(
                                'SEATS ($seatsCount)',
                                seatCodes.isNotEmpty
                                    ? seatCodes
                                    : 'None Selected',
                                isHighlight: true,
                              ),
                            ),
                            Expanded(
                              child: _buildTicketInfoCol(
                                'STATUS',
                                'PREVIEW ONLY',
                                isHighlight: true,
                              ),
                            ),
                          ],
                        ),

                        if (booking.selectedAddons.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          _buildTicketInfoCol(
                            'CONCESSIONS',
                            booking.selectedAddons
                                .map((a) => '${a.name} (×${a.quantity})')
                                .join(', '),
                          ),
                        ],
                      ],
                    ),
                  ),

                  // Perforated Divider with Cutout Notches
                  _buildPerforatedDivider(),

                  // Lower Ticket Section (Stub & Non-Scannable Code Area)
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        // Non-scannable barcode placeholder
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            vertical: 16,
                            horizontal: 16,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFAFAFA),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0xFFEDEDED)),
                          ),
                          child: Column(
                            children: [
                              const Icon(
                                Icons.qr_code_2_rounded,
                                size: 54,
                                color: Color(0xFF9E9E9E),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'PREVIEW PASS (NON-SCANNABLE)',
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.2,
                                  color: const Color(0xFF6B6B6B),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Official scannable gate pass & QR code will be generated upon cinema partner integration.',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.poppins(
                                  fontSize: 10.5,
                                  color: const Color(0xFF9E9E9E),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 14),

                        Text(
                          'Show this digital ticket preview at cinema entrance after launch',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: const Color(0xFF9E9E9E),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Action Buttons
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.storefront_outlined, size: 18),
                label: Text(
                  'View Theatre Information',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TheatreDetailsScreen(
                        theatreName: booking.theatreName,
                        theatreLocation: booking.theatreLocation,
                        movieContext: booking.movie,
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Color(0xFF404040)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  'Back to Summary',
                  style: GoogleFonts.poppins(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );

    if (isDesktop) {
      return Scaffold(
        backgroundColor: const Color(0xFF171717),
        body: Center(
          child: Container(
            width: 410,
            height: 870,
            margin: const EdgeInsets.symmetric(vertical: 24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(38),
              border: Border.all(color: const Color(0xFF404040), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.5),
                  blurRadius: 28,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: content,
          ),
        ),
      );
    }

    return content;
  }

  Widget _buildTicketInfoCol(
    String label,
    String value, {
    bool isHighlight = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF9E9E9E),
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: isHighlight ? AppColors.primary : const Color(0xFF171717),
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildPerforatedDivider() {
    return Row(
      children: [
        // Left Cutout Notch
        Container(
          width: 14,
          height: 28,
          decoration: const BoxDecoration(
            color: Color(0xFF171717),
            borderRadius: BorderRadius.horizontal(right: Radius.circular(14)),
          ),
        ),

        // Dashed Perforation
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              const dashWidth = 5.0;
              const dashSpace = 4.0;
              final dashCount =
                  (constraints.constrainWidth() / (dashWidth + dashSpace))
                      .floor();
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(dashCount, (_) {
                  return Container(
                    width: dashWidth,
                    height: 1.5,
                    color: const Color(0xFFD4D4D4),
                  );
                }),
              );
            },
          ),
        ),

        // Right Cutout Notch
        Container(
          width: 14,
          height: 28,
          decoration: const BoxDecoration(
            color: Color(0xFF171717),
            borderRadius: BorderRadius.horizontal(left: Radius.circular(14)),
          ),
        ),
      ],
    );
  }
}
