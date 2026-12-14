// Festival greeting on Home: "Happy Diwali, Karan!" on festival days.
// Festivals and their dates come from the admin panel (Festivals page).
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/api_service.dart';

/// Colours for each theme the admin can pick.
class FestivalTheme {
  const FestivalTheme(this.colors, this.ink, {this.bands = false});
  final List<Color> colors;
  final Color ink;
  final bool bands;

  static const Map<String, FestivalTheme> all = {
    'saffron': FestivalTheme([
      Color(0xFFFF9933),
      Color(0xFFFF6A00),
    ], Colors.white),
    'marigold': FestivalTheme([
      Color(0xFFFFC234),
      Color(0xFFFF8A00),
    ], Colors.white),
    'rose': FestivalTheme([Color(0xFFFF5C8A), Color(0xFFD61F69)], Colors.white),
    'royal': FestivalTheme([
      Color(0xFF7B5CFF),
      Color(0xFF4B2BD6),
    ], Colors.white),
    'leaf': FestivalTheme([Color(0xFF2FBF71), Color(0xFF138A4E)], Colors.white),
    'sky': FestivalTheme([Color(0xFF38B6FF), Color(0xFF1769E0)], Colors.white),
    'tricolour': FestivalTheme(
      // Soft saffron, white and green so the navy text reads on every band.
      [Color(0xFFFFC48A), Colors.white, Color(0xFFA8DFA4)],
      Color(0xFF0B2A6F),
      bands: true,
    ),
  };

  static FestivalTheme of(String? key) => all[key] ?? all['saffron']!;
}

class FestivalGreetingCard extends StatefulWidget {
  const FestivalGreetingCard({super.key});

  @override
  State<FestivalGreetingCard> createState() => _FestivalGreetingCardState();
}

class _FestivalGreetingCardState extends State<FestivalGreetingCard> {
  Map<String, dynamic>? _festival;
  String _firstName = '';
  String _today = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  String get _dismissKey => 'festival_closed_${_festival?['id']}_$_today';

  Future<void> _load() async {
    final api = ApiService();
    final results = await Future.wait([
      api.getTodayFestivals(),
      api.getCurrentUser(),
      SharedPreferences.getInstance(),
    ]);
    final r = results[0] as ApiResult;
    if (!mounted || !r.ok) return;
    final list = (r.data['festivals'] as List?) ?? const [];
    if (list.isEmpty) return;
    final user = results[1] as Map<String, dynamic>?;
    final prefs = results[2] as SharedPreferences;
    final name = (user?['displayName'] ?? user?['name'] ?? '')
        .toString()
        .trim();
    _today = r.data['today']?.toString() ?? '';
    final festival = Map<String, dynamic>.from(list.first as Map);
    if (prefs.getBool('festival_closed_${festival['id']}_$_today') ?? false) {
      return; // closed once today: not again until the next festival day
    }
    setState(() {
      _festival = festival;
      _firstName = name.isEmpty || name == 'Passwala User'
          ? ''
          : name.split(RegExp(r'\s+')).first;
    });
  }

  Future<void> _close() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_dismissKey, true);
    if (mounted) setState(() => _festival = null);
  }

  @override
  Widget build(BuildContext context) {
    final f = _festival;
    return AnimatedSize(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: f == null
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsets.only(bottom: 22),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeOutBack,
                builder: (context, t, child) => Opacity(
                  opacity: t.clamp(0.0, 1.0),
                  child: Transform.scale(scale: 0.92 + 0.08 * t, child: child),
                ),
                child: _card(f),
              ),
            ),
    );
  }

  Widget _card(Map<String, dynamic> f) {
    final theme = FestivalTheme.of(f['theme']?.toString());
    final greeting = f['greeting']?.toString() ?? 'Happy festival';
    final message = f['message']?.toString() ?? '';
    final title = _firstName.isEmpty ? '$greeting!' : '$greeting, $_firstName!';
    // Picture picked in the admin panel: one of the bundled illustrations.
    final art = f['art']?.toString() ?? '';
    final hasArt = RegExp(r'^[a-z0-9_]{2,30}$').hasMatch(art);
    final emojiTile = Container(
      width: 58,
      height: 58,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: theme.bands ? 0.85 : 0.24),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.5)),
      ),
      child: Text(
        f['emoji']?.toString() ?? '🎉',
        style: const TextStyle(fontSize: 30),
      ),
    );
    return Semantics(
      container: true,
      label: '$title $message',
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: theme.bands
              ? LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: theme.colors,
                  stops: const [0.0, 0.5, 1.0],
                )
              : LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: theme.colors,
                ),
          boxShadow: [
            BoxShadow(
              color: (theme.bands ? const Color(0xFF138808) : theme.colors.last)
                  .withValues(alpha: 0.22),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              // Rangoli-style rings and dots behind the text.
              Positioned(
                right: -36,
                top: -44,
                child: _ring(150, theme.bands ? 0.35 : 0.16),
              ),
              Positioned(
                right: 40,
                bottom: -60,
                child: _ring(110, theme.bands ? 0.25 : 0.10),
              ),
              for (final p in const [
                Offset(0.62, 0.18),
                Offset(0.78, 0.70),
                Offset(0.90, 0.35),
              ])
                Positioned.fill(
                  child: Align(
                    alignment: Alignment(p.dx * 2 - 1, p.dy * 2 - 1),
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.45),
                      ),
                    ),
                  ),
                ),
              Padding(
                padding: EdgeInsets.fromLTRB(16, 16, hasArt ? 8 : 40, 16),
                child: Row(
                  children: [
                    if (!hasArt) ...[emojiTile, const SizedBox(width: 14)],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'PASSWALA WISHES YOU',
                            style: GoogleFonts.poppins(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                              color: theme.ink.withValues(alpha: 0.8),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              height: 1.25,
                              color: theme.ink,
                            ),
                          ),
                          if (message.isNotEmpty) ...[
                            const SizedBox(height: 3),
                            Text(
                              message,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                height: 1.4,
                                color: theme.ink.withValues(alpha: 0.92),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (hasArt) ...[
                      const SizedBox(width: 6),
                      Transform.rotate(
                        angle: -0.07,
                        child: Image.asset(
                          'assets/festivals/$art.png',
                          width: 100,
                          height: 100,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => emojiTile,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Positioned(
                top: 2,
                right: 2,
                child: IconButton(
                  tooltip: 'Close',
                  onPressed: _close,
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    Icons.close_rounded,
                    size: 20,
                    color: hasArt
                        ? const Color(0xFF3A2A20).withValues(alpha: 0.75)
                        : theme.ink.withValues(alpha: 0.85),
                  ),
                  style: hasArt
                      ? IconButton.styleFrom(
                          backgroundColor: Colors.white.withValues(alpha: 0.85),
                          minimumSize: const Size(30, 30),
                          padding: EdgeInsets.zero,
                        )
                      : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _ring(double size, double alpha) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(
        color: Colors.white.withValues(alpha: alpha),
        width: 18,
      ),
    ),
  );
}
