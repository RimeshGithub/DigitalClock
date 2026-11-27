import 'package:flutter/material.dart';

/// Predefined color choices offered in the Settings screen, in addition to
/// the full custom color picker.
class AppColors {
  AppColors._();

  static const List<Color> fontColorOptions = [
    Colors.white,
    Colors.cyanAccent,
    Colors.greenAccent,
    Colors.orangeAccent,
    Colors.pinkAccent,
    Colors.amber,
    Colors.lightBlueAccent,
    Colors.redAccent,
  ];

  static const List<Color> backgroundColorOptions = [
    Colors.black,
    Color(0xFF0D1117),
    Color(0xFF1A1A2E),
    Color(0xFF102027),
    Color(0xFF1B1B1B),
    Color(0xFF002B36),
    Colors.indigo,
    Colors.deepPurple,
  ];
}
