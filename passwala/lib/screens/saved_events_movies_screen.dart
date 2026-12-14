import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/feature_flags.dart';
import '../controllers/saved_items_controller.dart';
import '../models/event_model.dart';
import '../models/movie_model.dart';
import 'event_details_screen.dart';
import 'events_home_screen.dart';
import 'movie_details_screen.dart';
import 'movies_home_screen.dart';
import '../widgets/app_bottom_nav.dart';

class SavedEventsMoviesScreen extends StatefulWidget {
  final int initialTabIndex; // 0: Events, 1: Movies
  final List<EventModel>? initialEvents;
  final List<MovieModel>? initialMovies;

  const SavedEventsMoviesScreen({
    super.key,
    this.initialTabIndex = 0,
    this.initialEvents,
    this.initialMovies,
  });

  @override
  State<SavedEventsMoviesScreen> createState() =>
      _SavedEventsMoviesScreenState();
}

class _SavedEventsMoviesScreenState extends State<SavedEventsMoviesScreen> {
  late int _selectedTab; // 0 = Events, 1 = Movies
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _sortBy = 'Recently Saved'; // 'Recently Saved', 'Name A–Z'

  late List<EventModel> _localEvents;
  late List<MovieModel> _localMovies;

  @override
  void initState() {
    super.initState();
    _selectedTab = FeatureFlags.showMovies ? widget.initialTabIndex : 0;
    if (widget.initialEvents != null) {
      _localEvents = List.from(widget.initialEvents!);
    } else {
      _localEvents = List.from(SavedItemsController.instance.savedEvents);
    }
    if (widget.initialMovies != null) {
      _localMovies = List.from(widget.initialMovies!);
    } else {
      _localMovies = List.from(SavedItemsController.instance.savedMovies);
    }
    SavedItemsController.instance.addListener(_onControllerUpdated);
  }

  void _onControllerUpdated() {
    if (mounted) {
      setState(() {
        if (widget.initialEvents == null) {
          _localEvents = List.from(SavedItemsController.instance.savedEvents);
        }
        if (widget.initialMovies == null) {
          _localMovies = List.from(SavedItemsController.instance.savedMovies);
        }
      });
    }
  }

  @override
  void dispose() {
    SavedItemsController.instance.removeListener(_onControllerUpdated);
    _searchController.dispose();
    super.dispose();
  }

