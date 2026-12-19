import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/api/vendor_api.dart';
import '../../../../core/state/vendor_account.dart';
import '../../../../core/state/vendor_session.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/utils/id_validators.dart';
import '../../../../core/widgets/form_section.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/vendor_category_card.dart';
import '../../../vendor_registration/data/models/vendor_registration_draft.dart';
import 'vendor_login_screen.dart';
import 'vendor_otp_screen.dart';

/// SCREEN 08 – CREATE ACCOUNT
/// Basic details for a new vendor: what they sell, who they are, the
/// business name and the IDs (GST and licence if they have them, Aadhaar).
/// Every number is checked against its real format before the OTP step.
class VendorRegistrationScreen extends StatefulWidget {
  const VendorRegistrationScreen({super.key});

  @override
  State<VendorRegistrationScreen> createState() =>
      _VendorRegistrationScreenState();
}

class _VendorRegistrationScreenState extends State<VendorRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();

  final _name = TextEditingController();
  final _mobile = TextEditingController();
  final _email = TextEditingController();
  final _business = TextEditingController();
  final _gst = TextEditingController();
  final _licence = TextEditingController();
  final _aadhaar = TextEditingController();
  final _address = TextEditingController();
  final _city = TextEditingController();
  final _state = TextEditingController(text: 'Gujarat');
  final _pincode = TextEditingController();

  late VendorCategoryType _type = VendorSession.instance.type;
  bool _agreed = false;
  bool _showAgreeError = false;
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [
      _name,
      _mobile,
      _email,
      _business,
      _gst,
      _licence,
      _aadhaar,
      _address,
      _city,
      _state,
      _pincode,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    final ok = _formKey.currentState!.validate();
    setState(() => _showAgreeError = !_agreed);
    if (!ok || !_agreed) return;

    VendorSession.instance.selectedType = _type;
    final mobile = IdValidators.digitsOnly(_mobile.text);
    final aadhaar = IdValidators.digitsOnly(_aadhaar.text);
    final draft = VendorRegistrationDraft(
      vendorType: _type,
      ownerLegalName: _name.text.trim(),
      ownerMobile: mobile,
      ownerEmail: _email.text.trim(),
      businessName: _business.text.trim(),
      businessContactMobile: mobile,
      businessContactEmail: _email.text.trim(),
      gstNumber: _gst.text.trim().isEmpty
          ? null
          : _gst.text.trim().toUpperCase(),
      licenceNumber: _licence.text.trim().isEmpty ? null : _licence.text.trim(),
      aadhaarLast4: aadhaar.substring(aadhaar.length - 4),
      streetRoad: _address.text.trim(),
      city: _city.text.trim(),
      state: _state.text.trim(),
      pinCode: IdValidators.digitsOnly(_pincode.text),
    );

    // Sent with the OTP so the server checks it before the code goes out;
    // the full Aadhaar number goes only to the server, which keeps the last 4.
    final registration = <String, dynamic>{
      'fullName': draft.ownerLegalName,
      'businessName': draft.businessName,
      'vendorType': vendorTypeToServer(_type),
      'email': draft.ownerEmail.isEmpty ? null : draft.ownerEmail,
      'gstNumber': draft.gstNumber,
      'licenceNumber': draft.licenceNumber,
      'aadhaarNumber': aadhaar,
      'address': {
        'addressLine': draft.streetRoad,
        'city': draft.city,
        'state': draft.state.isEmpty ? null : draft.state,
        'pincode': draft.pinCode,
      },
      'acceptedTerms': true,
    };

    setState(() => _busy = true);
    try {
      await VendorApi.instance.sendOtp(
        mobile,
        purpose: 'register',
        registration: registration,
      );
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => VendorOtpScreen(
            flow: VendorOtpFlow.registration,
            mobileNumber: mobile,
            vendorName: draft.ownerLegalName,
            email: draft.ownerEmail,
            selectedCategory: _type,
            draft: draft,
            registration: registration,
          ),
        ),
      );
    } on VendorApiException catch (e) {
      if (mounted) showVendorMessage(context, e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: formPageColor,
      appBar: AppBar(
        backgroundColor: formPageColor,
        title: Text(
          'Create account',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
      ),
      body: ResponsiveLayout(
        padding: EdgeInsets.zero,
        scrollable: false,
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: ListView(
            // Keep every field built, also when scrolled far away, so
            // "Create account" checks all of them (a field that is not
            // built is skipped by the form check).
            cacheExtent: 100000,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              _Intro(type: _type),
              const SizedBox(height: 14),
              FormSectionCard(
                step: 1,
                icon: Icons.category_rounded,
                title: 'What do you sell?',
                subtitle: 'You can change this later',
                children: [
                  Row(
                    children: [
                      for (final t in VendorCategoryType.values) ...[
                        Expanded(
                          child: _TypeOption(
                            type: t,
                            selected: _type == t,
                            onTap: () => setState(() => _type = t),
                          ),
                        ),
                        if (t != VendorCategoryType.values.last)
                          const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ],
              ),
              FormSectionCard(
                step: 2,
                icon: Icons.person_rounded,
                title: 'Your details',
                subtitle: 'We send a code to this number',
                children: [
                  _Field(
                    label: 'Full name',
                    controller: _name,
                    hint: 'As on your Aadhaar',
                    icon: Icons.badge_outlined,
                    validator: IdValidators.name,
                    capitalization: TextCapitalization.words,
                    formatters: [
                      FilteringTextInputFormatter.allow(RegExp(r"[A-Za-z .']")),
                      LengthLimitingTextInputFormatter(50),
                    ],
                  ),
                  _Field(
                    label: 'Mobile number',
                    controller: _mobile,
                    hint: '10-digit mobile number',
                    prefixText: '+91  ',
                    icon: Icons.phone_iphone_rounded,
                    keyboard: TextInputType.phone,
                    validator: IdValidators.mobile,
                    formatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(10),
                    ],
                  ),
                  _Field(
                    label: 'Email',
                    optional: true,
                    controller: _email,
                    hint: 'For receipts and account help',
                    icon: Icons.alternate_email_rounded,
                    keyboard: TextInputType.emailAddress,
                    validator: IdValidators.optionalEmail,
                    last: true,
                  ),
                ],
              ),
              FormSectionCard(
                step: 3,
                icon: _type.icon,
                title: 'Business details',
                subtitle: 'Shown to customers on Passwala',
                children: [
                  _Field(
                    label: _type.businessNameLabel,
                    controller: _business,
                    hint: _type.businessNameHint,
                    icon: Icons.storefront_outlined,
                    validator: IdValidators.businessName,
                    capitalization: TextCapitalization.words,
                    formatters: [LengthLimitingTextInputFormatter(60)],
                  ),
                  _Field(
                    label: 'GST number',
                    optional: true,
                    controller: _gst,
                    hint: '15 characters, e.g. 24ABCDE1234F1Z5',
                    icon: Icons.receipt_long_outlined,
                    validator: IdValidators.optionalGst,
                    capitalization: TextCapitalization.characters,
                    formatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')),
                      UpperCaseInputFormatter(),
                      LengthLimitingTextInputFormatter(15),
                    ],
                    counter: 15,
                  ),
                  _Field(
                    label: _type.licenceLabel,
                    optional: true,
                    controller: _licence,
                    hint: 'e.g. PII/AHM/2024/12345',
                    icon: Icons.workspace_premium_outlined,
                    validator: IdValidators.optionalLicence,
                    capitalization: TextCapitalization.characters,
                    formatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'[A-Za-z0-9/\-]'),
                      ),
                      LengthLimitingTextInputFormatter(25),
                    ],
                    last: true,
                  ),
                ],
              ),
              FormSectionCard(
                step: 4,
                icon: Icons.location_on_rounded,
                title: 'Business address',
                subtitle: 'Where customers can find you',
                children: [
                  _Field(
                    label: 'Shop no., building, street',
                    controller: _address,
                    hint: 'e.g. Shop 4, Sahjanand Complex, CG Road',
                    icon: Icons.home_work_outlined,
                    validator: IdValidators.addressLine,
                    capitalization: TextCapitalization.words,
                    formatters: [LengthLimitingTextInputFormatter(200)],
                  ),
                  _Field(
                    label: 'City',
                    controller: _city,
                    hint: 'e.g. Ahmedabad',
                    icon: Icons.location_city_rounded,
                    validator: IdValidators.city,
                    capitalization: TextCapitalization.words,
                    formatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r"[A-Za-z .'-]"),
                      ),
                      LengthLimitingTextInputFormatter(60),
                    ],
                  ),
                  _Field(
                    label: 'State',
                    optional: true,
                    controller: _state,
                    hint: 'e.g. Gujarat',
                    icon: Icons.map_outlined,
                    validator: IdValidators.optionalState,
                    capitalization: TextCapitalization.words,
                    formatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'[A-Za-z .&-]'),
                      ),
                      LengthLimitingTextInputFormatter(60),
                    ],
                  ),
                  _Field(
                    label: 'PIN code',
                    controller: _pincode,
                    hint: '6-digit PIN code',
                    icon: Icons.pin_drop_outlined,
                    keyboard: TextInputType.number,
                    validator: IdValidators.pincode,
                    formatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(6),
                    ],
                    counter: 6,
                    last: true,
                  ),
                ],
              ),
              FormSectionCard(
                step: 5,
                icon: Icons.fingerprint_rounded,
                title: 'Identity',
                subtitle: 'Needed to verify you as the owner',
                children: [
                  _Field(
                    label: 'Aadhaar number',
                    controller: _aadhaar,
                    hint: '1234 5678 9012',
                    icon: Icons.credit_card_rounded,
                    keyboard: TextInputType.number,
                    validator: IdValidators.aadhaar,
                    formatters: [AadhaarInputFormatter()],
                    obscure: true,
                    counter: 12,
                    last: true,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(
                        Icons.lock_outline_rounded,
                        size: 15,
                        color: VendorColors.secondaryText,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'We check the number and keep only the last 4 digits.',
                          style: GoogleFonts.poppins(
                            fontSize: 11.5,
                            color: VendorColors.secondaryText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              _AgreeBox(
                value: _agreed,
                showError: _showAgreeError,
                onChanged: (v) => setState(() {
                  _agreed = v;
                  if (v) _showAgreeError = false;
                }),
              ),
              const SizedBox(height: 16),
              Center(
                child: TextButton(
                  onPressed: () => Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (_) => const VendorLoginScreen(),
                    ),
                  ),
                  child: Text.rich(
                    TextSpan(
                      text: 'Already have an account? ',
                      style: GoogleFonts.poppins(
                        color: VendorColors.secondaryText,
                        fontWeight: FontWeight.w500,
                      ),
                      children: [
                        TextSpan(
                          text: 'Login',
                          style: GoogleFonts.poppins(
                            color: VendorColors.primaryOrange,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    style: GoogleFonts.poppins(fontSize: 13.5),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: FormBottomBar(
        primaryLabel: _busy ? 'Sending OTP...' : 'Create account',
        primaryIcon: Icons.arrow_forward_rounded,
        onPrimary: _busy ? null : _submit,
      ),
    );
  }
}

class _Intro extends StatelessWidget {
  final VendorCategoryType type;

  const _Intro({required this.type});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFF8A24), Color(0xFFFF5A00)],
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Join Passwala Business',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Takes about 2 minutes. Keep your Aadhaar handy.',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(type.icon, color: Colors.white, size: 26),
          ),
        ],
      ),
    );
  }
}

