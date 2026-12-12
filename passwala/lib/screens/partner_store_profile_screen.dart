import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/partner_application_model.dart';

/// Passwala – Screen 84: Partner Business Profile & Timings
///
/// Features:
/// 1. Reuses data from PartnerApplicationModel
/// 2. Editable preview fields (Name, Description, Email, Mobile, Address, Website)
/// 3. Monday–Sunday operating hours with open/close time and closed toggle
/// 4. Store banner placeholder container
/// 5. Delivery options preview for shop partners
/// 6. Save Preview action returning updated PartnerApplicationModel
/// 7. Responsive desktop container wrapper
class PartnerStoreProfileScreen extends StatefulWidget {
  final PartnerApplicationModel? application;

  const PartnerStoreProfileScreen({super.key, this.application});

  @override
  State<PartnerStoreProfileScreen> createState() =>
      _PartnerStoreProfileScreenState();
}

class _PartnerStoreProfileScreenState extends State<PartnerStoreProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _descController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _addressLine1Controller;
  late TextEditingController _areaController;
  late TextEditingController _cityController;
  late TextEditingController _stateController;
  late TextEditingController _pinController;
  late TextEditingController _websiteController;

  bool get _isShop =>
      (widget.application?.partnerType ?? 'Shop / Retail Business') ==
      'Shop / Retail Business';

  // Delivery options for shops
  bool _offersDelivery = true;
  double _deliveryRadiusKm = 5.0;

  // 7 Days Schedule
  final List<Map<String, dynamic>> _schedule = [
    {
      'day': 'Monday',
      'isOpen': true,
      'openTime': '09:00 AM',
      'closeTime': '09:00 PM',
    },
    {
      'day': 'Tuesday',
      'isOpen': true,
      'openTime': '09:00 AM',
      'closeTime': '09:00 PM',
    },
    {
      'day': 'Wednesday',
      'isOpen': true,
      'openTime': '09:00 AM',
      'closeTime': '09:00 PM',
    },
    {
      'day': 'Thursday',
      'isOpen': true,
      'openTime': '09:00 AM',
      'closeTime': '09:00 PM',
    },
    {
      'day': 'Friday',
      'isOpen': true,
      'openTime': '09:00 AM',
      'closeTime': '09:00 PM',
    },
    {
      'day': 'Saturday',
      'isOpen': true,
      'openTime': '09:00 AM',
      'closeTime': '09:00 PM',
    },
    {
      'day': 'Sunday',
      'isOpen': false,
      'openTime': '10:00 AM',
      'closeTime': '02:00 PM',
    },
  ];

  @override
  void initState() {
    super.initState();
    final app = widget.application ?? const PartnerApplicationModel();
    _nameController = TextEditingController(text: app.businessName);
    _descController = TextEditingController(text: app.businessDescription);
    _emailController = TextEditingController(text: app.businessEmail);
    _phoneController = TextEditingController(text: app.contactMobile);
    _addressLine1Controller = TextEditingController(text: app.addressLine1);
    _areaController = TextEditingController(text: app.areaLocality);
    _cityController = TextEditingController(text: app.city);
    _stateController = TextEditingController(text: app.state);
    _pinController = TextEditingController(text: app.pinCode);
    _websiteController = TextEditingController(text: app.website ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressLine1Controller.dispose();
    _areaController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pinController.dispose();
    _websiteController.dispose();
    super.dispose();
  }

  Future<void> _pickTime(int dayIndex, bool isOpenTime) async {
    final currentStr = isOpenTime
        ? _schedule[dayIndex]['openTime'] as String
        : _schedule[dayIndex]['closeTime'] as String;

    TimeOfDay initial = const TimeOfDay(hour: 9, minute: 0);
    try {
      final parts = currentStr.split(' ');
      final hm = parts[0].split(':');
      int h = int.parse(hm[0]);
      final int m = int.parse(hm[1]);
      if (parts.length > 1 && parts[1].toUpperCase() == 'PM' && h < 12) h += 12;
      if (parts.length > 1 && parts[1].toUpperCase() == 'AM' && h == 12) h = 0;
      initial = TimeOfDay(hour: h, minute: m);
    } catch (_) {}

    final picked = await showTimePicker(context: context, initialTime: initial);

    if (picked != null && mounted) {
      final formatted = picked.format(context);
      setState(() {
        if (isOpenTime) {
          _schedule[dayIndex]['openTime'] = formatted;
        } else {
          _schedule[dayIndex]['closeTime'] = formatted;
        }
      });
    }
  }

  void _saveProfile() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final baseApp = widget.application ?? const PartnerApplicationModel();
    final updated = baseApp.copyWith(
      businessName: _nameController.text.trim(),
      businessDescription: _descController.text.trim(),
      businessEmail: _emailController.text.trim(),
      contactMobile: _phoneController.text.trim(),
      addressLine1: _addressLine1Controller.text.trim(),
      areaLocality: _areaController.text.trim(),
      city: _cityController.text.trim(),
      state: _stateController.text.trim(),
      pinCode: _pinController.text.trim(),
      website: _websiteController.text.trim().isNotEmpty
          ? _websiteController.text.trim()
          : null,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Profile preview updated in session memory.',
          style: GoogleFonts.poppins(fontSize: 13),
        ),
        backgroundColor: const Color(0xFF171717),
        duration: const Duration(seconds: 2),
      ),
    );

    Navigator.pop(context, updated);
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 600;

    final body = Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Color(0xFF171717),
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
          tooltip: 'Back',
        ),
        title: Text(
          'Business Profile & Timings',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF171717),
          ),
        ),
        centerTitle: true,
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          border: const Border(top: BorderSide(color: Color(0xFFEDEDED))),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: SafeArea(
          child: SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: _saveProfile,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF6B00),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                'Save Profile Preview',
                style: GoogleFonts.poppins(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Store Banner Placeholder
              Container(
                height: 130,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF262626), Color(0xFF404040)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.store_rounded,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Store Cover Banner Preview',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        'Upload real storefront imagery upon live activation',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: const Color(0xFF9E9E9E),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Section 1: Business Details
              _buildSectionTitle('General Information'),
              const SizedBox(height: 12),

              _buildFieldLabel('Business / Store Name *'),
              TextFormField(
                controller: _nameController,
                decoration: _inputDecoration('e.g. Metro Supermarket'),
                validator: (val) => val == null || val.trim().isEmpty
                    ? 'Please enter name'
                    : null,
              ),

              const SizedBox(height: 14),

              _buildFieldLabel('Business Description *'),
              TextFormField(
                controller: _descController,
                maxLines: 3,
                decoration: _inputDecoration(
                  'Describe your store, products, or service offerings...',
                ),
                validator: (val) => val == null || val.trim().isEmpty
                    ? 'Please enter description'
                    : null,
              ),

              const SizedBox(height: 14),

              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildFieldLabel('Contact Mobile *'),
                        TextFormField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          decoration: _inputDecoration('10-digit number'),
                          validator: (val) => val == null || val.trim().isEmpty
                              ? 'Required'
                              : null,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildFieldLabel('Business Email *'),
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: _inputDecoration('email@domain.com'),
                          validator: (val) => val == null || val.trim().isEmpty
                              ? 'Required'
                              : null,
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              _buildFieldLabel('Website (Optional)'),
              TextFormField(
                controller: _websiteController,
                decoration: _inputDecoration('https://www.yourstore.com'),
              ),

              const SizedBox(height: 24),

              // Section 2: Address
              _buildSectionTitle('Store Location Address'),
              const SizedBox(height: 12),

              _buildFieldLabel('Address Line 1 *'),
              TextFormField(
                controller: _addressLine1Controller,
                decoration: _inputDecoration('Building / Shop No. & Street'),
                validator: (val) =>
                    val == null || val.trim().isEmpty ? 'Required' : null,
              ),

              const SizedBox(height: 14),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _areaController,
                      decoration: _inputDecoration('Area / Locality'),
                      validator: (val) =>
                          val == null || val.trim().isEmpty ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _cityController,
                      decoration: _inputDecoration('City'),
                      validator: (val) =>
                          val == null || val.trim().isEmpty ? 'Required' : null,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _stateController,
                      decoration: _inputDecoration('State'),
                      validator: (val) =>
                          val == null || val.trim().isEmpty ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _pinController,
                      decoration: _inputDecoration('PIN Code'),
                      validator: (val) =>
                          val == null || val.trim().isEmpty ? 'Required' : null,
                    ),
                  ),
                ],
              ),

              // Section 3: Delivery Options (Shop Only)
              if (_isShop) ...[
                const SizedBox(height: 24),
                _buildSectionTitle('Delivery Options (Shop Preview)'),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFEDEDED)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Offer Local Home Delivery',
                                  style: GoogleFonts.poppins(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  'Deliver directly to nearby neighborhood customers',
                                  style: GoogleFonts.poppins(
                                    fontSize: 11.5,
                                    color: const Color(0xFF6B6B6B),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch.adaptive(
                            value: _offersDelivery,
                            activeTrackColor: const Color(0xFFFF6B00),
                            onChanged: (val) =>
                                setState(() => _offersDelivery = val),
                          ),
                        ],
                      ),
                      if (_offersDelivery) ...[
                        const Divider(height: 24, color: Color(0xFFF5F5F5)),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Delivery Radius',
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '${_deliveryRadiusKm.toStringAsFixed(0)} km',
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFFFF6B00),
                              ),
                            ),
                          ],
                        ),
                        Slider(
                          value: _deliveryRadiusKm,
                          min: 1.0,
                          max: 20.0,
                          divisions: 19,
                          activeColor: const Color(0xFFFF6B00),
                          inactiveColor: const Color(0xFFFFE0CC),
                          onChanged: (val) =>
                              setState(() => _deliveryRadiusKm = val),
                        ),
                      ],
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 24),

              // Section 4: Operating Hours (Monday–Sunday)
              _buildSectionTitle('Operating Hours'),
              const SizedBox(height: 6),
              Text(
                'Set your daily opening and closing hours for customers.',
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  color: const Color(0xFF6B6B6B),
                ),
              ),
              const SizedBox(height: 12),

              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFEDEDED)),
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _schedule.length,
                  separatorBuilder: (_, _) => const Divider(
                    height: 1,
                    indent: 16,
                    color: Color(0xFFF5F5F5),
                  ),
                  itemBuilder: (context, i) {
                    final item = _schedule[i];
                    final isOpen = item['isOpen'] as bool;

                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 80,
                            child: Text(
                              item['day'] as String,
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: isOpen
                                    ? const Color(0xFF171717)
                                    : const Color(0xFF999999),
                              ),
                            ),
                          ),
                          Expanded(
                            child: isOpen
                                ? Wrap(
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      InkWell(
                                        onTap: () => _pickTime(i, true),
                                        borderRadius: BorderRadius.circular(8),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFF5F5F5),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: Text(
                                            item['openTime'] as String,
                                            style: GoogleFonts.poppins(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const Padding(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 4,
                                        ),
                                        child: Text('–'),
                                      ),
                                      InkWell(
                                        onTap: () => _pickTime(i, false),
                                        borderRadius: BorderRadius.circular(8),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFF5F5F5),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: Text(
                                            item['closeTime'] as String,
                                            style: GoogleFonts.poppins(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  )
                                : Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFEE2E2),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      'Closed',
                                      style: GoogleFonts.poppins(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFFDC2626),
                                      ),
                                    ),
                                  ),
                          ),
                          // Toggle open/closed
                          Transform.scale(
                            scale: 0.8,
                            child: Switch.adaptive(
                              value: isOpen,
                              activeTrackColor: const Color(0xFFFF6B00),
                              onChanged: (val) {
                                setState(() {
                                  _schedule[i]['isOpen'] = val;
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 28),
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
            child: body,
          ),
        ),
      );
    }

    return body;
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        fontSize: 15,
        fontWeight: FontWeight.w800,
        color: const Color(0xFF171717),
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF171717),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.poppins(
        fontSize: 13,
        color: const Color(0xFF999999),
        fontWeight: FontWeight.w500,
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFEDEDED)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFEDEDED)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFFF6B00), width: 1.5),
      ),
    );
  }
}