  void _removeEvent(EventModel event) {
    if (event.id == null) return;
    setState(() {
      _localEvents.removeWhere((e) => e.id == event.id);
    });
    SavedItemsController.instance.removeEvent(event.id!);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Removed "${event.title}" from saved events.',
          style: GoogleFonts.poppins(fontSize: 12.5),
        ),
        backgroundColor: const Color(0xFF171717),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _removeMovie(MovieModel movie) {
    if (movie.id == null) return;
    setState(() {
      _localMovies.removeWhere((m) => m.id == movie.id);
    });
    SavedItemsController.instance.removeMovie(movie.id!);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Removed "${movie.title}" from saved movies.',
          style: GoogleFonts.poppins(fontSize: 12.5),
        ),
        backgroundColor: const Color(0xFF171717),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _confirmClearCurrentSection() {
    final sectionName = _selectedTab == 0 ? 'Events' : 'Movies';
    final hasItems = _selectedTab == 0
        ? _localEvents.isNotEmpty
        : _localMovies.isNotEmpty;
    if (!hasItems) return;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Clear Saved $sectionName?',
          style: GoogleFonts.poppins(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF171717),
          ),
        ),
        content: Text(
          'Are you sure you want to remove all saved $sectionName?',
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: const Color(0xFF666666),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF6B6B6B),
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              setState(() {
                if (_selectedTab == 0) {
                  _localEvents.clear();
                  SavedItemsController.instance.clearSection('events');
                } else {
                  _localMovies.clear();
                  SavedItemsController.instance.clearSection('movies');
                }
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Saved $sectionName cleared from session.',
                    style: GoogleFonts.poppins(fontSize: 12.5),
                  ),
                  backgroundColor: const Color(0xFF171717),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              'Clear All',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<EventModel> get _filteredEvents {
    var list = _localEvents.where((e) {
      final q = _searchQuery.trim().toLowerCase();
      if (q.isEmpty) return true;
      return e.title.toLowerCase().contains(q) ||
          e.category.toLowerCase().contains(q) ||
          (e.venue != null && e.venue!.toLowerCase().contains(q));
    }).toList();

    if (_sortBy == 'Name A–Z') {
      list.sort(
        (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
      );
    }
    return list;
  }

  List<MovieModel> get _filteredMovies {
    var list = _localMovies.where((m) {
      final q = _searchQuery.trim().toLowerCase();
      if (q.isEmpty) return true;
      return m.title.toLowerCase().contains(q) ||
          m.genre.toLowerCase().contains(q) ||
          (m.language != null && m.language!.toLowerCase().contains(q));
    }).toList();

    if (_sortBy == 'Name A–Z') {
      list.sort(
        (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
      );
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 600;

    final hasCurrentSectionItems = _selectedTab == 0
        ? _localEvents.isNotEmpty
        : _localMovies.isNotEmpty;

    Widget body = Scaffold(
      bottomNavigationBar: const AppBottomNav(current: AppTab.profile),
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 20,
            color: Color(0xFF171717),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          FeatureFlags.showMovies ? 'Saved Events & Movies' : 'Saved Events',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF171717),
          ),
        ),
        actions: [
          if (hasCurrentSectionItems)
            IconButton(
              icon: const Icon(
                Icons.delete_sweep_outlined,
                color: Color(0xFF6B6B6B),
              ),
              tooltip: 'Clear section',
              onPressed: _confirmClearCurrentSection,
            ),
          const SizedBox(width: 8),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFFEDEDED), height: 1),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Notice Banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1E6),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFFFD8BF)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      color: Color(0xFFFF6B00),
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Saved items are kept in your Passwala account.',
                        style: GoogleFonts.poppins(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          height: 1.4,
                          color: const Color(0xFF171717),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Segmented Control (Events / Movies) with dynamic counts
              if (FeatureFlags.showMovies)
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFEDEDED)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () => setState(() {
                            _selectedTab = 0;
                            _searchQuery = '';
                            _searchController.clear();
                          }),
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: _selectedTab == 0
                                  ? const Color(0xFFFF6B00)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Center(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.celebration_outlined,
                                    size: 16,
                                    color: _selectedTab == 0
                                        ? Colors.white
                                        : const Color(0xFF6B6B6B),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Events (${_localEvents.length})',
                                    style: GoogleFonts.poppins(
                                      fontSize: 13,
                                      fontWeight: _selectedTab == 0
                                          ? FontWeight.w700
                                          : FontWeight.w600,
                                      color: _selectedTab == 0
                                          ? Colors.white
                                          : const Color(0xFF555555),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: InkWell(
                          onTap: () => setState(() {
                            _selectedTab = 1;
                            _searchQuery = '';
                            _searchController.clear();
                          }),
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: _selectedTab == 1
                                  ? const Color(0xFFFF6B00)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Center(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.movie_outlined,
                                    size: 16,
                                    color: _selectedTab == 1
                                        ? Colors.white
                                        : const Color(0xFF6B6B6B),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Movies (${_localMovies.length})',
                                    style: GoogleFonts.poppins(
                                      fontSize: 13,
                                      fontWeight: _selectedTab == 1
                                          ? FontWeight.w700
                                          : FontWeight.w600,
                                      color: _selectedTab == 1
                                          ? Colors.white
                                          : const Color(0xFF555555),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 16),

              // Search & Sorting controls if current section has items
              if (hasCurrentSectionItems) ...[
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        onChanged: (val) => setState(() => _searchQuery = val),
                        decoration: InputDecoration(
                          hintText: _selectedTab == 0
                              ? 'Search saved events...'
                              : 'Search saved movies...',
                          hintStyle: GoogleFonts.poppins(
                            fontSize: 13,
                            color: const Color(0xFFAAAAAA),
                          ),
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            size: 20,
                            color: Color(0xFFFF6B00),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Color(0xFFEDEDED),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Color(0xFFFF6B00),
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFEDEDED)),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _sortBy,
                          icon: const Icon(
                            Icons.sort_rounded,
                            color: Color(0xFFFF6B00),
                            size: 18,
                          ),
                          items: ['Recently Saved', 'Name A–Z'].map((s) {
                            return DropdownMenuItem<String>(
                              value: s,
                              child: Text(
                                s,
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF171717),
                                ),
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _sortBy = val);
                          },
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],

              // Content based on selected tab
              if (_selectedTab == 0)
                _buildEventsSection()
              else
                _buildMoviesSection(),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );

    if (isDesktop) {
      return Scaffold(
        backgroundColor: const Color(0xFFF5F5F5),
        body: Center(
          child: Container(
            width: 410,
            height: 870,
            margin: const EdgeInsets.symmetric(vertical: 24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(38),
              border: Border.all(color: const Color(0xFFEDEDED), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: body,
          ),
        ),
      );
    }

    return body;
  }

  Widget _buildEventsSection() {
    if (_filteredEvents.isEmpty) {
      final hasQuery = _searchQuery.trim().isNotEmpty;
      return _buildEmptyContainer(
        icon: Icons.celebration_outlined,
        title: hasQuery ? 'No Matching Saved Events' : 'No Saved Events Yet',
        description: hasQuery
            ? 'Try searching with different event keywords.'
            : 'Discover music, sports, food festivals, and community shows, then tap the heart icon to save events.',
        ctaText: 'Explore Events',
        onCta: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const EventsHomeScreen()),
          );
        },
      );
    }

    return Column(
      children: _filteredEvents.map((event) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFEDEDED)),
          ),
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => EventDetailsScreen(
                    event: event,
                    location: event.city ?? 'Local',
                  ),
                ),
              );
            },
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF1E6),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.celebration_rounded,
                      color: Color(0xFFFF6B00),
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          event.title,
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF171717),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          event.category,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFFFF6B00),
                          ),
                        ),
                        if (event.venue != null && event.venue!.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            event.venue!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: const Color(0xFF6B6B6B),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.favorite_rounded,
                      color: Colors.redAccent,
                      size: 22,
                    ),
                    tooltip: 'Remove event',
                    onPressed: () => _removeEvent(event),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildMoviesSection() {
    if (_filteredMovies.isEmpty) {
      final hasQuery = _searchQuery.trim().isNotEmpty;
      return _buildEmptyContainer(
        icon: Icons.movie_outlined,
        title: hasQuery ? 'No Matching Saved Movies' : 'No Saved Movies Yet',
        description: hasQuery
            ? 'Try searching with different movie keywords.'
            : 'Browse cinema releases, explore showtimes, and tap the heart icon to save movies to your watchlist.',
        ctaText: 'Explore Movies',
        onCta: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const MoviesHomeScreen()),
          );
        },
      );
    }

    return Column(
      children: _filteredMovies.map((movie) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFEDEDED)),
          ),
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      MovieDetailsScreen(movie: movie, location: 'Local'),
                ),
              );
            },
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF1E6),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.movie_rounded,
                      color: Color(0xFFFF6B00),
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          movie.title,
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF171717),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          movie.genre,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFFFF6B00),
                          ),
                        ),
                        if (movie.language != null &&
                            movie.language!.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Language: ${movie.language}',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: const Color(0xFF6B6B6B),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.favorite_rounded,
                      color: Colors.redAccent,
                      size: 22,
                    ),
                    tooltip: 'Remove movie',
                    onPressed: () => _removeMovie(movie),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildEmptyContainer({
    required IconData icon,
    required String title,
    required String description,
    required String ctaText,
    required VoidCallback onCta,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFEDEDED)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Color(0xFFFFF1E6),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 38, color: const Color(0xFFFF6B00)),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF171717),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            description,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 12.5,
              height: 1.4,
              color: const Color(0xFF6B6B6B),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: 190,
            height: 44,
            child: ElevatedButton.icon(
              onPressed: onCta,
              icon: const Icon(Icons.explore_outlined, size: 18),
              label: Text(
                ctaText,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF6B00),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
