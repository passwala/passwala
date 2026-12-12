import 'package:flutter/foundation.dart';
import '../models/search_model.dart';

/// In-Memory Search History Service
///
/// Strictly session-based. Maintains latest-first ordering without duplicates.
class SearchHistoryService extends ChangeNotifier {
  static final SearchHistoryService instance = SearchHistoryService._internal();

  SearchHistoryService._internal();

  final List<SearchHistoryItem> _history = [];

  List<SearchHistoryItem> get history => List.unmodifiable(_history);

  void addSearch(String query, {String category = 'All'}) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;

    // Remove prior identical query to prevent duplicates and bump to top
    _history.removeWhere(
      (item) => item.query.toLowerCase() == trimmed.toLowerCase(),
    );

    _history.insert(
      0,
      SearchHistoryItem(
        query: trimmed,
        category: category,
        timestamp: DateTime.now(),
      ),
    );

    // Keep reasonable maximum in-memory history
    if (_history.length > 25) {
      _history.removeLast();
    }

    notifyListeners();
  }

  void removeSearch(int index) {
    if (index >= 0 && index < _history.length) {
      _history.removeAt(index);
      notifyListeners();
    }
  }

  void removeByQuery(String query) {
    _history.removeWhere(
      (item) => item.query.toLowerCase() == query.trim().toLowerCase(),
    );
    notifyListeners();
  }

  void clearHistory() {
    _history.clear();
    notifyListeners();
  }
}
