import 'package:flutter/foundation.dart';
import '../models/event_model.dart';
import '../models/movie_model.dart';
import '../screens/nearby_shops_screen.dart';
import '../screens/product_listing_screen.dart';
import '../screens/service_listing_screen.dart';
import '../services/api_service.dart';

/// Saved shops, products, services and events (the heart buttons).
///
/// When logged in they are kept on the server, so they stay after the app is
/// closed or reinstalled. [loadFromServer] fills the lists; every toggle is
/// sent to the server and undone again if the server refuses it.
class SavedItemsController extends ChangeNotifier {
  static final SavedItemsController instance = SavedItemsController._internal();

  SavedItemsController._internal();

  static final _uuid = RegExp(r'^[0-9a-f-]{36}$');

  /// Shop of each saved product, so it can be ordered from Saved items.
  final Map<String, ShopItem> _productShops = {};
  ShopItem? shopForProduct(String productId) => _productShops[productId];

  bool _loading = false;

  /// Replaces the lists with what is saved on the server. Does nothing when
  /// logged out or offline (the lists are kept as they are).
  Future<void> loadFromServer() async {
    if (_loading) return;
    final api = ApiService();
    if (!await api.hasServerSession()) return;
    _loading = true;
    try {
      final r = await api.getSaved();
      if (!r.ok) return;
      List<Map<String, dynamic>> rows(String key) => [
        for (final x in (r.data[key] as List? ?? const []))
          Map<String, dynamic>.from(x as Map),
      ];
      final products = <ProductItem>[];
      _productShops.clear();
      for (final p in rows('products')) {
        final rawShop = p['shop'];
        final shop = rawShop is Map
            ? ShopItem.fromServer(Map<String, dynamic>.from(rawShop))
            : null;
        final product = ProductItem.fromServer(
          p,
          category: shop?.category,
        ).copyWith(isFavourite: true);
        if (shop != null) _productShops[product.id] = shop;
        products.add(product);
      }
      _savedShops
        ..clear()
        ..addAll(rows('shops').map(ShopItem.fromServer));
      _savedProducts
        ..clear()
        ..addAll(products);
      _savedServices
        ..clear()
        ..addAll(rows('services').map(ServiceProvider.fromServer));
      _savedEvents
        ..clear()
        ..addAll(rows('events').map(EventModel.fromServer));
      notifyListeners();
    } catch (_) {
      // Keep what is shown; the next load tries again.
    } finally {
      _loading = false;
    }
  }

  /// Clears everything on this phone only (used at logout).
  void resetLocal() {
    _savedShops.clear();
    _savedProducts.clear();
    _savedServices.clear();
    _savedEvents.clear();
    _savedMovies.clear();
    _productShops.clear();
    notifyListeners();
  }

  /// Sends one change to the server; on refusal [undo] restores the list.
  Future<void> _sync(
    String type,
    String? id,
    bool saved,
    void Function() undo,
  ) async {
    if (id == null || !_uuid.hasMatch(id)) return;
    final api = ApiService();
    if (!await api.hasServerSession()) return;
    final r = saved
        ? await api.saveItem(type, id)
        : await api.unsaveItem(type, id);
    if (!r.ok && r.status != 401) {
      undo();
      notifyListeners();
    }
  }

  final List<ShopItem> _savedShops = [];
  final List<ProductItem> _savedProducts = [];
  final List<ServiceProvider> _savedServices = [];
  final List<EventModel> _savedEvents = [];
  final List<MovieModel> _savedMovies = [];

  List<ShopItem> get savedShops => List.unmodifiable(_savedShops);
  List<ProductItem> get savedProducts => List.unmodifiable(_savedProducts);
  List<ServiceProvider> get savedServices => List.unmodifiable(_savedServices);
  List<EventModel> get savedEvents => List.unmodifiable(_savedEvents);
  List<MovieModel> get savedMovies => List.unmodifiable(_savedMovies);

  int get totalCount =>
      _savedShops.length +
      _savedProducts.length +
      _savedServices.length +
      _savedEvents.length +
      _savedMovies.length;

  bool isShopSaved(String id) => _savedShops.any((s) => s.id == id);
  bool isProductSaved(String id) => _savedProducts.any((p) => p.id == id);
  bool isServiceSaved(String id) => _savedServices.any((s) => s.id == id);
  bool isEventSaved(String? id) =>
      id != null && _savedEvents.any((e) => e.id == id);
  bool isMovieSaved(String? id) =>
      id != null && _savedMovies.any((m) => m.id == id);

