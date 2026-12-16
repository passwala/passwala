import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../constants/category_style.dart';
import '../models/event_model.dart';
import '../services/api_service.dart';
import '../services/location_service.dart';
import '../utils/format.dart';
import '../widgets/location_picker_sheet.dart';
import '../widgets/search_app_bar.dart';
import 'event_details_screen.dart';
import '../widgets/app_bottom_nav.dart';

/// Events near the user, from the Passwala server (events organisers add in
/// the Passwala Business app). Nothing here is made up: no events, no list.
class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  final _search = TextEditingController();
  final _location = LocationService.instance;
  String _query = '';
  String _category = 'All';

  bool _loading = true;
  String? _error;
  List<EventModel> _events = const [];

  @override
  void initState() {
    super.initState();
    _location.addListener(_onLocationChanged);
    _load();
  }

  @override
  void dispose() {
    _location.removeListener(_onLocationChanged);
    _search.dispose();
    super.dispose();
  }

  String? _lastCity;
  void _onLocationChanged() {
    if (!mounted || _location.isDetecting) return;
    if (_location.city != _lastCity) _load();
  }

  Future<void> _load() async {
    _lastCity = _location.city;
    setState(() {
      _loading = true;
      _error = null;
    });
    // All upcoming events; the user's city is listed first.
    final r = await ApiService().getEvents();
    if (!mounted) return;
    setState(() {
      _loading = false;
      if (!r.ok) {
        _error = r.error ?? 'Could not load events.';
        return;
      }
      _events = eventsCityFirst(
        (r.data['events'] as List? ?? [])
            .map((x) => EventModel.fromServer(Map<String, dynamic>.from(x)))
            .toList(),
        _location.city,
      );
      if (_category != 'All' && !_categories.contains(_category)) {
        _category = 'All';
      }
    });
  }

  /// "All" plus the categories that really have events.
  List<String> get _categories {
    final names = <String>{for (final e in _events) e.category};
    return ['All', ...names.toList()..sort()];
  }

  List<EventModel> get _visible {
    final q = _query.toLowerCase();
    return _events.where((e) {
      if (_category != 'All' && e.category != _category) return false;
      if (q.isEmpty) return true;
      return [
        e.title,
        e.venue ?? '',
        e.city ?? '',
        e.category,
        e.organizerName ?? '',
        ...e.tags,
      ].any((v) => v.toLowerCase().contains(q));
    }).toList();
  }

  void _open(EventModel event) {
    FocusScope.of(context).unfocus();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => EventDetailsScreen(
          event: event,
          location: event.city ?? _location.label,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final events = _visible;
    final categories = _categories;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        bottomNavigationBar: const AppBottomNav(current: AppTab.explore),
        backgroundColor: Colors.white,
        appBar: SearchAppBar(
          title: 'Events',
          hint: 'Search events, places...',
          controller: _search,
          onChanged: (v) => setState(() => _query = v.trim()),
        ),
        body: Column(
          children: [
            InkWell(
              onTap: () => showLocationPicker(context),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.location_on_rounded,
                      size: 16,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: ListenableBuilder(
                        listenable: _location,
                        builder: (_, _) => Text(
                          _location.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.keyboard_arrow_down,
                      size: 16,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            if (categories.length > 1)
              SizedBox(
                height: 44,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final name = categories[index];
                    final isSelected = _category == name;
                    final style = index == 0
                        ? const CategoryStyle(
                            Icons.apps_rounded,
                            AppColors.primary,
                          )
                        : CategoryStyle.of(name);
                    return GestureDetector(
                      onTap: () => setState(() => _category = name),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        margin: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 4,
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: isSelected ? style.color : style.tint,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              style.icon,
                              size: 16,
                              color: isSelected ? Colors.white : style.color,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              name,
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w600,
                                color: isSelected
                                    ? Colors.white
                                    : AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            const SizedBox(height: 8),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.primary,
                onRefresh: _load,
                child: _buildList(events),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList(List<EventModel> events) {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }
    if (_error != null) {
      return ListView(
        children: [
          _InfoState(
            icon: Icons.wifi_off_rounded,
            title: 'Could not load events',
            message: _error!,
            actionLabel: 'Try again',
            onAction: _load,
          ),
        ],
      );
    }
    if (_events.isEmpty) {
      return ListView(
        children: [
          _InfoState(
            icon: Icons.celebration_rounded,
            title: 'No events near you yet',
            message: _location.city != null
                ? 'When organisers in ${_location.city} add events on Passwala, they will show here.'
                : 'When organisers near you add events on Passwala, they will show here.',
          ),
        ],
      );
    }
    if (events.isEmpty) {
      return ListView(
        children: [
          SearchEmptyState(query: _query.isNotEmpty ? _query : _category),
        ],
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: events.length,
      separatorBuilder: (context, idx) => const SizedBox(height: 14),
      itemBuilder: (context, index) =>
          _EventCard(event: events[index], onTap: () => _open(events[index])),
    );
  }
}

class _InfoState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _InfoState({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 60, 32, 24),
      child: Column(
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: const BoxDecoration(
              color: AppColors.lightOrange,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.primary, size: 36),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 12.5,
              height: 1.45,
              color: AppColors.textSecondary,
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: onAction,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                actionLabel!,
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  final EventModel event;
  final VoidCallback onTap;

  const _EventCard({required this.event, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final style = CategoryStyle.of(event.category);
    final when = event.startDateTime;
    final place = [
      if ((event.venue ?? '').isNotEmpty) event.venue!,
      if ((event.city ?? '').isNotEmpty) event.city!,
    ].join(', ');
    final soldOut = event.availableSeats == 0;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              _Cover(event: event, style: style),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (place.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          const Icon(
                            Icons.place_outlined,
                            size: 13,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              place,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (when != null)
                      Row(
                        children: [
                          const Icon(
                            Icons.schedule_rounded,
                            size: 13,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '${Fmt.date(when)} • ${Fmt.time(when)}',
                            style: GoogleFonts.poppins(
                              fontSize: 11.5,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            event.priceDisplay,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: style.color,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: soldOut
                                ? AppColors.textMuted
                                : AppColors.primary,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            soldOut ? 'Sold out' : 'Book Now',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Cover extends StatelessWidget {
  final EventModel event;
  final CategoryStyle style;

  const _Cover({required this.event, required this.style});

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: style.gradient,
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            bottom: -8,
            right: -8,
            child: Icon(
              style.icon,
              size: 54,
              color: Colors.white.withValues(alpha: 0.15),
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(style.icon, size: 28, color: Colors.white),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  event.category.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
    final url = event.coverImageUrl;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 80,
        height: 80,
        child: url == null || url.isEmpty
            ? fallback
            : Image.network(
                url,
                fit: BoxFit.cover,
                cacheWidth: 240,
                errorBuilder: (_, _, _) => fallback,
              ),
      ),
    );
  }
}
