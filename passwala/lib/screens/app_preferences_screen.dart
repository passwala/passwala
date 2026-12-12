import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppPreferencesScreen extends StatefulWidget {
  final String? initialLanguage;
  final String? initialTheme;
  final String? initialLandingPage;

  const AppPreferencesScreen({
    super.key,
    this.initialLanguage,
    this.initialTheme,
    this.initialLandingPage,
  });

  @override
  State<AppPreferencesScreen> createState() => _AppPreferencesScreenState();
}

class _AppPreferencesScreenState extends State<AppPreferencesScreen> {
  late String _selectedLanguage;
  late String _selectedTheme;
  late String _selectedLandingPage;
  bool _productUpdatesEnabled = true;
  bool _personalizationEnabled = true;

  final List<Map<String, String>> _languages = [
    {'code': 'en', 'name': 'English', 'native': 'English'},
    {'code': 'gu', 'name': 'Gujarati', 'native': 'ગુજરાતી'},
    {'code': 'hi', 'name': 'Hindi', 'native': 'हिन्दी'},
  ];

  final List<Map<String, dynamic>> _themes = [
    {
      'id': 'system',
      'label': 'System Default',
      'icon': Icons.brightness_auto_rounded,
    },
    {'id': 'light', 'label': 'Light Mode', 'icon': Icons.light_mode_outlined},
    {'id': 'dark', 'label': 'Dark Mode', 'icon': Icons.dark_mode_outlined},
  ];

  final List<String> _landingPages = ['Home', 'Explore', 'Bookings', 'Profile'];

  @override
  void initState() {
    super.initState();
    _selectedLanguage = widget.initialLanguage ?? 'English';
    _selectedTheme = widget.initialTheme ?? 'System Default';
    _selectedLandingPage = widget.initialLandingPage ?? 'Home';
  }

