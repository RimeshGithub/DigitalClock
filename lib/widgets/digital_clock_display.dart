import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';

import '../models/clock_settings.dart';

/// Renders the large time text, date line, AM/PM indicator (12-hour mode),
/// and battery percentage. Updates itself every second using an internal
/// timer aligned to the start of each second for smooth, jitter-free ticks.
class DigitalClockDisplay extends StatefulWidget {
  final ClockSettings settings;
  final int batteryLevel;

  const DigitalClockDisplay({
    super.key,
    required this.settings,
    required this.batteryLevel,
  });

  @override
  State<DigitalClockDisplay> createState() => _DigitalClockDisplayState();
}

class _DigitalClockDisplayState extends State<DigitalClockDisplay> {
  late DateTime _now;
  Timer? _timer;

  static const _weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _scheduleNextTick();
  }

  /// Schedules updates so the displayed second changes right as the real
  /// second changes, rather than drifting based on when the widget built.
  void _scheduleNextTick() {
    final msUntilNextSecond = 1000 - _now.millisecond;
    _timer = Timer(Duration(milliseconds: msUntilNextSecond), () {
      if (!mounted) return;
      setState(() => _now = DateTime.now());
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        setState(() => _now = DateTime.now());
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _pad(int value) => value.toString().padLeft(2, '0');

  IconData _batteryIcon(int level) {
    if (level >= 95) return Icons.battery_full;
    if (level >= 80) return Icons.battery_6_bar;
    if (level >= 60) return Icons.battery_5_bar;
    if (level >= 40) return Icons.battery_4_bar;
    if (level >= 20) return Icons.battery_3_bar;
    if (level >= 10) return Icons.battery_2_bar;
    return Icons.battery_alert;
  }

  @override
  Widget build(BuildContext context) {
    final settings = widget.settings;

    int hour = _now.hour;
    String? amPm;
    if (!settings.is24HourFormat) {
      amPm = hour >= 12 ? 'PM' : 'AM';
      hour = hour % 12;
      if (hour == 0) hour = 12;
    }

    final timeString = '${_pad(hour)}:${_pad(_now.minute)}:${_pad(_now.second)}';
    final dateString =
        '${_weekdays[_now.weekday - 1]}, ${_months[_now.month - 1]} ${_now.day}, ${_now.year}';

    final fontColor = settings.fontColor;

    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              timeString,
              style: TextStyle(
                fontSize: settings.fontSize,
                fontWeight: FontWeight.w300,
                color: fontColor,
                fontFeatures: const [FontFeature.tabularFigures()],
                letterSpacing: 2,
              ),
            ),
            if (amPm != null) ...[
              const SizedBox(width: 14),
              Padding(
                padding: EdgeInsets.only(bottom: settings.fontSize * 0.3),
                child: Text(
                  amPm,
                  style: TextStyle(
                    fontSize: settings.fontSize * 0.2,
                    fontWeight: FontWeight.w500,
                    color: fontColor.withOpacity(1),
                  ),
                ),
              ),
            ],
          ],
        ),
        SizedBox(height: settings.fontSize * 0),
        Text(
          dateString,
          style: TextStyle(
            fontSize: settings.fontSize * 0.1,
            color: fontColor.withOpacity(0.75),
            letterSpacing: 1,
          ),
        ),
        if (settings.showBatteryPercentage) ...[
          SizedBox(height: settings.fontSize * 0.1),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _batteryIcon(widget.batteryLevel),
                color: fontColor.withOpacity(0.75),
                size: settings.fontSize * 0.1,
              ),
              const SizedBox(width: 6),
              Text(
                '${widget.batteryLevel}%',
                style: TextStyle(
                  fontSize: settings.fontSize * 0.08,
                  color: fontColor.withOpacity(0.75),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}