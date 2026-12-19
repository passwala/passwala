import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/photo_picker.dart';

/// Photo of a document (taken with the camera or chosen from the gallery).
class DocumentUploadCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final String? uploadedFileName;
  final ValueChanged<String?> onFileUploaded;

  const DocumentUploadCard({
    super.key,
    required this.title,
    required this.subtitle,
    this.uploadedFileName,
    required this.onFileUploaded,
  });

  @override
  State<DocumentUploadCard> createState() => _DocumentUploadCardState();
}

class _DocumentUploadCardState extends State<DocumentUploadCard> {
  Future<void> _pick() async {
    final path = await pickVendorPhoto(context, title: 'Add ${widget.title}');
    if (path != null) widget.onFileUploaded(path);
  }

  @override
  Widget build(BuildContext context) {
    final hasFile =
        widget.uploadedFileName != null && widget.uploadedFileName!.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: hasFile
              ? VendorColors.success.withValues(alpha: 0.4)
              : VendorColors.border,
          width: hasFile ? 1.6 : 1.2,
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
                style: GoogleFonts.poppins(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: VendorColors.primaryText,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: hasFile
                      ? VendorColors.successLight
                      : VendorColors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  hasFile ? 'Added' : 'Not Added',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: hasFile
                        ? VendorColors.success
                        : VendorColors.secondaryText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            widget.subtitle,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: VendorColors.secondaryText,
            ),
          ),
          const SizedBox(height: 16),

          if (hasFile) ...[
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
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LocalPhoto(
                      path: widget.uploadedFileName!,
                      width: 48,
                      height: 48,
                      iconSize: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          photoFileName(widget.uploadedFileName!),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: VendorColors.primaryText,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Added • saved on this phone',
                          style: GoogleFonts.poppins(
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
                    icon: const Icon(
                      Icons.refresh_rounded,
                      size: 20,
                      color: VendorColors.secondaryText,
                    ),
                    tooltip: 'Replace Document',
                    onPressed: _pick,
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      size: 20,
                      color: Color(0xFFDC2626),
                    ),
                    tooltip: 'Remove',
                    onPressed: () => widget.onFileUploaded(null),
                  ),
                ],
              ),
            ),
          ] else ...[
            // Empty Upload Placeholder Box
            InkWell(
              onTap: _pick,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 24,
                  horizontal: 16,
                ),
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
                      'Tap to add a photo',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: VendorColors.primaryOrange,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Take a clear photo or choose from gallery',
                      style: GoogleFonts.poppins(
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
