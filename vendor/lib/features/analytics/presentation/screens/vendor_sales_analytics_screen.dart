import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/vendor_category_card.dart';
import '../../../finance/data/models/vendor_transaction.dart';
import '../../../finance/data/vendor_finance_store.dart';
import '../../../orders/data/vendor_order_store.dart';
import '../../../ticket_orders/data/vendor_ticket_order_store.dart';
import '../../../vendor_registration/data/models/vendor_registration_draft.dart';
import '../../data/models/analytics_filter.dart';
import '../widgets/analytics_empty_state.dart';
import '../widgets/analytics_metric_card.dart';
import '../widgets/analytics_time_range_selector.dart';

/// SCREEN 87 – SALES & REVENUE ANALYTICS
/// Comprehensive financial revenue intelligence tracking gross sales, net payouts, and commission fee splits.
class VendorSalesAnalyticsScreen extends StatefulWidget {
  final VendorRegistrationDraft? draft;

  const VendorSalesAnalyticsScreen({super.key, this.draft});

  @override
  State<VendorSalesAnalyticsScreen> createState() =>
      _VendorSalesAnalyticsScreenState();
}

class _VendorSalesAnalyticsScreenState
    extends State<VendorSalesAnalyticsScreen> {
  final VendorFinanceStore _financeStore = VendorFinanceStore.instance;
  AnalyticsTimeRange _selectedRange = AnalyticsTimeRange.thisMonth;

  @override
  Widget build(BuildContext context) {
    final vendorType =
        widget.draft?.vendorType ?? VendorCategoryType.retailShop;
    final hasTransactions = _financeStore.transactions.isNotEmpty;

    final String grossLabel = vendorType == VendorCategoryType.eventOrganizer
        ? 'Gross Ticket Revenue'
        : vendorType == VendorCategoryType.localServices
        ? 'Gross Service Billing'
        : 'Gross Store Sales';

    final String volumeLabel = vendorType == VendorCategoryType.eventOrganizer
        ? 'Passes Sold'
        : vendorType == VendorCategoryType.localServices
        ? 'Appointments Fulfilled'
        : 'Completed Orders';

    final int volumeCount = vendorType == VendorCategoryType.eventOrganizer
        ? VendorTicketOrderStore.instance.totalOrdersCount
        : VendorOrderStore.instance.completedCount;

    // Actual platform fee records from verified transaction ledger
    final platformFeeTransactions = _financeStore.transactions.where(
      (tx) =>
          tx.type == TransactionType.platformFee &&
          tx.status == TransactionStatus.completed,
    );
    final bool hasPlatformFeeRecord = platformFeeTransactions.isNotEmpty;
    final double actualPlatformFee = platformFeeTransactions.fold(
      0.0,
      (acc, tx) => acc + tx.amount,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Sales & Revenue',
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
                // Notice banner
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
                        Icons.account_balance_wallet_outlined,
                        size: 20,
                        color: VendorColors.primaryOrange,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Verified Financial Ledger: Figures reflect actual recorded payments. Missing or unrecorded figures are indicated by "--" to prevent misleading projections.',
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

                const SizedBox(height: 16),

                // Time Range Filter
                AnalyticsTimeRangeSelector(
                  selectedRange: _selectedRange,
                  onRangeChanged: (r) => setState(() => _selectedRange = r),
                ),

                const SizedBox(height: 18),

                // Financial Overview Metrics Grid
                Row(
                  children: [
                    Expanded(
                      child: AnalyticsMetricCard(
                        title: grossLabel,
                        value: hasTransactions
                            ? '₹${_financeStore.totalEarnings.toStringAsFixed(0)}'
                            : '--',
                        subtitle: hasTransactions
                            ? 'Gross revenue'
                            : 'No sales recorded',
                        icon: Icons.currency_rupee_rounded,
                        iconColor: VendorColors.primaryOrange,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AnalyticsMetricCard(
                        title: 'Net Payout Balance',
                        value: hasTransactions
                            ? '₹${_financeStore.availableBalance.toStringAsFixed(0)}'
                            : '--',
                        subtitle: hasTransactions
                            ? 'After fee deduction'
                            : 'Zero balance',
                        icon: Icons.account_balance_rounded,
                        iconColor: const Color(0xFF16A34A),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: AnalyticsMetricCard(
                        title: 'Platform Commission',
                        value: hasPlatformFeeRecord
                            ? '₹${actualPlatformFee.toStringAsFixed(0)}'
                            : '--',
                        subtitle: hasPlatformFeeRecord
                            ? 'Verified fee deductions'
                            : 'Fee schedule unconfigured',
                        icon: Icons.pie_chart_outline_rounded,
                        iconColor: VendorColors.warning,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AnalyticsMetricCard(
                        title: volumeLabel,
                        value: volumeCount > 0 ? volumeCount.toString() : '--',
                        subtitle: 'Transaction count',
                        icon: Icons.receipt_long_outlined,
                        iconColor: const Color(0xFFFF6B00),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Sales Velocity Trend Section
                Text(
                  'Sales Revenue Trend (${_selectedRange.label})',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: VendorColors.primaryText,
                  ),
                ),
                const SizedBox(height: 10),

                if (!hasTransactions) ...[
                  const AnalyticsEmptyState(
                    icon: Icons.trending_up_rounded,
                    title: 'No Sales Trend Available',
                    message:
                        'Detailed revenue trends, daily sales charts, and peak purchasing hours will calculate automatically when verified transactions occur.',
                  ),
                ] else ...[
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: VendorColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Verified Sales Activity',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${_financeStore.transactions.length} verified transaction events recorded.',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: VendorColors.secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 24),

                // Payment Settlement Summary Card
                Text(
                  'Settlement Pipeline',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: VendorColors.primaryText,
                  ),
                ),
                const SizedBox(height: 10),

                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: VendorColors.border),
                  ),
                  child: Column(
                    children: [
                      _buildPipelineRow(
                        label: 'Gross Credited Funds',
                        value: hasTransactions
                            ? '₹${_financeStore.totalEarnings.toStringAsFixed(0)}'
                            : '--',
                        color: VendorColors.primaryText,
                      ),
                      const Divider(
                        height: 20,
                        color: VendorColors.borderSubtle,
                      ),
                      _buildPipelineRow(
                        label: 'Platform Fee & Commission',
                        value: hasPlatformFeeRecord
                            ? '-₹${actualPlatformFee.toStringAsFixed(0)}'
                            : '--',
                        color: VendorColors.warning,
                      ),
                      const Divider(
                        height: 20,
                        color: VendorColors.borderSubtle,
                      ),
                      _buildPipelineRow(
                        label: 'Withdrawn Payouts',
                        value: hasTransactions
                            ? '-₹${_financeStore.paidOutTotal.toStringAsFixed(0)}'
                            : '--',
                        color: const Color(0xFFFF6B00),
                      ),
                      const Divider(
                        height: 20,
                        color: VendorColors.borderSubtle,
                      ),
                      _buildPipelineRow(
                        label: 'Available Settlement Balance',
                        value: hasTransactions
                            ? '₹${_financeStore.availableBalance.toStringAsFixed(0)}'
                            : '--',
                        color: const Color(0xFF16A34A),
                        isBold: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Note: Passwala platform fee schedules are verified and activated upon backend compliance authorization. When no fee rate or deduction transaction is recorded, platform fee displays "--" to prevent premature financial estimations.',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: VendorColors.secondaryText,
                    height: 1.35,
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

  Widget _buildPipelineRow({
    required String label,
    required String value,
    required Color color,
    bool isBold = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
              color: VendorColors.secondaryText,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 13.5,
            fontWeight: isBold ? FontWeight.w800 : FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }
}
