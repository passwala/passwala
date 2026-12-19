import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../vendor_registration/data/models/vendor_registration_draft.dart';
import '../widgets/bulk_import_method_card.dart';

/// Screen 39: Bulk Import Preview & Guidelines.
/// Explains how bulk import will work in future backend integrations.
/// All actions are strictly disabled / informational.
class VendorBulkImportScreen extends StatelessWidget {
  final VendorRegistrationDraft? draft;

  const VendorBulkImportScreen({super.key, this.draft});

  void _showComingSoonNotice(BuildContext context, String actionName) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              color: VendorColors.primaryOrange,
              size: 24,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Coming Soon – Not Connected',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          '$actionName is not connected in this frontend draft build. '
          'Bulk import requires secure cloud storage and server-side spreadsheet parsing which will be integrated later.',
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: VendorColors.secondaryText,
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              'Got It',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                color: VendorColors.primaryOrange,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: VendorColors.background,
      appBar: AppBar(
        title: Text(
          'Bulk Import',
          style: GoogleFonts.poppins(
            color: VendorColors.primaryText,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: VendorColors.primaryText),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status banner clearly displaying "Coming Soon – Not Connected"
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF1E6),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFFFE0C7)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.cloud_off_rounded,
                    color: Color(0xFFD97706),
                    size: 22,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Coming Soon – Not Connected',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF9A3412),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Bulk import requires server-side spreadsheet parsing and database validation. This feature is not connected in this frontend draft build. No files are accessed or uploaded.',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: const Color(0xFFC2410C),
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // How it works intro
            Text(
              'How Bulk Import Works',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: VendorColors.primaryText,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'When activated by backend services, vendors will be able to populate catalog items by uploading inventory spreadsheets in standard formats.',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: VendorColors.secondaryText,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),

            // Import Methods (Disabled Preview)
            const BulkImportMethodCard(
              title: 'Upload Excel Spreadsheet',
              subtitle:
                  'Import products using standard .xlsx files (Feature coming soon).',
              icon: Icons.table_view_rounded,
              formatHint: 'Disabled • .xlsx supported in future',
            ),
            const BulkImportMethodCard(
              title: 'Upload CSV File',
              subtitle:
                  'Lightweight comma-separated format for catalogue syncing (Feature coming soon).',
              icon: Icons.description_outlined,
              formatHint: 'Disabled • .csv supported in future',
            ),
            const BulkImportMethodCard(
              title: 'Download template',
              subtitle:
                  'Get pre-formatted spreadsheet template with predefined column headings (Feature coming soon).',
              icon: Icons.file_download_outlined,
              formatHint: 'Disabled • Template available in future',
            ),
            const SizedBox(height: 16),

            // Supported Columns Spec
            Text(
              'Supported Column Specifications',
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: VendorColors.primaryText,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Your future import file columns must follow this structure for automatic mapping:',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: VendorColors.secondaryText,
              ),
            ),
            const SizedBox(height: 12),

            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: VendorColors.border),
              ),
              child: Column(
                children: [
                  _buildColumnRow('Product Name', 'Required', true),
                  const Divider(height: 1),
                  _buildColumnRow('Category', 'Required', true),
                  const Divider(height: 1),
                  _buildColumnRow('SKU / Code', 'Optional', false),
                  const Divider(height: 1),
                  _buildColumnRow('Selling Price (₹)', 'Required', true),
                  const Divider(height: 1),
                  _buildColumnRow('MRP (₹)', 'Optional', false),
                  const Divider(height: 1),
                  _buildColumnRow(
                    'Stock Quantity',
                    'Optional (Leave blank if unconfigured)',
                    false,
                  ),
                  const Divider(height: 1),
                  _buildColumnRow('Reorder Alert Level', 'Optional', false),
                  const Divider(height: 1),
                  _buildColumnRow('Unit / Measure', 'Required', true),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Column Structure Table (Headers & Requirement Indicators ONLY - No Fictional Products)
            Text(
              'Supported Column Structure',
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: VendorColors.primaryText,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Shows the column headings and what each column needs.',
              style: GoogleFonts.poppins(
                fontSize: 11.5,
                color: VendorColors.secondaryText,
              ),
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: VendorColors.border),
                ),
                child: DataTable(
                  headingRowColor: WidgetStateProperty.all(
                    VendorColors.surfaceSubtle,
                  ),
                  headingTextStyle: GoogleFonts.poppins(
                    fontWeight: FontWeight.w700,
                    fontSize: 11.5,
                    color: VendorColors.primaryText,
                  ),
                  dataTextStyle: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: VendorColors.secondaryText,
                  ),
                  columns: const [
                    DataColumn(label: Text('Product Name')),
                    DataColumn(label: Text('Category')),
                    DataColumn(label: Text('SKU')),
                    DataColumn(label: Text('Selling Price')),
                    DataColumn(label: Text('MRP')),
                    DataColumn(label: Text('Stock Quantity')),
                    DataColumn(label: Text('Reorder Level')),
                    DataColumn(label: Text('Unit')),
                  ],
                  rows: [
                    DataRow(
                      cells: [
                        DataCell(_buildStatusPill('Required', true)),
                        DataCell(_buildStatusPill('Required', true)),
                        DataCell(_buildStatusPill('Optional', false)),
                        DataCell(_buildStatusPill('Required', true)),
                        DataCell(_buildStatusPill('Optional', false)),
                        DataCell(_buildStatusPill('Optional', false)),
                        DataCell(_buildStatusPill('Optional', false)),
                        DataCell(_buildStatusPill('Required', true)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Import Checklist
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
                        Icons.checklist_rounded,
                        color: VendorColors.primaryOrange,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Import Preparation Guidelines',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: VendorColors.primaryText,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildChecklistItem(
                    'File format will support standard .xlsx or UTF-8 .csv',
                  ),
                  _buildChecklistItem(
                    'Required columns (Name, Price, Category, Unit) must not be empty',
                  ),
                  _buildChecklistItem(
                    'Prices and quantities must contain numbers only without currency symbols',
                  ),
                  _buildChecklistItem(
                    'Unconfigured stock items may leave stock quantity column blank',
                  ),
                  _buildChecklistItem(
                    'Future imported products will be saved in Draft state for vendor review',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Action button (disabled / preview)
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: () =>
                    _showComingSoonNotice(context, 'Spreadsheet File Upload'),
                icon: const Icon(Icons.cloud_off_rounded, size: 18),
                label: Text(
                  'Select File to Import (Coming Soon – Not Connected)',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: VendorColors.lightOrange,
                  foregroundColor: VendorColors.primaryOrange,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusPill(String label, bool isRequired) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isRequired
            ? const Color(0xFFFEE2E2)
            : VendorColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: isRequired
              ? const Color(0xFFDC2626)
              : VendorColors.secondaryText,
        ),
      ),
    );
  }

  Widget _buildColumnRow(String name, String type, bool isRequired) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              name,
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                fontSize: 12.5,
                color: VendorColors.primaryText,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: isRequired
                  ? const Color(0xFFFEE2E2)
                  : VendorColors.surfaceSubtle,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              type,
              style: GoogleFonts.poppins(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: isRequired
                    ? const Color(0xFFDC2626)
                    : VendorColors.secondaryText,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChecklistItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.check_circle_rounded,
            size: 16,
            color: VendorColors.success,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: VendorColors.secondaryText,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
