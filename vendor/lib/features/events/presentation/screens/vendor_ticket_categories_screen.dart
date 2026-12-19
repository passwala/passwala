import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/api/vendor_api.dart';
import '../../../../core/state/vendor_sync.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../data/models/vendor_event_draft.dart';
import '../../data/vendor_event_store.dart';
import '../widgets/ticket_category_card.dart';
import 'vendor_event_dates_screen.dart';

/// SCREEN 59 – TICKET CATEGORIES
/// Configure pass categories, ticket tiers, and pricing quotas for event drafts.
class VendorTicketCategoriesScreen extends StatefulWidget {
  final String? eventId;

  const VendorTicketCategoriesScreen({super.key, this.eventId});

  @override
  State<VendorTicketCategoriesScreen> createState() =>
      _VendorTicketCategoriesScreenState();
}

class _VendorTicketCategoriesScreenState
    extends State<VendorTicketCategoriesScreen> {
  String? _selectedEventId;

  static const List<String> _suggestedTiers = [
    'General Admission',
    'Standard Pass',
    'VIP Pass',
    'Early Bird',
    'Student Pass',
    'Group Pass (4+)',
  ];

  @override
  void initState() {
    super.initState();
    final events = VendorEventStore.instance.events;
    if (widget.eventId != null &&
        VendorEventStore.instance.findEventById(widget.eventId!) != null) {
      _selectedEventId = widget.eventId;
    } else if (events.isNotEmpty) {
      _selectedEventId = events.first.id;
    }
  }

  void _showAddOrEditCategoryModal({VendorTicketCategoryDraft? category}) {
    if (_selectedEventId == null) return;

    final isEdit = category != null;
    final nameCtrl = TextEditingController(text: category?.categoryName ?? '');
    final descCtrl = TextEditingController(text: category?.description ?? '');
    final priceCtrl = TextEditingController(
      text: category != null
          ? (category.price.truncateToDouble() == category.price
                ? category.price.toInt().toString()
                : category.price.toString())
          : '0',
    );
    final capacityCtrl = TextEditingController(
      text: category?.capacity != null ? category!.capacity.toString() : '',
    );
    final perCustomerCtrl = TextEditingController(
      text: category?.perCustomerLimit != null
          ? category!.perCustomerLimit.toString()
          : '4',
    );

    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                16,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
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
                        isEdit
                            ? 'Edit Ticket Category'
                            : 'Add Ticket Category Draft',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: VendorColors.primaryText,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Define access tier name, pricing, and ticket allotment quota.',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: VendorColors.secondaryText,
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Quick preset tier chips
                      if (!isEdit) ...[
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: _suggestedTiers.map((tier) {
                              return Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: ActionChip(
                                  label: Text(tier),
                                  labelStyle: GoogleFonts.poppins(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: VendorColors.primaryText,
                                  ),
                                  backgroundColor: VendorColors.surfaceSubtle,
                                  onPressed: () {
                                    setModalState(() {
                                      nameCtrl.text = tier;
                                    });
                                  },
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],

                      // Category Name
                      Text(
                        'Tier Name *',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      TextFormField(
                        controller: nameCtrl,
                        decoration: _modalInputDecoration(
                          hint: 'e.g. VIP Pass / General Admission',
                        ),
                        style: GoogleFonts.poppins(fontSize: 13),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Category name is required';
                          }
                          final existing = VendorEventStore.instance
                              .getTicketCategoriesForEvent(_selectedEventId!);
                          final isDuplicate = existing.any(
                            (c) =>
                                c.categoryName.toLowerCase() ==
                                    val.trim().toLowerCase() &&
                                c.id != category?.id,
                          );
                          if (isDuplicate) {
                            return 'This category name already exists for this event';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 12),

                      // Price & Per-Customer Limit Row
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Price (₹) *',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                TextFormField(
                                  controller: priceCtrl,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  decoration: _modalInputDecoration(
                                    hint: '0 for Free',
                                  ),
                                  style: GoogleFonts.poppins(fontSize: 13),
                                  validator: (val) {
                                    if (val == null || val.trim().isEmpty) {
                                      return 'Required';
                                    }
                                    final p = double.tryParse(val.trim());
                                    if (p == null || p < 0) {
                                      return 'Invalid price';
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Limit / Buyer',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                TextFormField(
                                  controller: perCustomerCtrl,
                                  keyboardType: TextInputType.number,
                                  decoration: _modalInputDecoration(
                                    hint: 'e.g. 4 passes',
                                  ),
                                  style: GoogleFonts.poppins(fontSize: 13),
                                  validator: (val) {
                                    if (val != null && val.trim().isNotEmpty) {
                                      final l = int.tryParse(val.trim());
                                      if (l == null || l <= 0) {
                                        return 'Must be > 0';
                                      }
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // Capacity Quota
                      Text(
                        'Total Pass Quota (Optional)',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      TextFormField(
                        controller: capacityCtrl,
                        keyboardType: TextInputType.number,
                        decoration: _modalInputDecoration(
                          hint: 'e.g. 200 (Leave empty for unlimited)',
                        ),
                        style: GoogleFonts.poppins(fontSize: 13),
                        validator: (val) {
                          if (val != null && val.trim().isNotEmpty) {
                            final c = int.tryParse(val.trim());
                            if (c == null || c <= 0) {
                              return 'Must be a positive whole number';
                            }
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 12),

                      // Description
                      Text(
                        'Perks / Tier Description (Optional)',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      TextFormField(
                        controller: descCtrl,
                        maxLines: 2,
                        decoration: _modalInputDecoration(
                          hint:
                              'e.g. Includes front-row seating and complimentary mocktail',
                        ),
                        style: GoogleFonts.poppins(fontSize: 13),
                      ),

                      const SizedBox(height: 20),

                      PrimaryButton(
                        text: isEdit
                            ? 'Update Ticket Tier'
                            : 'Save Ticket Tier Draft',
                        onPressed: () {
                          if (!formKey.currentState!.validate()) return;

                          final p = double.parse(priceCtrl.text.trim());
                          final cap = capacityCtrl.text.trim().isNotEmpty
                              ? int.tryParse(capacityCtrl.text.trim())
                              : null;
                          final lim = perCustomerCtrl.text.trim().isNotEmpty
                              ? int.tryParse(perCustomerCtrl.text.trim())
                              : null;

                          if (isEdit) {
                            final updated = category.copyWith(
                              categoryName: nameCtrl.text.trim(),
                              description: descCtrl.text.trim().isNotEmpty
                                  ? descCtrl.text.trim()
                                  : null,
                              price: p,
                              capacity: cap,
                              perCustomerLimit: lim,
                            );
                            VendorEventStore.instance.updateTicketCategory(
                              updated,
                            );
                          } else {
                            final newCat = VendorTicketCategoryDraft(
                              id: 'TC-${DateTime.now().millisecondsSinceEpoch}',
                              eventId: _selectedEventId!,
                              categoryName: nameCtrl.text.trim(),
                              description: descCtrl.text.trim().isNotEmpty
                                  ? descCtrl.text.trim()
                                  : null,
                              price: p,
                              capacity: cap,
                              perCustomerLimit: lim,
                            );
                            VendorEventStore.instance.addTicketCategory(newCat);
                          }

                          Navigator.of(ctx).pop();
                          setState(() {});
                          _syncTickets();
                        },
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  /// Saves the ticket types of the selected event to the server.
  Future<void> _syncTickets() async {
    final id = _selectedEventId;
    if (id == null) return;
    try {
      await VendorSync.instance.syncEventTickets(id);
      if (mounted) setState(() {});
    } on VendorApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  void _confirmDeleteCategory(VendorTicketCategoryDraft category) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            'Delete Ticket Category?',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: VendorColors.primaryText,
            ),
          ),
          content: Text(
            'Remove "${category.categoryName}" from this event draft?',
            style: GoogleFonts.poppins(
              fontSize: 12.5,
              color: VendorColors.secondaryText,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(
                'Cancel',
                style: GoogleFonts.poppins(color: VendorColors.secondaryText),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                VendorEventStore.instance.deleteTicketCategory(category.id);
                setState(() {});
                _syncTickets();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDC2626),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  InputDecoration _modalInputDecoration({required String hint}) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: VendorColors.surfaceSubtle,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: VendorColors.border),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = VendorEventStore.instance;
    final events = store.events;

    if (events.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Ticket Categories')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.style_outlined,
                  size: 48,
                  color: VendorColors.secondaryText,
                ),
                const SizedBox(height: 14),
                Text(
                  'No Event Drafts Available',
                  style: GoogleFonts.poppins(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: VendorColors.primaryText,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Create an event draft first before configuring ticket categories and access passes.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    color: VendorColors.secondaryText,
                  ),
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Back to Dashboard'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final currentEvent = store.findEventById(
      _selectedEventId ?? events.first.id,
    );
    final categories = currentEvent != null
        ? store.getTicketCategoriesForEvent(currentEvent.id)
        : <VendorTicketCategoryDraft>[];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Ticket Categories',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.event_repeat_rounded),
            tooltip: 'Event type & dates',
            onPressed: _selectedEventId == null
                ? null
                : () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          VendorEventDatesScreen(eventId: _selectedEventId!),
                    ),
                  ),
          ),
          IconButton(
            icon: const Icon(Icons.add_rounded, size: 24),
            tooltip: 'Add Ticket Category',
            onPressed: () => _showAddOrEditCategoryModal(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: AppBackground(
        showAmbientGlow: false,
        child: ResponsiveLayout(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Event Selector Dropdown
              Text(
                'Selected Event Draft',
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: VendorColors.secondaryText,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: VendorColors.border),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: currentEvent?.id,
                    isExpanded: true,
                    icon: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 20,
                    ),
                    items: events.map((e) {
                      return DropdownMenuItem(
                        value: e.id,
                        child: Text(
                          e.title,
                          style: GoogleFonts.poppins(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: VendorColors.primaryText,
                          ),
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedEventId = val);
                    },
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Disclaimer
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
                      size: 16,
                      color: VendorColors.secondaryText,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Pass tiers configured here are local drafts. No real payments, QR codes, or ticket orders will be created until event publication.',
                        style: GoogleFonts.poppins(
                          fontSize: 11.5,
                          color: VendorColors.secondaryText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Categories Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      'Ticket Tiers (${categories.length})',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: VendorColors.primaryText,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton.icon(
                    onPressed: () => _showAddOrEditCategoryModal(),
                    icon: const Icon(
                      Icons.add_circle_outline_rounded,
                      size: 16,
                    ),
                    label: Text(
                      'Add Tier',
                      style: GoogleFonts.poppins(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: VendorColors.primaryOrange,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // Categories List or Empty State
              Expanded(
                child: categories.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.confirmation_number_outlined,
                              size: 38,
                              color: VendorColors.secondaryText,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'No Ticket Categories Configured',
                              style: GoogleFonts.poppins(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: VendorColors.primaryText,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Add tiers like VIP, Early Bird, or General Admission for this event.',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: VendorColors.secondaryText,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        itemCount: categories.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final cat = categories[index];
                          return TicketCategoryCard(
                            category: cat,
                            onEdit: () =>
                                _showAddOrEditCategoryModal(category: cat),
                            onDelete: () => _confirmDeleteCategory(cat),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
