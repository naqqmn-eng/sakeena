import 'package:wakelock_plus/wakelock_plus.dart';

abstract class WakelockService {
  Future<void> setEnabled(bool enabled);
}

class FlutterWakelockService implements WakelockService {
  const FlutterWakelockService();

  @override
  Future<void> setEnabled(bool enabled) async {
    try {
      await WakelockPlus.toggle(enable: enabled);
    } catch (_) {
      // Gracefully ignore in test environments or unsupported platforms.
    }
  }
}
