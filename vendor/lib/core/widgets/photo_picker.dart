import 'dart:io';

import 'package:flutter/material.dart' hide Text;
import '../i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

import '../theme/vendor_colors.dart';

/// Lets the vendor take a photo or choose one from the gallery.
/// Returns the photo's path on this phone, or null when nothing was picked.
Future<String?> pickVendorPhoto(
  BuildContext context, {
  String title = 'Add photo',
}) async {
  final source = await showModalBottomSheet<ImageSource>(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 14, 24, 20),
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
            const SizedBox(height: 16),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 16.5,
                fontWeight: FontWeight.w700,
                color: VendorColors.primaryText,
              ),
            ),
            const SizedBox(height: 12),
            _SourceTile(
              icon: Icons.photo_camera_rounded,
              label: 'Take a photo',
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            const SizedBox(height: 10),
            _SourceTile(
              icon: Icons.photo_library_rounded,
              label: 'Choose from gallery',
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    ),
  );
  if (source == null) return null;

  try {
    final file = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1600,
      imageQuality: 82,
    );
    return file?.path;
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(
            source == ImageSource.camera
                ? 'Could not open the camera. Please allow camera access.'
                : 'Could not open your photos. Please allow photo access.',
            style: GoogleFonts.poppins(fontSize: 12.5, color: Colors.white),
          ),
        ),
      );
    }
    return null;
  }
}

/// Short file name of a picked photo, for display.
String photoFileName(String path) {
  final parts = path.split(RegExp(r'[\\/]'));
  return parts.isEmpty ? path : parts.last;
}

/// Shows a photo: a web link (uploaded to the server) or a file on this
/// phone. Anything else falls back to a plain photo icon.
class LocalPhoto extends StatelessWidget {
  final String path;
  final double? width;
  final double? height;
  final BoxFit fit;
  final double iconSize;

  const LocalPhoto({
    super.key,
    required this.path,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.iconSize = 28,
  });

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: width,
      height: height,
      color: VendorColors.lightOrange,
      alignment: Alignment.center,
      child: Icon(
        Icons.image_rounded,
        size: iconSize,
        color: VendorColors.primaryOrange,
      ),
    );
    if (path.startsWith('http')) {
      return Image.network(
        path,
        width: width,
        height: height,
        fit: fit,
        cacheWidth: 600,
        errorBuilder: (_, _, _) => fallback,
        loadingBuilder: (context, child, progress) =>
            progress == null ? child : fallback,
      );
    }
    final file = File(path);
    if (path.isEmpty || !file.existsSync()) return fallback;
    return Image.file(
      file,
      width: width,
      height: height,
      fit: fit,
      cacheWidth: 600,
      errorBuilder: (_, _, _) => fallback,
    );
  }
}

class _SourceTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _SourceTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: VendorColors.surfaceSubtle,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: VendorColors.lightOrange,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 20, color: VendorColors.primaryOrange),
              ),
              const SizedBox(width: 12),
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: VendorColors.primaryText,
                ),
              ),
              const Spacer(),
              const Icon(
                Icons.chevron_right_rounded,
                color: VendorColors.secondaryText,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
