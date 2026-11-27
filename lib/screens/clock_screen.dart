import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../providers/settings_provider.dart';
import '../services/battery_service.dart';
import '../widgets/brightness_gesture_layer.dart';
import '../widgets/digital_clock_display.dart';
import 'settings_screen.dart';

/// The primary full-screen clock display. Handles re-asserting immersive
/// mode on resume, listening for battery updates, and briefly revealing a
/// settings shortcut on tap (so the rest of the screen stays free for the
/// brightness swipe gesture).
class ClockScreen extends StatefulWidget {
  const ClockScreen({super.key});

  @override
  State<ClockScreen> createState() => _ClockScreenState();
}

class _ClockScreenState extends State<ClockScreen>
    with WidgetsBindingObserver {
  final BatteryService _batteryService = BatteryService();
  StreamSubscription<int>? _batterySub;
  int _batteryLevel = 100;

  bool _showSettingsButton = false;
  Timer? _settingsButtonTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _batterySub = _batteryService.batteryStream.listen((level) {
      if (mounted) setState(() => _batteryLevel = level);
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Android can reveal system bars again after the app resumes from the
    // background; re-apply immersive mode each time we come back.
    if (state == AppLifecycleState.resumed) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    }
  }

  void _revealSettingsButton() {
    setState(() => _showSettingsButton = true);
    _settingsButtonTimer?.cancel();
    _settingsButtonTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => _showSettingsButton = false);
    });
  }

  Future<void> _openSettings() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const SettingsScreen()),
    );
    // Settings screen shows the system UI; restore immersive mode when
    // coming back to the clock.
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _batterySub?.cancel();
    _batteryService.dispose();
    _settingsButtonTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settingsProvider = context.watch<SettingsProvider>();
    if (!settingsProvider.isLoaded) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final settings = settingsProvider.settings;

    return Scaffold(
      backgroundColor: settings.backgroundColor,
      body: SafeArea(
        child: BrightnessGestureLayer(
          onTap: _revealSettingsButton,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Center(
                child: DigitalClockDisplay(
                  settings: settings,
                  batteryLevel: _batteryLevel,
                ),
              ),
              AnimatedOpacity(
                opacity: _showSettingsButton ? 1 : 0,
                duration: const Duration(milliseconds: 250),
                child: IgnorePointer(
                  ignoring: !_showSettingsButton,
                  child: Align(
                    alignment: Alignment.topRight,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: IconButton(
                        icon: Icon(
                          Icons.settings,
                          color: settings.fontColor.withOpacity(0.85),
                        ),
                        onPressed: _openSettings,
                      ),
                    ),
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
