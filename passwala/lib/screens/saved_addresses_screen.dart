import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/saved_address_model.dart';
import '../services/api_service.dart';
import 'add_edit_address_screen.dart';
export '../models/saved_address_model.dart';

class SavedAddressesScreen extends StatefulWidget {
  final List<AddressItem>? initialAddresses;

  const SavedAddressesScreen({super.key, this.initialAddresses});

  @override
  State<SavedAddressesScreen> createState() => _SavedAddressesScreenState();
}

class _SavedAddressesScreenState extends State<SavedAddressesScreen> {
  // Empty by default: strictly no fabricated addresses
  late List<AddressItem> _addresses;
  String _selectedCategoryFilter = 'All';

  @override
  void initState() {
    super.initState();
    _addresses = List.from(widget.initialAddresses ?? []);
    if (widget.initialAddresses == null) _loadFromServer();
  }

  bool _online = false; // true when addresses are saved on the server

  Future<void> _loadFromServer() async {
    final api = ApiService();
    if (!await api.hasServerSession()) return;
    final r = await api.getAddresses();
    if (!mounted) return;
    if (!r.ok) {
      _showError(r.error);
      return;
    }
    setState(() {
      _online = true;
      _addresses = (r.data['addresses'] as List? ?? [])
          .map((a) => AddressItem.fromServer(Map<String, dynamic>.from(a)))
          .toList();
    });
  }

