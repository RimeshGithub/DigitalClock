import 'package:flutter/material.dart';

import '../models/clock_settings.dart';
import '../services/settings_service.dart';

/// App-wide state holder for [ClockSettings]. Loads persisted settings on
/// startup and writes through to storage whenever a value changes.
class SettingsProvider extends ChangeNotifier {
  final SettingsService _service = SettingsService();

  ClockSettings _settings = const ClockSettings();
  ClockSettings get settings => _settings;

  bool _isLoaded = false;
  bool get isLoaded => _isLoaded;

  Future<void> loadSettings() async {
    _settings = await _service.load();
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> updateFontSize(double size) async {
    _settings = _settings.copyWith(fontSize: size);
    notifyListeners();
    await _service.save(_settings);
  }

  Future<void> updateFontColor(Color color) async {
    _settings = _settings.copyWith(fontColor: color);
    notifyListeners();
    await _service.save(_settings);
  }

  Future<void> updateBackgroundColor(Color color) async {
    _settings = _settings.copyWith(backgroundColor: color);
    notifyListeners();
    await _service.save(_settings);
  }

  Future<void> updateTimeFormat(bool is24Hour) async {
    _settings = _settings.copyWith(is24HourFormat: is24Hour);
    notifyListeners();
    await _service.save(_settings);
  }

  Future<void> updateShowBatteryPercentage(bool showBattery) async {
    _settings = _settings.copyWith(showBatteryPercentage: showBattery);
    notifyListeners();
    await _service.save(_settings);
  }
}