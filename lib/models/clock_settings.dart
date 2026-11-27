import 'package:flutter/material.dart';

/// Immutable model describing all user-customizable clock settings.
class ClockSettings {
  final double fontSize;
  final Color fontColor;
  final Color backgroundColor;
  final bool is24HourFormat;
  final bool showBatteryPercentage;

  const ClockSettings({
    this.fontSize = 150.0,
    this.fontColor = Colors.white,
    this.backgroundColor = Colors.black,
    this.is24HourFormat = false,
    this.showBatteryPercentage = false,
  });

  ClockSettings copyWith({
    double? fontSize,
    Color? fontColor,
    Color? backgroundColor,
    bool? is24HourFormat,
    bool? showBatteryPercentage,
  }) {
    return ClockSettings(
      fontSize: fontSize ?? this.fontSize,
      fontColor: fontColor ?? this.fontColor,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      is24HourFormat: is24HourFormat ?? this.is24HourFormat,
      showBatteryPercentage:
          showBatteryPercentage ?? this.showBatteryPercentage,
    );
  }

  Map<String, dynamic> toJson() => {
        'fontSize': fontSize,
        'fontColor': fontColor.value,
        'backgroundColor': backgroundColor.value,
        'is24HourFormat': is24HourFormat,
        'showBatteryPercentage': showBatteryPercentage,
      };

  factory ClockSettings.fromJson(Map<String, dynamic> json) {
    const defaults = ClockSettings();
    return ClockSettings(
      fontSize: (json['fontSize'] as num?)?.toDouble() ?? defaults.fontSize,
      fontColor: Color(
        (json['fontColor'] as num?)?.toInt() ?? defaults.fontColor.value,
      ),
      backgroundColor: Color(
        (json['backgroundColor'] as num?)?.toInt() ??
            defaults.backgroundColor.value,
      ),
      is24HourFormat:
          json['is24HourFormat'] as bool? ?? defaults.is24HourFormat,
      showBatteryPercentage: json['showBatteryPercentage'] as bool? ??
          defaults.showBatteryPercentage,
    );
  }
}