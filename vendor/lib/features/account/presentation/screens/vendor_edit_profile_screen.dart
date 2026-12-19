import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:flutter/services.dart';
import '../../../../core/utils/id_validators.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/form_section.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../vendor_registration/data/models/vendor_registration_draft.dart';
import '../../data/vendor_account_store.dart';
import '../../../../core/api/vendor_api.dart';
import '../../../../core/state/vendor_account.dart';
import '../../../../core/widgets/verify_code_sheet.dart';

/// SCREEN 92 – EDIT VENDOR PERSONAL PROFILE
/// Form interface to edit owner legal name, display name, role, email and mobile numbers.
/// Name is saved on the server. A new email or mobile number is sent a code
/// first and changes on the account only after it is verified.
class VendorEditProfileScreen extends StatefulWidget {
  final VendorRegistrationDraft draft;

  const VendorEditProfileScreen({super.key, required this.draft});

  @override
  State<VendorEditProfileScreen> createState() =>
      _VendorEditProfileScreenState();
}

class _VendorEditProfileScreenState extends State<VendorEditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final VendorAccountStore _accountStore = VendorAccountStore.instance;

  late TextEditingController _legalNameController;
  late TextEditingController _displayNameController;
  late TextEditingController _emailController;
  late TextEditingController _mobileController;
  late TextEditingController _alternateMobileController;
  late TextEditingController _addressController;
  late TextEditingController _cityController;
  late TextEditingController _stateController;
  late TextEditingController _pincodeController;
  late OwnerRole _selectedRole;

  @override
  void initState() {
    super.initState();
    _legalNameController = TextEditingController(
      text: widget.draft.ownerLegalName,
    );
    _displayNameController = TextEditingController(
      text: widget.draft.ownerDisplayName ?? '',
    );
    final me = VendorApi.instance.profile;
    _emailController = TextEditingController(
      text: me?.email ?? widget.draft.ownerEmail,
    );
    _mobileController = TextEditingController(
      text: me?.phone ?? widget.draft.ownerMobile,
    );
    _alternateMobileController = TextEditingController(
      text: widget.draft.alternateMobile ?? '',
    );
    _selectedRole = widget.draft.ownerRole;
    _addressController = TextEditingController(
      text: me?.addressLine ?? widget.draft.streetRoad,
    );
    _cityController = TextEditingController(
      text: me?.city ?? (me == null ? widget.draft.city : ''),
    );
    _stateController = TextEditingController(
      text: me?.state ?? (me == null ? widget.draft.state : ''),
    );
    _pincodeController = TextEditingController(
      text: me?.pincode ?? widget.draft.pinCode,
    );
  }

  @override
  void dispose() {
    _legalNameController.dispose();
    _displayNameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _alternateMobileController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pincodeController.dispose();
    super.dispose();
  }

  bool _saving = false;

  Future<void> _saveProfile() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    final api = VendorApi.instance;
    final me = api.profile;
    final name = _legalNameController.text.trim();
    final email = _emailController.text.trim().toLowerCase();
    final phone = _mobileController.text.replaceAll(RegExp(r'\D'), '');
    final oldEmail = (me?.email ?? widget.draft.ownerEmail).toLowerCase();
    final oldPhone = me?.phone ?? widget.draft.ownerMobile;
    final emailChanged = email.isNotEmpty && email != oldEmail;
    final phoneChanged = phone.isNotEmpty && phone != oldPhone;

    final address = {
      'addressLine': _addressController.text.trim(),
      'city': _cityController.text.trim(),
      'state': _stateController.text.trim().isEmpty
          ? null
          : _stateController.text.trim(),
      'pincode': IdValidators.digitsOnly(_pincodeController.text),
    };
    final addressChanged =
        me != null &&
        (address['addressLine'] != (me.addressLine ?? '') ||
            address['city'] != (me.city ?? '') ||
            address['state'] != me.state ||
            address['pincode'] != (me.pincode ?? ''));

    setState(() => _saving = true);
    try {
      final patch = <String, dynamic>{
        if (me != null && name.isNotEmpty && name != me.name) 'fullName': name,
        if (addressChanged) 'address': address,
      };
      if (patch.isNotEmpty) await api.updateProfile(patch);
    } on VendorApiException catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        showVendorMessage(context, e.message);
      }
      return;
    }
    if (!mounted) return;
    setState(() => _saving = false);

    // Email and mobile change only after the code sent to the new one.
    var emailNow = oldEmail;
    var phoneNow = oldPhone;
    if (emailChanged &&
        await verifyNewContact(context, target: email, isPhone: false)) {
      emailNow = email;
    }
    if (!mounted) return;
    if (phoneChanged &&
        await verifyNewContact(context, target: phone, isPhone: true)) {
      phoneNow = phone;
    }
    if (!mounted) return;

    final updated = widget.draft.copyWith(
      ownerLegalName: name,
      ownerDisplayName: _displayNameController.text.trim().isNotEmpty
          ? _displayNameController.text.trim()
          : null,
      ownerEmail: emailNow,
      ownerMobile: phoneNow,
      alternateMobile: _alternateMobileController.text.trim().isNotEmpty
          ? _alternateMobileController.text.trim()
          : null,
      ownerRole: _selectedRole,
      streetRoad: address['addressLine'],
      city: address['city'],
      state: address['state'] ?? '',
      pinCode: address['pincode'],
    );
    _accountStore.updateDraft(updated);

    final skipped =
        (emailChanged && emailNow != email) ||
        (phoneChanged && phoneNow != phone);
    showVendorMessage(
      context,
      skipped
          ? 'Saved. The new email/mobile was not verified, so the old one stays.'
          : 'Profile updated.',
      error: skipped,
    );
    Navigator.of(context).pop(updated);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: formPageColor,
        title: Text(
          'Edit Personal Profile',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: VendorColors.primaryText,
          ),
        ),
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: VendorColors.primaryText),
        actions: [
          TextButton(
            onPressed: _saveProfile,
            child: Text(
              'Save',
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: VendorColors.primaryOrange,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: AppBackground(
        showAmbientGlow: false,
        color: formPageColor,
        child: ResponsiveLayout(
          padding: EdgeInsets.zero,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Notice Banner
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: VendorColors.lightOrange,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: VendorColors.primaryOrange.withValues(
                          alpha: 0.25,
                        ),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          size: 18,
                          color: VendorColors.primaryOrange,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Name and business address are saved to your account. A new email or mobile number is changed only after you verify it.',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: VendorColors.primaryText,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Profile Photo Placeholder
                  Center(
                    child: Column(
                      children: [
                        Stack(
                          children: [
                            Container(
                              width: 84,
                              height: 84,
                              decoration: BoxDecoration(
                                color: VendorColors.lightOrange,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: VendorColors.primaryOrange.withValues(
                                    alpha: 0.4,
                                  ),
                                  width: 2,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  _legalNameController.text.isNotEmpty
                                      ? _legalNameController.text[0]
                                            .toUpperCase()
                                      : 'P',
                                  style: GoogleFonts.poppins(
                                    fontSize: 32,
                                    fontWeight: FontWeight.w800,
                                    color: VendorColors.primaryOrange,
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: VendorColors.primaryOrange,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 2,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.camera_alt_rounded,
                                  size: 14,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Profile Photo',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: VendorColors.secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Legal Name Field
                  _buildFieldLabel('Legal Name (as per ID) *'),
                  TextFormField(
                    controller: _legalNameController,
                    decoration: _inputDecoration(
                      hintText: 'Full name as on your ID',
                      prefixIcon: Icons.badge_outlined,
                    ),
                    style: GoogleFonts.poppins(fontSize: 14),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Legal name is required';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  // Display Name Field
                  _buildFieldLabel('Display Name (Optional alias)'),
                  TextFormField(
                    controller: _displayNameController,
                    decoration: _inputDecoration(
                      hintText: 'Name customers will see',
                      prefixIcon: Icons.person_outline_rounded,
                    ),
                    style: GoogleFonts.poppins(fontSize: 14),
                  ),

                  const SizedBox(height: 16),

                  // Owner Role Selector
                  _buildFieldLabel('Role in Business *'),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: VendorColors.border),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<OwnerRole>(
                        value: _selectedRole,
                        isExpanded: true,
                        icon: const Icon(Icons.arrow_drop_down_rounded),
                        items: OwnerRole.values.map((role) {
                          return DropdownMenuItem<OwnerRole>(
                            value: role,
                            child: Text(
                              role.label,
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                color: VendorColors.primaryText,
                              ),
                            ),
                          );
                        }).toList(),
                        onChanged: (newRole) {
                          if (newRole != null) {
                            setState(() => _selectedRole = newRole);
                          }
                        },
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Email Address
                  _buildFieldLabel('Email Address (Optional)'),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: _inputDecoration(
                      hintText: 'vendor@domain.com',
                      prefixIcon: Icons.mail_outline_rounded,
                    ),
                    style: GoogleFonts.poppins(fontSize: 14),
                    validator: IdValidators.optionalEmail,
                  ),

                  _changeNote(
                    'A new email gets a code. It changes only after you enter it.',
                  ),
                  const SizedBox(height: 16),

                  // Primary Mobile Number
                  _buildFieldLabel('Primary Mobile Number *'),
                  TextFormField(
                    controller: _mobileController,
                    keyboardType: TextInputType.phone,
                    decoration: _inputDecoration(
                      hintText: '10-digit mobile number',
                      prefixIcon: (!kIsWeb && Platform.isIOS)
                          ? Icons.smartphone_rounded
                          : Icons.phone_android_rounded,
                      prefixText: '+91 ',
                    ),
                    style: GoogleFonts.poppins(fontSize: 14),
                    validator: IdValidators.mobile,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(10),
                    ],
                  ),

                  _changeNote(
                    'A new number gets a WhatsApp OTP. It changes only after you enter it.',
                  ),
                  const SizedBox(height: 16),

                  // Alternate Mobile Number
                  _buildFieldLabel('Alternate Contact Number (Optional)'),
                  TextFormField(
                    controller: _alternateMobileController,
                    keyboardType: TextInputType.phone,
                    decoration: _inputDecoration(
                      hintText: 'Optional secondary number',
                      prefixIcon: Icons.phone_outlined,
                      prefixText: '+91 ',
                    ),
                    style: GoogleFonts.poppins(fontSize: 14),
                  ),

                  const SizedBox(height: 24),
                  _sectionTitle(Icons.location_on_rounded, 'Business address'),
                  const SizedBox(height: 12),
                  _buildFieldLabel('Shop no., building, street *'),
                  TextFormField(
                    controller: _addressController,
                    textCapitalization: TextCapitalization.words,
                    decoration: _inputDecoration(
                      hintText: 'e.g. Shop 4, Sahjanand Complex, CG Road',
                      prefixIcon: Icons.home_work_outlined,
                    ),
                    style: GoogleFonts.poppins(fontSize: 14),
                    validator: IdValidators.addressLine,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildFieldLabel('City *'),
                            TextFormField(
                              controller: _cityController,
                              textCapitalization: TextCapitalization.words,
                              decoration: _inputDecoration(
                                hintText: 'Ahmedabad',
                                prefixIcon: Icons.location_city_rounded,
                              ),
                              style: GoogleFonts.poppins(fontSize: 14),
                              validator: IdValidators.city,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildFieldLabel('PIN code *'),
                            TextFormField(
                              controller: _pincodeController,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(6),
                              ],
                              decoration: _inputDecoration(
                                hintText: '380009',
                                prefixIcon: Icons.pin_drop_outlined,
                              ),
                              style: GoogleFonts.poppins(fontSize: 14),
                              validator: IdValidators.pincode,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildFieldLabel('State (Optional)'),
                  TextFormField(
                    controller: _stateController,
                    textCapitalization: TextCapitalization.words,
                    decoration: _inputDecoration(
                      hintText: 'Gujarat',
                      prefixIcon: Icons.map_outlined,
                    ),
                    style: GoogleFonts.poppins(fontSize: 14),
                    validator: IdValidators.optionalState,
                  ),

                  const SizedBox(height: 32),

                  // Actions
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            side: const BorderSide(color: VendorColors.border),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            'Cancel',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: VendorColors.secondaryText,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _saving ? null : _saveProfile,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: VendorColors.primaryOrange,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            _saving ? 'Saving...' : 'Save Changes',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(IconData icon, String text) => Row(
    children: [
      Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: VendorColors.lightOrange,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Icon(icon, size: 17, color: VendorColors.primaryOrange),
      ),
      const SizedBox(width: 10),
      Text(
        text,
        style: GoogleFonts.poppins(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: VendorColors.primaryText,
        ),
      ),
    ],
  );

  Widget _changeNote(String text) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Row(
      children: [
        const Icon(
          Icons.verified_user_outlined,
          size: 14,
          color: VendorColors.primaryOrange,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: VendorColors.secondaryText,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 2, bottom: 6),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: VendorColors.primaryText,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hintText,
    required IconData prefixIcon,
    String? prefixText,
  }) {
    return InputDecoration(
      hintText: hintText,
      prefixText: prefixText,
      prefixIcon: Icon(prefixIcon, size: 20, color: VendorColors.secondaryText),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: VendorColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: VendorColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: VendorColors.primaryOrange,
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFDC2626)),
      ),
    );
  }
}
