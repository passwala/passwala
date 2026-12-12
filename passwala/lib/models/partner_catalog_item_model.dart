/// Passwala – Partner Catalog Item Model
///
/// In-memory frontend representation of an item in the partner's catalog.
/// Supports Shop products, Service offerings, and Event packages.
class PartnerCatalogItem {
  final String id;
  final String name;
  final String category;
  final String description;
  final double? price;
  final String? unit; // for shops, e.g. "kg", "piece", "pack"
  final bool isAvailable; // in-stock or active
  final int? stockQuantity; // for shops
  final String? serviceDuration; // for services, e.g. "45 mins", "1 hour"
  final DateTime? eventDate; // for events
  final String? eventVenue; // for events
  final String? imageUrl;

  const PartnerCatalogItem({
    required this.id,
    required this.name,
    required this.category,
    this.description = '',
    this.price,
    this.unit,
    this.isAvailable = true,
    this.stockQuantity,
    this.serviceDuration,
    this.eventDate,
    this.eventVenue,
    this.imageUrl,
  });

  PartnerCatalogItem copyWith({
    String? id,
    String? name,
    String? category,
    String? description,
    double? price,
    String? unit,
    bool? isAvailable,
    int? stockQuantity,
    String? serviceDuration,
    DateTime? eventDate,
    String? eventVenue,
    String? imageUrl,
  }) {
    return PartnerCatalogItem(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      description: description ?? this.description,
      price: price ?? this.price,
      unit: unit ?? this.unit,
      isAvailable: isAvailable ?? this.isAvailable,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      serviceDuration: serviceDuration ?? this.serviceDuration,
      eventDate: eventDate ?? this.eventDate,
      eventVenue: eventVenue ?? this.eventVenue,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}

/// In-memory frontend session store for partner catalog items.
class PartnerCatalogSession {
  static final List<PartnerCatalogItem> items = [];
}
