import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/form_section.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../data/models/faq_item.dart';
import '../../data/models/vendor_support_ticket.dart';
import '../../data/vendor_support_store.dart';
import 'vendor_support_request_details_screen.dart';

/// SCREEN 97 – CREATE SUPPORT REQUEST
/// Intake form for merchant technical, verification, or settlement support inquiries.
class VendorCreateSupportRequestScreen extends StatefulWidget {
  final FaqCategory? initialCategory;

  const VendorCreateSupportRequestScreen({super.key, this.initialCategory});

  @override
  State<VendorCreateSupportRequestScreen> createState() =>
      _VendorCreateSupportRequestScreenState();
}

class _VendorCreateSupportRequestScreenState
    extends State<VendorCreateSupportRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final VendorSupportStore _supportStore = VendorSupportStore.instance;

  late FaqCategory _selectedCategory;
  late TextEditingController _subjectController;
  late TextEditingController _descriptionController;
  SupportPriority _selectedPriority = SupportPriority.normal;
  String? _attachmentPlaceholder;

  @override
  void initState() {
    super.initState();
    _selectedCategory =
        widget.initialCategory ?? FaqCategory.accountVerification;
    _subjectController = TextEditingController();
    _descriptionController = TextEditingController();
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _toggleAttachmentPlaceholder() {
    setState(() {
      if (_attachmentPlaceholder != null) {
        _attachmentPlaceholder = null;
      } else {
        _attachmentPlaceholder = 'screenshot_preview.png';
      }
    });
  }

  void _submitRequest() {
    if (!_formKey.currentState!.validate()) return;

    final newTicket = _supportStore.createTicketPreview(
      category: _selectedCategory,
      subject: _subjectController.text.trim(),
      description: _descriptionController.text.trim(),
      priority: _selectedPriority,
      attachmentPlaceholderName: _attachmentPlaceholder,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Support request draft saved locally (${newTicket.ticketNumber}).',
          style: GoogleFonts.poppins(fontSize: 13),
        ),
        backgroundColor: VendorColors.primaryOrange,
        behavior: SnackBarBehavior.floating,
      ),
    );

    // Replace current screen with ticket details
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) =>
            VendorSupportRequestDetailsScreen(ticketId: newTicket.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: formPageColor,
        title: Text(
          'Create Support Request',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: VendorColors.primaryText,
          ),
        ),
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: VendorColors.primaryText),
      ),
      body: AppBackground(
        showAmbientGlow: false,
        color: formPageColor,
        child: ResponsiveLayout(
          padding: EdgeInsets.zero,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Banner
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF1E6),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFFFD8BF)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          size: 18,
                          color: Color(0xFFFF6B00),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Tell us the problem and our team will get back to you.',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: const Color(0xFFC2410C),
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Issue Category
                  _buildFieldLabel('Issue Category *'),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: VendorColors.border),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<FaqCategory>(
                        value: _selectedCategory,
                        isExpanded: true,
                        items: FaqCategory.values.map((cat) {
                          return DropdownMenuItem<FaqCategory>(
                            value: cat,
                            child: Text(
                              cat.label,
                              style: GoogleFonts.poppins(
                                fontSize: 13.5,
                                color: VendorColors.primaryText,
                              ),
                            ),
                          );
                        }).toList(),
                        onChanged: (cat) {
                          if (cat != null) {
                            setState(() => _selectedCategory = cat);
                          }
                        },
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Priority Selection
                  _buildFieldLabel('Priority Level *'),
                  Row(
                    children: [
                      Expanded(
                        child: _buildPriorityOption(
                          title: 'Normal',
                          subtitle: 'Standard inquiry',
                          priority: SupportPriority.normal,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildPriorityOption(
                          title: 'Urgent',
                          subtitle: 'Blocking issue',
                          priority: SupportPriority.urgent,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Subject
                  _buildFieldLabel('Subject *'),
                  TextFormField(
                    controller: _subjectController,
                    decoration: _inputDecoration(
                      hintText: 'Brief summary of your inquiry...',
                      prefixIcon: Icons.title_rounded,
                    ),
                    style: GoogleFonts.poppins(fontSize: 13.5),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Subject line is required';
                      }
                      if (val.trim().length < 5) {
                        return 'Please provide a more descriptive subject';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  // Detailed Description
                  _buildFieldLabel('Detailed Description *'),
                  TextFormField(
                    controller: _descriptionController,
                    maxLines: 5,
                    decoration: InputDecoration(
                      hintText:
                          'Please provide complete context, including any relevant order IDs, dates, or error observations...',
                      contentPadding: const EdgeInsets.all(14),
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
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Description is required';
                      }
                      if (val.trim().length < 15) {
                        return 'Please enter at least 15 characters of detail';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  // Attachment Placeholder (No filesystem access)
                  _buildFieldLabel(
                    'Supporting Document / Screenshot (Optional)',
                  ),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _attachmentPlaceholder != null
                            ? VendorColors.primaryOrange
                            : VendorColors.border,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: _attachmentPlaceholder != null
                                ? VendorColors.lightOrange
                                : VendorColors.surfaceSubtle,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            _attachmentPlaceholder != null
                                ? Icons.attach_file_rounded
                                : Icons.upload_file_rounded,
                            size: 20,
                            color: _attachmentPlaceholder != null
                                ? VendorColors.primaryOrange
                                : VendorColors.secondaryText,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _attachmentPlaceholder ?? 'Attach Document',
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: VendorColors.primaryText,
                                ),
                              ),
                              Text(
                                _attachmentPlaceholder != null
                                    ? 'Attached'
                                    : 'PDF or image',
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  color: VendorColors.secondaryText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: _toggleAttachmentPlaceholder,
                          child: Text(
                            _attachmentPlaceholder != null
                                ? 'Remove'
                                : 'Select',
                            style: GoogleFonts.poppins(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: _attachmentPlaceholder != null
                                  ? const Color(0xFFDC2626)
                                  : VendorColors.primaryOrange,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Submit Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _submitRequest,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: VendorColors.primaryOrange,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        'Submit Support Request',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 2, bottom: 6),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: VendorColors.primaryText,
        ),
      ),
    );
  }

  Widget _buildPriorityOption({
    required String title,
    required String subtitle,
    required SupportPriority priority,
  }) {
    final isSelected = _selectedPriority == priority;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => setState(() => _selectedPriority = priority),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: isSelected
                ? (priority == SupportPriority.urgent
                      ? const Color(0xFFFEF2F2)
                      : VendorColors.lightOrange)
                : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected
                  ? (priority == SupportPriority.urgent
                        ? const Color(0xFFDC2626)
                        : VendorColors.primaryOrange)
                  : VendorColors.border,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                isSelected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_off,
                size: 18,
                color: isSelected
                    ? (priority == SupportPriority.urgent
                          ? const Color(0xFFDC2626)
                          : VendorColors.primaryOrange)
                    : VendorColors.secondaryText,
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: VendorColors.primaryText,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.poppins(
                      fontSize: 10.5,
                      color: VendorColors.secondaryText,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hintText,
    required IconData prefixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      prefixIcon: Icon(prefixIcon, size: 20, color: VendorColors.secondaryText),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: VendorColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: VendorColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: VendorColors.primaryOrange,
          width: 1.5,
        ),
      ),
    );
  }
}
