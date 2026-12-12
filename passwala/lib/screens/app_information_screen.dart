import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/feature_flags.dart';
import 'about_passwala_screen.dart';
import 'contact_support_screen.dart';
import 'help_support_screen.dart';
import 'privacy_policy_screen.dart';
import 'safety_center_screen.dart';
import 'terms_conditions_screen.dart';

class AppInformationScreen extends StatelessWidget {
  const AppInformationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 600;

    Widget body = Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 20,
            color: Color(0xFF171717),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'FAQ & App Information',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF171717),
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFFEDEDED), height: 1),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Logo & App Header Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFEDEDED)),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: const Color(0xFFEDEDED)),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(
                              0xFFFF6B00,
                            ).withValues(alpha: 0.12),
                            blurRadius: 16,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(10),
                      child: Image.asset(
                        'assets/images/passwala_logo.png',
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF1E6),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              'P',
                              style: GoogleFonts.poppins(
                                fontSize: 32,
                                fontWeight: FontWeight.w900,
                                color: const Color(0xFFFF6B00),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Passwala',
                      style: GoogleFonts.poppins(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF171717),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Near You • For Everything',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFFFF6B00),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'All-in-one local commerce, verified services, and local event discovery.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        height: 1.5,
                        color: const Color(0xFF666666),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Divider(height: 1, color: Color(0xFFEDEDED)),
                    const SizedBox(height: 16),
                    // Version & Build Metadata (from pubspec 1.0.0+1)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildMetaItem(label: 'Version', value: '1.0.0'),
                        Container(
                          width: 1,
                          height: 24,
                          color: const Color(0xFFEDEDED),
                        ),
                        _buildMetaItem(label: 'Build', value: '1'),
                        Container(
                          width: 1,
                          height: 24,
                          color: const Color(0xFFEDEDED),
                        ),
                        _buildMetaItem(label: 'Stage', value: 'UI Preview'),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Useful Links Section
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Quick Navigation',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF171717),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              _buildNavCard(
                context: context,
                icon: Icons.info_outline_rounded,
                title: 'About Passwala',
                subtitle: 'Platform overview, mission, and category guide',
                destination: const AboutPasswalaScreen(),
              ),
              _buildNavCard(
                context: context,
                icon: Icons.health_and_safety_outlined,
                title: 'Safety Center',
                subtitle: 'Guidelines, emergency advice, and practical tips',
                destination: const SafetyCenterScreen(),
              ),
              _buildNavCard(
                context: context,
                icon: Icons.help_outline_rounded,
                title: 'Help & Support Center',
                subtitle: 'Search complete FAQ database and topics',
                destination: const HelpSupportScreen(),
              ),
              _buildNavCard(
                context: context,
                icon: Icons.headset_mic_outlined,
                title: 'Contact Support',
                subtitle: 'Inquiry forms and customer feedback',
                destination: const ContactSupportScreen(),
              ),
              _buildNavCard(
                context: context,
                icon: Icons.gavel_rounded,
                title: 'Terms & Conditions',
                subtitle: 'Preliminary draft usage framework',
                destination: const TermsConditionsScreen(),
              ),
              _buildNavCard(
                context: context,
                icon: Icons.shield_outlined,
                title: 'Privacy Policy',
                subtitle: 'Data minimization principles and user controls',
                destination: const PrivacyPolicyScreen(),
              ),

              const SizedBox(height: 24),

              // FAQ Overview Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Frequently Asked Questions',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF171717),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const HelpSupportScreen(),
                        ),
                      );
                    },
                    child: Text(
                      'View All',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFFF6B00),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Sample Common Questions Preview
              _buildFaqPreviewTile(
                category: 'Account',
                question: 'How do I access Passwala features?',
                answer:
                    'During this UI preview, all categories and navigation are accessible. Account registration and profile sync will become active upon backend integration.',
              ),
              _buildFaqPreviewTile(
                category: 'Shopping',
                question: 'Can I place live product orders right now?',
                answer:
                    'Currently, store inventories and cart screens provide frontend preview flows. Real payment checkout and local store order dispatch are planned for subsequent phases.',
              ),
              _buildFaqPreviewTile(
                category: 'Services',
                question: 'How are home technicians booked?',
                answer:
                    'You can select dates and time slots via our booking UI. Once partner integration is live, technician assignment and doorstep visits will be confirmed.',
              ),
              if (FeatureFlags.showRides)
                _buildFaqPreviewTile(
                  category: 'Rides',
                  question: 'Are ride fares fixed or estimated?',
                  answer:
                      'Ride rates shown in the preview are standard upfront estimates. Live pricing and GPS driver dispatch will activate with our mobility partner APIs.',
                ),
              if (FeatureFlags.showCommunity)
                _buildFaqPreviewTile(
                  category: 'Community',
                  question: 'Who can post in neighborhood topics?',
                  answer:
                      'Community posts will be open to residents in verified neighborhoods. Content moderation will ensure discussions remain civil and helpful.',
                ),
              _buildFaqPreviewTile(
                category: FeatureFlags.showMovies
                    ? 'Events & Movies'
                    : 'Events',
                question: 'How will digital tickets be delivered?',
                answer:
                    'Upon payment confirmation in future versions, tickets and QR entry passes will be saved in your Bookings tab for digital scanning at venues.',
              ),
              _buildFaqPreviewTile(
                category: 'Payments',
                question: 'What payment options will be accepted?',
                answer:
                    'Passwala will support UPI, debit/credit cards, net banking, and Cash on Delivery where offered by local merchants.',
              ),

              const SizedBox(height: 16),

              // Button to Full FAQ Center
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const HelpSupportScreen(),
                      ),
                    );
                  },
                  icon: const Icon(
                    Icons.search_rounded,
                    size: 18,
                    color: Color(0xFFFF6B00),
                  ),
                  label: Text(
                    'Search All FAQs in Help Center',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFFFF6B00),
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFFFF6B00)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Share Preview Action Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFEDEDED)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF1E6),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.share_outlined,
                        color: Color(0xFFFF6B00),
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Share Passwala Preview',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF171717),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Introduce friends and neighbours to Passwala',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: const Color(0xFF6B6B6B),
                            ),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Passwala link sharing will be active upon public app release.',
                              style: GoogleFonts.poppins(fontSize: 12.5),
                            ),
                            backgroundColor: const Color(0xFF171717),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF6B00),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        'Share',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Clean Footer
              Text(
                '© 2026 Passwala. All rights reserved.',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: const Color(0xFF999999),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Designed for local community access.',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: const Color(0xFFBBBBBB),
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
            child: body,
          ),
        ),
      );
    }

    return body;
  }

  Widget _buildMetaItem({required String label, required String value}) {
    return Column(
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF888888),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF171717),
          ),
        ),
      ],
    );
  }

  Widget _buildNavCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget destination,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEDEDED)),
      ),
      child: ListTile(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => destination),
          );
        },
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF1E6),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 20, color: const Color(0xFFFF6B00)),
        ),
        title: Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF171717),
          ),
        ),
        subtitle: Text(
          subtitle,
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: const Color(0xFF6B6B6B),
          ),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios_rounded,
          size: 16,
          color: Color(0xFFB0B0B0),
        ),
      ),
    );
  }

  Widget _buildFaqPreviewTile({
    required String category,
    required String question,
    required String answer,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEDEDED)),
      ),
      child: Theme(
        data: ThemeData(
          dividerColor: Colors.transparent,
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
        ),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          iconColor: const Color(0xFFFF6B00),
          collapsedIconColor: const Color(0xFF888888),
          title: Text(
            question,
            style: GoogleFonts.poppins(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF171717),
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 2.0),
            child: Text(
              category,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: const Color(0xFFFF6B00),
              ),
            ),
          ),
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFAFAFA),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                answer,
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  height: 1.45,
                  color: const Color(0xFF555555),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
