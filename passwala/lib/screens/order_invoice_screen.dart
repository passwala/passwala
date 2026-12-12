import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../models/order_invoice_model.dart';

/// Passwala – Screen 109: Order Details & Tax Invoice
///
/// Verified purchase breakdown, merchant receipt, and tax invoice preview.
///
/// STRICT FINANCIAL ACCURACY & INTEGRITY RULES:
/// - Never invents dummy order IDs, fake GST numbers, or synthetic discounts.
/// - Calculates totals only from verified, genuine numbers.
/// - Displays an honest empty state if accessed without genuine order data.
/// - Print and download controls are safe preview notices only.
class OrderInvoiceScreen extends StatelessWidget {
  final OrderInvoiceModel? invoice;

  const OrderInvoiceScreen({super.key, this.invoice});

  void _handlePrintPreview(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Invoice print preview: Official printable PDF generation will activate after verified merchant billing integration.',
          style: GoogleFonts.poppins(fontSize: 12),
        ),
        backgroundColor: const Color(0xFF171717),
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _handleDownloadPreview(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Invoice download preview: Digital invoice receipts will be downloadable once cloud invoice archiving is connected.',
          style: GoogleFonts.poppins(fontSize: 12),
        ),
        backgroundColor: const Color(0xFF171717),
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 600;
    final hasGenuine = invoice != null && invoice!.hasGenuineOrder;

    final content = Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF171717)),
          onPressed: () => Navigator.pop(context),
          tooltip: 'Back',
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Order Details',
              style: GoogleFonts.poppins(
                color: const Color(0xFF171717),
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              'Order Details & Tax Invoice',
              style: GoogleFonts.poppins(
                color: const Color(0xFF6B6B6B),
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        actions: [
          if (hasGenuine) ...[
            IconButton(
              icon: const Icon(Icons.print_outlined, color: Color(0xFF171717)),
              tooltip: 'Print Invoice Preview',
              onPressed: () => _handlePrintPreview(context),
            ),
            IconButton(
              icon: const Icon(
                Icons.download_outlined,
                color: Color(0xFF171717),
              ),
              tooltip: 'Download Invoice Preview',
              onPressed: () => _handleDownloadPreview(context),
            ),
          ],
        ],
      ),
      body: hasGenuine
          ? _buildInvoiceContent(context)
          : _buildEmptyState(context),
    );

    if (isDesktop) {
      return Scaffold(
        backgroundColor: const Color(0xFFEDEDED),
        body: Center(
          child: Container(
            width: 410,
            height: 870,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(38),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: content,
          ),
        ),
      );
    }

    return content;
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFEDEDED)),
              ),
              child: const Icon(
                Icons.receipt_outlined,
                size: 52,
                color: Color(0xFF9E9E9E),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'No Verified Order Selected',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF171717),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Passwala strictly adheres to financial integrity rules. We do not generate fictitious order IDs, simulated invoice lines, or fake GST registration records. Once an authentic order is placed and confirmed by a partner shop on the live platform, its itemized receipt and tax invoice will appear here.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: const Color(0xFF6B6B6B),
                height: 1.45,
              ),
            ),
            const SizedBox(height: 24),
            OutlinedButton(
              onPressed: () => Navigator.pop(context),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                'Return to Previous Screen',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInvoiceContent(BuildContext context) {
    final inv = invoice!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Order Header Banner
          Container(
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
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Order #${inv.orderReference}',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF171717),
                      ),
                    ),
                    if (inv.paymentStatus != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFECFDF5),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          inv.paymentStatus!,
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF047857),
                          ),
                        ),
                      ),
                  ],
                ),
                if (inv.orderDate != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Date: ${_formatDate(inv.orderDate!)}',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: const Color(0xFF6B6B6B),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Merchant & Tax Information
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFEDEDED)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Merchant Details',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF171717),
                  ),
                ),
                const SizedBox(height: 8),
                if (inv.shopName != null)
                  Text(
                    inv.shopName!,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                if (inv.shopAddress != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    inv.shopAddress!,
                    style: GoogleFonts.poppins(
                      fontSize: 11.5,
                      color: const Color(0xFF6B6B6B),
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                if (inv.shopGstin != null && inv.shopGstin!.isNotEmpty)
                  Text(
                    'GSTIN: ${inv.shopGstin}',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF525252),
                    ),
                  )
                else
                  Text(
                    'Tax details will appear after verified merchant and tax integration.',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontStyle: FontStyle.italic,
                      color: const Color(0xFF9E9E9E),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Itemized Products Table
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFEDEDED)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Items Purchased (${inv.items.length})',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF171717),
                  ),
                ),
                const SizedBox(height: 12),
                ...inv.items.map((item) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F5F5),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            '${item.quantity}x',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF525252),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.productName,
                                style: GoogleFonts.poppins(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                '₹${item.unitPrice.toStringAsFixed(item.unitPrice.truncateToDouble() == item.unitPrice ? 0 : 2)} each',
                                style: GoogleFonts.poppins(
                                  fontSize: 10.5,
                                  color: const Color(0xFF9E9E9E),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '₹${item.totalPrice.toStringAsFixed(item.totalPrice.truncateToDouble() == item.totalPrice ? 0 : 2)}',
                          style: GoogleFonts.poppins(
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                const Divider(height: 20, color: Color(0xFFF5F5F5)),

                // Financial Breakdown
                if (inv.subtotal != null)
                  _buildFinancialRow(
                    'Item Subtotal',
                    '₹${inv.subtotal!.toStringAsFixed(inv.subtotal!.truncateToDouble() == inv.subtotal ? 0 : 2)}',
                  ),
                if (inv.deliveryCharge != null)
                  _buildFinancialRow(
                    'Delivery Charges',
                    '₹${inv.deliveryCharge!.toStringAsFixed(inv.deliveryCharge!.truncateToDouble() == inv.deliveryCharge ? 0 : 2)}',
                  ),
                if (inv.applicableTax != null)
                  _buildFinancialRow(
                    'Applicable Taxes',
                    '₹${inv.applicableTax!.toStringAsFixed(inv.applicableTax!.truncateToDouble() == inv.applicableTax ? 0 : 2)}',
                  ),
                if (inv.discount != null && inv.discount! > 0)
                  _buildFinancialRow(
                    'Discount Applied',
                    '-₹${inv.discount!.toStringAsFixed(inv.discount!.truncateToDouble() == inv.discount ? 0 : 2)}',
                    isDiscount: true,
                  ),
                const SizedBox(height: 10),
                const Divider(height: 1, color: Color(0xFFEDEDED)),
                const SizedBox(height: 10),
                if (inv.finalTotal != null)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total Amount',
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF171717),
                        ),
                      ),
                      Text(
                        '₹${inv.finalTotal!.toStringAsFixed(inv.finalTotal!.truncateToDouble() == inv.finalTotal ? 0 : 2)}',
                        style: GoogleFonts.poppins(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Invoice Preview Notice
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline,
                  size: 16,
                  color: Color(0xFF6B6B6B),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Preview Notice: This document is a digital order breakdown preview and does not constitute a legal tax invoice until commercial activation.',
                    style: GoogleFonts.poppins(
                      fontSize: 10.5,
                      color: const Color(0xFF6B6B6B),
                      height: 1.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildFinancialRow(
    String label,
    String value, {
    bool isDiscount = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: const Color(0xFF6B6B6B),
            ),
          ),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isDiscount
                  ? const Color(0xFF059669)
                  : const Color(0xFF171717),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
  }
}
