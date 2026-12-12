import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../models/ride_booking_model.dart';
import 'ride_selection_screen.dart';

/// Passwala – Screen 31: Pickup & Drop Location Screen
///
/// Features:
/// 1. Header: "Where would you like to go?" with back button
/// 2. Pickup Address Input (Editable, clearable, manual entry)
/// 3. Destination Address Input (Editable, clearable, manual entry)
/// 4. Swap Pickup & Destination Button
/// 5. Add Stop Option (Frontend UI only, can add/remove intermediate stops)
/// 6. Saved Places Section (Frontend data or clean empty note)
/// 7. Recent Places Section (Frontend data or clean empty note)
/// 8. Location Selection Interface / Clean Map Placeholder with explicit disclaimer
/// 9. Continue Button (Validates fields and passes data to Screen 32)
/// 10. Responsive Desktop Wrapper (> 600px)
class RideLocationScreen extends StatefulWidget {
  final String? initialPickup;
  final String? initialDestination;
  final List<String>? initialStops;
  final RideVehicleType? preferredVehicle;
  final bool focusDestination;

  const RideLocationScreen({
    super.key,
    this.initialPickup,
    this.initialDestination,
    this.initialStops,
    this.preferredVehicle,
    this.focusDestination = true,
  });

  @override
  State<RideLocationScreen> createState() => _RideLocationScreenState();
}

class _RideLocationScreenState extends State<RideLocationScreen> {
  late final TextEditingController _pickupController;
  late final TextEditingController _destinationController;
  final List<TextEditingController> _stopControllers = [];

  final FocusNode _pickupFocus = FocusNode();
  final FocusNode _destinationFocus = FocusNode();

  String? _validationError;

  // Saved / Recent places lists (Frontend memory only; empty by default)
  final List<Map<String, String>> _savedPlaces = [];
  final List<String> _recentSearches = [];

  @override
  void initState() {
    super.initState();
    _pickupController = TextEditingController(
      text: widget.initialPickup ?? 'Connaught Place, New Delhi',
    );
    _destinationController = TextEditingController(
      text: widget.initialDestination ?? '',
    );

    if (widget.initialStops != null && widget.initialStops!.isNotEmpty) {
      for (final s in widget.initialStops!) {
        _stopControllers.add(TextEditingController(text: s));
      }
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.focusDestination && _destinationController.text.isEmpty) {
        _destinationFocus.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    _pickupController.dispose();
    _destinationController.dispose();
    _pickupFocus.dispose();
    _destinationFocus.dispose();
    for (final c in _stopControllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _swapLocations() {
    setState(() {
      final temp = _pickupController.text;
      _pickupController.text = _destinationController.text;
      _destinationController.text = temp;
      _validationError = null;
    });
  }

  void _addStop() {
    if (_stopControllers.length >= 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Maximum 2 intermediate stops can be added.',
            style: GoogleFonts.poppins(fontSize: 13),
          ),
          backgroundColor: AppColors.textPrimary,
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }
    setState(() {
      _stopControllers.add(TextEditingController());
    });
  }

  void _removeStop(int index) {
    setState(() {
      _stopControllers[index].dispose();
      _stopControllers.removeAt(index);
    });
  }

  void _handleContinue() {
    final pickup = _pickupController.text.trim();
    final destination = _destinationController.text.trim();

    if (pickup.isEmpty) {
      setState(() => _validationError = 'Please enter a valid pickup address.');
      _pickupFocus.requestFocus();
      return;
    }

    if (destination.isEmpty) {
      setState(
        () => _validationError = 'Please enter a valid drop destination.',
      );
      _destinationFocus.requestFocus();
      return;
    }

    if (pickup.toLowerCase() == destination.toLowerCase()) {
      setState(
        () =>
            _validationError = 'Pickup and drop locations cannot be identical.',
      );
      return;
    }

    setState(() => _validationError = null);

    final stops = _stopControllers
        .map((c) => c.text.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RideSelectionScreen(
          pickupLocation: pickup,
          destinationLocation: destination,
          stops: stops,
          preSelectedVehicle: widget.preferredVehicle,
        ),
      ),
    );
  }

  void _showAddSavedPlaceDialog() {
    final titleCtrl = TextEditingController();
    final addressCtrl = TextEditingController(
      text: _destinationController.text,
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Save a Place',
          style: GoogleFonts.poppins(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: InputDecoration(
                labelText: 'Label (e.g. Home, Office, Gym)',
                labelStyle: GoogleFonts.poppins(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: addressCtrl,
              decoration: InputDecoration(
                labelText: 'Address Details',
                labelStyle: GoogleFonts.poppins(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              final title = titleCtrl.text.trim();
              final addr = addressCtrl.text.trim();
              if (title.isNotEmpty && addr.isNotEmpty) {
                setState(() {
                  _savedPlaces.add({'title': title, 'address': addr});
                });
                Navigator.pop(ctx);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              'Save',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final isDesktop = mediaQuery.size.width > 600;

    Widget body = Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 20,
            color: AppColors.textPrimary,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Where would you like to go?',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
            letterSpacing: -0.3,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_validationError != null) _buildValidationErrorBanner(),
                    _buildRouteCard(),
                    const SizedBox(height: 14),
                    _buildAddStopButton(),
                    const SizedBox(height: 18),
                    _buildMapPlaceholderCard(),
                    const SizedBox(height: 20),
                    _buildSavedPlacesSection(),
                    const SizedBox(height: 18),
                    _buildRecentPlacesSection(),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
            _buildBottomActionBar(),
          ],
        ),
      ),
    );

    if (!isDesktop) return body;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Center(
        child: Container(
          width: 410,
          height: 870,
          margin: const EdgeInsets.symmetric(vertical: 24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(38),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 36,
                offset: const Offset(0, 16),
              ),
            ],
            border: Border.all(color: const Color(0xFFEDEDED), width: 8),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(30),
            child: body,
          ),
        ),
      ),
    );
  }

