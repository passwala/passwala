import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../models/saved_address_model.dart';
import '../services/api_service.dart';
import '../services/location_service.dart';

/// Screen 99 – Add / Edit Saved Address
///
/// Features:
/// 1. Address type selection: Home, Work, Other.
/// 2. Comprehensive form: Name, Phone, House/Flat, Street, Landmark, City, State, PIN.
/// 3. Default address switch toggle.
/// 4. Privacy notice: no automated device GPS, data used strictly for fulfillment.
/// 5. Save preview action returning updated/new AddressItem to Screen 62.
/// 6. Cancel / Back navigation to Screen 62.
/// 7. Responsive desktop container wrapper (> 600px).
class AddEditAddressScreen extends StatefulWidget {
  final AddressItem? existingAddress;

  const AddEditAddressScreen({super.key, this.existingAddress});

  @override
  State<AddEditAddressScreen> createState() => _AddEditAddressScreenState();
}

class _AddEditAddressScreenState extends State<AddEditAddressScreen> {
  final _formKey = GlobalKey<FormState>();

  String _selectedCategory = 'Home'; // 'Home', 'Work', 'Other'
  bool _isDefault = false;

  late TextEditingController _nameCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _houseCtrl;
  late TextEditingController _streetCtrl;
  late TextEditingController _landmarkCtrl;
  late TextEditingController _cityCtrl;
  late TextEditingController _stateCtrl;
  late TextEditingController _pinCtrl;

  bool get _isEdit => widget.existingAddress != null;

  double? _latitude;
  double? _longitude;
  bool _locating = false;

