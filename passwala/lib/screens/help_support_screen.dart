import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/feature_flags.dart';
import 'contact_support_screen.dart';
import 'live_support_chat_screen.dart';
import 'support_tickets_screen.dart';

class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({super.key});

  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _FaqItem {
  final String category;
  final String question;
  final String answer;

  const _FaqItem({
    required this.category,
    required this.question,
    required this.answer,
  });
}

class _HelpSupportScreenState extends State<HelpSupportScreen> {
  int _currentBottomNavIndex = 3; // Profile / Help tab context
  String _selectedCategory = 'All';
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  final List<Map<String, dynamic>> _categories = [
    {'name': 'All', 'icon': Icons.apps_rounded},
    {'name': 'Account & Login', 'icon': Icons.person_outline_rounded},
    {'name': 'Shop & Orders', 'icon': Icons.shopping_bag_outlined},
    {'name': 'Services & Bookings', 'icon': Icons.handyman_outlined},
    if (FeatureFlags.showRides)
      {'name': 'Ride Booking', 'icon': Icons.directions_car_outlined},
    if (FeatureFlags.showCommunity)
      {'name': 'Community', 'icon': Icons.people_outline_rounded},
    {'name': _eventsCategory, 'icon': Icons.confirmation_number_outlined},
    {'name': 'Payments & Refunds', 'icon': Icons.payment_outlined},
    {'name': 'Safety & Privacy', 'icon': Icons.shield_outlined},
  ];