  void _showError(String? message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFFDC2626),
        behavior: SnackBarBehavior.floating,
        content: Text(
          message ?? 'Something went wrong.',
          style: GoogleFonts.poppins(fontSize: 12.5, color: Colors.white),
        ),
      ),
    );
  }

  Future<void> _setDefaultAddress(String id) async {
    if (_online) {
      final r = await ApiService().updateAddress(id, {'isDefault': true});
      if (!mounted) return;
      if (!r.ok) return _showError(r.error);
    }
    setState(() {
      _addresses = _addresses.map((addr) {
        return addr.copyWith(isDefault: addr.id == id);
      }).toList();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Default delivery address updated.',
          style: GoogleFonts.poppins(fontSize: 12.5),
        ),
        backgroundColor: const Color(0xFF171717),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _deleteAddress(String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Delete Address?',
          style: GoogleFonts.poppins(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF171717),
          ),
        ),
        content: Text(
          'Are you sure you want to remove this address from your session?',
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: const Color(0xFF666666),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF6B6B6B),
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              if (_online) {
                final r = await ApiService().deleteAddress(id);
                if (!mounted) return;
                if (!r.ok) return _showError(r.error);
                await _loadFromServer();
                if (!mounted) return;
              } else {
                setState(() {
                  _addresses.removeWhere((a) => a.id == id);
                });
              }
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Address deleted.',
                    style: GoogleFonts.poppins(fontSize: 12.5),
                  ),
                  backgroundColor: const Color(0xFF171717),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              'Delete',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddressFormModal({AddressItem? existingAddress}) async {
    final result = await Navigator.push<AddressItem>(
      context,
      MaterialPageRoute(
        builder: (_) => AddEditAddressScreen(existingAddress: existingAddress),
      ),
    );

    if (result != null && mounted && _online) {
      final api = ApiService();
      final r = existingAddress != null
          ? await api.updateAddress(existingAddress.id, result.toServer())
          : await api.addAddress(result.toServer());
      if (!mounted) return;
      if (!r.ok) return _showError(r.error);
      await _loadFromServer();
      return;
    }

    if (result != null && mounted) {
      setState(() {
        if (existingAddress != null) {
          final idx = _addresses.indexWhere((a) => a.id == existingAddress.id);
          if (idx != -1) {
            _addresses[idx] = result;
          }
        } else {
          if (_addresses.isEmpty) {
            _addresses.add(result.copyWith(isDefault: true));
          } else {
            if (result.isDefault) {
              _addresses = _addresses
                  .map((a) => a.copyWith(isDefault: false))
                  .toList();
            }
            _addresses.add(result);
          }
        }
      });
    }
  }

  List<AddressItem> get _filteredAddresses {
    if (_selectedCategoryFilter == 'All') return _addresses;
    return _addresses
        .where((a) => a.category == _selectedCategoryFilter)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 600;

    Widget body = Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 20,
            color: Color(0xFF171717),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Saved Addresses',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF171717),
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFFEDEDED), height: 1),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Notice Banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1E6),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFFFD8BF)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      color: Color(0xFFFF6B00),
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Addresses are currently stored only in this frontend preview session.',
                        style: GoogleFonts.poppins(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          height: 1.4,
                          color: const Color(0xFF171717),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Category Filter Row
              Row(
                children: ['All', 'Home', 'Work', 'Other'].map((cat) {
                  final isSelected = _selectedCategoryFilter == cat;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: FilterChip(
                      selected: isSelected,
                      label: Text(cat),
                      labelStyle: GoogleFonts.poppins(
                        fontSize: 12.5,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: isSelected
                            ? Colors.white
                            : const Color(0xFF171717),
                      ),
                      backgroundColor: Colors.white,
                      selectedColor: const Color(0xFFFF6B00),
                      side: BorderSide(
                        color: isSelected
                            ? const Color(0xFFFF6B00)
                            : const Color(0xFFEDEDED),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      onSelected: (selected) {
                        setState(() {
                          _selectedCategoryFilter = cat;
                        });
                      },
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 16),

              // Add New Address Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: () => _showAddressFormModal(),
                  icon: const Icon(
                    Icons.add_location_alt_outlined,
                    size: 18,
                    color: Color(0xFFFF6B00),
                  ),
                  label: Text(
                    'Add New Address',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFFFF6B00),
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFFFF6B00)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Address List or Empty State
              if (_filteredAddresses.isEmpty)
                _buildEmptyState()
              else
                Column(
                  children: _filteredAddresses
                      .map((addr) => _buildAddressCard(addr))
                      .toList(),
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

  Widget _buildEmptyState() {
    final hasAny = _addresses.isNotEmpty;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFEDEDED)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Color(0xFFFFF1E6),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.location_off_outlined,
              size: 38,
              color: Color(0xFFFF6B00),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            hasAny ? 'No Addresses In This Category' : 'No Saved Addresses',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF171717),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            hasAny
                ? 'Try selecting "All" to view your session addresses.'
                : 'You have not added any delivery addresses yet. Tap "Add New Address" above to create an address preview.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 12.5,
              height: 1.4,
              color: const Color(0xFF6B6B6B),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddressCard(AddressItem addr) {
    IconData categoryIcon = Icons.location_on_outlined;
    if (addr.category == 'Home') categoryIcon = Icons.home_outlined;
    if (addr.category == 'Work') categoryIcon = Icons.work_outline_rounded;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: addr.isDefault
              ? const Color(0xFFFF6B00)
              : const Color(0xFFEDEDED),
          width: addr.isDefault ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1E6),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  categoryIcon,
                  size: 18,
                  color: const Color(0xFFFF6B00),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                addr.label.isNotEmpty ? addr.label : addr.category,
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF171717),
                ),
              ),
              const SizedBox(width: 8),
              if (addr.isDefault)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF6B00),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'Default',
                    style: GoogleFonts.poppins(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              const Spacer(),
              PopupMenuButton<String>(
                icon: const Icon(
                  Icons.more_vert_rounded,
                  size: 20,
                  color: Color(0xFF888888),
                ),
                onSelected: (val) {
                  if (val == 'edit') {
                    _showAddressFormModal(existingAddress: addr);
                  } else if (val == 'default') {
                    _setDefaultAddress(addr.id);
                  } else if (val == 'delete') {
                    _deleteAddress(addr.id);
                  }
                },
                itemBuilder: (context) => [
                  if (!addr.isDefault)
                    PopupMenuItem(
                      value: 'default',
                      child: Row(
                        children: [
                          const Icon(
                            Icons.check_circle_outline_rounded,
                            size: 18,
                            color: Color(0xFFFF6B00),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Set as Default',
                            style: GoogleFonts.poppins(fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        const Icon(
                          Icons.edit_outlined,
                          size: 18,
                          color: Color(0xFF555555),
                        ),
                        const SizedBox(width: 8),
                        Text('Edit', style: GoogleFonts.poppins(fontSize: 13)),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        const Icon(
                          Icons.delete_outline_rounded,
                          size: 18,
                          color: Colors.redAccent,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Delete',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: Colors.redAccent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            addr.fullAddress,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: const Color(0xFF444444),
              height: 1.4,
            ),
          ),
          if (addr.landmark.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              'Landmark: ${addr.landmark}',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: const Color(0xFF6B6B6B),
              ),
            ),
          ],
          const SizedBox(height: 4),
          Text(
            '${addr.city}, ${addr.state} - ${addr.postalCode}',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF666666),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddressFormSheet extends StatefulWidget {
  final AddressItem? existingAddress;
  final ValueChanged<AddressItem> onSave;

  const _AddressFormSheet({required this.onSave}) : existingAddress = null;

  @override
  State<_AddressFormSheet> createState() => _AddressFormSheetState();
}

class _AddressFormSheetState extends State<_AddressFormSheet> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _labelController;
  late TextEditingController _addressController;
  late TextEditingController _landmarkController;
  late TextEditingController _cityController;
  late TextEditingController _stateController;
  late TextEditingController _pincodeController;

  String _category = 'Home';

  @override
  void initState() {
    super.initState();
    final a = widget.existingAddress;
    _category = a?.category ?? 'Home';
    _labelController = TextEditingController(text: a?.label ?? '');
    _addressController = TextEditingController(text: a?.fullAddress ?? '');
    _landmarkController = TextEditingController(text: a?.landmark ?? '');
    _cityController = TextEditingController(text: a?.city ?? '');
    _stateController = TextEditingController(text: a?.state ?? '');
    _pincodeController = TextEditingController(text: a?.postalCode ?? '');
  }

  @override
  void dispose() {
    _labelController.dispose();
    _addressController.dispose();
    _landmarkController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pincodeController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final item = AddressItem(
        id:
            widget.existingAddress?.id ??
            DateTime.now().millisecondsSinceEpoch.toString(),
        label: _labelController.text.trim().isNotEmpty
            ? _labelController.text.trim()
            : _category,
        category: _category,
        fullAddress: _addressController.text.trim(),
        landmark: _landmarkController.text.trim(),
        city: _cityController.text.trim(),
        state: _stateController.text.trim(),
        postalCode: _pincodeController.text.trim(),
        isDefault: widget.existingAddress?.isDefault ?? false,
      );
      widget.onSave(item);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.existingAddress != null
                        ? 'Edit Address'
                        : 'Add New Address',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF171717),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 20,
                      color: Color(0xFF6B6B6B),
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Category Selector
              Text(
                'Address Type',
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: ['Home', 'Work', 'Other'].map((cat) {
                  final isSelected = _category == cat;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ChoiceChip(
                      label: Text(cat),
                      selected: isSelected,
                      labelStyle: GoogleFonts.poppins(
                        fontSize: 12.5,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: isSelected
                            ? Colors.white
                            : const Color(0xFF171717),
                      ),
                      selectedColor: const Color(0xFFFF6B00),
                      backgroundColor: const Color(0xFFF7F7F7),
                      side: BorderSide(
                        color: isSelected
                            ? const Color(0xFFFF6B00)
                            : const Color(0xFFEDEDED),
                      ),
                      onSelected: (selected) {
                        if (selected) setState(() => _category = cat);
                      },
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 14),

              // Label
              _buildFieldLabel('Address Label (Optional)'),
              TextFormField(
                controller: _labelController,
                decoration: _sheetInputDecoration(
                  hint: 'e.g. My Apartment, Branch Office',
                ),
              ),
              const SizedBox(height: 12),

              // Full Address
              _buildFieldLabel('Full Address *'),
              TextFormField(
                controller: _addressController,
                maxLines: 2,
                decoration: _sheetInputDecoration(
                  hint: 'House/Flat No., Building name, Street address',
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Address cannot be empty';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),

              // Landmark
              _buildFieldLabel('Landmark'),
              TextFormField(
                controller: _landmarkController,
                decoration: _sheetInputDecoration(
                  hint: 'e.g. Near City Garden, Behind Metro Station',
                ),
              ),
              const SizedBox(height: 12),

              // City & State
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildFieldLabel('City *'),
                        TextFormField(
                          controller: _cityController,
                          decoration: _sheetInputDecoration(hint: 'City'),
                          validator: (val) => val == null || val.trim().isEmpty
                              ? 'Enter city'
                              : null,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildFieldLabel('State *'),
                        TextFormField(
                          controller: _stateController,
                          decoration: _sheetInputDecoration(hint: 'State'),
                          validator: (val) => val == null || val.trim().isEmpty
                              ? 'Enter state'
                              : null,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Postal Code
              _buildFieldLabel('Postal Code / PIN *'),
              TextFormField(
                controller: _pincodeController,
                keyboardType: TextInputType.number,
                decoration: _sheetInputDecoration(hint: '6-digit PIN code'),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Enter postal code';
                  }
                  if (val.trim().length < 4) {
                    return 'Enter valid postal code';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF6B00),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    widget.existingAddress != null
                        ? 'Update Address'
                        : 'Save Address',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4.0),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF171717),
        ),
      ),
    );
  }

  InputDecoration _sheetInputDecoration({required String hint}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.poppins(
        color: const Color(0xFFAAAAAA),
        fontSize: 13,
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFEDEDED)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFFF6B00), width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
      ),
    );
  }
}
