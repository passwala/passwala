import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../constants/category_style.dart';
import '../services/location_service.dart';
import '../widgets/location_picker_sheet.dart';
import '../widgets/search_app_bar.dart';

class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  final _search = TextEditingController();
  String _query = '';
  int _selectedCategoryIndex = 0;

  static const List<String> _categories = [
    'All',
    'Music',
    'Festival',
    'Comedy',
    'Sports',
  ];

  static const List<Map<String, String>> _events = [
    {
      'title': 'Coldplay Music Concert',
      'location': 'Ahmedabad Arena',
      'date': '12 Nov 2026 • 7:00 PM',
      'price': 'From ₹2,499',
      'category': 'Music',
    },
    {
      'title': 'Navratri Festival',
      'location': 'Riverfront Ground',
      'date': '18 Oct 2026 • 6:00 PM',
      'price': 'From ₹499',
      'category': 'Festival',
    },
    {
      'title': 'Stand Up Comedy Show',
      'location': 'The Comedy Club',
      'date': '25 Oct 2026 • 8:00 PM',
      'price': 'From ₹699',
      'category': 'Comedy',
    },
    {
      'title': 'IPL Match',
      'location': 'Narendra Modi Stadium',
      'date': '28 Apr 2026 • 7:30 PM',
      'price': 'From ₹1,499',
      'category': 'Sports',
    },
  ];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Map<String, String>> get _visibleEvents {
    final cat = _categories[_selectedCategoryIndex];
    final q = _query.toLowerCase();
    return _events.where((e) {
      if (cat != 'All' && e['category'] != cat) return false;
      if (q.isEmpty) return true;
      return e.values.any((v) => v.toLowerCase().contains(q));
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final events = _visibleEvents;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: SearchAppBar(
          title: 'Events',
          hint: 'Search events, places...',
          controller: _search,
          onChanged: (v) => setState(() => _query = v.trim()),
        ),
        body: Column(
          children: [
            // Location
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
                        listenable: LocationService.instance,
                        builder: (_, _) => Text(
                          LocationService.instance.label,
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

            // Categories, each with its own icon.
            SizedBox(
              height: 44,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: _categories.length,
                itemBuilder: (context, index) {
                  final isSelected = _selectedCategoryIndex == index;
                  final name = _categories[index];
                  final style = index == 0
                      ? const CategoryStyle(
                          Icons.apps_rounded,
                          AppColors.primary,
                        )
                      : CategoryStyle.of(name);
                  return GestureDetector(
                    onTap: () => setState(() => _selectedCategoryIndex = index),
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

            // Events List
            Expanded(
              child: events.isEmpty
                  ? ListView(
                      children: [
                        SearchEmptyState(
                          query: _query.isNotEmpty
                              ? _query
                              : _categories[_selectedCategoryIndex],
                        ),
                      ],
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: events.length,
                      separatorBuilder: (context, idx) =>
                          const SizedBox(height: 14),
                      itemBuilder: (context, index) =>
                          _EventCard(item: events[index]),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  final Map<String, String> item;

  const _EventCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final style = CategoryStyle.of(item['category']);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: style.gradient,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            clipBehavior: Clip.antiAlias,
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
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1.5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        item['category']!.toUpperCase(),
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
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['title']!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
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
                        item['location']!,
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
                Row(
                  children: [
                    const Icon(
                      Icons.schedule_rounded,
                      size: 13,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      item['date']!,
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
                    Text(
                      item['price']!,
                      style: GoogleFonts.poppins(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: style.color,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Book Now',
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
    );
  }
}
