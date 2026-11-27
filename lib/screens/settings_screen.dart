import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_colors.dart';
import '../providers/settings_provider.dart';
import '../widgets/color_option_row.dart';

/// Lets the user customize font size, font color, background color, and
/// 12/24-hour time format. All changes are persisted immediately via
/// [SettingsProvider] and reflected in a live preview.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SettingsProvider>();
    final settings = provider.settings;

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text('Clock Settings'),
        toolbarHeight: 80,
        backgroundColor: const Color(0xFF121212),
        elevation: 0,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          children: [
            const _SectionLabel('Time format'),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _FormatChip(
                    label: '12-hour',
                    selected: !settings.is24HourFormat,
                    onTap: () => provider.updateTimeFormat(false),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _FormatChip(
                    label: '24-hour',
                    selected: settings.is24HourFormat,
                    onTap: () => provider.updateTimeFormat(true),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            const _SectionLabel('Battery percentage'),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'Show battery percentage',
                style: TextStyle(color: Colors.white70),
              ),
              value: settings.showBatteryPercentage,
              activeColor: settings.fontColor,
              onChanged: (value) =>
                  provider.updateShowBatteryPercentage(value),
            ),
            const SizedBox(height: 20),
            const _SectionLabel('Font size'),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.text_fields, size: 14, color: Colors.white54),
                Expanded(
                  child: Slider(
                    min: 40,
                    max: 220,
                    value: settings.fontSize.clamp(40, 220),
                    activeColor: settings.fontColor,
                    onChanged: (value) => provider.updateFontSize(value),
                  ),
                ),
                const Icon(Icons.text_fields, size: 26, color: Colors.white54),
              ],
            ),
            const SizedBox(height: 20),
            const _SectionLabel('Clock color'),
            const SizedBox(height: 12),
            ColorOptionRow(
              options: AppColors.fontColorOptions,
              selectedColor: settings.fontColor,
              onColorSelected: provider.updateFontColor,
            ),
            const SizedBox(height: 28),
            const _SectionLabel('Background color'),
            const SizedBox(height: 12),
            ColorOptionRow(
              options: AppColors.backgroundColorOptions,
              selectedColor: settings.backgroundColor,
              onColorSelected: provider.updateBackgroundColor,
            ),
            const SizedBox(height: 32),
            const _SectionLabel('Preview'),
            const SizedBox(height: 12),
            Container(
              height: 130,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: settings.backgroundColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white12),
              ),
              child: Text(
                settings.is24HourFormat ? '14:32:07' : '02:32:07 PM',
                style: TextStyle(
                  fontSize: (settings.fontSize * 0.4).clamp(24, 60),
                  color: settings.fontColor,
                  fontWeight: FontWeight.w300,
                  letterSpacing: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: const TextStyle(
        color: Colors.white54,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.2,
      ),
    );
  }
}

class _FormatChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FormatChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.white10,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? Colors.white : Colors.white24,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.black : Colors.white70,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}