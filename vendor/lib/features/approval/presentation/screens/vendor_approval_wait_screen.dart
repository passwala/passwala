import 'dart:async';

import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/api/vendor_api.dart';
import '../../../../core/state/vendor_account.dart';
import '../../../../core/state/vendor_sync.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/awning.dart';
import '../../../../core/widgets/passwala_mark.dart';
import '../../../onboarding/presentation/screens/vendor_welcome_screen.dart';

/// Step 2: the profile is with Passwala. An admin approves it, or it opens by
/// itself when the countdown ends. The screen checks the server on its own.
class VendorApprovalWaitScreen extends StatefulWidget {
  const VendorApprovalWaitScreen({super.key});

  /// How often the screen asks the server while waiting.
  static Duration pollEvery = const Duration(seconds: 20);

  @override
  State<VendorApprovalWaitScreen> createState() =>
      _VendorApprovalWaitScreenState();
}

class _VendorApprovalWaitScreenState extends State<VendorApprovalWaitScreen>
    with SingleTickerProviderStateMixin {
  final _api = VendorApi.instance;
  late final AnimationController _spin;
  VendorProfile? _profile;
  Timer? _tick;
  Timer? _poll;
  bool _checking = false;
  bool _approved = false;
  bool _askedAtZero = false;

  @override
  void initState() {
    super.initState();
    _profile = _api.profile;
    _spin = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {});
      // Countdown over: the server approves it on the next check.
      if (_left == Duration.zero && !_askedAtZero) {
        _askedAtZero = true;
        _check();
      }
    });
    _poll = Timer.periodic(VendorApprovalWaitScreen.pollEvery, (_) => _check());
    _check();
  }

  @override
  void dispose() {
    _tick?.cancel();
    _poll?.cancel();
    _spin.dispose();
    super.dispose();
  }

  Duration get _left {
    final at = _profile?.autoApproveAt;
    if (at == null) return Duration.zero;
    final d = at.difference(DateTime.now());
    return d.isNegative ? Duration.zero : d;
  }

  Future<void> _check({bool tapped = false}) async {
    if (_checking || _approved) return;
    setState(() => _checking = true);
    try {
      final p = await _api.refreshProfile();
      if (!mounted) return;
      setState(() => _profile = p);
      if (p.isApproved) {
        setState(() => _approved = true);
        _tick?.cancel();
        _poll?.cancel();
        await Future<void>.delayed(const Duration(milliseconds: 1600));
        if (mounted) openDashboardFor(context, p);
      } else if (!p.isWaiting) {
        openDashboardFor(context, p); // back to the profile steps
      } else if (tapped) {
        showVendorMessage(
          context,
          'Still being checked. We will open it as soon as it is approved.',
          error: false,
        );
      }
    } on VendorApiException catch (e) {
      if (mounted && tapped) showVendorMessage(context, e.message);
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _logout() async {
    await _api.logout();
    VendorSync.instance.reset();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const VendorWelcomeScreen()),
      (route) => false,
    );
  }

  String _clock(DateTime? t) {
    if (t == null) return '';
    final l = t.toLocal();
    final h = l.hour % 12 == 0 ? 12 : l.hour % 12;
    return '$h:${l.minute.toString().padLeft(2, '0')} ${l.hour < 12 ? 'AM' : 'PM'}';
  }

  @override
  Widget build(BuildContext context) {
    final p = _profile;
    final left = _left;
    final total = Duration(minutes: p?.autoApproveMinutes ?? 30);
    final progress = total.inSeconds == 0
        ? 1.0
        : (1 - left.inSeconds / total.inSeconds).clamp(0.0, 1.0);
    final mm = left.inMinutes.toString().padLeft(2, '0');
    final ss = (left.inSeconds % 60).toString().padLeft(2, '0');

    return Scaffold(
      backgroundColor: VendorColors.background,
      body: RefreshIndicator(
        color: VendorColors.primaryOrange,
        onRefresh: () => _check(tapped: true),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          children: [
            ClipPath(
              clipper: const ScallopClipper(scallop: 40, depth: 12),
              child: Container(
                decoration: BoxDecoration(
                  gradient: _approved
                      ? const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF22C55E), Color(0xFF15803D)],
                        )
                      : VendorColors.primaryGradient,
                ),
                padding: EdgeInsets.fromLTRB(
                  20,
                  MediaQuery.of(context).padding.top + 12,
                  12,
                  44,
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const PasswalaMark(
                          size: 34,
                          shadow: false,
                          inverted: true,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Passwala Business',
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Log out',
                          onPressed: _logout,
                          icon: const Icon(
                            Icons.logout_rounded,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    _dial(progress),
                    const SizedBox(height: 18),
                    if (_approved) ...[
                      Text(
                        'You are approved!',
                        style: GoogleFonts.poppins(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Opening your dashboard...',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: Colors.white.withValues(alpha: 0.92),
                        ),
                      ),
                    ] else ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'STEP 2 OF 2 · UNDER REVIEW',
                          style: GoogleFonts.poppins(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Passwala is checking your profile',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        left == Duration.zero
                            ? 'Opening now...'
                            : 'Opens by itself at ${_clock(p?.autoApproveAt)} at the latest',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 12.5,
                          color: Colors.white.withValues(alpha: 0.92),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (!_approved) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                child: Center(
                  child: Text(
                    '$mm:$ss',
                    key: const Key('approval-countdown'),
                    style: GoogleFonts.poppins(
                      fontSize: 40,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2,
                      color: VendorColors.primaryOrange,
                    ),
                  ),
                ),
              ),
              Center(
                child: Text(
                  'minutes left at most',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: VendorColors.secondaryText,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _timeline(p),
              ),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: VendorColors.surfaceSubtle,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.notifications_active_rounded,
                        color: VendorColors.primaryOrange,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'This screen updates by itself. You can close the app and come back later.',
                          style: GoogleFonts.poppins(
                            fontSize: 12.5,
                            height: 1.4,
                            color: VendorColors.primaryText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
                child: SizedBox(
                  height: 52,
                  child: OutlinedButton.icon(
                    key: const Key('check-approval'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: VendorColors.primaryOrange,
                      side: const BorderSide(
                        color: VendorColors.primaryOrange,
                        width: 1.5,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: _checking ? null : () => _check(tapped: true),
                    icon: _checking
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: VendorColors.primaryOrange,
                            ),
                          )
                        : const Icon(Icons.refresh_rounded),
                    label: Text(
                      'Check now',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// White disc with a turning hourglass inside a ring that fills up.
  Widget _dial(double progress) {
    return SizedBox(
      width: 140,
      height: 140,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.expand(
            child: CircularProgressIndicator(
              value: _approved ? 1 : progress,
              strokeWidth: 8,
              strokeCap: StrokeCap.round,
              color: Colors.white,
              backgroundColor: Colors.white.withValues(alpha: 0.25),
            ),
          ),
          Container(
            width: 106,
            height: 106,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: _approved
                ? const Icon(
                    Icons.verified_rounded,
                    size: 56,
                    color: VendorColors.success,
                  )
                : RotationTransition(
                    turns: CurvedAnimation(
                      parent: _spin,
                      curve: const Interval(0.6, 1, curve: Curves.easeInOut),
                    ),
                    child: const Icon(
                      Icons.hourglass_top_rounded,
                      size: 50,
                      color: VendorColors.primaryOrange,
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _timeline(VendorProfile? p) {
    Widget row({
      required Widget mark,
      required String title,
      required String sub,
      bool last = false,
    }) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              mark,
              if (!last)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    color: VendorColors.accentOrange,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: VendorColors.primaryText,
                    ),
                  ),
                  Text(
                    sub,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      height: 1.35,
                      color: VendorColors.secondaryText,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
    Widget circle(Color bg, Widget child) => Container(
      width: 26,
      height: 26,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      child: child,
    );
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: VendorColors.border),
      ),
      child: Column(
        children: [
          row(
            mark: circle(
              VendorColors.success,
              const Icon(Icons.check_rounded, size: 16, color: Colors.white),
            ),
            title: 'Profile sent',
            sub: p?.submittedAt == null
                ? '100% complete'
                : '100% complete · sent at ${_clock(p!.submittedAt)}',
          ),
          row(
            mark: circle(
              VendorColors.primaryOrange,
              FadeTransition(
                opacity: Tween(begin: 0.35, end: 1.0).animate(_spin),
                child: Container(
                  width: 9,
                  height: 9,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
            title: 'Passwala checks your details',
            sub: 'Our team can approve it any moment.',
          ),
          row(
            mark: circle(
              VendorColors.lightOrange,
              const Icon(
                Icons.storefront_rounded,
                size: 15,
                color: VendorColors.primaryOrange,
              ),
            ),
            title: 'Your dashboard opens',
            sub: 'Then add your shop, products, services or events.',
            last: true,
          ),
        ],
      ),
    );
  }
}
