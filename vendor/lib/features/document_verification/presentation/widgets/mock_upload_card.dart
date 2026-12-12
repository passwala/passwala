import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';

class MockUploadCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final String? uploadedFileName;
  final ValueChanged<String?> onFileUploaded;

  const MockUploadCard({
    super.key,
    required this.title,
    required this.subtitle,
    this.uploadedFileName,
    required this.onFileUploaded,
  });

  @override
  State<MockUploadCard> createState() => _MockUploadCardState();
}

class _MockUploadCardState extends State<MockUploadCard> {
  bool _isUploading = false;
  double _uploadProgress = 0.0;

  void _simulateUpload(String mockFileName) {
    setState(() {
      _isUploading = true;
      _uploadProgress = 0.15;
    });

    Future.delayed(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      setState(() => _uploadProgress = 0.65);
    });

    Future.delayed(const Duration(milliseconds: 700), () {
      if (!mounted) return;
      setState(() {
        _isUploading = false;
        _uploadProgress = 1.0;
      });
      widget.onFileUploaded(mockFileName);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: VendorColors.success,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          content: Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: Colors.white, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Mock Demo: "$mockFileName" attached successfully.',
                  style: GoogleFonts.plusJakartaSans(fontSize: 12.5, color: Colors.white),
                ),
              ),
            ],
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    });
  }

  void _showMockPickerModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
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
              const SizedBox(height: 20),
              Text(
                'Attach Document (Mock Demo)',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: VendorColors.primaryText,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Select a simulated file format for UI demonstration. No local device storage is accessed.',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w400,
                  color: VendorColors.secondaryText,
                ),
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Color(0xFFEFF6FF),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.picture_as_pdf_rounded, color: Color(0xFF2563EB), size: 22),
                ),
                title: Text(
                  'Sample PDF Document (1.2 MB)',
                  style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                subtitle: const Text('PDF format • High resolution'),
                onTap: () {
                  Navigator.pop(ctx);
                  _simulateUpload('${widget.title.toLowerCase().replaceAll(" ", "_")}_demo.pdf');
                },
              ),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: VendorColors.lightOrange,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.image_outlined, color: VendorColors.primaryOrange, size: 22),
                ),
                title: Text(
                  'Sample Scanned Image (2.4 MB)',
                  style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                subtitle: const Text('JPG / PNG scanned format'),
                onTap: () {
                  Navigator.pop(ctx);
                  _simulateUpload('${widget.title.toLowerCase().replaceAll(" ", "_")}_scan_demo.jpg');
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasFile = widget.uploadedFileName != null && widget.uploadedFileName!.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: hasFile
              ? VendorColors.success.withValues(alpha: 0.4)
              : _isUploading
                  ? VendorColors.primaryOrange
                  : VendorColors.border,
          width: hasFile || _isUploading ? 1.6 : 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                widget.title,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: VendorColors.primaryText,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: VendorColors.lightOrange,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'DEMO ONLY',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    color: VendorColors.primaryOrange,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: hasFile ? VendorColors.successLight : VendorColors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  hasFile ? 'Added (Demo)' : 'Not Added',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: hasFile ? VendorColors.success : VendorColors.secondaryText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            widget.subtitle,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: VendorColors.secondaryText,
            ),
          ),
          const SizedBox(height: 16),

          if (_isUploading) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: VendorColors.lightOrange.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          valueColor: AlwaysStoppedAnimation<Color>(VendorColors.primaryOrange),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Simulating mock upload...',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: VendorColors.primaryOrange,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${(_uploadProgress * 100).toInt()}%',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: VendorColors.primaryOrange,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: _uploadProgress,
                      minHeight: 4,
                      backgroundColor: VendorColors.borderSubtle,
                      valueColor: const AlwaysStoppedAnimation<Color>(VendorColors.primaryOrange),
                    ),
                  ),
                ],
              ),
            ),
          ] else if (hasFile) ...[
            // Attached File Preview Box
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: VendorColors.surfaceSubtle,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: VendorColors.borderSubtle),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.file_present_rounded,
                      size: 24,
                      color: VendorColors.primaryOrange,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.uploadedFileName!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: VendorColors.primaryText,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '1.4 MB • Uploaded (Mock Demo)',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: VendorColors.success,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.refresh_rounded, size: 20, color: VendorColors.secondaryText),
                    tooltip: 'Replace Document',
                    onPressed: _showMockPickerModal,
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline_rounded, size: 20, color: Color(0xFFDC2626)),
                    tooltip: 'Remove',
                    onPressed: () => widget.onFileUploaded(null),
                  ),
                ],
              ),
            ),
          ] else ...[
            // Empty Upload Placeholder Box
            InkWell(
              onTap: _showMockPickerModal,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                decoration: BoxDecoration(
                  color: VendorColors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: VendorColors.border,
                    style: BorderStyle.solid,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.cloud_upload_outlined,
                        size: 26,
                        color: VendorColors.primaryOrange,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Tap to Attach File (Mock Demo)',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: VendorColors.primaryOrange,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'PDF, JPG, PNG up to 5MB',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        color: VendorColors.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