  final List<_FaqItem> _allFaqs = const [
    _FaqItem(
      category: 'Account & Login',
      question: 'How do I create or update my Passwala account?',
      answer:
          'You can set up your profile through our onboarding flow with your mobile number and email. Once backend accounts are active, you can edit your personal details, profile picture, and notification settings directly in the Profile section.',
    ),
    _FaqItem(
      category: 'Account & Login',
      question: 'What should I do if I forget my login credentials?',
      answer:
          'Passwala uses secure phone and OTP verification. In upcoming releases, you will be able to request an instant OTP to log back in without needing a password.',
    ),
    _FaqItem(
      category: 'Shop & Orders',
      question: 'How do I place an order from local stores?',
      answer:
          'Browse categories in the Shop section, view product specifications, and add items to your cart. Once live commerce is enabled, you will be able to review addresses, select delivery slots, and complete checkout.',
    ),
    _FaqItem(
      category: 'Shop & Orders',
      question: 'How will order tracking work?',
      answer:
          'Orders will include a step-by-step timeline covering confirmation, dispatch, and delivery. Currently, order tracking screens provide a visual preview of how status updates will be displayed.',
    ),
    _FaqItem(
      category: 'Services & Bookings',
      question: 'How do I request a local home service?',
      answer:
          'Select your required trade (e.g. Electrician, Plumbing, AC Repair), choose a verified provider profile, pick a preferred date and time slot, and submit the booking request for provider confirmation.',
    ),
    _FaqItem(
      category: 'Services & Bookings',
      question: 'Can I reschedule or cancel a service appointment?',
      answer:
          'Yes, once booking APIs are operational, you will have the ability to reschedule or cancel appointments up to 2 hours before the scheduled time slot without penalty.',
    ),
    _FaqItem(
      category: 'Ride Booking',
      question: 'What ride options does Passwala support?',
      answer:
          'Passwala connects you to Bikes, Autos, and Cabs for affordable urban commutes. The app provides upfront fare previews and estimated travel durations before booking.',
    ),
    _FaqItem(
      category: 'Ride Booking',
      question: 'Are ride drivers verified?',
      answer:
          'Driver partner background checks, vehicle inspections, and compliance verification will be managed prior to launching live rides in your city.',
    ),
    _FaqItem(
      category: 'Community',
      question: 'How do I participate in neighbourhood discussions?',
      answer:
          'Navigate to the Community section to read local notices, create recommendations, ask for nearby help, or join verified neighbourhood topics once live community interaction is available.',
    ),
    _FaqItem(
      category: 'Community',
      question: 'What guidelines govern community posts?',
      answer:
          'Passwala encourages friendly, constructive, and respectful communication. Spam, commercial advertising outside designated channels, and abusive behaviour are strictly prohibited.',
    ),
    _FaqItem(
      category: _eventsCategory,
      question: FeatureFlags.showMovies
          ? 'How do I book tickets for events or movies?'
          : 'How do I book tickets for events?',
      answer: FeatureFlags.showMovies
          ? 'Browse upcoming cultural events, concerts, or movies. View synopsis, schedules, and ticket tiers. Full seat reservation and digital QR passes will be generated after cinema integration.'
          : 'Browse upcoming cultural events and concerts. View details, schedules, and ticket tiers. Digital QR passes will be generated after ticketing integration.',
    ),
    _FaqItem(
      category: _eventsCategory,
      question: 'Are event ticket quantities limited?',
      answer: FeatureFlags.showMovies
          ? 'Real seat availability and live inventory depend on the respective organizers and cinema venues. Availability will be confirmed dynamically upon checkout integration.'
          : 'Real seat availability and live inventory depend on the respective organizers and venues. Availability will be confirmed dynamically upon checkout integration.',
    ),
    _FaqItem(
      category: 'Payments & Refunds',
      question: 'Which payment methods will Passwala support?',
      answer:
          'Passwala will support UPI (Google Pay, PhonePe, Paytm), credit/debit cards, net banking, and Cash on Delivery / Pay on Service where applicable.',
    ),
    _FaqItem(
      category: 'Payments & Refunds',
      question: 'What is the refund turnaround time?',
      answer:
          'For digital transactions, authorized refunds will typically be processed back to the original payment source within 3 to 5 business days subject to banking schedules.',
    ),
    _FaqItem(
      category: 'Safety & Privacy',
      question: 'How does Passwala safeguard personal data?',
      answer:
          'We strictly protect your contact numbers and address details. In active bookings, numbers are masked to ensure your privacy is never compromised.',
    ),
    _FaqItem(
      category: 'Safety & Privacy',
      question: 'What safety measures exist during trips and home visits?',
      answer: FeatureFlags.showRides
          ? 'Future updates will include live trip sharing with trusted contacts, an in-app emergency guide, and verified partner identification codes.'
          : 'Future updates will include an in-app emergency guide and verified partner identification codes.',
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  static const String _eventsCategory = FeatureFlags.showMovies
      ? 'Events & Movies'
      : 'Events';

  static bool _isFaqVisible(_FaqItem item) =>
      (FeatureFlags.showRides || item.category != 'Ride Booking') &&
      (FeatureFlags.showCommunity || item.category != 'Community');

  List<_FaqItem> get _filteredFaqs {
    final query = _searchQuery.trim().toLowerCase();
    return _allFaqs.where(_isFaqVisible).where((item) {
      final matchesCategory =
          _selectedCategory == 'All' ||
          item.category.toLowerCase() == _selectedCategory.toLowerCase();
      final matchesQuery =
          query.isEmpty ||
          item.question.toLowerCase().contains(query) ||
          item.answer.toLowerCase().contains(query) ||
          item.category.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();
  }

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
          'Help & Support',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF171717),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.confirmation_number_outlined,
              color: Color(0xFF6B6B6B),
            ),
            tooltip: 'Support Tickets',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SupportTicketsScreen(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(
              Icons.chat_bubble_outline_rounded,
              color: Color(0xFFFF6B00),
            ),
            tooltip: 'Support Assistant',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const LiveSupportChatScreen(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(
              Icons.headset_mic_outlined,
              color: Color(0xFFFF6B00),
            ),
            tooltip: 'Contact Support',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ContactSupportScreen(),
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFFEDEDED), height: 1),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Header & Search Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(24),
                  bottomRight: Radius.circular(24),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'How can we help you today?',
                    style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF171717),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Find quick answers to common questions or reach out to our team.',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: const Color(0xFF6B6B6B),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Search Bar
                  TextField(
                    controller: _searchController,
                    onChanged: (val) {
                      setState(() {
                        _searchQuery = val;
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Search FAQ, questions, keywords...',
                      hintStyle: GoogleFonts.poppins(
                        color: const Color(0xFFAAAAAA),
                        fontSize: 14,
                      ),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: Color(0xFFFF6B00),
                        size: 22,
                      ),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(
                                Icons.close_rounded,
                                size: 20,
                                color: Color(0xFF888888),
                              ),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {
                                  _searchQuery = '';
                                });
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: const Color(0xFFFAFAFA),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: Color(0xFFEDEDED)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(
                          color: Color(0xFFFF6B00),
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Popular Topic Quick Chips
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'Popular Help Topics',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF171717),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _buildPopularChip('Order Tracking', 'Shop & Orders'),
                  _buildPopularChip(
                    'Service Rescheduling',
                    'Services & Bookings',
                  ),
                  if (FeatureFlags.showRides)
                    _buildPopularChip('Fare Estimates', 'Ride Booking'),
                  _buildPopularChip('Refund Timeline', 'Payments & Refunds'),
                  if (FeatureFlags.showCommunity)
                    _buildPopularChip('Community Guidelines', 'Community'),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Category Filter Selector
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'Browse by Category',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF171717),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: _categories.map((cat) {
                  final name = cat['name'] as String;
                  final icon = cat['icon'] as IconData;
                  final isSelected = _selectedCategory == name;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: FilterChip(
                      selected: isSelected,
                      avatar: Icon(
                        icon,
                        size: 16,
                        color: isSelected
                            ? Colors.white
                            : const Color(0xFFFF6B00),
                      ),
                      label: Text(name),
                      labelStyle: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: isSelected
                            ? Colors.white
                            : const Color(0xFF171717),
                      ),
                      backgroundColor: Colors.white,
                      selectedColor: const Color(0xFFFF6B00),
                      side: BorderSide(
                        color: isSelected
                            ? const Color(0xFFFF6B00)
                            : const Color(0xFFEDEDED),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      onSelected: (selected) {
                        setState(() {
                          _selectedCategory = name;
                        });
                      },
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 24),

            // FAQ Accordion List / Empty State
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Frequently Asked Questions',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF171717),
                    ),
                  ),
                  Text(
                    '${_filteredFaqs.length} answers',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF888888),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            if (_filteredFaqs.isEmpty)
              _buildEmptyFaqState()
            else
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: _filteredFaqs
                      .map((faq) => _buildFaqCard(faq))
                      .toList(),
                ),
              ),

