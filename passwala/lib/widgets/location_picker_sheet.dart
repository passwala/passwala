import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/app_colors.dart';
import '../services/location_service.dart';

/// Opens the location picker. Returns the chosen place (already saved as the
/// app's location), or null if the user closed it.
Future<AppLocation?> showLocationPicker(BuildContext context) {
  return showModalBottomSheet<AppLocation>(
    context: context,
    backgroundColor: Colors.white,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => const _LocationPickerSheet(),
  );
}

class _LocationPickerSheet extends StatefulWidget {
  const _LocationPickerSheet();

  @override
  State<_LocationPickerSheet> createState() => _LocationPickerSheetState();
}

class _LocationPickerSheetState extends State<_LocationPickerSheet> {
  static const _cities = [
    'Ahmedabad',
    'Gandhinagar',
    'Surat',
    'Vadodara',
    'Rajkot',
    'Mumbai',
  ];

  final _service = LocationService.instance;
  final _searchController = TextEditingController();
  bool _gpsBusy = false;
  String? _searching; // the text being searched, while busy
  LocationResult? _gpsError;
  String? _searchError;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _useGps() async {
    setState(() {
      _gpsBusy = true;
      _gpsError = null;
      _searchError = null;
    });
    final result = await _service.detect();
    if (!mounted) return;
    setState(() => _gpsBusy = false);
    if (result.ok) {
      Navigator.of(context).pop(result.location);
    } else {
      setState(() => _gpsError = result);
    }
  }

  Future<void> _search(String text) async {
    final q = text.trim();
    if (q.length < 3 || _searching != null) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _searching = q;
      _searchError = null;
      _gpsError = null;
    });
    final found = await _service.search(q);
    if (!mounted) return;
    setState(() => _searching = null);
    if (found == null) {
      setState(
        () => _searchError =
            'Could not find "$q". Try an area name, city or 6-digit pincode.',
      );
      return;
    }
    await _service.set(found);
    if (mounted) Navigator.of(context).pop(found);
  }

  @override
  Widget build(BuildContext context) {
    final current = _service.current;
    final busy = _gpsBusy || _searching != null;

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFEDEDED),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Select Your Location',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'We use it to show shops and services near you.',
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),

            // ── Use current location ───────────────────────────────────
            Material(
              color: AppColors.lightOrange,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                key: const Key('use_current_location'),
                borderRadius: BorderRadius.circular(14),
                onTap: busy ? null : _useGps,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 13,
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 22,
                        height: 22,
                        child: _gpsBusy
                            ? const CircularProgressIndicator(
                                strokeWidth: 2.4,
                                color: AppColors.primary,
                              )
                            : const Icon(
                                Icons.my_location_rounded,
                                color: AppColors.primary,
                                size: 22,
                              ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _gpsBusy
                                  ? 'Finding your location...'
                                  : 'Use my current location',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                            Text(
                              'Using GPS',
                              style: GoogleFonts.poppins(
                                fontSize: 11.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.primary,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (_gpsError != null) _gpsProblem(_gpsError!),
            const SizedBox(height: 16),

            // ── Search ────────────────────────────────────────────────
            TextField(
              key: const Key('location_search'),
              controller: _searchController,
              enabled: !busy,
              textInputAction: TextInputAction.search,
              onSubmitted: _search,
              decoration: InputDecoration(
                hintText: 'Search area, city or pincode...',
                hintStyle: GoogleFonts.poppins(
                  fontSize: 13,
                  color: AppColors.textMuted,
                ),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: AppColors.primary,
                  size: 20,
                ),
                suffixIcon: _searching != null
                    ? const Padding(
                        padding: EdgeInsets.all(14),
                        child: SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.primary,
                          ),
                        ),
                      )
                    : IconButton(
                        icon: const Icon(
                          Icons.arrow_forward_rounded,
                          color: AppColors.primary,
                        ),
                        onPressed: () => _search(_searchController.text),
                      ),
                filled: true,
                fillColor: const Color(0xFFFAFAFA),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFEDEDED)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFEDEDED)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: AppColors.primary,
                    width: 1.5,
                  ),
                ),
              ),
            ),
            if (_searchError != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _searchError!,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.red.shade700,
                  ),
                ),
              ),

            if (current != null) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Icon(
                    current.fromGps
                        ? Icons.gps_fixed_rounded
                        : Icons.location_on_rounded,
                    size: 16,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Current: ${current.fullText}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 16),
            Text(
              'Popular Cities',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _cities.map((city) {
                final selected =
                    current?.city.toLowerCase() == city.toLowerCase();
                return ChoiceChip(
                  label: Text(city),
                  selected: selected,
                  selectedColor: AppColors.lightOrange,
                  backgroundColor: Colors.white,
                  side: BorderSide(
                    color: selected
                        ? AppColors.primary
                        : const Color(0xFFEDEDED),
                  ),
                  labelStyle: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected ? AppColors.primary : AppColors.textPrimary,
                  ),
                  onSelected: busy ? null : (_) => _search(city),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _gpsProblem(LocationResult r) {
    final action = switch (r.problem) {
      LocationProblem.serviceOff => ('Turn on', _service.openLocationSettings),
      LocationProblem.deniedForever => (
        'Open Settings',
        _service.openAppSettings,
      ),
      _ => null,
    };
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4F2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFFD9D2)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 18,
            color: Colors.red.shade700,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              r.message,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: Colors.red.shade800,
              ),
            ),
          ),
          if (action != null)
            TextButton(
              onPressed: action.$2,
              child: Text(
                action.$1,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
