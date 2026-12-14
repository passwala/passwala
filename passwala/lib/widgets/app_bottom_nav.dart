import 'package:flutter/material.dart';

import '../screens/bookings_screen.dart';
import '../screens/explore_screen.dart';
import '../screens/profile_screen.dart';
import 'passwala_nav_tab.dart';

/// The four main tabs of the app.
enum AppTab { home, explore, bookings, profile }

/// The one bottom bar used on every main page, so it looks and works the
/// same everywhere. [current] is the highlighted tab (null: none).
///
/// Home goes back to the Home screen (the first page). The other tabs open
/// on top of Home, so the back stack never grows from tab to tab.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, this.current});

  final AppTab? current;

  static const _tabs = [
    (AppTab.home, Icons.home_rounded, 'Home'),
    (AppTab.explore, Icons.explore_rounded, 'Explore'),
    (AppTab.bookings, Icons.bookmark_border_rounded, 'Bookings'),
    (AppTab.profile, Icons.person_outline_rounded, 'Profile'),
  ];

  static void open(BuildContext context, AppTab tab) {
    final nav = Navigator.of(context);
    nav.popUntil((route) => route.isFirst);
    if (tab == AppTab.home) return;
    final Widget page = switch (tab) {
      AppTab.explore => const ExploreScreen(),
      AppTab.bookings => const BookingsScreen(),
      _ => const ProfileScreen(),
    };
    nav.push(
      PageRouteBuilder(
        pageBuilder: (_, _, _) => page,
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 200),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(
          top: BorderSide(color: Color(0xFFEDEDED), width: 1.0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              for (final (tab, icon, label) in _tabs)
                Semantics(
                  button: true,
                  selected: tab == current,
                  child: GestureDetector(
                    key: Key('nav-${tab.name}'),
                    behavior: HitTestBehavior.opaque,
                    onTap: tab == current ? null : () => open(context, tab),
                    child: PasswalaNavTab(
                      icon: icon,
                      label: label,
                      isSelected: tab == current,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
