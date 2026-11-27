import 'dart:async';

import 'package:battery_plus/battery_plus.dart';

/// Wraps [Battery] to expose a simple broadcast stream of the current
/// battery percentage. Polls periodically and also reacts to battery
/// state changes (charging/discharging/full) for quicker updates.
class BatteryService {
  final Battery _battery = Battery();
  final StreamController<int> _controller = StreamController<int>.broadcast();
  Timer? _pollTimer;
  StreamSubscription<BatteryState>? _stateSub;

  Stream<int> get batteryStream => _controller.stream;

  BatteryService() {
    _init();
  }

  Future<void> _init() async {
    await _emitLevel();
    _pollTimer =
        Timer.periodic(const Duration(seconds: 30), (_) => _emitLevel());
    _stateSub = _battery.onBatteryStateChanged.listen((_) => _emitLevel());
  }

  Future<void> _emitLevel() async {
    try {
      final level = await _battery.batteryLevel;
      if (!_controller.isClosed) _controller.add(level);
    } catch (_) {
      // Some devices/emulators may not report battery level reliably;
      // fail silently rather than disrupting the clock display.
    }
  }

  void dispose() {
    _pollTimer?.cancel();
    _stateSub?.cancel();
    _controller.close();
  }
}
