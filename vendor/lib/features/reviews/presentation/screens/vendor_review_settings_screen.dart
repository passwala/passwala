import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../data/models/vendor_review_preferences.dart';
import '../../data/vendor_review_store.dart';

/// SCREEN 80 – REVIEW MANAGEMENT PREFERENCES
/// Settings and policy guidelines governing review visibility, response workflows, and fair rating ethics.
class VendorReviewSettingsScreen extends StatefulWidget {
  const VendorReviewSettingsScreen({super.key});

  @override
  State<VendorReviewSettingsScreen> createState() =>
      _VendorReviewSettingsScreenState();
}

class _VendorReviewSettingsScreenState
    extends State<VendorReviewSettingsScreen> {
  final VendorReviewStore _store = VendorReviewStore.instance;

  late bool _allowCustomerReviews;
  late bool _notifyOnNewReview;
  late bool _notifyOnNegativeReview;
  late bool _displayOnStorefront;
  late String _sortReviewsBy;
  late bool _autoReplyGreeting;
  late TextEditingController _defaultTemplateController;

  static const List<String> _sortOptions = [
    'Newest First',
    'Highest Rated',
    'Lowest Rated',
    'Most Helpful',
  ];

  @override
  void initState() {
    super.initState();
    final p = _store.preferences;
    _allowCustomerReviews = p.allowCustomerReviews;
    _notifyOnNewReview = p.notifyOnNewReview;
    _notifyOnNegativeReview = p.notifyOnNegativeReview;
    _displayOnStorefront = p.displayReviewsOnStorefront;
    _sortReviewsBy = p.sortReviewsBy;
    _autoReplyGreeting = p.autoReplyGreeting;
    _defaultTemplateController = TextEditingController(
      text: p.defaultReplyTemplate,
    );
  }

  @override
  void dispose() {
    _defaultTemplateController.dispose();
    super.dispose();
  }

  void _savePreferences() {
    final updated = VendorReviewPreferences(
      allowCustomerReviews: _allowCustomerReviews,
      notifyOnNewReview: _notifyOnNewReview,
      notifyOnNegativeReview: _notifyOnNegativeReview,
      displayReviewsOnStorefront: _displayOnStorefront,
      sortReviewsBy: _sortReviewsBy,
      autoReplyGreeting: _autoReplyGreeting,
      defaultReplyTemplate: _defaultTemplateController.text.trim(),
    );

    _store.updatePreferences(updated);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Review preferences saved.'),
        backgroundColor: VendorColors.success,
      ),
    );

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Review Preferences',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 18),
        ),
      ),
      body: AppBackground(
        showAmbientGlow: false,
        child: ResponsiveLayout(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Disclaimer Banner
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: VendorColors.lightOrange,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: VendorColors.primaryOrange.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.settings_suggest_outlined,
                        size: 20,
                        color: VendorColors.primaryOrange,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Choose how you handle reviews.',
                          style: GoogleFonts.poppins(
                            fontSize: 11.5,
                            color: VendorColors.primaryText,
                            height: 1.35,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // Storefront Visibility Section
                _buildSectionHeader('Storefront Review Visibility'),
                const SizedBox(height: 8),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: VendorColors.border),
                  ),
                  child: Column(
                    children: [
                      SwitchListTile.adaptive(
                        title: Text(
                          'Accept Customer Reviews',
                          style: GoogleFonts.poppins(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: VendorColors.primaryText,
                          ),
                        ),
                        subtitle: Text(
                          'Allow verified patrons to leave star ratings and feedback.',
                          style: GoogleFonts.poppins(
                            fontSize: 11.5,
                            color: VendorColors.secondaryText,
                          ),
                        ),
                        value: _allowCustomerReviews,
                        activeTrackColor: VendorColors.primaryOrange,
                        onChanged: (val) =>
                            setState(() => _allowCustomerReviews = val),
                      ),
                      const Divider(
                        height: 1,
                        color: VendorColors.borderSubtle,
                      ),
                      SwitchListTile.adaptive(
                        title: Text(
                          'Display Reviews on Public Profile',
                          style: GoogleFonts.poppins(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: VendorColors.primaryText,
                          ),
                        ),
                        subtitle: Text(
                          'Show customer rating averages on your Passwala storefront.',
                          style: GoogleFonts.poppins(
                            fontSize: 11.5,
                            color: VendorColors.secondaryText,
                          ),
                        ),
                        value: _displayOnStorefront,
                        activeTrackColor: VendorColors.primaryOrange,
                        onChanged: (val) =>
                            setState(() => _displayOnStorefront = val),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Notifications Preference (Local UI Preview)
                _buildSectionHeader('Notification Preferences'),
                const SizedBox(height: 8),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: VendorColors.border),
                  ),
                  child: Column(
                    children: [
                      SwitchListTile.adaptive(
                        title: Text(
                          'Notify on New Review',
                          style: GoogleFonts.poppins(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: VendorColors.primaryText,
                          ),
                        ),
                        subtitle: Text(
                          'Receive instant alert when a customer leaves new feedback.',
                          style: GoogleFonts.poppins(
                            fontSize: 11.5,
                            color: VendorColors.secondaryText,
                          ),
                        ),
                        value: _notifyOnNewReview,
                        activeTrackColor: VendorColors.primaryOrange,
                        onChanged: (val) =>
                            setState(() => _notifyOnNewReview = val),
                      ),
                      const Divider(
                        height: 1,
                        color: VendorColors.borderSubtle,
                      ),
                      SwitchListTile.adaptive(
                        title: Text(
                          'Priority Alert for Negative Reviews',
                          style: GoogleFonts.poppins(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: VendorColors.primaryText,
                          ),
                        ),
                        subtitle: Text(
                          'Highlight reviews with 1 or 2 stars for swift resolution.',
                          style: GoogleFonts.poppins(
                            fontSize: 11.5,
                            color: VendorColors.secondaryText,
                          ),
                        ),
                        value: _notifyOnNegativeReview,
                        activeTrackColor: VendorColors.primaryOrange,
                        onChanged: (val) =>
                            setState(() => _notifyOnNegativeReview = val),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Display & Sorting
                _buildSectionHeader('Default Review Sorting'),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: VendorColors.border),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _sortReviewsBy,
                      isExpanded: true,
                      icon: const Icon(
                        Icons.arrow_drop_down_rounded,
                        color: VendorColors.secondaryText,
                      ),
                      items: _sortOptions.map((opt) {
                        return DropdownMenuItem<String>(
                          value: opt,
                          child: Text(
                            opt,
                            style: GoogleFonts.poppins(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: VendorColors.primaryText,
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _sortReviewsBy = val);
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Reply Automation & Template
                _buildSectionHeader('Vendor Reply Draft Template'),
                const SizedBox(height: 8),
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
                      Text(
                        'Saved Default Greeting',
                        style: GoogleFonts.poppins(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: VendorColors.primaryText,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _defaultTemplateController,
                        maxLines: 3,
                        style: GoogleFonts.poppins(fontSize: 13),
                        decoration: InputDecoration(
                          hintText:
                              'e.g., "Thank you for visiting us! We appreciate your feedback and hope to serve you again soon."',
                          hintStyle: GoogleFonts.poppins(
                            fontSize: 12.5,
                            color: VendorColors.tertiaryText,
                          ),
                          filled: true,
                          fillColor: VendorColors.surfaceSubtle,
                          contentPadding: const EdgeInsets.all(12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: VendorColors.borderSubtle,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: VendorColors.borderSubtle,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                // Fairness and Policy Guidelines Card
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
                        children: [
                          const Icon(
                            Icons.gavel_rounded,
                            size: 18,
                            color: VendorColors.primaryOrange,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Passwala Authenticity & Anti-Bias Policy',
                            style: GoogleFonts.poppins(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: VendorColors.primaryText,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '• Vendors cannot delete, suppress, or modify honest negative customer reviews.\n'
                        '• Self-reviewing or soliciting synthetic/paid ratings is strictly prohibited and subject to account suspension.\n'
                        '• Suspected fraudulent, defamatory, or abusive reviews can be reported to Passwala Trust & Safety.',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: VendorColors.secondaryText,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 26),

                // Save Preferences CTA
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _savePreferences,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: VendorColors.primaryOrange,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      'Save Preferences',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 36),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w800,
        color: VendorColors.primaryText,
      ),
    );
  }
}
