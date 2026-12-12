import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import 'partner_type_selection_screen.dart';

/// Passwala – Screen 75: Become a Partner
///
/// Features:
/// 1. Premium header with Passwala branding
/// 2. Heading: "Grow Your Business with Passwala"
/// 3. Subtitle explaining local customer reach
/// 4. Three partner category cards (Shops, Services, Events)
/// 5. Benefits section (Reach customers, Showcase business, Enquiries, Local presence)
/// 6. FAQ preview section
/// 7. Primary CTA: "Become a Partner" -> Screen 76
/// 8. Responsive desktop container wrapper
class BecomePartnerScreen extends StatelessWidget {
  const BecomePartnerScreen({super.key});

  final List<Map<String, dynamic>> _partnerCategories = const [
    {
      'title': 'Shop & Store Partner',
      'subtitle':
          'For grocery stores, retail merchants, pharmacies, fashion boutiques & local markets.',
      'icon': Icons.storefront_rounded,
      'color': Color(0xFFFF6B00),
      'type': 'Shop / Retail Business',
    },
    {
      'title': 'Service Provider Partner',
      'subtitle':
          'For technicians, plumbers, electricians, cleaners, salon specialists & professionals.',
      'icon': Icons.build_rounded,
      'color': Color(0xFFF59E0B),
      'type': 'Home / Local Service Provider',
    },
    {
      'title': 'Events & Entertainment Partner',
      'subtitle':
          'For event organizers, concert hosts, workshop curators, sports leagues & venues.',
      'icon': Icons.celebration_rounded,
      'color': Color(0xFFEA580C),
      'type': 'Event Organizer',
    },
  ];

  final List<Map<String, String>> _benefits = const [
    {
      'title': 'Reach Local Customers',
      'description':
          'Connect with people living and shopping in your neighborhood.',
      'icon': 'pin_drop',
    },
    {
      'title': 'Showcase Your Business',
      'description':
          'Present your storefront, service offerings, catalog, and working hours.',
      'icon': 'visibility',
    },
    {
      'title': 'Manage Business Enquiries',
      'description':
          'Receive direct customer queries, order requests, and appointments.',
      'icon': 'chat',
    },
    {
      'title': 'Grow Your Local Presence',
      'description':
          'Establish verified visibility across your town and local communities.',
      'icon': 'trending_up',
    },
  ];

  final List<Map<String, String>> _faqs = const [
    {
      'question': 'Who can become a Passwala partner?',
      'answer':
          'Any registered local business, freelance service provider, retail merchant, or event organizer operating within serviced locations can apply.',
    },
    {
      'question': 'Is there a registration fee to apply?',
      'answer':
          'Expressing partnership interest and creating your preview profile is completely free during this phase.',
    },
    {
      'question': 'How will nearby customers find my business?',
      'answer':
          'Once public listing is live, customers searching nearby will discover your profile through category browsing, map filters, and smart search.',
    },
    {
      'question': 'What documents are required for onboarding?',
      'answer':
          'Basic business identification, contact verification, and location details are collected during the onboarding review.',
    },
  ];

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
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: const Color(0xFFFF6B00),
                borderRadius: BorderRadius.circular(8),
              ),
              alignment: Alignment.center,
              child: Text(
                'P',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'Partner with Passwala',
              style: GoogleFonts.poppins(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF171717),
              ),
            ),
          ],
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
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const PartnerTypeSelectionScreen(),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF6B00),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Become a Partner',
                    style: GoogleFonts.poppins(
                      fontSize: 15.5,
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
            // Hero Intro Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF262626), Color(0xFF171717)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF6B00),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'PARTNER NETWORK',
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Grow Your Business with Passwala',
                    style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Connect with nearby customers across your neighborhood, showcase your offerings, and manage local enquiries in one unified platform.',
                    style: GoogleFonts.poppins(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF9E9E9E),
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // Partner Categories Heading
            Text(
              'Partner Categories',
              style: GoogleFonts.poppins(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF171717),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Choose the role that best describes your operations.',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF6B6B6B),
              ),
            ),
            const SizedBox(height: 14),

            // 3 Partner Category Cards
            ..._partnerCategories.map((cat) {
              final color = cat['color'] as Color;
              final type = cat['type'] as String;

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFEDEDED)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.02),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            cat['icon'] as IconData,
                            color: color,
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                cat['title'] as String,
                                style: GoogleFonts.poppins(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF171717),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                cat['subtitle'] as String,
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
                    const SizedBox(height: 14),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PartnerTypeSelectionScreen(
                                initialSelectedType: type,
                              ),
                            ),
                          );
                        },
                        icon: Text(
                          'Continue',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFFFF6B00),
                          ),
                        ),
                        label: const Icon(
                          Icons.arrow_forward_rounded,
                          size: 16,
                          color: Color(0xFFFF6B00),
                        ),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          backgroundColor: const Color(0xFFFFF1E6),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),

            const SizedBox(height: 24),

            // Why Partner With Us (Benefits)
            Text(
              'Why Partner with Passwala',
              style: GoogleFonts.poppins(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF171717),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFEDEDED)),
              ),
              child: Column(
                children: _benefits.asMap().entries.map((entry) {
                  final index = entry.key;
                  final b = entry.value;
                  IconData icon;
                  switch (b['icon']) {
                    case 'pin_drop':
                      icon = Icons.location_on_outlined;
                      break;
                    case 'visibility':
                      icon = Icons.storefront_outlined;
                      break;
                    case 'chat':
                      icon = Icons.chat_bubble_outline_rounded;
                      break;
                    default:
                      icon = Icons.trending_up_rounded;
                  }

                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF1E6),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                icon,
                                color: AppColors.primary,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    b['title']!,
                                    style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF171717),
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    b['description']!,
                                    style: GoogleFonts.poppins(
                                      fontSize: 12.5,
                                      color: const Color(0xFF666666),
                                      height: 1.35,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (index < _benefits.length - 1)
                        const Divider(
                          height: 1,
                          indent: 56,
                          color: Color(0xFFEDEDED),
                        ),
                    ],
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 28),

            // FAQ Preview Section
            Text(
              'Frequently Asked Questions',
              style: GoogleFonts.poppins(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF171717),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFEDEDED)),
              ),
              child: Column(
                children: _faqs.asMap().entries.map((entry) {
                  final index = entry.key;
                  final faq = entry.value;

                  return Column(
                    children: [
                      Theme(
                        data: Theme.of(
                          context,
                        ).copyWith(dividerColor: Colors.transparent),
                        child: ExpansionTile(
                          tilePadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          title: Text(
                            faq['question']!,
                            style: GoogleFonts.poppins(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF171717),
                            ),
                          ),
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                              child: Text(
                                faq['answer']!,
                                style: GoogleFonts.poppins(
                                  fontSize: 12.5,
                                  color: const Color(0xFF666666),
                                  height: 1.45,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (index < _faqs.length - 1)
                        const Divider(height: 1, color: Color(0xFFEDEDED)),
                    ],
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 32),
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
}
