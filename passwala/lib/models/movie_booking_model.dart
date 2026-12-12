import 'movie_model.dart';

/// Passwala – Movie Seat Item Representation
class MovieSeatItem {
  final String row;
  final int number;
  final String tier; // 'Recliner', 'Premium', 'Regular'
  final double? price;

  const MovieSeatItem({
    required this.row,
    required this.number,
    this.tier = 'Regular',
    this.price,
  });

  String get seatCode => '$row$number';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MovieSeatItem &&
          runtimeType == other.runtimeType &&
          row == other.row &&
          number == other.number;

  @override
  int get hashCode => row.hashCode ^ number.hashCode;
}

/// Passwala – Movie Food & Beverage Add-on Item
class MovieAddonItem {
  final String id;
  final String name;
  final String category; // 'Popcorn', 'Drinks', 'Combos', 'Snacks'
  final String description;
  final double? price;
  final int quantity;
  final String? iconName;

  const MovieAddonItem({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    this.price,
    this.quantity = 0,
    this.iconName,
  });

  MovieAddonItem copyWith({
    String? id,
    String? name,
    String? category,
    String? description,
    double? price,
    int? quantity,
    String? iconName,
  }) {
    return MovieAddonItem(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      description: description ?? this.description,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      iconName: iconName ?? this.iconName,
    );
  }
}

/// Passwala – Movie Booking Session Model
///
/// Encapsulates selected cinema booking state across Screens 85–88.
/// Purely local frontend session model; no backend, payment, or database binding.
class MovieBookingModel {
  final MovieModel? movie;
  final String? theatreName;
  final String? theatreLocation;
  final String? showtime;
  final String? showDate;
  final String? screenType;
  final double? ticketPrice; // genuine ticket price per seat if supplied
  final List<MovieSeatItem> selectedSeats;
  final List<MovieAddonItem> selectedAddons;
  final bool isPreview;

  const MovieBookingModel({
    this.movie,
    this.theatreName,
    this.theatreLocation,
    this.showtime,
    this.showDate,
    this.screenType,
    this.ticketPrice,
    this.selectedSeats = const [],
    this.selectedAddons = const [],
    this.isPreview = true,
  });

  int get totalSeatsCount => selectedSeats.length;

  int get totalAddonsCount =>
      selectedAddons.fold(0, (sum, item) => sum + item.quantity);

  /// Computes genuine seat total if genuine ticket price is available
  double? get seatsTotalPrice {
    if (ticketPrice != null && selectedSeats.isNotEmpty) {
      return ticketPrice! * selectedSeats.length;
    }
    // Check if seats have individual tier prices
    double total = 0;
    bool hasAnyPrice = false;
    for (final seat in selectedSeats) {
      if (seat.price != null) {
        total += seat.price!;
        hasAnyPrice = true;
      }
    }
    return hasAnyPrice ? total : null;
  }

  /// Computes genuine addons total if prices are available
  double? get addonsTotalPrice {
    double total = 0;
    bool hasAnyPrice = false;
    for (final item in selectedAddons) {
      if (item.price != null && item.quantity > 0) {
        total += (item.price! * item.quantity);
        hasAnyPrice = true;
      }
    }
    return hasAnyPrice ? total : null;
  }

  /// Total amount only when genuine pricing is available
  double? get grandTotal {
    final seatTotal = seatsTotalPrice;
    final addonTotal = addonsTotalPrice;
    if (seatTotal != null && addonTotal != null) {
      return seatTotal + addonTotal;
    }
    if (seatTotal != null && selectedAddons.isEmpty) {
      return seatTotal;
    }
    return null;
  }

  MovieBookingModel copyWith({
    MovieModel? movie,
    String? theatreName,
    String? theatreLocation,
    String? showtime,
    String? showDate,
    String? screenType,
    double? ticketPrice,
    List<MovieSeatItem>? selectedSeats,
    List<MovieAddonItem>? selectedAddons,
    bool? isPreview,
  }) {
    return MovieBookingModel(
      movie: movie ?? this.movie,
      theatreName: theatreName ?? this.theatreName,
      theatreLocation: theatreLocation ?? this.theatreLocation,
      showtime: showtime ?? this.showtime,
      showDate: showDate ?? this.showDate,
      screenType: screenType ?? this.screenType,
      ticketPrice: ticketPrice ?? this.ticketPrice,
      selectedSeats: selectedSeats ?? this.selectedSeats,
      selectedAddons: selectedAddons ?? this.selectedAddons,
      isPreview: isPreview ?? this.isPreview,
    );
  }
}