  void _confirmClearPreferences() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Reset All Preferences?',
          style: GoogleFonts.poppins(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF171717),
          ),
        ),
        content: Text(
          'This will restore language, theme, and landing page settings to their default values.',
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: const Color(0xFF666666),
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF6B6B6B),
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              setState(() {
                _selectedLanguage = 'English';
                _selectedTheme = 'System Default';
                _selectedLandingPage = 'Home';
                _productUpdatesEnabled = true;
                _personalizationEnabled = true;
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Preferences reset to defaults in preview.',
                    style: GoogleFonts.poppins(fontSize: 12.5),
                  ),
                  backgroundColor: const Color(0xFF171717),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF6B00),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              'Reset',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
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
          'App Preferences',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF171717),
          ),
        ),
        actions: [
          TextButton(
            onPressed: _confirmClearPreferences,
            child: Text(
              'Reset',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: const Color(0xFFFF6B00),
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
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
              // Notice Banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1E6),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFFFD8BF)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      color: Color(0xFFFF6B00),
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Preferences are currently stored in frontend memory only and will not persist after the application restarts.',
                        style: GoogleFonts.poppins(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          height: 1.4,
                          color: const Color(0xFF171717),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // A. Language Preferences
              Text(
                'Language Preference',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF171717),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Selecting a language records your preference in frontend state. Full multilingual translation is in development.',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: const Color(0xFF6B6B6B),
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 12),

              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFEDEDED)),
                ),
                child: Column(
                  children: List.generate(_languages.length, (idx) {
                    final lang = _languages[idx];
                    final name = lang['name']!;
                    final nativeName = lang['native']!;
                    final isSelected = _selectedLanguage == name;

                    return Column(
                      children: [
                        ListTile(
                          onTap: () {
                            setState(() => _selectedLanguage = name);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Language preference set to $name ($nativeName) in preview.',
                                  style: GoogleFonts.poppins(fontSize: 12.5),
                                ),
                                duration: const Duration(seconds: 1),
                                backgroundColor: const Color(0xFF171717),
                              ),
                            );
                          },
                          leading: Container(
                            width: 36,
                            height: 36,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFFFFF1E6)
                                  : const Color(0xFFF7F7F7),
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              lang['code']!.toUpperCase(),
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: isSelected
                                    ? const Color(0xFFFF6B00)
                                    : const Color(0xFF6B6B6B),
                              ),
                            ),
                          ),
                          title: Text(
                            name,
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: const Color(0xFF171717),
                            ),
                          ),
                          subtitle: Text(
                            nativeName,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: const Color(0xFF888888),
                            ),
                          ),
                          trailing: Icon(
                            isSelected
                                ? Icons.radio_button_checked_rounded
                                : Icons.radio_button_off_rounded,
                            color: isSelected
                                ? const Color(0xFFFF6B00)
                                : const Color(0xFFCCCCCC),
                            size: 20,
                          ),
                        ),
                        if (idx < _languages.length - 1)
                          const Divider(
                            height: 1,
                            indent: 56,
                            color: Color(0xFFEDEDED),
                          ),
                      ],
                    );
                  }),
                ),
              ),

              const SizedBox(height: 24),

              // B. Theme Preferences
              Text(
                'Theme Preference',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF171717),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Theme preference is recorded in frontend preview. System-wide dark mode will be activated in upcoming app updates.',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: const Color(0xFF6B6B6B),
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 12),

              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFEDEDED)),
                ),
                child: Column(
                  children: List.generate(_themes.length, (idx) {
                    final item = _themes[idx];
                    final label = item['label'] as String;
                    final icon = item['icon'] as IconData;
                    final isSelected = _selectedTheme == label;

                    return Column(
                      children: [
                        ListTile(
                          onTap: () {
                            setState(() => _selectedTheme = label);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Theme preference set to $label in preview.',
                                  style: GoogleFonts.poppins(fontSize: 12.5),
                                ),
                                duration: const Duration(seconds: 1),
                                backgroundColor: const Color(0xFF171717),
                              ),
                            );
                          },
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFFFFF1E6)
                                  : const Color(0xFFF7F7F7),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              icon,
                              size: 18,
                              color: isSelected
                                  ? const Color(0xFFFF6B00)
                                  : const Color(0xFF6B6B6B),
                            ),
                          ),
                          title: Text(
                            label,
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: const Color(0xFF171717),
                            ),
                          ),
                          trailing: Icon(
                            isSelected
                                ? Icons.radio_button_checked_rounded
                                : Icons.radio_button_off_rounded,
                            color: isSelected
                                ? const Color(0xFFFF6B00)
                                : const Color(0xFFCCCCCC),
                            size: 20,
                          ),
                        ),
                        if (idx < _themes.length - 1)
                          const Divider(
                            height: 1,
                            indent: 56,
                            color: Color(0xFFEDEDED),
                          ),
                      ],
                    );
                  }),
                ),
              ),

              const SizedBox(height: 24),

              // C. General Preferences
              Text(
                'General Experience',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF171717),
                ),
              ),
              const SizedBox(height: 12),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFEDEDED)),
                ),
                child: Column(
                  children: [
                    // Default Landing Page Selector
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Default Landing Tab',
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF171717),
                                ),
                              ),
                              Text(
                                'Preferred tab when opening the app',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: const Color(0xFF6B6B6B),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFAFAFA),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFEDEDED)),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _selectedLandingPage,
                              icon: const Icon(
                                Icons.arrow_drop_down_rounded,
                                color: Color(0xFFFF6B00),
                              ),
                              items: _landingPages.map((page) {
                                return DropdownMenuItem<String>(
                                  value: page,
                                  child: Text(
                                    page,
                                    style: GoogleFonts.poppins(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF171717),
                                    ),
                                  ),
                                );
                              }).toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() => _selectedLandingPage = val);
                                }
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24, color: Color(0xFFEDEDED)),

                    // Product Updates Toggle
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Product & Feature Updates',
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF171717),
                                ),
                              ),
                              Text(
                                'Receive in-app previews of newly launched features',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: const Color(0xFF6B6B6B),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch.adaptive(
                          value: _productUpdatesEnabled,
                          activeTrackColor: const Color(0xFFFF6B00),
                          onChanged: (val) =>
                              setState(() => _productUpdatesEnabled = val),
                        ),
                      ],
                    ),
                    const Divider(height: 24, color: Color(0xFFEDEDED)),

                    // Personalization Preference
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Personalized Suggestions',
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF171717),
                                ),
                              ),
                              Text(
                                'Tailor categories and nearby suggestions to your usage',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: const Color(0xFF6B6B6B),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch.adaptive(
                          value: _personalizationEnabled,
                          activeTrackColor: const Color(0xFFFF6B00),
                          onChanged: (val) =>
                              setState(() => _personalizationEnabled = val),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // Save Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Preferences updated in frontend session.',
                          style: GoogleFonts.poppins(fontSize: 12.5),
                        ),
                        backgroundColor: const Color(0xFF171717),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF6B00),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Save Preferences',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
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
}
