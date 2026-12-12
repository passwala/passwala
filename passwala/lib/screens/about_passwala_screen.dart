import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/feature_flags.dart';
import 'app_information_screen.dart';
import 'contact_support_screen.dart';
import 'privacy_policy_screen.dart';
import 'terms_conditions_screen.dart';

class AboutPasswalaScreen extends StatelessWidget {
  const AboutPasswalaScreen({super.key});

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
          'About Passwala',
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
              // Logo & Brand Identity
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFFEDEDED)),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFF6B00).withValues(alpha: 0.12),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(12),
                child: Image.asset(
                  'assets/images/passwala_logo.png',
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF1E6),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'P',
                        style: GoogleFonts.poppins(
                          fontSize: 36,
                          fontWeight: FontWeight.w900,
                          color: const Color(0xFFFF6B00),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),

              Text(
                'Passwala',
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF171717),
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4),

              // Tagline
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1E6),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Near You • For Everything',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFFF6B00),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Brand Introduction
              Text(
                (FeatureFlags.showRides ||
                        FeatureFlags.showCommunity ||
                        FeatureFlags.showMovies)
                    ? 'Passwala is designed to bring your entire neighborhood to your fingertips. By unifying local shopping, skilled home services, quick daily rides, neighborhood connections, and entertainment into a single seamless experience, Passwala empowers residents and local businesses alike.'
                    : 'Passwala is designed to bring your entire neighborhood to your fingertips. By unifying local shopping, skilled home services, and local events into a single seamless experience, Passwala empowers residents and local businesses alike.',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 13.5,
                  height: 1.6,
                  color: const Color(0xFF555555),
                ),
              ),

              const SizedBox(height: 28),

              // Platform Categories Section
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'What Passwala Connects',
                  style: GoogleFonts.poppins(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF171717),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              _buildCategoryPill(
                icon: Icons.storefront_outlined,
                title: 'Shops & Local Stores',
                subtitle:
                    'Discover verified neighborhood merchants, grocers, and specialty products.',
              ),
              _buildCategoryPill(
                icon: Icons.handyman_outlined,
                title: 'Home & Professional Services',
                subtitle:
                    'Book trusted electricians, plumbers, appliance technicians, and home care.',
              ),
              if (FeatureFlags.showRides)
                _buildCategoryPill(
                  icon: Icons.directions_car_outlined,
                  title: 'City & Neighborhood Rides',
                  subtitle:
                      'Commute easily with upfront fare estimates on bikes, autos, and cabs.',
                ),
              if (FeatureFlags.showCommunity)
                _buildCategoryPill(
                  icon: Icons.people_outline_rounded,
                  title: 'Community & Connect',
                  subtitle:
                      'Share recommendations, find local help, and engage in resident discussions.',
                ),
              _buildCategoryPill(
                icon: Icons.celebration_outlined,
                title: 'Local Events & Festivals',
                subtitle:
                    'Explore cultural gatherings, music concerts, workshops, and sports shows.',
              ),
              if (FeatureFlags.showMovies)
                _buildCategoryPill(
                  icon: Icons.movie_outlined,
                  title: 'Movies & Entertainment',
                  subtitle:
                      'Browse cinema releases, explore showtimes, and view movie trailers.',
                ),

              const SizedBox(height: 24),

              // Vision & Mission Cards
              _buildInfoCard(
                icon: Icons.visibility_outlined,
                title: 'Our Vision',
                description:
                    'To foster connected, resilient neighborhoods where every resident can discover, access, and support local businesses effortlessly through technology.',
              ),
              const SizedBox(height: 12),
              _buildInfoCard(
                icon: Icons.rocket_launch_outlined,
                title: 'Our Mission',
                description:
                    'To build an honest, transparent, and user-centric platform that simplifies daily logistics, empowers independent entrepreneurs, and strengthens community ties.',
              ),
              const SizedBox(height: 12),
              _buildInfoCard(
                icon: Icons.star_outline_rounded,
                title: 'Why Choose Passwala?',
                description: FeatureFlags.showRides
                    ? 'Instead of juggling ten separate apps for shopping, repairs, rides, and local news, Passwala provides a single clean interface designed with privacy and local accessibility at its core.'
                    : 'Instead of juggling ten separate apps for shopping, repairs, and local news, Passwala provides a single clean interface designed with privacy and local accessibility at its core.',
              ),

              const SizedBox(height: 28),

              // Useful Shortcuts
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Explore More',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF171717),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              _buildNavTile(
                context: context,
                icon: Icons.info_outline_rounded,
                title: 'App Information & FAQ',
                subtitle: 'Build versions, project details, and quick answers',
                destination: const AppInformationScreen(),
              ),
              _buildNavTile(
                context: context,
                icon: Icons.gavel_rounded,
                title: 'Terms & Conditions',
                subtitle: 'Platform usage rules and draft agreements',
                destination: const TermsConditionsScreen(),
              ),
              _buildNavTile(
                context: context,
                icon: Icons.shield_outlined,
                title: 'Privacy Policy',
                subtitle: 'Data minimization and user privacy principles',
                destination: const PrivacyPolicyScreen(),
              ),
              _buildNavTile(
                context: context,
                icon: Icons.headset_mic_outlined,
                title: 'Contact Support',
                subtitle: 'Submit an inquiry or report an issue',
                destination: const ContactSupportScreen(),
              ),

              const SizedBox(height: 28),

              Text(
                '© 2026 Passwala. All rights reserved.',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: const Color(0xFF999999),
                ),
              ),

              const SizedBox(height: 16),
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

  Widget _buildCategoryPill({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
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
            child: Icon(icon, size: 22, color: const Color(0xFFFF6B00)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF171717),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: const Color(0xFF666666),
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEDEDED)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1E6),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 20, color: const Color(0xFFFF6B00)),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF171717),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            description,
            style: GoogleFonts.poppins(
              fontSize: 13,
              height: 1.5,
              color: const Color(0xFF555555),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavTile({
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
}
