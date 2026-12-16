import 'package:flutter/material.dart';
import '../constants/feature_flags.dart';

/// Event category definition for Passwala Events & Shows
class EventCategoryItem {
  final String title;
  final String description;
  final IconData icon;

  const EventCategoryItem({
    required this.title,
    required this.description,
    required this.icon,
  });

  static const List<EventCategoryItem> categories = [
    EventCategoryItem(
      title: 'Music',
      description:
          'Live concerts, acoustic gigs, classical recitals, and music festivals.',
      icon: Icons.music_note_rounded,
    ),
    EventCategoryItem(
      title: 'Food',
      description:
          'Food truck fests, gourmet tasting, baking popups, and street food carnivals.',
      icon: Icons.restaurant_rounded,
    ),
    EventCategoryItem(
      title: 'Sports',
      description:
          'Local marathons, cricket tournaments, football leagues, and fitness meets.',
      icon: Icons.sports_soccer_rounded,
    ),
    EventCategoryItem(
      title: 'Education',
      description:
          'Seminars, academic expos, career guidance, and student conferences.',
      icon: Icons.school_rounded,
    ),
    EventCategoryItem(
      title: 'Business',
      description:
          'Startup pitch days, networking meetups, trade expos, and summits.',
      icon: Icons.business_center_rounded,
    ),
    EventCategoryItem(
      title: 'Cultural',
      description:
          'Art exhibitions, theatrical plays, folk heritage shows, and dance recitals.',
      icon: Icons.palette_rounded,
    ),
    EventCategoryItem(
      title: 'Family',
      description:
          'Kids carnivals, magic shows, family fun fairs, and weekend entertainment.',
      icon: Icons.family_restroom_rounded,
    ),
    EventCategoryItem(
      title: 'Entertainment',
      description: FeatureFlags.showMovies
          ? 'Standup comedy, open mics, movie trivia nights, and magic performances.'
          : 'Standup comedy, open mics, trivia nights, and magic performances.',
      icon: Icons.theater_comedy_rounded,
    ),
    EventCategoryItem(
      title: 'Workshops',
      description:
          'Pottery classes, coding bootcamps, photography walks, and creative skills.',
      icon: Icons.handyman_rounded,
    ),
    EventCategoryItem(
      title: 'Community',
      description:
          'Society gatherings, charity fundraisers, book clubs, and eco drives.',
      icon: Icons.groups_rounded,
    ),
  ];

  static EventCategoryItem findByTitle(String title) {
    return categories.firstWhere(
      (c) => c.title.toLowerCase() == title.toLowerCase(),
      orElse: () => categories[0],
    );
  }
}

/// Event Data Model
class EventModel {
  final String? id;
  final String title;
  final String category;
  final String description;
  final String? coverImageUrl;
  final String? venue;
  final String? city;
  /// Ticket types (price + seats). Empty = single price event.
  final List<EventTicketOption> tickets;
  /// Dates for multi-day or tour events. Empty = one date (startDateTime).
  final List<EventDateOption> dates;
  final DateTime? startDateTime;
  final DateTime? endDateTime;
  final String? organizerName;
  final String? organizerContact;
  final double? price; // null if not specified, 0.0 for free
  final String currency;
  final bool isFree;
  final int? availableSeats;
  final List<String> tags;
  final bool isFavourite;

  const EventModel({
    this.id,
    required this.title,
    required this.category,
    required this.description,
    this.coverImageUrl,
    this.venue,
    this.city,
    this.startDateTime,
    this.endDateTime,
    this.organizerName,
    this.organizerContact,
    this.price,
    this.currency = '₹',
    this.isFree = false,
    this.availableSeats,
    this.tags = const [],
    this.isFavourite = false,
    this.tickets = const [],
    this.dates = const [],
  });

