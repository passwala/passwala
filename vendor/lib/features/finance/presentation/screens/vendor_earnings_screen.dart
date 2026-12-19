import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import '../../../../core/widgets/app_text_scale.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/state/vendor_sync.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../vendor_registration/data/models/vendor_registration_draft.dart';
import '../../data/vendor_finance_store.dart';
import '../widgets/vendor_withdraw_sheet.dart';
import 'vendor_payout_methods_screen.dart';
import 'vendor_transactions_screen.dart';

/// SCREEN 67 – EARNINGS OVERVIEW
/// Executive financial summary tracking verified earnings, settlement balances, and payout pipelines.
class VendorEarningsScreen extends StatefulWidget {
  final VendorRegistrationDraft? draft;

  const VendorEarningsScreen({super.key, this.draft});

  @override
  State<VendorEarningsScreen> createState() => _VendorEarningsScreenState();
}

class _VendorEarningsScreenState extends State<VendorEarningsScreen> {
  int _selectedFilterIndex = 3; // Default to 'All Time'
  static const List<String> _dateFilters = [
    '7 Days',
    '30 Days',
    '90 Days',
    'All Time',
  ];

  @override
  void initState() {
    super.initState();
    VendorSync.instance.addListener(_changed);
    // Fresh earnings every time this screen opens.
    VendorSync.instance.reloadWallet();
  }