class _TypeOption extends StatelessWidget {
  final VendorCategoryType type;
  final bool selected;
  final VoidCallback onTap;

  const _TypeOption({
    required this.type,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? VendorColors.lightOrange : formPageColor,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected
                  ? VendorColors.primaryOrange
                  : VendorColors.border,
              width: selected ? 1.8 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(
                type.icon,
                size: 24,
                color: selected
                    ? VendorColors.primaryOrange
                    : VendorColors.secondaryText,
              ),
              const SizedBox(height: 4),
              Text(
                type.shortName,
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected
                      ? VendorColors.primaryOrange
                      : VendorColors.primaryText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Field extends StatefulWidget {
  final String label;
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final String? Function(String?) validator;
  final List<TextInputFormatter> formatters;
  final TextInputType keyboard;
  final TextCapitalization capitalization;
  final String? prefixText;
  final bool optional;
  final bool obscure;
  final bool last;
  final int? counter;

  const _Field({
    required this.label,
    required this.controller,
    required this.hint,
    required this.icon,
    required this.validator,
    this.formatters = const [],
    this.keyboard = TextInputType.text,
    this.capitalization = TextCapitalization.none,
    this.prefixText,
    this.optional = false,
    this.obscure = false,
    this.last = false,
    this.counter,
  });

  @override
  State<_Field> createState() => _FieldState();
}

class _FieldState extends State<_Field> {
  late bool _hidden = widget.obscure;

  @override
  void initState() {
    super.initState();
    if (widget.counter != null) widget.controller.addListener(_refresh);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_refresh);
    super.dispose();
  }

  void _refresh() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final count = widget.counter == null
        ? null
        : widget.controller.text.replaceAll(' ', '').length;
    return Padding(
      padding: EdgeInsets.only(bottom: widget.last ? 0 : 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                widget.label,
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: VendorColors.primaryText,
                ),
              ),
              if (widget.optional) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: formPageColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'if you have',
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      color: VendorColors.secondaryText,
                    ),
                  ),
                ),
              ],
              const Spacer(),
              if (count != null)
                Text(
                  '$count/${widget.counter}',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: count == widget.counter
                        ? const Color(0xFF16A34A)
                        : VendorColors.secondaryText,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: widget.controller,
            validator: widget.validator,
            inputFormatters: widget.formatters,
            keyboardType: widget.keyboard,
            textCapitalization: widget.capitalization,
            obscureText: _hidden,
            textInputAction: widget.last
                ? TextInputAction.done
                : TextInputAction.next,
            style: GoogleFonts.poppins(
              fontSize: 14.5,
              fontWeight: FontWeight.w500,
              letterSpacing: widget.obscure || widget.counter != null ? 1.2 : 0,
            ),
            decoration: InputDecoration(
              hintText: widget.hint,
              hintStyle: GoogleFonts.poppins(
                fontSize: 13,
                letterSpacing: 0,
                color: VendorColors.secondaryText.withValues(alpha: 0.8),
              ),
              prefixIcon: widget.prefixText == null
                  ? Icon(widget.icon, size: 20)
                  : Padding(
                      padding: const EdgeInsets.only(left: 12, right: 8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(widget.icon, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            widget.prefixText!.trim(),
                            style: GoogleFonts.poppins(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w600,
                              color: VendorColors.primaryText,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: 1,
                            height: 22,
                            color: VendorColors.border,
                          ),
                        ],
                      ),
                    ),
              suffixIcon: widget.obscure
                  ? IconButton(
                      icon: Icon(
                        _hidden
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 20,
                      ),
                      onPressed: () => setState(() => _hidden = !_hidden),
                    )
                  : null,
              filled: true,
              fillColor: formPageColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _AgreeBox extends StatelessWidget {
  final bool value;
  final bool showError;
  final ValueChanged<bool> onChanged;

  const _AgreeBox({
    required this.value,
    required this.showError,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.fromLTRB(6, 6, 12, 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: showError
                ? const Color(0xFFDC2626)
                : const Color(0xFFF6E7DA),
          ),
        ),
        child: Row(
          children: [
            Checkbox(value: value, onChanged: (v) => onChanged(v ?? false)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'I confirm these details are mine and agree to the Passwala '
                    'terms and privacy policy. My Aadhaar number is used only '
                    'to check my identity; Passwala keeps only its last 4 digits.',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      height: 1.4,
                      color: showError
                          ? const Color(0xFFDC2626)
                          : VendorColors.primaryText,
                    ),
                  ),
                  TextButton(
                    key: const Key('open-privacy-policy'),
                    onPressed: () => launchUrl(
                      Uri.parse(
                        'https://passwala-vendor-api.onrender.com/privacy',
                      ),
                      mode: LaunchMode.externalApplication,
                    ),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(0, 32),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      'Read the privacy policy',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: VendorColors.primaryOrange,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
