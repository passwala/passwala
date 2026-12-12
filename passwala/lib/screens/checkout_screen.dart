import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../services/api_service.dart';
import '../services/location_service.dart';
import '../services/cart_service.dart';
import '../utils/format.dart';
import 'bookings_screen.dart';
import 'shop_categories_screen.dart';

/// Passwala – Screen 20: Checkout Screen
///
/// Features:
/// 1. Checkout Header:
///    - Back button returning to Cart (Screen 19)
///    - Title: "Checkout"
///    - Subtitle: "Review your order before proceeding."
/// 2. Delivery Address Section:
///    - Form with Name, Mobile Number, Flat/House No., Area, City, State, and PIN Code
///    - Client-side validation with helpful inline indicators
///    - Clean notice stating details are kept in active session only (no fake saved DB claim)
/// 3. Order Summary:
///    - Real cart items with quantities, unit prices, and subtotals
///    - Accurate subtotal and total calculations without fabricated charges
/// 4. Payment Method Selection:
///    - Selectable options: UPI, Credit/Debit Card, and Cash on Delivery
///    - Clear selected styling
///    - Notice banner indicating payment gateway integration is pending
/// 5. Place Order Button:
///    - Validates address form and non-empty cart
///    - Displays transparent modal dialog informing user that backend order placement is pending
///    - Never creates fake orders or claims payment completion
/// 6. Empty State Handling:
///    - Graceful empty cart banner with button to explore shops
/// 7. Responsive Desktop Wrapper:
///    - Max width constraint (480px) on wide viewports
class CheckoutScreen extends StatefulWidget {
  final VoidCallback? onHomeTap;
  final VoidCallback? onExploreTap;
  final VoidCallback? onBookingsTap;
  final VoidCallback? onProfileTap;

  const CheckoutScreen({
    super.key,
    this.onHomeTap,
    this.onExploreTap,
    this.onBookingsTap,
    this.onProfileTap,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _houseController = TextEditingController();
  final _areaController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _pinController = TextEditingController();

  String _selectedPaymentMethod = 'COD';
  bool _isPlacing = false;

  static final _uuid = RegExp(r'^[0-9a-f-]{36}$');

  /// True when every cart item is a real product from the Passwala server.
  bool _cartIsFromServer(CartService cart) =>
      cart.items.isNotEmpty &&
      cart.items.every(
        (i) => _uuid.hasMatch(i.product.id) && _uuid.hasMatch(i.shop?.id ?? ''),
      );

  /// Delivery fee per shop (the server charges each shop's fee once).
  double? _deliveryFee(CartService cart) {
    final fees = <String, double?>{
      for (final i in cart.items) i.shop?.id ?? '': i.shop?.deliveryFee,
    };
    if (fees.values.any((f) => f == null)) return null;
    return fees.values.fold<double>(0, (a, b) => a + b!);
  }

  @override
  void initState() {
    super.initState();
    _prefill();
  }

  /// Fill the form from the profile and the default saved address.
  Future<void> _prefill() async {
    final api = ApiService();
    final user = await api.getCurrentUser();
    if (!mounted || user == null) return;
    final phone = (user['phoneNumber'] ?? user['phone'] ?? '')
        .toString()
        .replaceAll(RegExp(r'\D'), '');
    setState(() {
      if (_nameController.text.isEmpty) {
        _nameController.text = user['displayName']?.toString() ?? '';
      }
      if (_phoneController.text.isEmpty && phone.length >= 10) {
        _phoneController.text = phone.substring(phone.length - 10);
      }
    });
    if (!await api.hasServerSession()) {
      _prefillFromLocation();
      return;
    }
    final r = await api.getAddresses();
    final list = r.data['addresses'] as List? ?? [];
    if (!mounted) return;
    if (!r.ok || list.isEmpty) {
      _prefillFromLocation();
      return;
    }
    final a = Map<String, dynamic>.from(list.first); // default comes first
    String v(String k) => a[k]?.toString() ?? '';
    setState(() {
      if (_houseController.text.isEmpty) {
        _houseController.text = v('house_flat').isNotEmpty
            ? v('house_flat')
            : v('full_address');
      }
      if (_areaController.text.isEmpty) _areaController.text = v('street_area');
      if (_cityController.text.isEmpty) _cityController.text = v('city');
      if (_stateController.text.isEmpty) _stateController.text = v('state');
      if (_pinController.text.isEmpty) _pinController.text = v('postal_code');
    });
  }

  /// No saved address yet: start from the location picked in the app.
  void _prefillFromLocation() {
    final loc = LocationService.instance.current;
    if (loc == null || !mounted) return;
    setState(() {
      final area = [
        if (loc.street.isNotEmpty) loc.street,
        if (loc.area.isNotEmpty && loc.area != loc.street) loc.area,
      ].join(', ');
      if (_areaController.text.isEmpty && area.isNotEmpty) {
        _areaController.text = area;
      }
      if (_cityController.text.isEmpty) _cityController.text = loc.city;
      if (_stateController.text.isEmpty) _stateController.text = loc.state;
      if (_pinController.text.isEmpty) _pinController.text = loc.postalCode;
    });
  }

  void _snack(String message, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: error
            ? const Color(0xFFEF4444)
            : AppColors.textPrimary,
        content: Text(
          message,
          style: GoogleFonts.poppins(fontSize: 13, color: Colors.white),
        ),
      ),
    );
  }

