import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/feature_flags.dart';
import 'contact_support_screen.dart';
import 'privacy_policy_screen.dart';

class TermsConditionsScreen extends StatelessWidget {
  const TermsConditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    var section = 0;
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
          'Terms & Conditions',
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
                      Icons.gavel_rounded,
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
                            'This document is a preliminary draft provided for platform review and preview purposes only. It has not been approved by legal counsel and does not constitute an active legal contract or warranty.',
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
                'Introduction',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF171717),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                (FeatureFlags.showRides ||
                        FeatureFlags.showCommunity ||
                        FeatureFlags.showMovies)
                    ? 'Welcome to Passwala. These Terms and Conditions outline the draft framework governing user participation across our local discovery, commerce, services, rides, community, and entertainment platform. Formal legal terms will be published prior to full public commercial release.'
                    : 'Welcome to Passwala. These Terms and Conditions outline the draft framework governing user participation across our local discovery, commerce, services, and events platform. Formal legal terms will be published prior to full public commercial release.',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  height: 1.5,
                  color: const Color(0xFF666666),
                ),
              ),

              const SizedBox(height: 20),

              // Expandable Terms Sections
              _buildTermsSection(
                sectionNumber: '${++section}',
                title: 'Acceptance of Terms',
                content:
                    'By accessing or using the Passwala application or preview environment, users acknowledge that these draft terms represent platform principles. Acceptance of finalized terms will be required upon the activation of live user accounts and transactional services.',
              ),
              _buildTermsSection(
                sectionNumber: '${++section}',
                title: 'Account Responsibilities',
                content:
                    'Users are responsible for safeguarding login credentials and OTP codes. Account holders must provide accurate registration information and notify support promptly if unauthorized access is suspected.',
              ),
              _buildTermsSection(
                sectionNumber: '${++section}',
                title: 'User Conduct',
                content:
                    (FeatureFlags.showRides ||
                        FeatureFlags.showCommunity ||
                        FeatureFlags.showMovies)
                    ? 'Users agree to interact respectfully with merchants, service professionals, drivers, and fellow community members. Any unlawful activity, harassment, impersonation, or interference with platform operations is strictly prohibited.'
                    : 'Users agree to interact respectfully with merchants, service professionals, and fellow customers. Any unlawful activity, harassment, impersonation, or interference with platform operations is strictly prohibited.',
              ),
              _buildTermsSection(
                sectionNumber: '${++section}',
                title: 'Shops & Products',
                content:
                    'Passwala acts as a discovery and marketplace facilitator connecting users with independent neighborhood vendors. Product descriptions, availability, warranties, and pricing are subject to direct merchant confirmation upon live integration.',
              ),
              _buildTermsSection(
                sectionNumber: '${++section}',
                title: 'Service Bookings',
                content:
                    'Local home service bookings submitted through Passwala represent appointment requests between users and independent service providers. Final pricing and service scopes are established upon provider inspection and confirmation.',
              ),
              if (FeatureFlags.showRides)
                _buildTermsSection(
                  sectionNumber: '${++section}',
                  title: 'Ride Services',
                  content:
                      'Passwala mobility previews connect riders with independent transport partners. Upfront fare estimates and travel durations are calculated based on standard distance formulas and may vary with traffic, route alterations, or toll conditions.',
                ),
              if (FeatureFlags.showCommunity)
                _buildTermsSection(
                  sectionNumber: '${++section}',
                  title: 'Community Guidelines',
                  content:
                      'Neighborhood posts, discussions, and local recommendations must comply with community standards. Spam, offensive content, unauthorized advertising, and defamatory remarks will result in content removal and account suspension.',
                ),
              _buildTermsSection(
                sectionNumber: '${++section}',
                title: FeatureFlags.showMovies
                    ? 'Events & Movie Services'
                    : 'Event Services',
                content: FeatureFlags.showMovies
                    ? 'Event passes and cinema bookings displayed on Passwala are subject to host venue regulations, seat allocation policies, and organizer admission guidelines. Live ticketing will be coordinated directly with partner organizers.'
                    : 'Event passes displayed on Passwala are subject to host venue regulations, seat allocation policies, and organizer admission guidelines. Live ticketing will be coordinated directly with partner organizers.',
              ),
              _buildTermsSection(
                sectionNumber: '${++section}',
                title: 'Payments & Refunds',
                content:
                    'Payment gateway integrations will process secure transactions once commercial operations commence. Refund procedures will be managed according to individual merchant, provider, or organizer policies as finalized in formal terms.',
              ),
              _buildTermsSection(
                sectionNumber: '${++section}',
                title: 'Cancellations',
                content: FeatureFlags.showRides
                    ? 'Cancellation terms vary by category. Order cancellations, service rescheduling, and ride cancellations will follow defined time windows and fee schedules that will be transparently displayed prior to booking confirmation.'
                    : 'Cancellation terms vary by category. Order cancellations and service rescheduling will follow defined time windows and fee schedules that will be transparently displayed prior to booking confirmation.',
              ),
              _buildTermsSection(
                sectionNumber: '${++section}',
                title: 'Limitation of Liability',
                content:
                    'To the maximum extent permitted by applicable law, Passwala and its team shall not be liable for indirect, incidental, or consequential damages resulting from third-party vendor transactions, service disputes, or platform downtime during this development phase.',
              ),
              _buildTermsSection(
                sectionNumber: '${++section}',
                title: 'Changes to Terms',
                content:
                    'Passwala reserves the right to amend or replace these draft terms at any time. When formal terms are published or updated, users will receive notification through the application interface.',
              ),
              _buildTermsSection(
                sectionNumber: '${++section}',
                title: 'Contact Information',
                content:
                    'For questions or feedback regarding these draft terms, please reach out via our in-app support center or the Contact Support screen.',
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
                            builder: (context) => const PrivacyPolicyScreen(),
                          ),
                        );
                      },
                      icon: const Icon(
                        Icons.shield_outlined,
                        size: 18,
                        color: Color(0xFFFF6B00),
                      ),
                      label: Text(
                        'Privacy Policy',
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

  Widget _buildTermsSection({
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
