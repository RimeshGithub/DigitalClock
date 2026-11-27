import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/clock_settings.dart';

/// Handles reading and writing [ClockSettings] to local device storage.
class SettingsService {
  static const _storageKey = 'clock_settings_v1';

  Future<ClockSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null) return const ClockSettings();

    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return ClockSettings.fromJson(map);
    } catch (_) {
      // If stored data is corrupted, fall back to sensible defaults
      // rather than crashing the app.
      return const ClockSettings();
    }
  }

  Future<void> save(ClockSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(settings.toJson()));
  }
}