  @override
  void dispose() {
    VendorSync.instance.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final financeStore = VendorFinanceStore.instance;
    final hasData = financeStore.hasTransactions;

    final totalEarnings = financeStore.totalEarnings;
    final availableBalance = financeStore.availableBalance;
    final pendingSettlement = financeStore.pendingSettlement;
    final paidOutTotal = financeStore.paidOutTotal;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Earnings & Payouts',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.receipt_long_rounded, size: 22),
            tooltip: 'Transaction Log',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const VendorTransactionsScreen(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.account_balance_outlined, size: 22),
            tooltip: 'Payout Setup',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const VendorPayoutMethodsScreen(),
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: AppBackground(
        showAmbientGlow: false,
        child: ResponsiveLayout(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Honest Local Preview Banner
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: VendorColors.surfaceSubtle,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: VendorColors.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        size: 18,
                        color: VendorColors.secondaryText,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Payments start once your account is approved.',
                          style: GoogleFonts.poppins(
                            fontSize: 11.5,
                            color: VendorColors.secondaryText,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Date Filter Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _dateFilters.asMap().entries.map((entry) {
                      final isSelected = _selectedFilterIndex == entry.key;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(entry.value),
                          selected: isSelected,
                          selectedColor: VendorColors.lightOrange,
                          backgroundColor: Colors.white,
                          side: BorderSide(
                            color: isSelected
                                ? VendorColors.primaryOrange
                                : VendorColors.border,
                          ),
                          labelStyle: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isSelected
                                ? VendorColors.primaryOrange
                                : VendorColors.secondaryText,
                          ),
                          onSelected: (val) {
                            if (val) {
                              setState(() => _selectedFilterIndex = entry.key);
                            }
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),

                const SizedBox(height: 16),

                // Main Balance Card (Available for Payout)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              'Available Balance',
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF94A3B8),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              hasData ? 'Active' : 'Unfunded',
                              style: GoogleFonts.poppins(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        hasData
                            ? '₹${availableBalance.toStringAsFixed(2)}'
                            : '₹0.00',
                        style: GoogleFonts.poppins(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        hasData
                            ? 'Ready for automatic payout transfer'
                            : 'No customer sales or bookings recorded yet',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: const Color(0xFF94A3B8),
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: availableBalance >= financeStore.minPayout
                              ? () => showWithdrawSheet(context)
                              : null,
                          icon: const Icon(Icons.north_east_rounded, size: 16),
                          label: Text(
                            availableBalance >= financeStore.minPayout
                                ? 'Withdraw to UPI'
                                : 'Withdraw (from ₹${financeStore.minPayout.toStringAsFixed(0)})',
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF059669),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 11),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const VendorPayoutMethodsScreen(),
                                  ),
                                );
                              },
                              icon: const Icon(
                                Icons.account_balance_outlined,
                                size: 16,
                              ),
                              label: const Text('Payout Settings'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: VendorColors.primaryOrange,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const VendorTransactionsScreen(),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.history_rounded, size: 16),
                              label: const Text('View Ledger'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: const BorderSide(
                                  color: Color(0xFF475569),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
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

                const SizedBox(height: 16),

                // Financial Overview 3-Tile Grid
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  mainAxisExtent: tileHeight(context, 104),
                  children: [
                    _buildMetricCard(
                      title: 'Total Gross Earnings',
                      amount: hasData
                          ? '₹${totalEarnings.toStringAsFixed(2)}'
                          : '₹0.00',
                      subtitle: 'Cumulative order income',
                      icon: Icons.trending_up_rounded,
                      color: const Color(0xFF059669),
                    ),
                    _buildMetricCard(
                      title: 'Pending Settlement',
                      amount: hasData
                          ? '₹${pendingSettlement.toStringAsFixed(2)}'
                          : '₹0.00',
                      subtitle: 'In clearance pipeline',
                      icon: Icons.hourglass_top_rounded,
                      color: const Color(0xFFD97706),
                    ),
                    _buildMetricCard(
                      title: 'Total Paid Out',
                      amount: hasData
                          ? '₹${paidOutTotal.toStringAsFixed(2)}'
                          : '₹0.00',
                      subtitle: 'Transferred to bank',
                      icon: Icons.check_circle_outline_rounded,
                      color: const Color(0xFFFF6B00),
                    ),
                    _buildMetricCard(
                      title: 'Platform Commission',
                      amount: hasData ? '₹0.00' : '--',
                      subtitle: 'Standard partner share',
                      icon: Icons.percent_rounded,
                      color: const Color(0xFF6B7280),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Revenue Trend Section
                Text(
                  'Revenue Trend',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: VendorColors.primaryText,
                  ),
                ),
                const SizedBox(height: 8),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 28,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: VendorColors.border),
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: VendorColors.lightOrange,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.insights_rounded,
                          size: 28,
                          color: VendorColors.primaryOrange,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'No Earning Trends Available',
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: VendorColors.primaryText,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Revenue performance charts will generate automatically once verified customer transactions occur.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: VendorColors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Category-specific Breakdown Card
                Text(
                  'Business Channel Breakdown',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: VendorColors.primaryText,
                  ),
                ),
                const SizedBox(height: 8),

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: VendorColors.border),
                  ),
                  child: Column(
                    children: [
                      _buildChannelRow(
                        title: 'Retail Shop & Catalog Orders',
                        icon: Icons.storefront_outlined,
                        amount: hasData ? '₹0.00' : '₹0.00',
                        status: 'Zero active orders',
                      ),
                      const Divider(
                        height: 20,
                        color: VendorColors.borderSubtle,
                      ),
                      _buildChannelRow(
                        title: 'Home & Local Service Jobs',
                        icon: Icons.handyman_outlined,
                        amount: hasData ? '₹0.00' : '₹0.00',
                        status: 'Zero completed visits',
                      ),
                      const Divider(
                        height: 20,
                        color: VendorColors.borderSubtle,
                      ),
                      _buildChannelRow(
                        title: 'Event Ticket Sales & Gate Passes',
                        icon: Icons.festival_outlined,
                        amount: hasData ? '₹0.00' : '₹0.00',
                        status: 'Zero tickets sold',
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String amount,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: VendorColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: VendorColors.secondaryText,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 13, color: color),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            amount,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: VendorColors.primaryText,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 10,
              color: VendorColors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChannelRow({
    required String title,
    required IconData icon,
    required String amount,
    required String status,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: VendorColors.surfaceSubtle,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: VendorColors.border),
          ),
          child: Icon(icon, size: 18, color: VendorColors.primaryOrange),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: VendorColors.primaryText,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                status,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: VendorColors.secondaryText,
                ),
              ),
            ],
          ),
        ),
        Text(
          amount,
          style: GoogleFonts.poppins(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: VendorColors.primaryText,
          ),
        ),
      ],
    );
  }
}
