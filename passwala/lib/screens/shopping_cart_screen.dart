import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../services/cart_service.dart';
import 'checkout_screen.dart';
import 'shop_categories_screen.dart';

/// Passwala – Screen 19: Shopping Cart Screen
///
/// Features:
/// 1. Cart Header:
///    - Back button, "My Cart" title, and item count badge only when items exist
///    - "Clear Cart" action button when items are present
/// 2. Cart Items List:
///    - Product thumbnail or placeholder, title, shop name, unit price
///    - Quantity increment / decrement controls with immediate state synchronization
///    - Delete / remove item button
///    - Item subtotal calculation
/// 3. Price Summary Section:
///    - Subtotal calculation based on actual cart items
///    - Delivery fee and tax notice ("Calculated at checkout") without fake charges
///    - Final calculated total
/// 4. Cart Actions:
///    - "Continue Shopping" secondary action
///    - "Proceed to Checkout" primary CTA button linking to Screen 20
/// 5. Clean Empty State:
///    - Heading: "Your Cart is Empty"
///    - Description: "Explore nearby shops and add products you love."
///    - Custom vector shopping illustration
///    - "Explore Shops" button routing to Screen 13 / 14
/// 6. Responsive Desktop Wrapper:
///    - Max width constraint (480px) on wide viewports
class ShoppingCartScreen extends StatefulWidget {
  final VoidCallback? onHomeTap;
  final VoidCallback? onExploreTap;
  final VoidCallback? onBookingsTap;
  final VoidCallback? onProfileTap;

  const ShoppingCartScreen({
    super.key,
    this.onHomeTap,
    this.onExploreTap,
    this.onBookingsTap,
    this.onProfileTap,
  });

  @override
  State<ShoppingCartScreen> createState() => _ShoppingCartScreenState();
}

