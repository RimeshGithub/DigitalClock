import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'providers/settings_provider.dart';
import 'screens/clock_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock the app to landscape orientation only.
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  // Hide status bar and navigation bar for a true full-screen clock.
  // "immersiveSticky" lets the user swipe to reveal the bars temporarily,
  // after which they hide again automatically, while still allowing the
  // user to exit the app normally (e.g. via the system back gesture).
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  // Keep the screen from sleeping for as long as the app is running.
  await WakelockPlus.enable();

  runApp(const DigitalClockApp());
}

class DigitalClockApp extends StatelessWidget {
  const DigitalClockApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SettingsProvider()..loadSettings(),
      child: MaterialApp(
        title: 'Digital Clock',
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark(useMaterial3: true),
        home: const ClockScreen(),
      ),
    );
  }
}
