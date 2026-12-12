import 'package:flutter/material.dart';

/// Movie genre item definition
class MovieGenreItem {
  final String name;
  final String description;
  final IconData icon;

  const MovieGenreItem({
    required this.name,
    required this.description,
    required this.icon,
  });

  static const List<MovieGenreItem> genres = [
    MovieGenreItem(
      name: 'Action',
      description:
          'High-octane blockbusters, adrenaline chases, and superhero sagas.',
      icon: Icons.flash_on_rounded,
    ),
    MovieGenreItem(
      name: 'Comedy',
      description:
          'Laugh-out-loud comedies, satire, family humour, and rom-coms.',
      icon: Icons.sentiment_very_satisfied_rounded,
    ),
    MovieGenreItem(
      name: 'Drama',
      description:
          'Gripping storytelling, emotional journeys, and biographical cinema.',
      icon: Icons.theater_comedy_rounded,
    ),
    MovieGenreItem(
      name: 'Thriller',
      description:
          'Edge-of-the-seat suspense, mystery investigations, and psychological thrillers.',
      icon: Icons.visibility_rounded,
    ),
    MovieGenreItem(
      name: 'Romance',
      description:
          'Heartfelt love stories, emotional connections, and romantic dramas.',
      icon: Icons.favorite_rounded,
    ),
    MovieGenreItem(
      name: 'Horror',
      description:
          'Supernatural chills, haunted mysteries, and spine-tingling thrillers.',
      icon: Icons.dark_mode_rounded,
    ),
    MovieGenreItem(
      name: 'Adventure',
      description:
          'Expeditions, treasure quests, epic voyages, and fantasy realms.',
      icon: Icons.explore_rounded,
    ),
    MovieGenreItem(
      name: 'Animation',
      description:
          'Family animated features, computer-generated visual adventures, and anime.',
      icon: Icons.animation_rounded,
    ),
    MovieGenreItem(
      name: 'Sci-Fi',
      description:
          'Futuristic worlds, space exploration, time-travel, and advanced technology.',
      icon: Icons.rocket_launch_rounded,
    ),
    MovieGenreItem(
      name: 'Documentary',
      description:
          'Real-life stories, wildlife chronicles, historical investigations, and docuseries.',
      icon: Icons.videocam_rounded,
    ),
  ];

  static MovieGenreItem findByName(String name) {
    return genres.firstWhere(
      (g) => g.name.toLowerCase() == name.toLowerCase(),
      orElse: () => genres[0],
    );
  }
}

/// Movie Data Model
class MovieModel {
  final String? id;
  final String title;
  final String genre;
  final String description;
  final String? posterUrl;
  final String? bannerUrl;
  final String? language;
  final DateTime? releaseDate;
  final String? duration;
  final String? certification; // UA, A, U, etc.
  final String? director;
  final List<String> cast;
  final double? rating; // null if not rated or unavailable
  final bool isFavourite;

  const MovieModel({
    this.id,
    required this.title,
    required this.genre,
    required this.description,
    this.posterUrl,
    this.bannerUrl,
    this.language,
    this.releaseDate,
    this.duration,
    this.certification,
    this.director,
    this.cast = const [],
    this.rating,
    this.isFavourite = false,
  });

  MovieModel copyWith({
    String? id,
    String? title,
    String? genre,
    String? description,
    String? posterUrl,
    String? bannerUrl,
    String? language,
    DateTime? releaseDate,
    String? duration,
    String? certification,
    String? director,
    List<String>? cast,
    double? rating,
    bool? isFavourite,
  }) {
    return MovieModel(
      id: id ?? this.id,
      title: title ?? this.title,
      genre: genre ?? this.genre,
      description: description ?? this.description,
      posterUrl: posterUrl ?? this.posterUrl,
      bannerUrl: bannerUrl ?? this.bannerUrl,
      language: language ?? this.language,
      releaseDate: releaseDate ?? this.releaseDate,
      duration: duration ?? this.duration,
      certification: certification ?? this.certification,
      director: director ?? this.director,
      cast: cast ?? this.cast,
      rating: rating ?? this.rating,
      isFavourite: isFavourite ?? this.isFavourite,
    );
  }
}

/// Theatre and Showtime model for frontend preview
class TheatreShowtimeModel {
  final String theatreName;
  final String theatreLocation;
  final List<String> showtimes;
  final double? ticketPrice;
  final String? screenType;

  const TheatreShowtimeModel({
    required this.theatreName,
    required this.theatreLocation,
    required this.showtimes,
    this.ticketPrice,
    this.screenType,
  });
}
