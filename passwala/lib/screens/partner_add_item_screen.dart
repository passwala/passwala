import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/partner_catalog_item_model.dart';

/// Passwala – Screen 82: Add / Edit Partner Item
///
/// Features:
/// 1. Dynamic form tailored to partner type (Shop, Service, Event)
/// 2. Common fields: Name/Title, Category, Description, Price, Image placeholder
/// 3. Shop-specific: Unit, Stock toggle, optional quantity
/// 4. Service-specific: Duration, starting price
/// 5. Event-specific: Event date, venue location
/// 6. Form validation
/// 7. Save Preview returns PartnerCatalogItem to Screen 81
/// 8. Responsive desktop container wrapper
class PartnerAddItemScreen extends StatefulWidget {
  final String
  partnerType; // 'Shop / Retail Business', 'Home / Local Service Provider', 'Event Organizer'
  final PartnerCatalogItem? initialItem;

  const PartnerAddItemScreen({
    super.key,
    this.partnerType = 'Shop / Retail Business',
    this.initialItem,
  });

  @override
  State<PartnerAddItemScreen> createState() => _PartnerAddItemScreenState();
}

class _PartnerAddItemScreenState extends State<PartnerAddItemScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _priceController;
  late TextEditingController _unitController;
  late TextEditingController _quantityController;
  late TextEditingController _durationController;
  late TextEditingController _venueController;

  String? _selectedCategory;
  bool _isAvailable = true;
  DateTime? _selectedEventDate;

  bool get _isShop => widget.partnerType == 'Shop / Retail Business';
  bool get _isService => widget.partnerType == 'Home / Local Service Provider';
  bool get _isEvent => widget.partnerType == 'Event Organizer';

  @override
  void initState() {
    super.initState();
    final item = widget.initialItem;
    _nameController = TextEditingController(text: item?.name ?? '');
    _descriptionController = TextEditingController(
      text: item?.description ?? '',
    );
    _priceController = TextEditingController(
      text: item?.price != null
          ? item!.price!.toStringAsFixed(
              item.price!.truncateToDouble() == item.price ? 0 : 2,
            )
          : '',
    );
    _unitController = TextEditingController(
      text: item?.unit ?? (_isShop ? 'piece' : ''),
    );
    _quantityController = TextEditingController(
      text: item?.stockQuantity != null ? item!.stockQuantity.toString() : '',
    );
    _durationController = TextEditingController(
      text: item?.serviceDuration ?? (_isService ? '1 hour' : ''),
    );
    _venueController = TextEditingController(text: item?.eventVenue ?? '');
    _selectedCategory = item?.category;
    _isAvailable = item?.isAvailable ?? true;
    _selectedEventDate = item?.eventDate;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _unitController.dispose();
    _quantityController.dispose();
    _durationController.dispose();
    _venueController.dispose();
    super.dispose();
  }

  List<String> get _categoryOptions {
    if (_isShop) {
      return [
        'Grocery & Essentials',
        'Fruits & Vegetables',
        'Dairy & Bakery',
        'Beverages & Snacks',
        'Personal Care',
        'Home & Cleaning',
        'Electronics & Gadgets',
        'Clothing & Fashion',
        'Other Products',
      ];
    } else if (_isService) {
      return [
        'Plumbing & Water',
        'Electrical & Wiring',
        'AC & Cooling Repair',
        'Carpentry & Fitting',
        'Home Deep Cleaning',
        'Painting & Polishing',
        'Salon & Grooming',
        'Appliance Servicing',
        'Other Services',
      ];
    } else {
      return [
        'Music & Concert',
        'Food & Beverage Fest',
        'Sports Tournament',
        'Workshop & Learning',
        'Art & Cultural Show',
        'Comedy & Entertainment',
        'Community Meetup',
        'Other Events',
      ];
    }
  }

  Future<void> _pickEventDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate:
          _selectedEventDate ?? DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _selectedEventDate = picked;
      });
    }
  }

  void _saveItem() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final double? parsedPrice = _priceController.text.trim().isNotEmpty
        ? double.tryParse(_priceController.text.trim())
        : null;

    final int? parsedQty = _isShop && _quantityController.text.trim().isNotEmpty
        ? int.tryParse(_quantityController.text.trim())
        : null;

    final result = PartnerCatalogItem(
      id:
          widget.initialItem?.id ??
          'item_${DateTime.now().millisecondsSinceEpoch}',
      name: _nameController.text.trim(),
      category: _selectedCategory ?? _categoryOptions.first,
      description: _descriptionController.text.trim(),
      price: parsedPrice,
      unit: _isShop && _unitController.text.trim().isNotEmpty
          ? _unitController.text.trim()
          : null,
      isAvailable: _isAvailable,
      stockQuantity: parsedQty,
      serviceDuration: _isService && _durationController.text.trim().isNotEmpty
          ? _durationController.text.trim()
          : null,
      eventDate: _isEvent ? _selectedEventDate : null,
      eventVenue: _isEvent && _venueController.text.trim().isNotEmpty
          ? _venueController.text.trim()
          : null,
    );

    Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 600;
    final isEdit = widget.initialItem != null;

    final String titleText;
    if (_isShop) {
      titleText = isEdit ? 'Edit Product' : 'Add New Product';
    } else if (_isService) {
      titleText = isEdit ? 'Edit Service' : 'Add New Service';
    } else {
      titleText = isEdit ? 'Edit Event' : 'Add New Event';
    }

    final body = Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Color(0xFF171717),
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
          tooltip: 'Back',
        ),
        title: Text(
          titleText,
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF171717),
          ),
        ),
        centerTitle: true,
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          border: const Border(top: BorderSide(color: Color(0xFFEDEDED))),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF666666),
                    side: const BorderSide(color: Color(0xFFEDEDED)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(
                    'Cancel',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: _saveItem,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF6B00),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(
                    isEdit ? 'Save Changes' : 'Save to Catalog (Preview)',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Notice
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1E6),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFFCCAA)),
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
                        'Items saved here are for frontend preview in session memory. Real catalog publishing requires live account activation.',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: const Color(0xFF9A3412),
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Image Placeholder Box
              _buildFieldLabel('Item Image (Optional Preview)'),
              Container(
                height: 110,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFFEDEDED),
                    style: BorderStyle.solid,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(
                        color: Color(0xFFF5F5F5),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _isShop
                            ? Icons.shopping_bag_outlined
                            : (_isService
                                  ? Icons.build_outlined
                                  : Icons.celebration_outlined),
                        size: 22,
                        color: const Color(0xFF6B6B6B),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Photo upload preview',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF6B6B6B),
                      ),
                    ),
                    Text(
                      'Camera & gallery upload enabled in production',
                      style: GoogleFonts.poppins(
                        fontSize: 10.5,
                        color: const Color(0xFF9E9E9E),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // Name Field
              _buildFieldLabel(
                _isShop
                    ? 'Product Name *'
                    : (_isService ? 'Service Name *' : 'Event Title *'),
              ),
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: _inputDecoration(
                  _isShop
                      ? 'e.g. Organic Brown Rice 1kg'
                      : (_isService
                            ? 'e.g. AC Deep Cleaning Service'
                            : 'e.g. Weekend Music Festival'),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter a name';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Category Dropdown
              _buildFieldLabel('Category *'),
              DropdownButtonFormField<String>(
                initialValue: _selectedCategory,
                decoration: _inputDecoration('Select category'),
                items: _categoryOptions.map((cat) {
                  return DropdownMenuItem(
                    value: cat,
                    child: Text(
                      cat,
                      style: GoogleFonts.poppins(fontSize: 13.5),
                    ),
                  );
                }).toList(),
                onChanged: (val) {
                  setState(() {
                    _selectedCategory = val;
                  });
                },
                validator: (val) {
                  if (val == null || val.isEmpty) {
                    return 'Please select a category';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Price / Pricing
              _buildFieldLabel(
                _isShop
                    ? 'Price (₹) *'
                    : (_isService
                          ? 'Starting Price (₹) - Optional'
                          : 'Ticket Price (₹) - Leave blank for Free'),
              ),
              TextFormField(
                controller: _priceController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                ],
                decoration: _inputDecoration('0.00').copyWith(
                  prefixText: '₹ ',
                  prefixStyle: GoogleFonts.poppins(
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF171717),
                  ),
                ),
                validator: (val) {
                  if (_isShop && (val == null || val.trim().isEmpty)) {
                    return 'Please enter product price';
                  }
                  return null;
                },
              ),

              // Shop-Specific: Unit and Stock Quantity
              if (_isShop) ...[
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildFieldLabel('Unit (e.g. kg, piece, pack) *'),
                          TextFormField(
                            controller: _unitController,
                            decoration: _inputDecoration('e.g. piece, kg'),
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) {
                                return 'Enter unit';
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildFieldLabel('Available Qty (Optional)'),
                          TextFormField(
                            controller: _quantityController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            decoration: _inputDecoration('e.g. 50'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],

              // Service-Specific: Duration
              if (_isService) ...[
                const SizedBox(height: 16),
                _buildFieldLabel('Service Duration (e.g. 45 mins, 2 hours)'),
                TextFormField(
                  controller: _durationController,
                  decoration: _inputDecoration('e.g. 1 hour'),
                ),
              ],

              // Event-Specific: Date & Venue
              if (_isEvent) ...[
                const SizedBox(height: 16),
                _buildFieldLabel('Event Date (Optional)'),
                InkWell(
                  onTap: _pickEventDate,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFEDEDED)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _selectedEventDate != null
                              ? '${_selectedEventDate!.day}/${_selectedEventDate!.month}/${_selectedEventDate!.year}'
                              : 'Select event date',
                          style: GoogleFonts.poppins(
                            fontSize: 13.5,
                            color: _selectedEventDate != null
                                ? const Color(0xFF171717)
                                : const Color(0xFF999999),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Icon(
                          Icons.calendar_today_rounded,
                          size: 18,
                          color: Color(0xFFFF6B00),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _buildFieldLabel('Event Venue / Location (Optional)'),
                TextFormField(
                  controller: _venueController,
                  decoration: _inputDecoration(
                    'e.g. City Community Hall, Ground Floor',
                  ),
                ),
              ],

              const SizedBox(height: 16),

              // Description
              _buildFieldLabel('Description *'),
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: _inputDecoration(
                  'Provide clear specifications, features, or service scope...',
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter a description';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 18),

              // Availability Switch
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFEDEDED)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isShop
                              ? 'In-Stock Availability'
                              : (_isService
                                    ? 'Active Service Status'
                                    : 'Event Active / Accepting Bookings'),
                          style: GoogleFonts.poppins(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          _isAvailable
                              ? 'Item will be listed as available'
                              : 'Item will be marked unavailable',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: const Color(0xFF6B6B6B),
                          ),
                        ),
                      ],
                    ),
                    Switch.adaptive(
                      value: _isAvailable,
                      activeTrackColor: const Color(0xFFFF6B00),
                      onChanged: (val) => setState(() => _isAvailable = val),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );

    if (isDesktop) {
      return Scaffold(
        backgroundColor: const Color(0xFFF5F5F5),
        body: Center(
          child: Container(
            width: 410,
            height: 870,
            margin: const EdgeInsets.symmetric(vertical: 24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(38),
              border: Border.all(color: const Color(0xFFEDEDED), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: body,
          ),
        ),
      );
    }

    return body;
  }

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF171717),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.poppins(
        fontSize: 13,
        color: const Color(0xFF999999),
        fontWeight: FontWeight.w500,
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFEDEDED)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFEDEDED)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFFF6B00), width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
      ),
    );
  }
}
