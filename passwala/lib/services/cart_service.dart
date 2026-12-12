import 'package:flutter/foundation.dart';
import '../screens/nearby_shops_screen.dart';
import '../screens/product_listing_screen.dart';

/// Passwala – Cart Item Model
class CartItem {
  final ProductItem product;
  final ShopItem? shop;
  int quantity;

  CartItem({required this.product, this.shop, this.quantity = 1});

  double get subtotal => product.price * quantity;

  CartItem copyWith({ProductItem? product, ShopItem? shop, int? quantity}) {
    return CartItem(
      product: product ?? this.product,
      shop: shop ?? this.shop,
      quantity: quantity ?? this.quantity,
    );
  }
}

/// Passwala – Shared Frontend-Only Cart Service
///
/// Keeps cart data available in-memory across Screens 18, 19, and 20
/// during the active application session without external state-management dependencies.
class CartService extends ChangeNotifier {
  CartService._internal();
  static final CartService instance = CartService._internal();

  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);

  bool get isEmpty => _items.isEmpty;
  bool get isNotEmpty => _items.isNotEmpty;

  int get totalItemCount =>
      _items.fold<int>(0, (sum, item) => sum + item.quantity);

  double get subtotal =>
      _items.fold<double>(0.0, (sum, item) => sum + item.subtotal);

  /// Add a product to the cart or increment quantity if already present.
  void addItem(ProductItem product, {ShopItem? shop, int quantity = 1}) {
    if (quantity <= 0) return;

    final existingIndex = _items.indexWhere(
      (item) => item.product.id == product.id,
    );

    if (existingIndex >= 0) {
      _items[existingIndex].quantity += quantity;
    } else {
      _items.add(CartItem(product: product, shop: shop, quantity: quantity));
    }
    notifyListeners();
  }

  /// Update the quantity of a specific product.
  /// If newQuantity <= 0, the product is removed from the cart.
  void updateQuantity(String productId, int newQuantity) {
    final existingIndex = _items.indexWhere(
      (item) => item.product.id == productId,
    );

    if (existingIndex >= 0) {
      if (newQuantity <= 0) {
        _items.removeAt(existingIndex);
      } else {
        _items[existingIndex].quantity = newQuantity;
      }
      notifyListeners();
    }
  }

  /// Remove an item entirely from the cart.
  void removeItem(String productId) {
    final beforeCount = _items.length;
    _items.removeWhere((item) => item.product.id == productId);
    if (_items.length != beforeCount) {
      notifyListeners();
    }
  }

  /// Clear all items from the cart.
  void clear() {
    if (_items.isNotEmpty) {
      _items.clear();
      notifyListeners();
    }
  }
}
