import 'package:flutter/services.dart';

abstract class HapticService {
  Future<void> onTap();
  Future<void> onTargetReached();
}

class FlutterHapticService implements HapticService {
  const FlutterHapticService();

  @override
  Future<void> onTap() async {
    try {
      await HapticFeedback.lightImpact();
    } catch (_) {
      // Ignore on platforms without haptic support.
    }
  }

  @override
  Future<void> onTargetReached() async {
    try {
      await HapticFeedback.mediumImpact();
    } catch (_) {
      // Ignore on platforms without haptic support.
    }
  }
}
