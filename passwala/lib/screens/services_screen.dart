import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/location_service.dart';
import '../widgets/location_picker_sheet.dart';
import '../widgets/search_app_bar.dart';
import '../constants/app_colors.dart';
import '../constants/category_style.dart';
import '../services/api_service.dart';
import '../utils/format.dart';
import 'service_categories_screen.dart';
import 'service_details_screen.dart';
import 'service_listing_screen.dart';
import '../widgets/app_bottom_nav.dart';

class ServicesScreen extends StatefulWidget {
  const ServicesScreen({super.key});

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  final _search = TextEditingController();
  String _query = '';

  // name: shown on the tile; category: sent to the service list.
  static const List<Map<String, String>> _serviceCategories = [
    {'title': 'Home\nCleaning', 'category': 'Home Cleaning'},
    {'title': 'AC Repair', 'category': 'AC Repair'},
    {'title': 'Plumbing', 'category': 'Plumbing'},
    {'title': 'Electrician', 'category': 'Electrician'},
    {'title': 'Mobile\nRepair', 'category': 'Mobile Repair'},
    {'title': 'Beauty\n& Salon', 'category': 'Beauty & Salon'},
    {'title': 'Carpentry', 'category': 'Carpentry'},
    {'title': 'Painting', 'category': 'Painting'},
    {'title': 'Pest\nControl', 'category': 'Pest Control'},
  ];

  /// Top-rated real services near the user (empty until the server answers;
  /// nothing is shown when there are none).
  List<ServiceProvider> _popular = const [];

  @override
  void initState() {
    super.initState();
    _loadPopular();
  }

  Future<void> _loadPopular() async {
    final r = await ApiService().getServices(
      city: LocationService.instance.city,
    );
    if (!mounted || !r.ok) return;
    final all = (r.data['services'] as List? ?? [])
        .map((x) => ServiceProvider.fromServer(Map<String, dynamic>.from(x)))
        .toList();
    setState(() => _popular = all.take(4).toList());
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _openService(ServiceProvider service) {
    FocusScope.of(context).unfocus();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ServiceDetailsScreen(provider: service),
      ),
    );
  }

  bool _matches(String text) =>
      _query.isEmpty ||
      text.toLowerCase().replaceAll('\n', ' ').contains(_query.toLowerCase());

  void _openCategory(String category) {
    FocusScope.of(context).unfocus();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ServiceListingScreen(
          initialCategory: category,
          initialLocation: LocationService.instance.label,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categories = _serviceCategories
        .where((c) => _matches(c['title']!))
        .toList();
    final popular = _popular
        .where((s) => _matches('${s.name} ${s.serviceCategory}'))
        .toList();
    final searching = _query.isNotEmpty;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        bottomNavigationBar: const AppBottomNav(current: AppTab.explore),
        backgroundColor: Colors.white,
        appBar: SearchAppBar(
          title: 'Services',
          hint: 'Search services...',
          controller: _search,
          onChanged: (v) => setState(() => _query = v.trim()),
        ),
        body: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          children: [
            _LocationRow(),
            const SizedBox(height: 16),

            if (searching && categories.isEmpty && popular.isEmpty)
              SearchEmptyState(query: _query)
            else ...[
              // Category grid, each with its own icon and colour, plus "All".
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 8,
                  childAspectRatio: 0.82,
                ),
                itemCount: categories.length + (searching ? 0 : 1),
                itemBuilder: (context, index) {
                  if (index == categories.length) {
                    return _CategoryTile(
                      title: 'All\nServices',
                      style: CategoryStyle.of('more'),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const ServiceCategoriesScreen(),
                        ),
                      ),
                    );
                  }
                  final item = categories[index];
                  return _CategoryTile(
                    title: item['title']!,
                    style: CategoryStyle.of(item['category']),
                    onTap: () => _openCategory(item['category']!),
                  );
                },
              ),
              if (popular.isNotEmpty) ...[
                const SizedBox(height: 24),
                Text(
                  'Popular Services',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.05,
                  ),
                  itemCount: popular.length,
                  itemBuilder: (context, index) {
                    final item = popular[index];
                    final rating = item.rating ?? 0;
                    return _PopularCard(
                      title: item.name,
                      category: item.serviceCategory,
                      imageUrl: item.imageUrl,
                      price: item.startingPrice != null
                          ? 'From ${Fmt.rupees(item.startingPrice)}'
                          : '',
                      rating: rating > 0 ? rating.toStringAsFixed(1) : 'New',
                      onTap: () => _openService(item),
                    );
                  },
                ),
              ],
            ],
            const SizedBox(height: 20),
            if (!searching) const _PromoBanner(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _LocationRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => showLocationPicker(context),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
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
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final String title;
  final CategoryStyle style;
  final VoidCallback onTap;

  const _CategoryTile({
    required this.title,
    required this.style,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: style.tint,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(style.icon, size: 27, color: style.color),
          ),
          const SizedBox(height: 6),
          Flexible(
            child: Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
                height: 1.15,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PopularCard extends StatelessWidget {
  final String title;
  final String category;
  final String? imageUrl;
  final String price;
  final String rating;
  final VoidCallback onTap;

  const _PopularCard({
    required this.title,
    required this.category,
    required this.imageUrl,
    required this.price,
    required this.rating,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final style = CategoryStyle.of(category);
    final hasImage = imageUrl != null && imageUrl!.isNotEmpty;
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  width: double.infinity,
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
                    fit: StackFit.expand,
                    children: [
                      Positioned(
                        right: -8,
                        bottom: -10,
                        child: Icon(
                          style.icon,
                          size: 64,
                          color: Colors.white.withValues(alpha: 0.18),
                        ),
                      ),
                      Center(
                        child: Icon(style.icon, size: 34, color: Colors.white),
                      ),
                      if (hasImage)
                        Image.network(
                          imageUrl!,
                          fit: BoxFit.cover,
                          cacheWidth: 400,
                          errorBuilder: (_, _, _) => const SizedBox.shrink(),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 3),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      price,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: style.color,
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        size: 14,
                        color: Color(0xFFFFB300),
                      ),
                      const SizedBox(width: 2),
                      Text(
                        rating,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PromoBanner extends StatelessWidget {
  const _PromoBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFF6600), Color(0xFFFF4800)],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Professional Services\nat Your Doorstep',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Trusted • Verified • Fast',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: Colors.white.withValues(alpha: 0.9),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.22),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.engineering_rounded,
              size: 32,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
