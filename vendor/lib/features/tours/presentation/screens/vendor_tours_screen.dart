import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/photo_picker.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../data/models/vendor_tour.dart';
import '../../data/vendor_tour_store.dart';
import 'vendor_tour_details_screen.dart';
import 'vendor_tour_form_screen.dart';

/// Lists every tour the vendor has created, with seats left and revenue.
class VendorToursScreen extends StatefulWidget {
  const VendorToursScreen({super.key});

  @override
  State<VendorToursScreen> createState() => _VendorToursScreenState();
}

class _VendorToursScreenState extends State<VendorToursScreen> {
  Future<void> _openForm([VendorTour? tour]) async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => VendorTourFormScreen(tour: tour)));
    if (mounted) setState(() {});
  }

  Future<void> _openDetails(String id) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => VendorTourDetailsScreen(tourId: id)),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final tours = VendorTourStore.instance.tours;
    final seatsLeft = tours.fold<int>(0, (s, t) => s + t.availableSeats);
    final revenue = tours.fold<int>(0, (s, t) => s + t.revenue);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Tours',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            tooltip: 'Add tour',
            onPressed: () => _openForm(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: tours.isEmpty
          ? null
          : FloatingActionButton.extended(
              backgroundColor: VendorColors.primaryOrange,
              foregroundColor: Colors.white,
              onPressed: () => _openForm(),
              icon: const Icon(Icons.add_rounded),
              label: Text(
                'Add tour',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
              ),
            ),
      body: AppBackground(
        showAmbientGlow: false,
        child: ResponsiveLayout(
          scrollable: false,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
          child: tours.isEmpty
              ? _emptyState()
              : ListView(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _statTile(
                            'Tours',
                            '${tours.length}',
                            Icons.tour_rounded,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _statTile(
                            'Seats left',
                            '$seatsLeft',
                            Icons.event_seat_rounded,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _statTile(
                            'Revenue',
                            '₹$revenue',
                            Icons.payments_rounded,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    for (final t in tours) _tourCard(t),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _emptyState() {
    return Padding(
      padding: const EdgeInsets.only(top: 48),
      child: Column(
        children: [
          const Icon(
            Icons.tour_rounded,
            size: 56,
            color: VendorColors.primaryOrange,
          ),
          const SizedBox(height: 14),
          Text(
            'No tours yet',
            style: GoogleFonts.poppins(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: VendorColors.primaryText,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Create a tour with its route, date, prices and seats.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 12.5,
              color: VendorColors.secondaryText,
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: VendorColors.primaryOrange,
            ),
            onPressed: () => _openForm(),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Create first tour'),
          ),
        ],
      ),
    );
  }

  Widget _statTile(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF6E7DA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: VendorColors.primaryOrange),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: VendorColors.primaryText,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: VendorColors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _tourCard(VendorTour t) {
    final status = !t.isOpen
        ? ('Closed', VendorColors.secondaryText)
        : t.isSoldOut
        ? ('Sold out', VendorColors.warning)
        : ('Open', VendorColors.success);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF6E7DA)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openDetails(t.id),
        child: Row(
          children: [
            SizedBox(
              width: 96,
              height: 110,
              child: t.imagePaths.isEmpty
                  ? Container(
                      color: VendorColors.lightOrange,
                      child: const Icon(
                        Icons.tour_rounded,
                        color: VendorColors.primaryOrange,
                      ),
                    )
                  : LocalPhoto(
                      path: t.imagePaths.first,
                      width: 96,
                      height: 110,
                    ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: VendorColors.primaryText,
                      ),
                    ),
                    Text(
                      '${t.startLocation} → ${t.destination}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 11.5,
                        color: VendorColors.secondaryText,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${formatTourDate(t.tourDate)} • ${t.durationDays} '
                      'day${t.durationDays == 1 ? '' : 's'} • ₹${t.adultPrice}/adult',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: VendorColors.primaryText,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          '${t.availableSeats}/${t.totalSeats} seats left',
                          style: GoogleFonts.poppins(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: VendorColors.primaryOrange,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: status.$2.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            status.$1,
                            style: GoogleFonts.poppins(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: status.$2,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