  Widget _buildValidationErrorBanner() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFECACA)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: AppColors.error,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _validationError!,
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.error,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ROUTE CARD (Pickup, Stops, Destination, Swap)
  Widget _buildRouteCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Visual Indicators Column
          Column(
            children: [
              const SizedBox(height: 12),
              Container(
                width: 12,
                height: 12,
                decoration: const BoxDecoration(
                  color: AppColors.success,
                  shape: BoxShape.circle,
                ),
              ),
              Container(width: 2, height: 36, color: AppColors.border),
              for (int i = 0; i < _stopControllers.length; i++) ...[
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: AppColors.secondary,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Container(width: 2, height: 36, color: AppColors.border),
              ],
              Container(
                width: 12,
                height: 12,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          // Text Fields Column
          Expanded(
            child: Column(
              children: [
                // Pickup Field
                _buildAddressInputField(
                  controller: _pickupController,
                  focusNode: _pickupFocus,
                  hintText: 'Enter pickup address',
                  label: 'Pickup',
                  isDestination: false,
                ),
                // Stops
                for (int i = 0; i < _stopControllers.length; i++) ...[
                  const Divider(height: 16, color: AppColors.borderLight),
                  _buildStopInputField(i),
                ],
                const Divider(height: 16, color: AppColors.borderLight),
                // Destination Field
                _buildAddressInputField(
                  controller: _destinationController,
                  focusNode: _destinationFocus,
                  hintText: 'Enter drop destination',
                  label: 'Drop Destination',
                  isDestination: true,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Swap Button
          IconButton(
            tooltip: 'Swap pickup and drop',
            icon: Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: AppColors.lightOrange,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.swap_vert_rounded,
                color: AppColors.primary,
                size: 20,
              ),
            ),
            onPressed: _swapLocations,
          ),
        ],
      ),
    );
  }

  Widget _buildAddressInputField({
    required TextEditingController controller,
    required FocusNode focusNode,
    required String hintText,
    required String label,
    required bool isDestination,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        TextField(
          controller: controller,
          focusNode: focusNode,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
          decoration: InputDecoration(
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(vertical: 6),
            hintText: hintText,
            hintStyle: GoogleFonts.poppins(
              fontSize: 13.5,
              fontWeight: FontWeight.w400,
              color: AppColors.textMuted,
            ),
            filled: false,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            suffixIcon: controller.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(
                      Icons.clear_rounded,
                      size: 18,
                      color: AppColors.textMuted,
                    ),
                    onPressed: () {
                      controller.clear();
                      setState(() {});
                    },
                  )
                : null,
          ),
          onChanged: (_) {
            if (_validationError != null) {
              setState(() => _validationError = null);
            } else {
              setState(() {});
            }
          },
        ),
      ],
    );
  }

  Widget _buildStopInputField(int index) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Stop ${index + 1}',
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.secondary,
              ),
            ),
            InkWell(
              onTap: () => _removeStop(index),
              child: Text(
                'Remove',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.error,
                ),
              ),
            ),
          ],
        ),
        TextField(
          controller: _stopControllers[index],
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
          decoration: InputDecoration(
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(vertical: 6),
            hintText: 'Enter intermediate stop',
            hintStyle: GoogleFonts.poppins(
              fontSize: 13.5,
              fontWeight: FontWeight.w400,
              color: AppColors.textMuted,
            ),
            filled: false,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
          ),
        ),
      ],
    );
  }

  Widget _buildAddStopButton() {
    return Align(
      alignment: Alignment.centerRight,
      child: TextButton.icon(
        onPressed: _addStop,
        icon: const Icon(
          Icons.add_location_alt_outlined,
          size: 18,
          color: AppColors.primary,
        ),
        label: Text(
          'Add Stop',
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }

  // MAP PLACEHOLDER
  Widget _buildMapPlaceholderCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.lightBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.map_rounded,
              color: AppColors.primary,
              size: 32,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Interactive Map Placeholder',
            style: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Live map view, GPS auto-detect, and live turn-by-turn routing will be available after map provider and backend integration. Please input your pickup and drop locations manually above.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  // SAVED PLACES SECTION
  Widget _buildSavedPlacesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Saved Places',
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            TextButton.icon(
              onPressed: _showAddSavedPlaceDialog,
              icon: const Icon(
                Icons.bookmark_add_outlined,
                size: 16,
                color: AppColors.primary,
              ),
              label: Text(
                'Add Place',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (_savedPlaces.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.bookmark_border_rounded,
                  size: 20,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'No saved places yet. Save frequent destinations like Home or Work for single-tap booking.',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          Column(
            children: _savedPlaces.map((sp) {
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: ListTile(
                  dense: true,
                  leading: const Icon(
                    Icons.bookmark_rounded,
                    color: AppColors.primary,
                  ),
                  title: Text(
                    sp['title']!,
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                    ),
                  ),
                  subtitle: Text(
                    sp['address']!,
                    style: GoogleFonts.poppins(
                      fontSize: 11.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  onTap: () {
                    setState(() {
                      _destinationController.text = sp['address']!;
                    });
                  },
                ),
              );
            }).toList(),
          ),
      ],
    );
  }

  // RECENT PLACES SECTION
  Widget _buildRecentPlacesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recent Places',
          style: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        if (_recentSearches.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.access_time_rounded,
                  size: 20,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'No recent search history. Actual searched addresses will be displayed here.',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          Column(
            children: _recentSearches.map((r) {
              return ListTile(
                dense: true,
                leading: const Icon(
                  Icons.history_rounded,
                  color: AppColors.textSecondary,
                ),
                title: Text(
                  r,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () => setState(() => _destinationController.text = r),
              );
            }).toList(),
          ),
      ],
    );
  }

  // BOTTOM ACTION BAR
  Widget _buildBottomActionBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(
          top: BorderSide(color: AppColors.borderLight, width: 1.2),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: _handleContinue,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Continue to Vehicle Selection',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.arrow_forward_rounded,
                  size: 18,
                  color: Colors.white,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