  void toggleShop(ShopItem shop) {
    final idx = _savedShops.indexWhere((s) => s.id == shop.id);
    if (idx != -1) {
      final old = _savedShops.removeAt(idx);
      _sync('shop', shop.id, false, () => _savedShops.insert(idx, old));
    } else {
      _savedShops.add(shop);
      _sync('shop', shop.id, true, () => _savedShops.remove(shop));
    }
    notifyListeners();
  }

  void removeShop(String id) {
    final idx = _savedShops.indexWhere((s) => s.id == id);
    if (idx == -1) return;
    final old = _savedShops.removeAt(idx);
    _sync('shop', id, false, () => _savedShops.insert(idx, old));
    notifyListeners();
  }

  void toggleProduct(ProductItem product) {
    final idx = _savedProducts.indexWhere((p) => p.id == product.id);
    if (idx != -1) {
      final old = _savedProducts.removeAt(idx);
      _sync(
        'product',
        product.id,
        false,
        () => _savedProducts.insert(idx, old),
      );
    } else {
      _savedProducts.add(product);
      _sync('product', product.id, true, () => _savedProducts.remove(product));
    }
    notifyListeners();
  }

  void removeProduct(String id) {
    final idx = _savedProducts.indexWhere((p) => p.id == id);
    if (idx == -1) return;
    final old = _savedProducts.removeAt(idx);
    _sync('product', id, false, () => _savedProducts.insert(idx, old));
    notifyListeners();
  }

  void toggleService(ServiceProvider service) {
    final idx = _savedServices.indexWhere((s) => s.id == service.id);
    if (idx != -1) {
      final old = _savedServices.removeAt(idx);
      _sync(
        'service',
        service.id,
        false,
        () => _savedServices.insert(idx, old),
      );
    } else {
      _savedServices.add(service);
      _sync('service', service.id, true, () => _savedServices.remove(service));
    }
    notifyListeners();
  }

  void removeService(String id) {
    final idx = _savedServices.indexWhere((s) => s.id == id);
    if (idx == -1) return;
    final old = _savedServices.removeAt(idx);
    _sync('service', id, false, () => _savedServices.insert(idx, old));
    notifyListeners();
  }

  void toggleEvent(EventModel event) {
    if (event.id == null) return;
    final idx = _savedEvents.indexWhere((e) => e.id == event.id);
    if (idx != -1) {
      final old = _savedEvents.removeAt(idx);
      _sync('event', event.id, false, () => _savedEvents.insert(idx, old));
    } else {
      _savedEvents.add(event);
      _sync('event', event.id, true, () => _savedEvents.remove(event));
    }
    notifyListeners();
  }

  void removeEvent(String id) {
    final idx = _savedEvents.indexWhere((e) => e.id == id);
    if (idx == -1) return;
    final old = _savedEvents.removeAt(idx);
    _sync('event', id, false, () => _savedEvents.insert(idx, old));
    notifyListeners();
  }

  void toggleMovie(MovieModel movie) {
    if (movie.id == null) return;
    final idx = _savedMovies.indexWhere((m) => m.id == movie.id);
    if (idx != -1) {
      _savedMovies.removeAt(idx);
    } else {
      _savedMovies.add(movie);
    }
    notifyListeners();
  }

  void removeMovie(String id) {
    _savedMovies.removeWhere((m) => m.id == id);
    notifyListeners();
  }

  void clearSection(String sectionKey) {
    final key = sectionKey.toLowerCase();
    void unsaveAll(String type, Iterable<String?> ids) {
      for (final id in ids.toList()) {
        _sync(type, id, false, () {});
      }
    }

    if (key == 'shops' || key == 'all') {
      unsaveAll('shop', _savedShops.map((x) => x.id));
    }
    if (key == 'products' || key == 'all') {
      unsaveAll('product', _savedProducts.map((x) => x.id));
    }
    if (key == 'services' || key == 'all') {
      unsaveAll('service', _savedServices.map((x) => x.id));
    }
    if (key == 'events' || key == 'all') {
      unsaveAll('event', _savedEvents.map((x) => x.id));
    }
    switch (key) {
      case 'shops':
        _savedShops.clear();
        break;
      case 'products':
        _savedProducts.clear();
        break;
      case 'services':
        _savedServices.clear();
        break;
      case 'events':
        _savedEvents.clear();
        break;
      case 'movies':
        _savedMovies.clear();
        break;
      case 'all':
        _savedShops.clear();
        _savedProducts.clear();
        _savedServices.clear();
        _savedEvents.clear();
        _savedMovies.clear();
        break;
    }
    notifyListeners();
  }
}
