import 'package:flutter/foundation.dart';
import '../models/event_model.dart';
import '../models/movie_model.dart';
import '../screens/nearby_shops_screen.dart';
import '../screens/product_listing_screen.dart';
import '../screens/service_listing_screen.dart';

/// Central in-memory controller for Saved Items & Wishlist
///
/// Strictly defaults to empty. Stores items purely in frontend memory.
class SavedItemsController extends ChangeNotifier {
  static final SavedItemsController instance = SavedItemsController._internal();

  SavedItemsController._internal();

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
      _savedShops.removeAt(idx);
    } else {
      _savedShops.add(shop);
    }
    notifyListeners();
  }

  void removeShop(String id) {
    _savedShops.removeWhere((s) => s.id == id);
    notifyListeners();
  }

  void toggleProduct(ProductItem product) {
    final idx = _savedProducts.indexWhere((p) => p.id == product.id);
    if (idx != -1) {
      _savedProducts.removeAt(idx);
    } else {
      _savedProducts.add(product);
    }
    notifyListeners();
  }

  void removeProduct(String id) {
    _savedProducts.removeWhere((p) => p.id == id);
    notifyListeners();
  }

  void toggleService(ServiceProvider service) {
    final idx = _savedServices.indexWhere((s) => s.id == service.id);
    if (idx != -1) {
      _savedServices.removeAt(idx);
    } else {
      _savedServices.add(service);
    }
    notifyListeners();
  }

  void removeService(String id) {
    _savedServices.removeWhere((s) => s.id == id);
    notifyListeners();
  }

  void toggleEvent(EventModel event) {
    if (event.id == null) return;
    final idx = _savedEvents.indexWhere((e) => e.id == event.id);
    if (idx != -1) {
      _savedEvents.removeAt(idx);
    } else {
      _savedEvents.add(event);
    }
    notifyListeners();
  }

  void removeEvent(String id) {
    _savedEvents.removeWhere((e) => e.id == id);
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
    switch (sectionKey.toLowerCase()) {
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
