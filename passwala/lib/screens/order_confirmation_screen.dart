import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/feature_flags.dart';
import '../constants/app_colors.dart';
import '../models/order_invoice_model.dart';
import '../services/cart_service.dart';
import 'nearby_shops_screen.dart';
import 'order_invoice_screen.dart';
import 'order_tracking_screen.dart';
import 'shop_categories_screen.dart';

/// Passwala – Order Summary Data Carrier
class OrderSummaryData {
  final String? orderId;
  final ShopItem? shop;
  final List<CartItem> items;
  final String? deliveryAddress;
  final String? paymentMethod;
  final double totalAmount;
  final DateTime? orderDate;

  const OrderSummaryData({
    this.orderId,
    this.shop,
    this.items = const [],
    this.deliveryAddress,
    this.paymentMethod,
    this.totalAmount = 0.0,
    this.orderDate,
  });
}

/// Passwala – Screen 21: Order Confirmation Screen
///
/// Features:
/// 1. Success-style Illustration & Header:
///    - Custom vector checkmark / package illustration
///    - Heading: "Order Confirmation"
///    - Clear status explanation adhering to strict rules
/// 2. Pending-Backend State (when no genuine order ID exists):
///    - Transparent explanation that order placement requires backend integration
/// 3. Genuine Order Summary (when order data is supplied):
///    - Order reference section
///    - Shop information (name, category, address)
///    - Ordered product list with quantities and prices
///    - Delivery address summary & Payment method summary
///    - Final order total
/// 4. Action Buttons:
///    - "Track Order" button opening Screen 22 (Order Tracking)
///    - "Continue Shopping" button returning to explore shops
/// 5. Responsive Desktop Wrapper (> 600px)
class OrderConfirmationScreen extends StatelessWidget {
  final OrderSummaryData? order;
  final VoidCallback? onHomeTap;
  final VoidCallback? onExploreTap;
  final VoidCallback? onBookingsTap;
  final VoidCallback? onProfileTap;

  const OrderConfirmationScreen({
    super.key,
    this.order,
    this.onHomeTap,
    this.onExploreTap,
    this.onBookingsTap,
    this.onProfileTap,
  });

