import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/api/vendor_api.dart';
import '../../../../core/state/vendor_account.dart';
import '../../../../core/state/vendor_sync.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/form_section.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../vendor_registration/data/models/vendor_registration_draft.dart';
import '../../data/models/vendor_service_draft.dart';
import '../../data/vendor_service_store.dart';
import '../widgets/service_empty_state.dart';
import '../widgets/service_pricing_type_badge.dart';
import 'vendor_add_service_screen.dart';

/// SCREEN 49 – SERVICE PRICING
/// Dedicated rate cards and pricing management for service vendors.
class VendorServicePricingScreen extends StatefulWidget {
  final VendorRegistrationDraft? draft;
  final String? initialServiceId;

  const VendorServicePricingScreen({
    super.key,
    this.draft,
    this.initialServiceId,
  });

  @override
  State<VendorServicePricingScreen> createState() =>
      _VendorServicePricingScreenState();
}

class _VendorServicePricingScreenState
    extends State<VendorServicePricingScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _minDurationController = TextEditingController();
  final TextEditingController _pricingNotesController = TextEditingController();

  VendorServiceDraft? _selectedService;
  late ServicePricingType _pricingType;

  @override
  void initState() {
    super.initState();
    final services = VendorServiceStore.instance.services;
    if (services.isNotEmpty) {
      if (widget.initialServiceId != null) {
        _selectedService =
            VendorServiceStore.instance.findServiceById(
              widget.initialServiceId!,
            ) ??
            services.first;
      } else {
        _selectedService = services.first;
      }
      _populateFields(_selectedService!);
    }
  }

  void _populateFields(VendorServiceDraft s) {
    _pricingType = s.pricingType;
    if (s.priceAmount != null) {
      _priceController.text =
          s.priceAmount!.truncateToDouble() == s.priceAmount!
          ? s.priceAmount!.toInt().toString()
          : s.priceAmount!.toString();
    } else {
      _priceController.clear();
    }
    _minDurationController.text = s.minimumDurationHours != null
        ? s.minimumDurationHours.toString()
        : '';
    _pricingNotesController.text = s.pricingNotes ?? '';
  }

  @override
  void dispose() {
    _priceController.dispose();
    _minDurationController.dispose();
    _pricingNotesController.dispose();
    super.dispose();
  }

  double? get _parsedPrice {
    final text = _priceController.text.trim();
    if (text.isEmpty) return null;
    return double.tryParse(text);
  }

  Future<void> _savePricing() async {
    if (!_formKey.currentState!.validate() || _selectedService == null) return;

    final priceVal = _pricingType.requiresPrice ? _parsedPrice : null;
    final minDuration = int.tryParse(_minDurationController.text.trim());

    VendorServiceStore.instance.updateServicePricing(
      _selectedService!.id,
      pricingType: _pricingType,
      priceAmount: priceVal,
      pricingNotes: _pricingNotesController.text.trim().isNotEmpty
          ? _pricingNotesController.text.trim()
          : null,
      minimumDurationHours: minDuration,
    );

    try {
      await VendorSync.instance.pushService(_selectedService!.id);
    } on VendorApiException catch (e) {
      if (mounted) showVendorMessage(context, e.message);
      return;
    }
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: VendorColors.primaryText,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        content: Text(
          'Pricing updated for "${_selectedService!.serviceName}" .',
          style: GoogleFonts.poppins(fontSize: 12.5, color: Colors.white),
        ),
      ),
    );

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final services = VendorServiceStore.instance.services;

    return Scaffold(
      backgroundColor: VendorColors.background,
      appBar: AppBar(
        backgroundColor: formPageColor,
        title: Text(
          'Service Rate Cards & Pricing',
          style: GoogleFonts.poppins(
            color: VendorColors.primaryText,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: AppBackground(
        showAmbientGlow: false,
        color: formPageColor,
        child: ResponsiveLayout(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: services.isEmpty
              ? _buildNoServicesState()
              : _buildPricingForm(services),
        ),
      ),
    );
  }

  Widget _buildNoServicesState() {
    return Column(
      children: [
        const Spacer(),
        ServiceEmptyState(
          title: 'No Services Available to Price',
          message:
              'You have not created any service drafts yet. Add a service draft before configuring rate cards.',
          onAddService: () async {
            await Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) =>
                    VendorAddServiceScreen(draft: widget.draft),
              ),
            );
            if (mounted) setState(() {});
          },
        ),
        const Spacer(),
      ],
    );
  }

  Widget _buildPricingForm(List<VendorServiceDraft> services) {
    final currentS = _selectedService ?? services.first;

    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Notice Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF1E6),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFFD8BF)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    size: 18,
                    color: Color(0xFFFF6B00),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Rate card updates modify your local service draft. Customer-facing rates will activate upon store launch.',
                      style: GoogleFonts.poppins(
                        fontSize: 11.5,
                        color: const Color(0xFFC2410C),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Service Selector Dropdown
            Text(
              'Select Service *',
              style: GoogleFonts.poppins(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: VendorColors.primaryText,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: VendorColors.border),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: currentS.id,
                  isExpanded: true,
                  icon: const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: VendorColors.secondaryText,
                  ),
                  items: services.map((s) {
                    return DropdownMenuItem<String>(
                      value: s.id,
                      child: Text(
                        '${s.serviceName} (${s.categoryName})',
                        style: GoogleFonts.poppins(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: VendorColors.primaryText,
                        ),
                      ),
                    );
                  }).toList(),
                  onChanged: (id) {
                    if (id != null) {
                      final found = services.firstWhere(
                        (item) => item.id == id,
                      );
                      setState(() {
                        _selectedService = found;
                        _populateFields(found);
                      });
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 18),

            // Pricing Model Selector
            Text(
              'Pricing Model *',
              style: GoogleFonts.poppins(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: VendorColors.primaryText,
              ),
            ),
            const SizedBox(height: 8),

            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ServicePricingType.values.map((pt) {
                  final isSelected = _pricingType == pt;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(pt.label),
                      selected: isSelected,
                      selectedColor: VendorColors.lightOrange,
                      backgroundColor: Colors.white,
                      side: BorderSide(
                        color: isSelected
                            ? VendorColors.primaryOrange
                            : VendorColors.border,
                      ),
                      labelStyle: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: isSelected
                            ? VendorColors.primaryOrange
                            : VendorColors.primaryText,
                      ),
                      onSelected: (val) {
                        if (val) setState(() => _pricingType = pt);
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _pricingType.description,
              style: GoogleFonts.poppins(
                fontSize: 11.5,
                color: VendorColors.secondaryText,
              ),
            ),
            const SizedBox(height: 14),

            // Price Field
            if (_pricingType.requiresPrice) ...[
              Text(
                _pricingType == ServicePricingType.fixedPrice
                    ? 'Fixed Price Amount (₹) *'
                    : (_pricingType == ServicePricingType.startingFrom
                          ? 'Starting Base Amount (₹) *'
                          : 'Hourly Rate Amount (₹ / hour) *'),
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: VendorColors.primaryText,
                ),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _priceController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
                onChanged: (_) => setState(() {}),
                decoration: _inputDecoration('e.g. 400'),
                validator: (val) {
                  if (_pricingType.requiresPrice) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Please enter a price amount';
                    }
                    final p = double.tryParse(val.trim());
                    if (p == null || p <= 0) {
                      return 'Price must be greater than zero';
                    }
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
            ] else ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: VendorColors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Custom Quote: Exact price is provided after diagnostic inspection. No upfront numeric price required.',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: VendorColors.secondaryText,
                  ),
                ),
              ),
              const SizedBox(height: 14),
            ],

            // Minimum Booking Duration for Hourly Services
            if (_pricingType == ServicePricingType.hourlyRate) ...[
              Text(
                'Minimum Booking Duration in Hours (Optional)',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: VendorColors.primaryText,
                ),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _minDurationController,
                keyboardType: TextInputType.number,
                style: GoogleFonts.poppins(fontSize: 14),
                decoration: _inputDecoration('e.g. 2 (Minimum 2 hours billed)'),
                validator: (val) {
                  if (val != null && val.trim().isNotEmpty) {
                    final n = int.tryParse(val.trim());
                    if (n == null || n <= 0) {
                      return 'Duration must be a positive number of hours';
                    }
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
            ],

            // Pricing Notes
            Text(
              'Pricing Terms & Conditions (Optional)',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: VendorColors.primaryText,
              ),
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: _pricingNotesController,
              maxLines: 2,
              style: GoogleFonts.poppins(fontSize: 13),
              decoration: _inputDecoration(
                'e.g. Inspection fee waived if customer approves repair quote...',
              ),
            ),
            const SizedBox(height: 18),

            // Live Price Preview Card (strictly based on entered values)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: VendorColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          'Customer Price',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: VendorColors.primaryText,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ServicePricingTypeBadge(pricingType: _pricingType),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _buildPreviewRateString(),
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: VendorColors.primaryOrange,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'This is the price customers will see.',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: VendorColors.secondaryText,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Actions
            PrimaryButton(
              text: 'Save Rate Card as Draft',
              onPressed: _savePricing,
            ),
            const SizedBox(height: 10),

            PrimaryButton(
              text: 'Cancel',
              variant: ButtonVariant.secondary,
              onPressed: () => Navigator.pop(context),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  String _buildPreviewRateString() {
    if (_pricingType == ServicePricingType.customQuote) {
      return 'Custom Quote (On Inspection)';
    }
    final p = _parsedPrice;
    if (p != null && p > 0) {
      final formatted = p.truncateToDouble() == p
          ? p.toInt().toString()
          : p.toStringAsFixed(2);
      switch (_pricingType) {
        case ServicePricingType.fixedPrice:
          return '₹$formatted Flat';
        case ServicePricingType.startingFrom:
          return 'Starts at ₹$formatted';
        case ServicePricingType.hourlyRate:
          return '₹$formatted / hour';
        case ServicePricingType.customQuote:
          return 'Custom Quote';
      }
    }
    return 'Price on Request';
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.poppins(
        fontSize: 13,
        color: VendorColors.secondaryText,
      ),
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
          width: 1.6,
        ),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    );
  }
}
