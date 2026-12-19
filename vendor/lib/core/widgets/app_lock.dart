import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import '../../features/settings/data/vendor_settings_store.dart';
import '../i18n/app_i18n.dart';
import '../services/biometric_service.dart';
import '../theme/vendor_colors.dart';

/// Covers the app with a lock screen until the vendor proves it is them with
/// fingerprint, face or the phone's screen lock. Only active when "Biometric
/// Login" is on in Security settings.
class AppLock extends StatefulWidget {
  const AppLock({super.key, required this.child});
  final Widget child;

  @override
  State<AppLock> createState() => _AppLockState();
}

class _AppLockState extends State<AppLock> with WidgetsBindingObserver {
  static const _relockAfter = Duration(seconds: 30);

  final _settings = VendorSettingsStore.instance;
  bool _locked = false;
  bool _asking = false;
  DateTime? _leftAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _settings.addListener(_onSettings);
    // Cold start: locked right away when the lock is on.
    if (_settings.security.biometricLoginEnabled) {
      _locked = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _unlock());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _settings.removeListener(_onSettings);
    super.dispose();
  }

  void _onSettings() {
    // Turned off (or the account logged out): never leave the screen locked.
    if (!_settings.security.biometricLoginEnabled && _locked) {
      setState(() => _locked = false);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_settings.security.biometricLoginEnabled) return;
    if (state == AppLifecycleState.paused) {
      // While the system prompt is up the app also goes inactive; only a real
      // trip to the background counts.
      _leftAt ??= DateTime.now();
    } else if (state == AppLifecycleState.resumed) {
      final left = _leftAt;
      _leftAt = null;
      if (_asking || _locked) return;
      if (left != null && DateTime.now().difference(left) > _relockAfter) {
        setState(() => _locked = true);
        _unlock();
      }
    }
  }

  Future<void> _unlock() async {
    if (_asking) return;
    _asking = true;
    final bio = BiometricService.instance;
    var ok = false;
    if (await bio.isAvailable()) {
      ok = await bio.authenticate(tr('Confirm it is you to open Passwala'));
    } else {
      // The phone's lock was removed: do not trap the vendor outside.
      ok = true;
    }
    _asking = false;
    if (!mounted) return;
    if (ok) setState(() => _locked = false);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (_locked)
          Positioned.fill(
            child: PopScope(
              canPop: false,
              onPopInvokedWithResult: (didPop, _) {
                if (!didPop) SystemNavigator.pop();
              },
              child: Material(
                color: Colors.white,
                child: SafeArea(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 84,
                            height: 84,
                            decoration: const BoxDecoration(
                              color: VendorColors.lightOrange,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.fingerprint_rounded,
                              size: 46,
                              color: VendorColors.primaryOrange,
                            ),
                          ),
                          const SizedBox(height: 22),
                          const Text(
                            'Passwala is locked',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: VendorColors.primaryText,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Confirm it is you to open Passwala',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              color: VendorColors.secondaryText,
                            ),
                          ),
                          const SizedBox(height: 26),
                          ElevatedButton.icon(
                            onPressed: _unlock,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: VendorColors.primaryOrange,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 28,
                                vertical: 14,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            icon: const Icon(Icons.lock_open_rounded),
                            label: const Text('Unlock'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
