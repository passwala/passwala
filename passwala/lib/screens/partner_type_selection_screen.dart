import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/partner_application_model.dart';
import 'partner_business_information_screen.dart';

/// Passwala – Screen 76: Partner Type Selection
///
/// Features:
/// 1. Header: "Choose Your Partner Type" with back navigation
/// 2. Step indicator (Step 1 of 4)
/// 3. Three supported partner types:
///    - Shop / Retail Business
///    - Home / Local Service Provider
///    - Event Organizer
/// 4. Selection indicator, icon, title, description
/// 5. Single-select only
/// 6. Continue button disabled until a type is selected
/// 7. Preserves state and navigates to Screen 77
/// 8. Responsive desktop container wrapper
class PartnerTypeSelectionScreen extends StatefulWidget {
  final String? initialSelectedType;
  final PartnerApplicationModel? existingApplication;

  const PartnerTypeSelectionScreen({
    super.key,
    this.initialSelectedType,
    this.existingApplication,
  });

  @override
  State<PartnerTypeSelectionScreen> createState() =>
      _PartnerTypeSelectionScreenState();
}

class _PartnerTypeSelectionScreenState
    extends State<PartnerTypeSelectionScreen> {
  String? _selectedType;

  final List<Map<String, dynamic>> _types = const [
    {
      'title': 'Shop / Retail Business',
      'subtitle':
          'For grocery stores, retail merchants, pharmacies, fashion boutiques & local markets.',
      'icon': Icons.storefront_rounded,
      'color': Color(0xFFFF6B00),
      'badge': 'Retail & Stores',
    },
    {
      'title': 'Home / Local Service Provider',
      'subtitle':
          'For technicians, plumbers, electricians, cleaners, salon specialists & professionals.',
      'icon': Icons.build_rounded,
      'color': Color(0xFFF59E0B),
      'badge': 'Services & Repairs',
    },
    {
      'title': 'Event Organizer',
      'subtitle':
          'For event organizers, concert hosts, workshop curators, sports leagues & venues.',
      'icon': Icons.celebration_rounded,
      'color': Color(0xFFEA580C),
      'badge': 'Events & Shows',
    },
  ];

  @override
  void initState() {
    super.initState();
    _selectedType = widget.existingApplication?.partnerType.isNotEmpty == true
        ? widget.existingApplication!.partnerType
        : widget.initialSelectedType;
  }

  void _onContinue() {
    if (_selectedType == null) return;

    final baseApp =
        widget.existingApplication ?? const PartnerApplicationModel();
    final updatedApp = baseApp.copyWith(partnerType: _selectedType);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            PartnerBusinessInformationScreen(application: updatedApp),
      ),
    );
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
          'Choose Partner Type',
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
            height: 52,
            child: ElevatedButton(
              onPressed: _selectedType != null ? _onContinue : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF6B00),
                disabledBackgroundColor: const Color(0xFFFFCCAA),
                foregroundColor: Colors.white,
                disabledForegroundColor: Colors.white.withValues(alpha: 0.8),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Continue to Business Info',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward_rounded, size: 18),
                ],
              ),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Progress Indicator
            _buildStepIndicator(),

            const SizedBox(height: 24),

            Text(
              'Select Your Category',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF171717),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Choose the option that matches your core business activities.',
              style: GoogleFonts.poppins(
                fontSize: 13.5,
                color: const Color(0xFF6B6B6B),
              ),
            ),

            const SizedBox(height: 20),

            // Selectable Cards
            ..._types.map((t) {
              final title = t['title'] as String;
              final subtitle = t['subtitle'] as String;
              final icon = t['icon'] as IconData;
              final color = t['color'] as Color;
              final badge = t['badge'] as String;
              final isSelected = _selectedType == title;

              return Container(
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFFFF6B00)
                        : const Color(0xFFEDEDED),
                    width: isSelected ? 2 : 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: isSelected
                          ? const Color(0xFFFF6B00).withValues(alpha: 0.08)
                          : Colors.black.withValues(alpha: 0.02),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: InkWell(
                  onTap: () {
                    setState(() {
                      _selectedType = title;
                    });
                  },
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(icon, color: color, size: 24),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      title,
                                      style: GoogleFonts.poppins(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF171717),
                                      ),
                                    ),
                                  ),
                                  Container(
                                    width: 22,
                                    height: 22,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: isSelected
                                            ? const Color(0xFFFF6B00)
                                            : const Color(0xFFCCCCCC),
                                        width: 2,
                                      ),
                                      color: isSelected
                                          ? const Color(0xFFFF6B00)
                                          : Colors.transparent,
                                    ),
                                    child: isSelected
                                        ? const Icon(
                                            Icons.check,
                                            size: 14,
                                            color: Colors.white,
                                          )
                                        : null,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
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
                                  badge,
                                  style: GoogleFonts.poppins(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF6B6B6B),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                subtitle,
                                style: GoogleFonts.poppins(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFF666666),
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),

            const SizedBox(height: 20),
          ],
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

  Widget _buildStepIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEDEDED)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: const BoxDecoration(
                  color: Color(0xFFFF6B00),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  '1',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Step 1 of 4',
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF171717),
                ),
              ),
            ],
          ),
          Text(
            'Partner Type',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: const Color(0xFFFF6B00),
            ),
          ),
        ],
      ),
    );
  }
}
