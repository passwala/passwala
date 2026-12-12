import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/feature_flags.dart';
import 'contact_support_screen.dart';
import 'terms_conditions_screen.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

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
          'Privacy Policy',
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
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Draft Legal Notice Banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1E6),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFFFD8BF)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.shield_outlined,
                      color: Color(0xFFFF6B00),
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFF6B00),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'Draft – Subject to Legal Review',
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'This privacy policy is a draft document designed for platform preview. Real data collection and processing systems will become operational after backend launch and formal legal review.',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              height: 1.45,
                              color: const Color(0xFF555555),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Introduction
              Text(
                'Our Commitment to Privacy',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF171717),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Passwala is built to connect you with neighborhood essentials while respecting your privacy. This policy explains our intended data handling principles once online accounts, bookings, and commerce systems are activated.',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  height: 1.5,
                  color: const Color(0xFF666666),
                ),
              ),

              const SizedBox(height: 20),

              // Privacy Highlights Cards
              Text(
                'Privacy Highlights',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF171717),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildHighlightCard(
                      icon: Icons.compress_rounded,
                      title: 'Data Minimization',
                      description:
                          'Future accounts intend to collect only details required to fulfill requests.',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildHighlightCard(
                      icon: Icons.phonelink_lock_rounded,
                      title: 'OTP Number Masking',
                      description:
                          'Phone numbers are displayed in masked format on the OTP verification screen.',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildHighlightCard(
                      icon: Icons.manage_accounts_outlined,
                      title: 'User Control',
                      description:
                          'Configure session-based notification settings and category preferences in settings.',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildHighlightCard(
                      icon: Icons.policy_outlined,
                      title: 'Transparent Data Practices',
                      description:
                          "Passwala's actual data collection, sharing and retention practices will be clearly documented before public launch.",
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Expandable Privacy Sections
              _buildPrivacySection(
                sectionNumber: '1',
                title: 'Information We May Collect',
                content:
                    'When live accounts are enabled, Passwala may collect user-provided details including name, contact number, email address, and service delivery addresses required to process orders and bookings.',
              ),
              _buildPrivacySection(
                sectionNumber: '2',
                title: 'Account Information',
                content:
                    'Account data may include profile preferences, verification records, communication preferences, and order history strictly for account management and transaction tracking.',
              ),
              _buildPrivacySection(
                sectionNumber: '3',
                title: 'Location Information',
                content: FeatureFlags.showRides
                    ? 'To display nearby stores, service providers, and calculate upfront ride fares, future versions may request device location with explicit user permission. Location data will not be accessed without consent.'
                    : 'To display nearby stores and service providers, future versions may request device location with explicit user permission. Location data will not be accessed without consent.',
              ),
              _buildPrivacySection(
                sectionNumber: '4',
                title: 'Device & Usage Information',
                content:
                    'When operational, basic diagnostics, operating system versions, and app error logs may be reviewed to resolve technical crashes and optimize platform responsiveness.',
              ),
              _buildPrivacySection(
                sectionNumber: '5',
                title: 'How Information May Be Used',
                content:
                    'Collected information will be used to facilitate merchant orders, dispatch home service requests, coordinate transportation, deliver customer support, and send transactional receipts.',
              ),
              _buildPrivacySection(
                sectionNumber: '6',
                title: 'Data Sharing',
                content: FeatureFlags.showRides
                    ? 'Passwala will only share relevant order and delivery information with designated merchants, service partners, or ride drivers strictly to complete requested services.'
                    : 'Passwala will only share relevant order and delivery information with designated merchants or service partners strictly to complete requested services.',
              ),
              _buildPrivacySection(
                sectionNumber: '7',
                title: 'Data Security',
                content:
                    'Future infrastructure will implement industry-standard encryption protocols, restricted employee access controls, and secure communication channels to protect personal records.',
              ),
              _buildPrivacySection(
                sectionNumber: '8',
                title: 'Data Retention',
                content:
                    'User records will be retained only as long as necessary to maintain active accounts, resolve disputes, and fulfill tax or regulatory compliance guidelines.',
              ),
              _buildPrivacySection(
                sectionNumber: '9',
                title: 'User Choices & Controls',
                content:
                    'Users will maintain the right to view, update, export, or delete their profile information and adjust notification preferences directly within application settings.',
              ),
              _buildPrivacySection(
                sectionNumber: '10',
                title: 'Cookies & Similar Technologies',
                content:
                    'In web preview environments, local session tokens and storage preferences may be used to remember login states and language preferences.',
              ),
              _buildPrivacySection(
                sectionNumber: '11',
                title: 'Children\'s Privacy',
                content:
                    'Passwala services are intended for individuals who have attained legal age to form binding contracts in their jurisdiction. The platform does not knowingly collect data from children under 18 years of age.',
              ),
              _buildPrivacySection(
                sectionNumber: '12',
                title: 'Policy Changes',
                content:
                    'We may update this draft policy to reflect new features, regulatory requirements, or security standards. Updated versions will be posted within the application with notice.',
              ),
              _buildPrivacySection(
                sectionNumber: '13',
                title: 'Contact Information',
                content:
                    'If you have questions regarding data privacy principles or future compliance policies, please submit an inquiry through our Contact Support screen.',
              ),

              const SizedBox(height: 24),

              // Date Notice
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFEDEDED)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_rounded,
                      size: 18,
                      color: Color(0xFF6B6B6B),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Publication Date: Formal date will be assigned upon legal approval.',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: const Color(0xFF6B6B6B),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Shortcuts
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const TermsConditionsScreen(),
                          ),
                        );
                      },
                      icon: const Icon(
                        Icons.gavel_rounded,
                        size: 18,
                        color: Color(0xFFFF6B00),
                      ),
                      label: Text(
                        'Terms & Conditions',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFFFF6B00),
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFFF6B00)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ContactSupportScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.headset_mic_outlined, size: 18),
                      label: Text(
                        'Support Center',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF6B00),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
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

  Widget _buildHighlightCard({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEDEDED)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF1E6),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: const Color(0xFFFF6B00)),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF171717),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: GoogleFonts.poppins(
              fontSize: 11.5,
              height: 1.4,
              color: const Color(0xFF666666),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrivacySection({
    required String sectionNumber,
    required String title,
    required String content,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          iconColor: const Color(0xFFFF6B00),
          collapsedIconColor: const Color(0xFF888888),
          leading: Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF1E6),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              sectionNumber,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: const Color(0xFFFF6B00),
              ),
            ),
          ),
          title: Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF171717),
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
                content,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  height: 1.5,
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
