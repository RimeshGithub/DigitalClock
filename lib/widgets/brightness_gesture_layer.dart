import 'dart:async';

import 'package:flutter/material.dart';
import 'package:screen_brightness/screen_brightness.dart';

/// Wraps [child] with a full-screen gesture detector that lets the user
/// swipe vertically anywhere on the screen to adjust device brightness in
/// real time (swipe up = brighter, swipe down = dimmer), without
/// interfering with the clock content itself. A tap is forwarded via
/// [onTap] (used to briefly reveal the settings button) and does not
/// conflict with the vertical drag gesture.
class BrightnessGestureLayer extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;

  const BrightnessGestureLayer({
    super.key,
    required this.child,
    this.onTap,
  });

  @override
  State<BrightnessGestureLayer> createState() =>
      _BrightnessGestureLayerState();
}

class _BrightnessGestureLayerState extends State<BrightnessGestureLayer> {
  double _brightness = 0.5;
  bool _showIndicator = false;
  Timer? _hideTimer;

  @override
  void initState() {
    super.initState();
    _loadCurrentBrightness();
  }

  Future<void> _loadCurrentBrightness() async {
    try {
      final current = await ScreenBrightness().current;
      if (mounted) setState(() => _brightness = current);
    } catch (_) {
      // Keep default mid-level brightness if the platform value can't be
      // read (e.g. unsupported device).
    }
  }

  void _onVerticalDragStart(DragStartDetails details) {
    _hideTimer?.cancel();
    setState(() => _showIndicator = true);
  }

  Future<void> _onVerticalDragUpdate(DragUpdateDetails details) async {
    final screenHeight = MediaQuery.of(context).size.height;
    // Moving the finger up (negative dy) should increase brightness.
    final delta = -details.delta.dy / screenHeight;
    final next = (_brightness + delta).clamp(0.0, 1.0);
    setState(() => _brightness = next);
    try {
      await ScreenBrightness().setScreenBrightness(next);
    } catch (_) {
      // Ignore devices/platforms that reject programmatic brightness
      // changes; the UI indicator still reflects the attempted value.
    }
  }

  void _onVerticalDragEnd(DragEndDetails details) {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(milliseconds: 900), () {
      if (mounted) setState(() => _showIndicator = false);
    });
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap,
      onVerticalDragStart: _onVerticalDragStart,
      onVerticalDragUpdate: _onVerticalDragUpdate,
      onVerticalDragEnd: _onVerticalDragEnd,
      child: Stack(
        fit: StackFit.expand,
        children: [
          widget.child,
          IgnorePointer(
            child: AnimatedOpacity(
              opacity: _showIndicator ? 1 : 0,
              duration: const Duration(milliseconds: 200),
              child: Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(right: 28),
                  child: _BrightnessIndicator(level: _brightness),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BrightnessIndicator extends StatelessWidget {
  final double level;

  const _BrightnessIndicator({required this.level});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 150,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        children: [
          const Icon(Icons.wb_sunny_outlined, color: Colors.white70, size: 16),
          const SizedBox(height: 6),
          Expanded(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: FractionallySizedBox(
                heightFactor: level.clamp(0.03, 1.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.amberAccent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${(level * 100).round()}%',
            style: const TextStyle(color: Colors.white70, fontSize: 10),
          ),
        ],
      ),
    );
  }
}
