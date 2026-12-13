import 'package:flutter/material.dart';

/// One look (icon + colours) per category, so every shop type, service,
/// event kind and booking has its own recognisable icon instead of the same
/// orange one everywhere.
class CategoryStyle {
  final IconData icon;
  final Color color;

  const CategoryStyle(this.icon, this.color);

  /// Light background for the icon tile.
  Color get tint => color.withValues(alpha: 0.12);

  /// Two-colour gradient for bigger cards.
  List<Color> get gradient => [
    Color.lerp(color, Colors.black, 0.25)!,
    Color.lerp(color, Colors.white, 0.15)!,
  ];

  static const _fallback = CategoryStyle(
    Icons.category_rounded,
    Color(0xFFFF6B00),
  );

  // Keys are matched against the lower-cased name: the first key the name
  // contains wins, so put the more specific words first.
  static const List<MapEntry<String, CategoryStyle>> _styles = [
    // Shops
    MapEntry(
      'grocery',
      CategoryStyle(Icons.local_grocery_store_rounded, Color(0xFF16A34A)),
    ),
    MapEntry(
      'food',
      CategoryStyle(Icons.lunch_dining_rounded, Color(0xFFDC2626)),
    ),
    MapEntry(
      'fashion',
      CategoryStyle(Icons.checkroom_rounded, Color(0xFFDB2777)),
    ),
    MapEntry(
      'electronic',
      CategoryStyle(Icons.devices_other_rounded, Color(0xFF2563EB)),
    ),
    MapEntry(
      'pharmacy',
      CategoryStyle(Icons.medication_rounded, Color(0xFF0D9488)),
    ),
    MapEntry(
      'medical',
      CategoryStyle(Icons.medication_rounded, Color(0xFF0D9488)),
    ),
    MapEntry(
      'bakery',
      CategoryStyle(Icons.bakery_dining_rounded, Color(0xFFB45309)),
    ),
    MapEntry(
      'stationery',
      CategoryStyle(Icons.menu_book_rounded, Color(0xFF7C3AED)),
    ),
    MapEntry(
      'hardware',
      CategoryStyle(Icons.hardware_rounded, Color(0xFF475569)),
    ),
    // Services
    MapEntry(
      'cleaning',
      CategoryStyle(Icons.cleaning_services_rounded, Color(0xFF0891B2)),
    ),
    MapEntry('ac', CategoryStyle(Icons.ac_unit_rounded, Color(0xFF0284C7))),
    MapEntry('plumb', CategoryStyle(Icons.plumbing_rounded, Color(0xFF1D4ED8))),
    MapEntry(
      'electric',
      CategoryStyle(Icons.electrical_services_rounded, Color(0xFFCA8A04)),
    ),
    MapEntry(
      'mobile',
      CategoryStyle(Icons.phone_iphone_rounded, Color(0xFF4F46E5)),
    ),
    MapEntry('beauty', CategoryStyle(Icons.spa_rounded, Color(0xFFC026D3))),
    MapEntry(
      'salon',
      CategoryStyle(Icons.content_cut_rounded, Color(0xFFC026D3)),
    ),
    MapEntry(
      'carpent',
      CategoryStyle(Icons.carpenter_rounded, Color(0xFF92400E)),
    ),
    MapEntry(
      'paint',
      CategoryStyle(Icons.format_paint_rounded, Color(0xFFE11D48)),
    ),
    MapEntry(
      'pest',
      CategoryStyle(Icons.pest_control_rounded, Color(0xFF65A30D)),
    ),
    MapEntry(
      'repair',
      CategoryStyle(Icons.build_circle_rounded, Color(0xFF475569)),
    ),
    // Events
    MapEntry(
      'music',
      CategoryStyle(Icons.queue_music_rounded, Color(0xFF7C3AED)),
    ),
    MapEntry(
      'concert',
      CategoryStyle(Icons.queue_music_rounded, Color(0xFF7C3AED)),
    ),
    MapEntry(
      'festival',
      CategoryStyle(Icons.celebration_rounded, Color(0xFFEA580C)),
    ),
    MapEntry(
      'comedy',
      CategoryStyle(Icons.theater_comedy_rounded, Color(0xFFDB2777)),
    ),
    MapEntry(
      'sport',
      CategoryStyle(Icons.sports_cricket_rounded, Color(0xFF16A34A)),
    ),
    MapEntry(
      'workshop',
      CategoryStyle(Icons.school_rounded, Color(0xFF0891B2)),
    ),
    MapEntry(
      'event',
      CategoryStyle(Icons.local_activity_rounded, Color(0xFFEA580C)),
    ),
    // Bookings
    MapEntry(
      'shop_order',
      CategoryStyle(Icons.shopping_bag_rounded, Color(0xFF16A34A)),
    ),
    MapEntry(
      'order',
      CategoryStyle(Icons.shopping_bag_rounded, Color(0xFF16A34A)),
    ),
    MapEntry(
      'service',
      CategoryStyle(Icons.home_repair_service_rounded, Color(0xFF2563EB)),
    ),
    MapEntry(
      'ride',
      CategoryStyle(Icons.local_taxi_rounded, Color(0xFFCA8A04)),
    ),
    MapEntry(
      'movie',
      CategoryStyle(Icons.movie_filter_rounded, Color(0xFFE11D48)),
    ),
    MapEntry(
      'community',
      CategoryStyle(Icons.diversity_3_rounded, Color(0xFF0D9488)),
    ),
    // Generic
    MapEntry('more', CategoryStyle(Icons.apps_rounded, Color(0xFF64748B))),
    MapEntry(
      'other',
      CategoryStyle(Icons.storefront_rounded, Color(0xFFFF6B00)),
    ),
  ];

  static CategoryStyle of(String? name) {
    final n = (name ?? '').toLowerCase().replaceAll('\n', ' ');
    if (n.isEmpty) return _fallback;
    for (final e in _styles) {
      // "ac" must be a whole word (not inside "practice", "space"...).
      final hit = e.key == 'ac'
          ? RegExp(r'\bac\b').hasMatch(n)
          : n.contains(e.key);
      if (hit) return e.value;
    }
    return _fallback;
  }
}
