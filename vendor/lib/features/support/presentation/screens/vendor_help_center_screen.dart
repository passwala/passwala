import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../data/models/faq_item.dart';
import '../../data/models/vendor_support_ticket.dart';
import '../../data/vendor_support_store.dart';
import '../widgets/faq_expandable_card.dart';
import 'vendor_create_support_request_screen.dart';
import 'vendor_support_request_details_screen.dart';

/// SCREEN 96 – VENDOR HELP CENTER
/// Searchable FAQ repository covering the 8 core merchant topics with quick link to support requests.
class VendorHelpCenterScreen extends StatefulWidget {
  const VendorHelpCenterScreen({super.key});

  @override
  State<VendorHelpCenterScreen> createState() => _VendorHelpCenterScreenState();
}

class _VendorHelpCenterScreenState extends State<VendorHelpCenterScreen> {
  final VendorSupportStore _supportStore = VendorSupportStore.instance;

  String _searchQuery = '';
  FaqCategory? _selectedCategory;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _supportStore.addListener(_onStoreChanged);
  }

  @override
  void dispose() {
    _supportStore.removeListener(_onStoreChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onStoreChanged() {
    if (mounted) setState(() {});
  }

  List<FaqItem> get _filteredFaqs {
    return _supportStore.faqs.where((faq) {
      if (_selectedCategory != null && faq.category != _selectedCategory) {
        return false;
      }
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final matchesQuestion = faq.question.toLowerCase().contains(query);
        final matchesAnswer = faq.answer.toLowerCase().contains(query);
        final matchesCategory = faq.category.label.toLowerCase().contains(
          query,
        );
        return matchesQuestion || matchesAnswer || matchesCategory;
      }
      return true;
    }).toList();
  }

  void _showMyRequestsModal() {
    final tickets = _supportStore.tickets;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.7,
          ),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: VendorColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      'My Support Requests',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: VendorColors.primaryText,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: VendorColors.lightOrange,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${tickets.length} Local Drafts',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: VendorColors.primaryOrange,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Your support requests.',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: VendorColors.secondaryText,
                ),
              ),
              const SizedBox(height: 16),
              const Divider(height: 1, color: VendorColors.border),
              const SizedBox(height: 12),
              Expanded(
                child: tickets.isEmpty
                    ? Center(
                        child: Text(
                          'No support requests submitted yet.\nTap "Create Support Request" below to log an inquiry.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: VendorColors.secondaryText,
                            height: 1.4,
                          ),
                        ),
                      )
                    : ListView.builder(
                        itemCount: tickets.length,
                        itemBuilder: (context, index) {
                          final ticket = tickets[index];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: VendorColors.border),
                            ),
                            child: ListTile(
                              onTap: () {
                                Navigator.of(ctx).pop();
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        VendorSupportRequestDetailsScreen(
                                          ticketId: ticket.id,
                                        ),
                                  ),
                                );
                              },
                              leading: Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: ticket.status.backgroundColor,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  ticket.status.icon,
                                  size: 18,
                                  color: ticket.status.color,
                                ),
                              ),
                              title: Text(
                                ticket.subject,
                                style: GoogleFonts.poppins(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: VendorColors.primaryText,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: Text(
                                '${ticket.ticketNumber} • ${ticket.category.label}',
                                style: GoogleFonts.poppins(
                                  fontSize: 11.5,
                                  color: VendorColors.secondaryText,
                                ),
                              ),
                              trailing: const Icon(
                                Icons.chevron_right_rounded,
                                size: 18,
                                color: VendorColors.secondaryText,
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final faqs = _filteredFaqs;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Help Center',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: VendorColors.primaryText,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: VendorColors.primaryText),
        actions: [
          IconButton(
            icon: Badge(
              isLabelVisible: _supportStore.totalTicketsCount > 0,
              label: Text('${_supportStore.totalTicketsCount}'),
              child: const Icon(
                Icons.inbox_outlined,
                color: VendorColors.primaryOrange,
              ),
            ),
            tooltip: 'My Requests',
            onPressed: _showMyRequestsModal,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: AppBackground(
        showAmbientGlow: false,
        child: ResponsiveLayout(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              // Search & Header
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
                child: Column(
                  children: [
                    TextField(
                      controller: _searchController,
                      onChanged: (val) =>
                          setState(() => _searchQuery = val.trim()),
                      decoration: InputDecoration(
                        hintText: 'Search merchant guides & FAQs...',
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          size: 20,
                          color: VendorColors.secondaryText,
                        ),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear_rounded, size: 18),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _searchQuery = '');
                                },
                              )
                            : null,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: VendorColors.border,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: VendorColors.border,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: VendorColors.primaryOrange,
                            width: 1.5,
                          ),
                        ),
                      ),
                      style: GoogleFonts.poppins(fontSize: 13.5),
                    ),
                    const SizedBox(height: 10),

                    // Category Filter Chips
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildFilterChip(
                            'All Topics (${_supportStore.faqs.length})',
                            null,
                          ),
                          ...FaqCategory.values.map((cat) {
                            final count = _supportStore.faqs
                                .where((f) => f.category == cat)
                                .length;
                            return _buildFilterChip(
                              '${cat.label} ($count)',
                              cat,
                            );
                          }),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Quick Action Card for Support Request
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 6,
                ),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: VendorColors.lightOrange,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: VendorColors.primaryOrange.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.contact_support_outlined,
                          size: 20,
                          color: VendorColors.primaryOrange,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Can\'t find what you need?',
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: VendorColors.primaryText,
                              ),
                            ),
                            Text(
                              'Log a support inquiry to reach merchant desk',
                              style: GoogleFonts.poppins(
                                fontSize: 11.5,
                                color: VendorColors.secondaryText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) =>
                                  const VendorCreateSupportRequestScreen(),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: VendorColors.primaryOrange,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          minimumSize: Size.zero,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text(
                          'Contact',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 8),

              // FAQs List
              Expanded(
                child: faqs.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.search_off_rounded,
                                size: 40,
                                color: VendorColors.secondaryText,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'No matching topics found',
                                style: GoogleFonts.poppins(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: VendorColors.primaryText,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Try another keyword or select a different category.',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: VendorColors.secondaryText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
                        itemCount: faqs.length,
                        itemBuilder: (context, index) {
                          return FaqExpandableCard(faq: faqs[index]);
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, FaqCategory? cat) {
    final isSelected = _selectedCategory == cat;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 11.5,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? Colors.white : VendorColors.primaryText,
          ),
        ),
        selected: isSelected,
        selectedColor: VendorColors.primaryOrange,
        backgroundColor: Colors.white,
        showCheckmark: false,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: isSelected
                ? VendorColors.primaryOrange
                : VendorColors.border,
          ),
        ),
        onSelected: (_) {
          setState(() {
            _selectedCategory = isSelected ? null : cat;
          });
        },
      ),
    );
  }
}