  /// From GET /api/app/events.
  factory EventModel.fromServer(Map<String, dynamic> e) {
    final price = double.tryParse(e['price']?.toString() ?? '') ?? 0;
    final category = e['category'] as Map<String, dynamic>?;
    return EventModel(
      id: e['id']?.toString(),
      title: e['title']?.toString() ?? '',
      category: category?['name']?.toString() ?? 'Event',
      description: e['description']?.toString() ?? '',
      coverImageUrl: e['cover_image_url']?.toString(),
      venue: e['venue']?.toString(),
      city: e['city']?.toString(),
      startDateTime: DateTime.tryParse(
        e['starts_at']?.toString() ?? '',
      )?.toLocal(),
      endDateTime: DateTime.tryParse(e['ends_at']?.toString() ?? '')?.toLocal(),
      organizerName: e['organizer_name']?.toString(),
      organizerContact: e['organizer_contact']?.toString(),
      price: price,
      currency: '₹',
      isFree: price == 0,
      availableSeats: e['available_seats'] as int?,
      tags: (e['tags'] as List? ?? []).map((t) => t.toString()).toList(),
      tickets: (e['tickets'] as List? ?? []).whereType<Map>().map((t) => EventTicketOption.fromServer(Map<String, dynamic>.from(t))).toList(),
      dates: (e['dates'] as List? ?? []).whereType<Map>().map((d) => EventDateOption.fromServer(Map<String, dynamic>.from(d))).toList(),
    );
  }

  String get priceDisplay {
    if (isFree || (price != null && price == 0)) {
      return 'Free Entry';
    }
    if (price != null) {
      return '$currency${price!.toStringAsFixed(price!.truncateToDouble() == price ? 0 : 2)}';
    }
    return 'Pricing to be announced';
  }

  EventModel copyWith({
    String? id,
    String? title,
    String? category,
    String? description,
    String? coverImageUrl,
    String? venue,
    String? city,
    DateTime? startDateTime,
    DateTime? endDateTime,
    String? organizerName,
    String? organizerContact,
    double? price,
    String? currency,
    bool? isFree,
    int? availableSeats,
    List<String>? tags,
    bool? isFavourite,
    List<EventTicketOption>? tickets,
    List<EventDateOption>? dates,
  }) {
    return EventModel(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      description: description ?? this.description,
      coverImageUrl: coverImageUrl ?? this.coverImageUrl,
      venue: venue ?? this.venue,
      city: city ?? this.city,
      startDateTime: startDateTime ?? this.startDateTime,
      endDateTime: endDateTime ?? this.endDateTime,
      organizerName: organizerName ?? this.organizerName,
      organizerContact: organizerContact ?? this.organizerContact,
      price: price ?? this.price,
      currency: currency ?? this.currency,
      isFree: isFree ?? this.isFree,
      availableSeats: availableSeats ?? this.availableSeats,
      tags: tags ?? this.tags,
      isFavourite: isFavourite ?? this.isFavourite,
      tickets: tickets ?? this.tickets,
      dates: dates ?? this.dates,
    );
  }
}

/// Sorts events so the ones in [city] come first. Nothing is removed: an
/// event in another city is still listed (after the local ones).
List<EventModel> eventsCityFirst(List<EventModel> events, String? city) {
  final mine = (city ?? '').trim().toLowerCase();
  bool local(EventModel e) =>
      mine.isNotEmpty && (e.city ?? '').trim().toLowerCase() == mine;
  final sorted = List<EventModel>.from(events);
  sorted.sort((a, b) => (local(a) ? 0 : 1).compareTo(local(b) ? 0 : 1));
  return sorted;
}

/// One ticket type of an event: its own price and seats left.
class EventTicketOption {
  final String id;
  final String name;
  final double price;
  final int? availableSeats; // null = unlimited

  const EventTicketOption({
    required this.id,
    required this.name,
    required this.price,
    this.availableSeats,
  });

  bool get soldOut => availableSeats == 0;

  factory EventTicketOption.fromServer(Map<String, dynamic> t) {
    return EventTicketOption(
      id: t['id'].toString(),
      name: t['name']?.toString() ?? 'Ticket',
      price: double.tryParse(t['price']?.toString() ?? '') ?? 0,
      availableSeats: t['available_seats'] as int?,
    );
  }
}

/// One date of a multi-day or tour event.
class EventDateOption {
  final String id;
  final DateTime startsAt;
  final String? venue;
  final String? city;

  const EventDateOption({
    required this.id,
    required this.startsAt,
    this.venue,
    this.city,
  });

  factory EventDateOption.fromServer(Map<String, dynamic> d) {
    return EventDateOption(
      id: d['id'].toString(),
      startsAt:
          DateTime.tryParse(d['starts_at']?.toString() ?? '')?.toLocal() ??
          DateTime.now(),
      venue: d['venue']?.toString(),
      city: d['city']?.toString(),
    );
  }
}
