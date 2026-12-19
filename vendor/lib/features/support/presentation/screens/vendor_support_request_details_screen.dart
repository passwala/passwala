import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../data/models/faq_item.dart';
import '../../data/models/vendor_support_ticket.dart';
import '../../data/vendor_support_store.dart';

/// SCREEN 98 – SUPPORT REQUEST DETAILS
/// Inspection screen for recorded support request drafts and local timeline updates.
class VendorSupportRequestDetailsScreen extends StatefulWidget {
  final String ticketId;

  const VendorSupportRequestDetailsScreen({super.key, required this.ticketId});

  @override
  State<VendorSupportRequestDetailsScreen> createState() =>
      _VendorSupportRequestDetailsScreenState();
}

class _VendorSupportRequestDetailsScreenState
    extends State<VendorSupportRequestDetailsScreen> {
  final VendorSupportStore _store = VendorSupportStore.instance;
  final TextEditingController _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _store.addListener(_onStoreChanged);
  }

  @override
  void dispose() {
    _store.removeListener(_onStoreChanged);
    _noteController.dispose();
    super.dispose();
  }

  void _onStoreChanged() {
    if (mounted) setState(() {});
  }

  void _addFollowUpNote() {
    final note = _noteController.text.trim();
    if (note.isEmpty) return;

    _store.addTimelineNote(ticketId: widget.ticketId, noteText: note);

    _noteController.clear();
    FocusScope.of(context).unfocus();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Vendor note added to local ticket timeline.',
          style: GoogleFonts.poppins(fontSize: 13),
        ),
        backgroundColor: VendorColors.primaryOrange,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ticket = _store.getTicketById(widget.ticketId);

    if (ticket == null) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text('Support Request'),
          backgroundColor: Colors.white,
          elevation: 0,
        ),
        body: Center(
          child: Text(
            'Support request not found.',
            style: GoogleFonts.poppins(color: VendorColors.secondaryText),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          ticket.ticketNumber,
          style: GoogleFonts.poppins(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: VendorColors.primaryText,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: VendorColors.primaryText),
      ),
      body: AppBackground(
        showAmbientGlow: false,
        child: ResponsiveLayout(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Banner
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF1E6),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFFFD8BF)),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.info_outline_rounded,
                              size: 18,
                              color: Color(0xFFFF6B00),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Our team replies here.',
                                style: GoogleFonts.poppins(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFFC2410C),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Ticket Header Card
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: VendorColors.border),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.02),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: ticket.status.backgroundColor,
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(
                                      color: ticket.status.color.withValues(
                                        alpha: 0.3,
                                      ),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        ticket.status.icon,
                                        size: 13,
                                        color: ticket.status.color,
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        ticket.status.label,
                                        style: GoogleFonts.poppins(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: ticket.status.color,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  ticket.createdAt,
                                  style: GoogleFonts.poppins(
                                    fontSize: 11.5,
                                    color: VendorColors.secondaryText,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              ticket.subject,
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: VendorColors.primaryText,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Category: ${ticket.category.label} • Priority: ${ticket.priority.label}',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: VendorColors.secondaryText,
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Divider(
                              height: 1,
                              color: VendorColors.border,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              ticket.description,
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                color: VendorColors.primaryText,
                                height: 1.45,
                              ),
                            ),
                            if (ticket.attachmentPlaceholderName != null) ...[
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: VendorColors.surfaceSubtle,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: VendorColors.border,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.attach_file_rounded,
                                      size: 14,
                                      color: VendorColors.secondaryText,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      ticket.attachmentPlaceholderName!,
                                      style: GoogleFonts.poppins(
                                        fontSize: 11.5,
                                        color: VendorColors.secondaryText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Timeline
                      Text(
                        'Audit & Activity Timeline',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: VendorColors.primaryText,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Displays actual locally logged timeline events only. No fabricated agent responses.',
                        style: GoogleFonts.poppins(
                          fontSize: 11.5,
                          color: VendorColors.secondaryText,
                        ),
                      ),
                      const SizedBox(height: 14),

                      ...ticket.timeline.map((event) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: VendorColors.border),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: VendorColors.lightOrange,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.history_rounded,
                                  size: 16,
                                  color: VendorColors.primaryOrange,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          event.title,
                                          style: GoogleFonts.poppins(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: VendorColors.primaryText,
                                          ),
                                        ),
                                        Text(
                                          event.timestamp,
                                          style: GoogleFonts.poppins(
                                            fontSize: 11,
                                            color: VendorColors.secondaryText,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      event.description,
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        color: VendorColors.secondaryText,
                                        height: 1.35,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),

              // Reply / Add Note Composer
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: VendorColors.border)),
                ),
                child: SafeArea(
                  top: false,
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _noteController,
                          decoration: InputDecoration(
                            hintText: 'Add a vendor update note...',
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            filled: true,
                            fillColor: VendorColors.surfaceSubtle,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          style: GoogleFonts.poppins(fontSize: 13),
                        ),
                      ),
                      const SizedBox(width: 10),
                      IconButton(
                        onPressed: _addFollowUpNote,
                        icon: const Icon(Icons.send_rounded),
                        color: VendorColors.primaryOrange,
                        tooltip: 'Post Note',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