  /// Fills area, city, state and pincode from the phone's GPS.
  Future<void> _fillFromGps() async {
    setState(() => _locating = true);
    final result = await LocationService.instance.detect(save: false);
    if (!mounted) return;
    setState(() => _locating = false);
    final loc = result.location;
    if (loc == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(result.message)));
      return;
    }
    setState(() {
      final street = [
        if (loc.street.isNotEmpty) loc.street,
        if (loc.area.isNotEmpty && loc.area != loc.street) loc.area,
      ].join(', ');
      if (street.isNotEmpty) _streetCtrl.text = street;
      if (loc.city.isNotEmpty) _cityCtrl.text = loc.city;
      if (loc.state.isNotEmpty) _stateCtrl.text = loc.state;
      if (loc.postalCode.isNotEmpty) _pinCtrl.text = loc.postalCode;
      _latitude = loc.latitude;
      _longitude = loc.longitude;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Address filled from your location. Add your house / flat no.',
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    final addr = widget.existingAddress;

    _selectedCategory = addr?.category ?? 'Home';
    _isDefault = addr?.isDefault ?? false;

    _nameCtrl = TextEditingController(
      text: addr?.fullName ?? (addr != null ? addr.label : ''),
    );
    _phoneCtrl = TextEditingController(text: addr?.mobileNumber ?? '');
    _houseCtrl = TextEditingController(text: addr?.houseFlat ?? '');
    _streetCtrl = TextEditingController(
      text: addr?.streetArea ?? (addr != null ? addr.fullAddress : ''),
    );
    _landmarkCtrl = TextEditingController(text: addr?.landmark ?? '');
    _cityCtrl = TextEditingController(text: addr?.city ?? '');
    _stateCtrl = TextEditingController(text: addr?.state ?? '');
    _pinCtrl = TextEditingController(text: addr?.postalCode ?? '');
    _latitude = addr?.latitude;
    _longitude = addr?.longitude;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _houseCtrl.dispose();
    _streetCtrl.dispose();
    _landmarkCtrl.dispose();
    _cityCtrl.dispose();
    _stateCtrl.dispose();
    _pinCtrl.dispose();
    super.dispose();
  }

  bool _saving = false;

  Future<void> _handleSave() async {
    if (_saving) return;
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final id =
        widget.existingAddress?.id ??
        'addr_${DateTime.now().millisecondsSinceEpoch}';
    final name = _nameCtrl.text.trim();
    final phone = _phoneCtrl.text.trim();
    final house = _houseCtrl.text.trim();
    final street = _streetCtrl.text.trim();
    final landmark = _landmarkCtrl.text.trim();
    final city = _cityCtrl.text.trim();
    final state = _stateCtrl.text.trim();
    final pin = _pinCtrl.text.trim();

    final fullAddrCombined = house.isNotEmpty ? '$house, $street' : street;

    final updated = AddressItem(
      id: id,
      label: name.isNotEmpty ? name : '$_selectedCategory Address',
      category: _selectedCategory,
      fullAddress: fullAddrCombined,
      landmark: landmark,
      city: city,
      state: state,
      postalCode: pin,
      isDefault: _isDefault,
      fullName: name,
      mobileNumber: phone,
      houseFlat: house,
      streetArea: street,
      latitude: _latitude,
      longitude: _longitude,
    );

    // Logged in: save on the server here, so the form stays open (with the
    // typed details) if saving fails, and only closes once it is stored.
    final api = ApiService();
    if (await api.hasServerSession()) {
      setState(() => _saving = true);
      final existingId = widget.existingAddress?.id;
      final isServerId =
          existingId != null && !existingId.startsWith('addr_');
      final r = isServerId
          ? await api.updateAddress(existingId, updated.toServer())
          : await api.addAddress(updated.toServer());
      if (!mounted) return;
      setState(() => _saving = false);
      if (!r.ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFFDC2626),
            behavior: SnackBarBehavior.floating,
            content: Text(
              r.error ?? 'Could not save the address. Please try again.',
              style: GoogleFonts.poppins(fontSize: 12.5, color: Colors.white),
            ),
          ),
        );
        return;
      }
      final saved = r.data['address'];
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF16A34A),
          duration: const Duration(seconds: 2),
          content: Text(
            _isEdit ? 'Address updated.' : 'Address saved.',
            style: GoogleFonts.poppins(fontSize: 12.5, color: Colors.white),
          ),
        ),
      );
      Navigator.pop(
        context,
        saved is Map
            ? AddressItem.fromServer(Map<String, dynamic>.from(saved))
            : updated,
      );
      return;
    }

    if (!mounted) return;
    Navigator.pop(context, updated);
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 600;

    final Widget content = Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Color(0xFF171717),
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _isEdit ? 'Edit Address' : 'Add New Address',
              style: GoogleFonts.poppins(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF171717),
              ),
            ),
            Text(
              'Saved Address Management',
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFFEDEDED), height: 1),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Address Type Selection
              Text(
                'Address Type',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF171717),
                ),
              ),
              const SizedBox(height: 10),

              Row(
                children: ['Home', 'Work', 'Other'].map((type) {
                  final isSelected = _selectedCategory == type;
                  IconData icon;
                  if (type == 'Home') {
                    icon = Icons.home_rounded;
                  } else if (type == 'Work') {
                    icon = Icons.work_rounded;
                  } else {
                    icon = Icons.place_rounded;
                  }

                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: InkWell(
                        onTap: () => setState(() => _selectedCategory = type),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFFFFF1E6)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.primary
                                  : const Color(0xFFEDEDED),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                icon,
                                size: 18,
                                color: isSelected
                                    ? AppColors.primary
                                    : const Color(0xFF6B6B6B),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                type,
                                style: GoogleFonts.poppins(
                                  fontSize: 12.5,
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w600,
                                  color: isSelected
                                      ? AppColors.primary
                                      : const Color(0xFF525252),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 20),

              // Contact Information Card
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFEDEDED)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Contact Details',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF171717),
                      ),
                    ),
                    const SizedBox(height: 14),

                    TextFormField(
                      controller: _nameCtrl,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                        labelText: 'Full Name',
                        hintText: 'e.g. Karan Kumar',
                        prefixIcon: const Icon(
                          Icons.person_outline_rounded,
                          size: 20,
                          color: Color(0xFF6B6B6B),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Please enter full name'
                          : null,
                    ),

                    const SizedBox(height: 12),

                    TextFormField(
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(10),
                      ],
                      decoration: InputDecoration(
                        labelText: 'Mobile Number',
                        hintText: '10-digit number for delivery calls',
                        prefixIcon: const Icon(
                          Icons.phone_outlined,
                          size: 20,
                          color: Color(0xFF6B6B6B),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Please enter mobile number';
                        }
                        if (v.trim().length != 10) {
                          return 'Must be a valid 10-digit mobile number';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Address Details Card
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFEDEDED)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Address Information',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF171717),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        key: const Key('address_use_location'),
                        onPressed: _locating ? null : _fillFromGps,
                        icon: _locating
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.primary,
                                ),
                              )
                            : const Icon(Icons.my_location_rounded, size: 18),
                        label: Text(
                          _locating
                              ? 'Finding your location...'
                              : 'Use my current location',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          side: const BorderSide(color: AppColors.primary),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    TextFormField(
                      controller: _houseCtrl,
                      decoration: InputDecoration(
                        labelText: 'House / Flat / Building No.',
                        hintText: 'e.g. Flat 402, Block B',
                        prefixIcon: const Icon(
                          Icons.apartment_rounded,
                          size: 20,
                          color: Color(0xFF6B6B6B),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Enter house or flat number'
                          : null,
                    ),

                    const SizedBox(height: 12),

                    TextFormField(
                      controller: _streetCtrl,
                      decoration: InputDecoration(
                        labelText: 'Street / Area / Colony',
                        hintText: 'e.g. Sector 14, Ring Road',
                        prefixIcon: const Icon(
                          Icons.add_road_rounded,
                          size: 20,
                          color: Color(0xFF6B6B6B),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Enter street or area'
                          : null,
                    ),

                    const SizedBox(height: 12),

                    TextFormField(
                      controller: _landmarkCtrl,
                      decoration: InputDecoration(
                        labelText: 'Landmark (Optional)',
                        hintText: 'e.g. Near City Mall',
                        prefixIcon: const Icon(
                          Icons.flag_outlined,
                          size: 20,
                          color: Color(0xFF6B6B6B),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _cityCtrl,
                            textCapitalization: TextCapitalization.words,
                            decoration: InputDecoration(
                              labelText: 'City',
                              hintText: 'e.g. New Delhi',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Enter city'
                                : null,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: _stateCtrl,
                            textCapitalization: TextCapitalization.words,
                            decoration: InputDecoration(
                              labelText: 'State',
                              hintText: 'e.g. Delhi',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Enter state'
                                : null,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    TextFormField(
                      controller: _pinCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(6),
                      ],
                      decoration: InputDecoration(
                        labelText: 'PIN Code',
                        hintText: '6-digit postal code',
                        prefixIcon: const Icon(
                          Icons.pin_drop_outlined,
                          size: 20,
                          color: Color(0xFF6B6B6B),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Enter 6-digit PIN code';
                        }
                        if (v.trim().length != 6) {
                          return 'PIN code must be exactly 6 digits';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Default Switch Card
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFEDEDED)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_circle_outline_rounded,
                      color: AppColors.primary,
                      size: 22,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Set as Default Delivery Address',
                            style: GoogleFonts.poppins(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF171717),
                            ),
                          ),
                          Text(
                            'Used automatically for checkout & booking',
                            style: GoogleFonts.poppins(
                              fontSize: 11.5,
                              color: const Color(0xFF6B6B6B),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch.adaptive(
                      value: _isDefault,
                      activeTrackColor: AppColors.primary,
                      activeThumbColor: Colors.white,
                      onChanged: (val) => setState(() => _isDefault = val),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Privacy Notice
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1E6),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFFFD8BF)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.privacy_tip_outlined,
                      color: AppColors.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Your address is private and used only for deliveries and service visits. Location is read only when you tap "Use my current location".',
                        style: GoogleFonts.poppins(
                          fontSize: 11.5,
                          color: const Color(0xFF9A3412),
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // Save Action Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _saving ? null : _handleSave,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: AppColors.primary.withValues(
                      alpha: 0.7,
                    ),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _saving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          _isEdit ? 'Update Address' : 'Save Address',
                          style: GoogleFonts.poppins(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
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
                    foregroundColor: const Color(0xFF525252),
                    side: const BorderSide(color: Color(0xFFD4D4D4)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    'Cancel',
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
      ),
    );

    if (isDesktop) {
      return Scaffold(
        backgroundColor: const Color(0xFFF5F5F5),
        body: Center(
          child: Container(
            width: 410,
            height: 870,
            margin: const EdgeInsets.symmetric(vertical: 24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(38),
              border: Border.all(color: const Color(0xFFEDEDED), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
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
}