class _ShoppingCartScreenState extends State<ShoppingCartScreen> {
  void _confirmClearCart() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Clear Cart',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF171717),
          ),
        ),
        content: Text(
          'Are you sure you want to remove all items from your cart?',
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF555555),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                color: const Color(0xFF6B6B6B),
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              CartService.instance.clear();
              Navigator.of(ctx).pop();
            },
            child: Text(
              'Clear All',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700,
                color: const Color(0xFFEF4444),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _proceedToCheckout() {
    if (CartService.instance.isEmpty) return;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CheckoutScreen(
          onHomeTap: widget.onHomeTap,
          onExploreTap: widget.onExploreTap,
          onBookingsTap: widget.onBookingsTap,
          onProfileTap: widget.onProfileTap,
        ),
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
                final items = cart.items;
                final isEmpty = items.isEmpty;

                return Column(
                  children: [
                    // STEP 9: CART HEADER
                    _buildCartHeader(items.length),

                    // STEP 10, 11 & 12: ITEMS LIST OR EMPTY STATE
                    Expanded(
                      child: isEmpty
                          ? _buildEmptyCart()
                          : SingleChildScrollView(
                              physics: const BouncingScrollPhysics(),
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                12,
                                16,
                                24,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Cart Items List
                                  ...List.generate(items.length, (index) {
                                    final cartItem = items[index];
                                    return Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 12,
                                      ),
                                      child: _CartItemCard(cartItem: cartItem),
                                    );
                                  }),

                                  const SizedBox(height: 12),

                                  // STEP 11: PRICE SUMMARY
                                  _buildPriceSummary(cart),
                                ],
                              ),
                            ),
                    ),

                    // STEP 13: CART ACTIONS BOTTOM BAR
                    if (!isEmpty) _buildCartActionsBottomBar(cart),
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
  // STEP 9: CART HEADER
  // ==========================================

  Widget _buildCartHeader(int itemCount) {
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

          // Title & Item Count
          Expanded(
            child: Row(
              children: [
                Text(
                  'My Cart',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF171717),
                  ),
                ),
                if (itemCount > 0) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.lightOrange,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '$itemCount item${itemCount > 1 ? "s" : ""}',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Clear cart button
          if (itemCount > 0)
            InkWell(
              onTap: _confirmClearCart,
              borderRadius: BorderRadius.circular(10),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Text(
                  'Clear',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFFEF4444),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ==========================================
  // STEP 11: PRICE SUMMARY
  // ==========================================

  Widget _buildPriceSummary(CartService cart) {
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
          Text(
            'Order Summary',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF171717),
            ),
          ),
          const SizedBox(height: 14),

          // Subtotal
          _buildSummaryRow(
            label: 'Subtotal (${cart.totalItemCount} items)',
            value:
                '₹${subtotal.toStringAsFixed(subtotal.truncateToDouble() == subtotal ? 0 : 2)}',
            isBold: false,
          ),

          const SizedBox(height: 10),

          // Delivery fee notice
          _buildSummaryRow(
            label: 'Delivery Fee',
            value: 'Calculated at checkout',
            valueColor: const Color(0xFF6B6B6B),
            isBold: false,
          ),

          const SizedBox(height: 10),

          // Taxes & Discounts notice
          _buildSummaryRow(
            label: 'Taxes & Discounts',
            value: 'Applicable at checkout',
            valueColor: const Color(0xFF6B6B6B),
            isBold: false,
          ),

          const SizedBox(height: 14),
          const Divider(height: 1, color: Color(0xFFEDEDED)),
          const SizedBox(height: 14),

          // Final Total
          _buildSummaryRow(
            label: 'Estimated Total',
            value:
                '₹${subtotal.toStringAsFixed(subtotal.truncateToDouble() == subtotal ? 0 : 2)}',
            isBold: true,
            valueColor: const Color(0xFF171717),
            fontSize: 17,
          ),

          const SizedBox(height: 10),

          Text(
            'Final charges and delivery slots will be confirmed at checkout.',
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

  Widget _buildSummaryRow({
    required String label,
    required String value,
    bool isBold = false,
    Color? valueColor,
    double fontSize = 14,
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
            fontWeight: isBold ? FontWeight.w800 : FontWeight.w500,
            color:
                valueColor ??
                (isBold ? const Color(0xFF171717) : const Color(0xFF171717)),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // STEP 12: EMPTY CART
  // ==========================================

  Widget _buildEmptyCart() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomPaint(
              size: const Size(120, 120),
              painter: _CartEmptyIllustrationPainter(),
            ),
            const SizedBox(height: 24),
            Text(
              'Your Cart is Empty',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF171717),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Explore nearby shops and add products you love.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF6B6B6B),
                height: 1.5,
              ),
            ),
            const SizedBox(height: 28),
            ElevatedButton(
              onPressed: _exploreShops,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                'Explore Shops',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // STEP 13: CART ACTIONS BOTTOM BAR
  // ==========================================

  Widget _buildCartActionsBottomBar(CartService cart) {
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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Continue Shopping link
          GestureDetector(
            onTap: () => Navigator.of(context).maybePop(),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                'Continue Shopping',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF6B6B6B),
                ),
              ),
            ),
          ),

          // Proceed to Checkout Button
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _proceedToCheckout,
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
                    'Proceed to Checkout',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.2,
                    ),
                  ),
                  Text(
                    '₹${subtotal.toStringAsFixed(subtotal.truncateToDouble() == subtotal ? 0 : 2)}',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// REUSABLE CART ITEM CARD (STEP 10)
// ==========================================

class _CartItemCard extends StatelessWidget {
  final CartItem cartItem;

  const _CartItemCard({required this.cartItem});

  @override
  Widget build(BuildContext context) {
    final product = cartItem.product;
    final shop = cartItem.shop;
    final hasImage =
        product.imageUrl != null && product.imageUrl!.trim().isNotEmpty;
    final subtotal = cartItem.subtotal;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEDEDED)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product Thumbnail
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 72,
              height: 72,
              color: const Color(0xFFFAFAFA),
              child: hasImage
                  ? Image.network(
                      product.imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          _buildThumbPlaceholder(),
                    )
                  : _buildThumbPlaceholder(),
            ),
          ),

          const SizedBox(width: 12),

          // Item Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product Title & Remove Button
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        product.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF171717),
                          height: 1.25,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: () {
                        CartService.instance.removeItem(product.id);
                      },
                      borderRadius: BorderRadius.circular(8),
                      child: const Padding(
                        padding: EdgeInsets.all(2),
                        child: Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: Color(0xFF9E9E9E),
                        ),
                      ),
                    ),
                  ],
                ),

                // Shop Name if available
                if (shop != null && shop.name.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    shop.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: AppColors.primary,
                    ),
                  ),
                ],

                // Unit Price
                const SizedBox(height: 4),
                Text(
                  '₹${product.price.toStringAsFixed(product.price.truncateToDouble() == product.price ? 0 : 2)} each',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF6B6B6B),
                  ),
                ),

                const SizedBox(height: 8),

                // Quantity Controls & Item Subtotal
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Quantity Pill
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFFAFAFA),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFEDEDED)),
                      ),
                      child: Row(
                        children: [
                          InkWell(
                            onTap: () {
                              CartService.instance.updateQuantity(
                                product.id,
                                cartItem.quantity - 1,
                              );
                            },
                            borderRadius: const BorderRadius.horizontal(
                              left: Radius.circular(8),
                            ),
                            child: const Padding(
                              padding: EdgeInsets.all(6),
                              child: Icon(
                                Icons.remove_rounded,
                                size: 16,
                                color: Color(0xFF171717),
                              ),
                            ),
                          ),
                          Container(
                            constraints: const BoxConstraints(minWidth: 28),
                            alignment: Alignment.center,
                            child: Text(
                              '${cartItem.quantity}',
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF171717),
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: () {
                              CartService.instance.updateQuantity(
                                product.id,
                                cartItem.quantity + 1,
                              );
                            },
                            borderRadius: const BorderRadius.horizontal(
                              right: Radius.circular(8),
                            ),
                            child: const Padding(
                              padding: EdgeInsets.all(6),
                              child: Icon(
                                Icons.add_rounded,
                                size: 16,
                                color: Color(0xFF171717),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Subtotal
                    Text(
                      '₹${subtotal.toStringAsFixed(subtotal.truncateToDouble() == subtotal ? 0 : 2)}',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF171717),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildThumbPlaceholder() {
    return Container(
      color: AppColors.lightOrange.withValues(alpha: 0.5),
      child: const Center(
        child: Icon(
          Icons.inventory_2_outlined,
          size: 24,
          color: AppColors.primary,
        ),
      ),
    );
  }
}

// ==========================================
// MINIMAL CART EMPTY ILLUSTRATION PAINTER
// ==========================================

class _CartEmptyIllustrationPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Warm background circle
    final haloPaint = Paint()
      ..color = AppColors.lightOrange.withValues(alpha: 0.8)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 48, haloPaint);

    // Cart wireframe body
    final cartPaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final cartPath = Path()
      ..moveTo(center.dx - 32, center.dy - 16)
      ..lineTo(center.dx - 22, center.dy - 16)
      ..lineTo(center.dx - 12, center.dy + 12)
      ..lineTo(center.dx + 22, center.dy + 12)
      ..lineTo(center.dx + 28, center.dy - 10)
      ..lineTo(center.dx - 18, center.dy - 10);
    canvas.drawPath(cartPath, cartPaint);

    // Cart wheels
    final wheelPaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(center.dx - 8, center.dy + 20), 4, wheelPaint);
    canvas.drawCircle(Offset(center.dx + 18, center.dy + 20), 4, wheelPaint);

    // Small sparkles
    final sparklePaint = Paint()..color = const Color(0xFFFF8A24);
    canvas.drawCircle(Offset(center.dx + 28, center.dy - 22), 3, sparklePaint);
    canvas.drawCircle(Offset(center.dx - 26, center.dy + 4), 2, sparklePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