  void _trackOrder(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OrderTrackingScreen(
          order: order,
          onHomeTap: onHomeTap,
          onExploreTap: onExploreTap,
          onBookingsTap: onBookingsTap,
          onProfileTap: onProfileTap,
        ),
      ),
    );
  }

  void _continueShopping(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => ShopCategoriesScreen(
          onHomeTap: onHomeTap,
          onExploreTap: onExploreTap,
          onBookingsTap: onBookingsTap,
          onProfileTap: onProfileTap,
        ),
      ),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasGenuineOrder =
        order != null && order!.orderId != null && order!.orderId!.isNotEmpty;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth > 600;

        Widget content = Scaffold(
          backgroundColor: const Color(0xFFFAFAFA),
          body: SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              child: Column(
                children: [
                  // Top Back / Close row
                  Row(
                    children: [
                      InkWell(
                        onTap: () => Navigator.of(context).maybePop(),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.white,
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
                      const Spacer(),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // 1. Success-style Illustration
                  CustomPaint(
                    size: const Size(100, 100),
                    painter: _ConfirmationIllustrationPainter(
                      isConfirmed: hasGenuineOrder,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 2. Heading
                  Text(
                    'Order Confirmation',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF171717),
                    ),
                  ),

                  const SizedBox(height: 8),

                  // 3. Subtitle / Status Explanation
                  Text(
                    hasGenuineOrder
                        ? 'Your order reference has been received and is being verified.'
                        : 'Real order placement requires backend integration. No live transaction was processed.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF6B6B6B),
                      height: 1.45,
                    ),
                  ),

                  const SizedBox(height: 24),

                  if (!hasGenuineOrder) ...[
                    // PENDING BACKEND INTEGRATION CARD
                    _buildPendingBackendCard(),
                  ] else ...[
                    // GENUINE ORDER DETAILS
                    _buildOrderDetailsCard(),
                  ],

                  const SizedBox(height: 28),

                  // 10. Action Buttons
                  // Track Order Button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () => _trackOrder(context),
                      icon: const Icon(
                        Icons.local_shipping_outlined,
                        size: 18,
                        color: Colors.white,
                      ),
                      label: Text(
                        'Track Order',
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.2,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),

                  if (order != null &&
                      order!.orderId != null &&
                      order!.orderId!.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => OrderInvoiceScreen(
                                invoice: OrderInvoiceModel(
                                  orderReference: order!.orderId,
                                  shopName: order!.shop?.name,
                                  shopAddress: order!.shop?.address,
                                  items: order!.items.map((item) {
                                    return InvoiceItemRecord(
                                      productName: item.product.name,
                                      quantity: item.quantity,
                                      unitPrice: item.product.price,
                                    );
                                  }).toList(),
                                  subtotal: order!.items.fold<double>(
                                    0.0,
                                    (sum, item) => sum + item.subtotal,
                                  ),
                                  finalTotal: order!.totalAmount,
                                  paymentMethod: order!.paymentMethod,
                                  paymentStatus: 'Paid',
                                  orderDate: order!.orderDate ?? DateTime.now(),
                                ),
                              ),
                            ),
                          );
                        },
                        icon: const Icon(
                          Icons.receipt_long_outlined,
                          size: 18,
                          color: AppColors.primary,
                        ),
                        label: Text(
                          'View Tax Invoice',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.primary),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          backgroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 12),

                  // Continue Shopping Button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: OutlinedButton(
                      onPressed: () => _continueShopping(context),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFEDEDED)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        backgroundColor: Colors.white,
                      ),
                      child: Text(
                        'Continue Shopping',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF171717),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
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
  // PENDING BACKEND INTEGRATION CARD
  // ==========================================

  Widget _buildPendingBackendCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFEDEDED)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.lightOrange,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.hourglass_top_rounded,
                  color: AppColors.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pending Backend Integration',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF171717),
                      ),
                    ),
                    Text(
                      'Live order creation is awaiting server setup',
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
          const SizedBox(height: 16),
          const Divider(height: 1, color: Color(0xFFEDEDED)),
          const SizedBox(height: 14),
          Text(
            'What will happen when backend is connected:',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF171717),
            ),
          ),
          const SizedBox(height: 10),
          _buildFeatureBullet(
            'Unique order reference ID generated by server database',
          ),
          _buildFeatureBullet(
            'Instant store notification and real-time inventory deduction',
          ),
          _buildFeatureBullet(
            FeatureFlags.showRides
                ? 'Live order status updates and driver dispatch coordination'
                : 'Live order status updates and delivery coordination',
          ),
          _buildFeatureBullet(
            'Digital payment receipt and verified tax invoice',
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureBullet(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.check_circle_outline_rounded,
            size: 16,
            color: AppColors.primary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF555555),
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // GENUINE ORDER DETAILS CARD
  // ==========================================

  Widget _buildOrderDetailsCard() {
    final ord = order!;
    final shop = ord.shop;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFEDEDED)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 4. Order Reference Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Order ID',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF6B6B6B),
                ),
              ),
              Text(
                '#${ord.orderId}',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF171717),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),
          const Divider(height: 1, color: Color(0xFFEDEDED)),
          const SizedBox(height: 14),

          // 5. Shop Information
          if (shop != null) ...[
            Text(
              'Shop Information',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF171717),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              shop.name,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
            if (shop.address != null && shop.address!.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                shop.address!,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF6B6B6B),
                ),
              ),
            ],
            const SizedBox(height: 14),
            const Divider(height: 1, color: Color(0xFFEDEDED)),
            const SizedBox(height: 14),
          ],

          // 6. Ordered Product List
          if (ord.items.isNotEmpty) ...[
            Text(
              'Ordered Items (${ord.items.length})',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF171717),
              ),
            ),
            const SizedBox(height: 10),
            ...ord.items.map((item) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${item.quantity} × ${item.product.name}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF333333),
                        ),
                      ),
                    ),
                    Text(
                      '₹${item.subtotal.toStringAsFixed(item.subtotal.truncateToDouble() == item.subtotal ? 0 : 2)}',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF171717),
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 8),
            const Divider(height: 1, color: Color(0xFFEDEDED)),
            const SizedBox(height: 14),
          ],

          // 7. Delivery Address Summary
          if (ord.deliveryAddress != null &&
              ord.deliveryAddress!.isNotEmpty) ...[
            Text(
              'Delivery Address',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF171717),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              ord.deliveryAddress!,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF555555),
              ),
            ),
            const SizedBox(height: 14),
            const Divider(height: 1, color: Color(0xFFEDEDED)),
            const SizedBox(height: 14),
          ],

          // 8. Payment Method Summary
          if (ord.paymentMethod != null && ord.paymentMethod!.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Payment Method',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF6B6B6B),
                  ),
                ),
                Text(
                  ord.paymentMethod!,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF171717),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const Divider(height: 1, color: Color(0xFFEDEDED)),
            const SizedBox(height: 14),
          ],

          // 9. Order Total
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Paid',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF171717),
                ),
              ),
              Text(
                '₹${ord.totalAmount.toStringAsFixed(ord.totalAmount.truncateToDouble() == ord.totalAmount ? 0 : 2)}',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ==========================================
// CONFIRMATION VECTOR PAINTER
// ==========================================

class _ConfirmationIllustrationPainter extends CustomPainter {
  final bool isConfirmed;

  const _ConfirmationIllustrationPainter({required this.isConfirmed});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Warm background halo
    final haloPaint = Paint()
      ..color = AppColors.lightOrange.withValues(alpha: 0.85)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 44, haloPaint);

    // Inner circle
    final innerPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    canvas.drawCircle(center, 30, innerPaint);
    canvas.drawCircle(center, 30, borderPaint);

    if (isConfirmed) {
      // Checkmark icon
      final checkPaint = Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      final path = Path()
        ..moveTo(center.dx - 12, center.dy + 1)
        ..lineTo(center.dx - 3, center.dy + 10)
        ..lineTo(center.dx + 13, center.dy - 7);
      canvas.drawPath(path, checkPaint);
    } else {
      // Hourglass outline
      final iconPaint = Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      final path = Path()
        ..moveTo(center.dx - 10, center.dy - 12)
        ..lineTo(center.dx + 10, center.dy - 12)
        ..lineTo(center.dx - 10, center.dy + 12)
        ..lineTo(center.dx + 10, center.dy + 12)
        ..close();
      canvas.drawPath(path, iconPaint);
    }

    // Sparkle accents
    final dotPaint = Paint()..color = const Color(0xFFFF8A24);
    canvas.drawCircle(Offset(center.dx + 34, center.dy - 24), 3.5, dotPaint);
    canvas.drawCircle(Offset(center.dx - 30, center.dy + 20), 2.5, dotPaint);
  }

  @override
  bool shouldRepaint(covariant _ConfirmationIllustrationPainter oldDelegate) =>
      oldDelegate.isConfirmed != isConfirmed;
}