  /// Places one order per shop on the server.
  Future<void> _placeOnServer(CartService cart) async {
    final api = ApiService();
    if (!await api.hasServerSession()) {
      if (mounted) {
        _snack('Please log in with WhatsApp to place an order.', error: true);
      }
      return;
    }
    setState(() => _isPlacing = true);
    final references = <String>[];
    var total = 0.0;
    try {
      final house = _houseController.text.trim();
      final area = _areaController.text.trim();
      final here = LocationService.instance.current;
      final gps =
          here != null &&
              here.fromGps &&
              here.postalCode == _pinController.text.trim()
          ? here
          : null;
      final addressId = await api.ensureAddress(
        fullAddress: [house, area].where((x) => x.isNotEmpty).join(', '),
        postalCode: _pinController.text.trim(),
        fullName: _nameController.text.trim(),
        mobileNumber: _phoneController.text.trim(),
        houseFlat: house,
        streetArea: area,
        city: _cityController.text.trim(),
        state: _stateController.text.trim(),
        // Map point only when the PIN still matches the GPS location.
        latitude: gps?.latitude,
        longitude: gps?.longitude,
      );

      final byShop = <String, List<CartItem>>{};
      for (final item in cart.items) {
        byShop.putIfAbsent(item.shop!.id, () => []).add(item);
      }
      for (final entry in byShop.entries) {
        final r = await api.createBooking({
          'kind': 'shop_order',
          'shopId': entry.key,
          'addressId': addressId,
          'paymentMethod': _selectedPaymentMethod == 'WALLET'
              ? 'wallet'
              : 'cash',
          'items': [
            for (final i in entry.value)
              {'productId': i.product.id, 'quantity': i.quantity},
          ],
        });
        if (!r.ok) {
          throw '${entry.value.first.shop!.name}: ${r.error}';
        }
        references.add(r.data['booking']['reference'].toString());
        total += Fmt.toDouble(r.data['booking']['total']);
        // This shop's items are ordered; keep the rest if a later shop fails.
        for (final i in entry.value) {
          cart.removeItem(i.product.id);
        }
      }
    } catch (e) {
      if (mounted) {
        final done = references.isEmpty
            ? ''
            : ' (Placed: ${references.join(', ')})';
        _snack('$e$done', error: true);
      }
      return;
    } finally {
      if (mounted) setState(() => _isPlacing = false);
    }
    if (!mounted) return;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: Color(0xFF16A34A)),
            const SizedBox(width: 10),
            Text(
              'Order placed!',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
            ),
          ],
        ),
        content: Text(
          'Order ID: ${references.join(', ')}\n'
          'Total: ${Fmt.rupees(total)} '
          '(${_selectedPaymentMethod == 'WALLET' ? 'paid from wallet' : 'pay on delivery'})',
          style: GoogleFonts.poppins(fontSize: 13, height: 1.5),
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('View My Bookings'),
            ),
          ),
        ],
      ),
    );
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const BookingsScreen()),
      (route) => route.isFirst,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _houseController.dispose();
    _areaController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  void _handlePlaceOrder() {
    final cart = CartService.instance;
    if (cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Your cart is empty. Please add items before placing an order.',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
          backgroundColor: const Color(0xFFEF4444),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please fill in all required delivery address fields.',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
          backgroundColor: const Color(0xFFEF4444),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      return;
    }

    if (_isPlacing) return;
    if (_cartIsFromServer(cart)) {
      _placeOnServer(cart);
      return;
    }

    // Items that are not from the server cannot be ordered for real.
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.lightOrange,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.info_outline_rounded,
                color: AppColors.primary,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Order Placement',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF171717),
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Backend Integration Pending',
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Real order placement and payment gateway integration will be available in an upcoming release. No real order was placed and no payment was processed.',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF555555),
                height: 1.45,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFAFAFA),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFEDEDED)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Preview Summary',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF171717),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '• Name: ${_nameController.text.trim()}\n• Delivery Area: ${_areaController.text.trim()}, ${_cityController.text.trim()}\n• Payment Method: $_selectedPaymentMethod\n• Total: ₹${cart.subtotal.toStringAsFixed(cart.subtotal.truncateToDouble() == cart.subtotal ? 0 : 2)}',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF555555),
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'Understood',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _exploreShops() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ShopCategoriesScreen(
          onHomeTap: widget.onHomeTap,
          onExploreTap: widget.onExploreTap,
          onBookingsTap: widget.onBookingsTap,
          onProfileTap: widget.onProfileTap,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth > 600;

        Widget content = Scaffold(
          backgroundColor: const Color(0xFFFAFAFA),
          body: SafeArea(
            child: ListenableBuilder(
              listenable: CartService.instance,
              builder: (context, _) {
                final cart = CartService.instance;
                final isEmpty = cart.isEmpty;

                return Column(
                  children: [
                    // STEP 15: CHECKOUT HEADER
                    _buildHeader(),

                    // CONTENT OR EMPTY STATE
                    Expanded(
                      child: isEmpty
                          ? _buildEmptyState()
                          : SingleChildScrollView(
                              physics: const BouncingScrollPhysics(),
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                12,
                                16,
                                24,
                              ),
                              child: Form(
                                key: _formKey,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // STEP 16: DELIVERY ADDRESS
                                    _buildDeliveryAddressSection(),

                                    const SizedBox(height: 16),

                                    // STEP 17: ORDER SUMMARY
                                    _buildOrderSummarySection(cart),

                                    const SizedBox(height: 16),

                                    // STEP 18: PAYMENT METHOD SELECTION
                                    _buildPaymentMethodSection(),

                                    const SizedBox(height: 24),
                                  ],
                                ),
                              ),
                            ),
                    ),

                    // STEP 19: FIXED BOTTOM ACTION AREA
                    if (!isEmpty) _buildBottomBar(cart),
                  ],
                );
              },
            ),
          ),
        );

        if (isDesktop) {
          return Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 480),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: const Color(0xFFEDEDED)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: content,
            ),
          );
        }

        return content;
      },
    );
  }

  // ==========================================
  // STEP 15: CHECKOUT HEADER
  // ==========================================

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFEDEDED), width: 1)),
      ),
      child: Row(
        children: [
          // Back Button
          InkWell(
            onTap: () => Navigator.of(context).maybePop(),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFFFAFAFA),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFEDEDED)),
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 16,
                color: Color(0xFF171717),
              ),
            ),
          ),

          const SizedBox(width: 14),

          // Titles
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Checkout',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF171717),
                  ),
                ),
                Text(
                  'Review your order before proceeding.',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF6B6B6B),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // STEP 16: DELIVERY ADDRESS SECTION
  // ==========================================

  Widget _buildDeliveryAddressSection() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEDEDED)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: AppColors.lightOrange,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.location_on_outlined,
                  size: 18,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Delivery Address',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF171717),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Full Name
          _buildTextField(
            controller: _nameController,
            label: 'Full Name *',
            hint: 'Enter your full name',
            validator: (val) {
              if (val == null || val.trim().isEmpty) {
                return 'Please enter your name';
              }
              return null;
            },
          ),

          const SizedBox(height: 12),

          // Phone Number
          _buildTextField(
            controller: _phoneController,
            label: 'Mobile Number *',
            hint: '10-digit mobile number',
            keyboardType: TextInputType.phone,
            validator: (val) {
              if (val == null || val.trim().isEmpty) {
                return 'Please enter your mobile number';
              }
              if (val.trim().length < 10) {
                return 'Enter a valid 10-digit mobile number';
              }
              return null;
            },
          ),

          const SizedBox(height: 12),

          // Flat / House / Building
          _buildTextField(
            controller: _houseController,
            label: 'Flat / House / Building No. *',
            hint: 'e.g. Flat 402, Shivalik Residency',
            validator: (val) {
              if (val == null || val.trim().isEmpty) {
                return 'Please enter house/building details';
              }
              return null;
            },
          ),

          const SizedBox(height: 12),

          // Area / Street
          _buildTextField(
            controller: _areaController,
            label: 'Area / Street / Sector *',
            hint: 'e.g. Navrangpura, Near Commerce College',
            validator: (val) {
              if (val == null || val.trim().isEmpty) {
                return 'Please enter area or street';
              }
              return null;
            },
          ),

          const SizedBox(height: 12),

          // City & State Row
          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  controller: _cityController,
                  label: 'City *',
                  hint: 'e.g. Ahmedabad',
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Enter city';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildTextField(
                  controller: _stateController,
                  label: 'State *',
                  hint: 'e.g. Gujarat',
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Enter state';
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // PIN Code
          _buildTextField(
            controller: _pinController,
            label: 'PIN Code *',
            hint: '6-digit PIN code',
            keyboardType: TextInputType.number,
            validator: (val) {
              if (val == null || val.trim().isEmpty) {
                return 'Please enter PIN code';
              }
              if (val.trim().length < 6) {
                return 'Enter valid 6-digit PIN';
              }
              return null;
            },
          ),

          const SizedBox(height: 10),

          Text(
            'Your address is saved to your account for future orders.',
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF888888),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF171717),
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          validator: validator,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF171717),
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF9E9E9E),
            ),
            filled: true,
            fillColor: const Color(0xFFFAFAFA),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFEDEDED)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFEDEDED)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.primary,
                width: 1.5,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFEF4444)),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color(0xFFEF4444),
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // STEP 17: ORDER SUMMARY SECTION
  // ==========================================

  Widget _buildOrderSummarySection(CartService cart) {
    final subtotal = cart.subtotal;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEDEDED)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: AppColors.lightOrange,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.receipt_long_outlined,
                  size: 18,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Order Items (${cart.totalItemCount})',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF171717),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Items list
          ...cart.items.map((item) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.product.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF171717),
                          ),
                        ),
                        Text(
                          'Qty: ${item.quantity} × ₹${item.product.price.toStringAsFixed(item.product.price.truncateToDouble() == item.product.price ? 0 : 2)}',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            color: const Color(0xFF6B6B6B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '₹${item.subtotal.toStringAsFixed(item.subtotal.truncateToDouble() == item.subtotal ? 0 : 2)}',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF171717),
                    ),
                  ),
                ],
              ),
            );
          }),

          const Divider(height: 1, color: Color(0xFFEDEDED)),
          const SizedBox(height: 12),

          // Subtotal
          _buildSummaryLine(
            'Subtotal',
            '₹${subtotal.toStringAsFixed(subtotal.truncateToDouble() == subtotal ? 0 : 2)}',
          ),

          const SizedBox(height: 8),

          // Delivery info
          _buildSummaryLine(
            'Delivery Charges',
            _deliveryFee(cart) == null
                ? 'To be confirmed by shop'
                : _deliveryFee(cart) == 0
                ? 'Free'
                : Fmt.rupees(_deliveryFee(cart)),
            valueColor: const Color(0xFF6B6B6B),
          ),

          const SizedBox(height: 12),
          const Divider(height: 1, color: Color(0xFFEDEDED)),
          const SizedBox(height: 12),

          // Total
          _buildSummaryLine(
            'Total Payable',
            Fmt.rupees(subtotal + (_deliveryFee(cart) ?? 0)),
            isBold: true,
            fontSize: 16,
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryLine(
    String label,
    String value, {
    bool isBold = false,
    Color? valueColor,
    double fontSize = 13,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: fontSize,
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w400,
            color: isBold ? const Color(0xFF171717) : const Color(0xFF555555),
          ),
        ),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: fontSize,
            fontWeight: isBold ? FontWeight.w800 : FontWeight.w600,
            color: valueColor ?? const Color(0xFF171717),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // STEP 18: PAYMENT METHOD SECTION
  // ==========================================

  Widget _buildPaymentMethodSection() {
    final paymentMethods = [
      {
        'id': 'COD',
        'title': 'Cash on Delivery',
        'icon': Icons.payments_outlined,
      },
      {
        'id': 'WALLET',
        'title': 'Passwala Wallet',
        'icon': Icons.account_balance_wallet_outlined,
      },
    ];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEDEDED)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: AppColors.lightOrange,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.payment_outlined,
                  size: 18,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Payment Method',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF171717),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Payment option cards
          ...paymentMethods.map((method) {
            final isSelected = _selectedPaymentMethod == method['id'];
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: InkWell(
                onTap: () {
                  setState(() {
                    _selectedPaymentMethod = method['id'] as String;
                  });
                },
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.lightOrange.withValues(alpha: 0.5)
                        : const Color(0xFFFAFAFA),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : const Color(0xFFEDEDED),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        method['icon'] as IconData,
                        size: 20,
                        color: isSelected
                            ? AppColors.primary
                            : const Color(0xFF6B6B6B),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          method['title'] as String,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isSelected
                                ? const Color(0xFF171717)
                                : const Color(0xFF333333),
                          ),
                        ),
                      ),
                      Icon(
                        isSelected
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_off_rounded,
                        size: 20,
                        color: isSelected
                            ? AppColors.primary
                            : const Color(0xFF9E9E9E),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),

          const SizedBox(height: 12),

          // Notice banner
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.lock_outline_rounded,
                  size: 16,
                  color: Color(0xFF6B6B6B),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Pay in cash when your order arrives, or pay from your Passwala Wallet balance.',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF525252),
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // STEP 19: BOTTOM BAR
  // ==========================================

  Widget _buildBottomBar(CartService cart) {
    final subtotal = cart.subtotal;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(
          top: BorderSide(color: Color(0xFFEDEDED), width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton(
          onPressed: _isPlacing ? null : _handlePlaceOrder,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _isPlacing ? 'Placing order...' : 'Place Order',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                ),
              ),
              Text(
                Fmt.rupees(subtotal + (_deliveryFee(cart) ?? 0)),
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // STEP 20: CHECKOUT EMPTY STATE
  // ==========================================

  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.lightOrange,
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Icon(
                  Icons.remove_shopping_cart_outlined,
                  size: 38,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'No Items to Checkout',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF171717),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Your shopping cart is currently empty. Please add items to proceed with checkout.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF6B6B6B),
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _exploreShops,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'Explore Shops',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