            const SizedBox(height: 24),

            // Contact Support Shortcut Card
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFF1E6), Color(0xFFFFE5D0)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFFFD2B2)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFF6B00),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.support_agent_rounded,
                            color: Colors.white,
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Need more help?',
                                style: GoogleFonts.poppins(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF171717),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Our support team is here to assist you',
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  color: const Color(0xFF666666),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ContactSupportScreen(
                                initialCategory: _selectedCategory != 'All'
                                    ? _selectedCategory
                                    : null,
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.send_rounded, size: 18),
                        label: Text(
                          'Contact Support',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF6B00),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const SupportTicketsScreen(),
                                ),
                              );
                            },
                            icon: const Icon(
                              Icons.confirmation_number_outlined,
                              size: 16,
                            ),
                            label: const Text('My Tickets'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF171717),
                              side: const BorderSide(color: Color(0xFFD4D4D4)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const LiveSupportChatScreen(),
                                ),
                              );
                            },
                            icon: const Icon(
                              Icons.chat_bubble_outline_rounded,
                              size: 16,
                            ),
                            label: const Text('Assistant Chat'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFFFF6B00),
                              side: const BorderSide(color: Color(0xFFFF6B00)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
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

  Widget _buildPopularChip(String label, String category) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, right: 8),
      child: ActionChip(
        backgroundColor: Colors.white,
        side: const BorderSide(color: Color(0xFFEDEDED)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        avatar: const Icon(
          Icons.bolt_rounded,
          size: 16,
          color: Color(0xFFFF6B00),
        ),
        label: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF333333),
          ),
        ),
        onPressed: () {
          setState(() {
            _selectedCategory = category;
            _searchController.text = label;
            _searchQuery = label;
          });
        },
      ),
    );
  }

  Widget _buildFaqCard(_FaqItem faq) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEDEDED)),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(
          dividerColor: Colors.transparent,
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
        ),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          iconColor: const Color(0xFFFF6B00),
          collapsedIconColor: const Color(0xFF888888),
          title: Row(
            children: [
              Expanded(
                child: Text(
                  faq.question,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF171717),
                  ),
                ),
              ),
            ],
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4.0),
            child: Text(
              faq.category,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w500,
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
                faq.answer,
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

  Widget _buildEmptyFaqState() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFEDEDED)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Color(0xFFFFF1E6),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.search_off_rounded,
              size: 36,
              color: Color(0xFFFF6B00),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'No matching help topics found',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF171717),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Try searching with different keywords or contact our support team.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: const Color(0xFF6B6B6B),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () {
              setState(() {
                _searchController.clear();
                _searchQuery = '';
                _selectedCategory = 'All';
              });
            },
            child: Text(
              'Reset Search & Category',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: const Color(0xFFFF6B00),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFEDEDED), width: 1)),
      ),
      child: BottomNavigationBar(
        currentIndex: _currentBottomNavIndex,
        onTap: (index) {
          setState(() {
            _currentBottomNavIndex = index;
          });
          if (index == 0) {
            Navigator.popUntil(context, (route) => route.isFirst);
          }
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFFFF6B00),
        unselectedItemColor: const Color(0xFF9E9E9E),
        selectedLabelStyle: GoogleFonts.poppins(
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: GoogleFonts.poppins(
          fontSize: 11,
          fontWeight: FontWeight.w500,
        ),
        elevation: 0,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.explore_outlined),
            activeIcon: Icon(Icons.explore_rounded),
            label: 'Explore',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today_outlined),
            activeIcon: Icon(Icons.calendar_today_rounded),
            label: 'Bookings',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline_rounded),
            activeIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
