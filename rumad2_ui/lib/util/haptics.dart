import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Meaningful-action haptics, reserved for iOS as in the Solid frontend.
Future<void> hapticLight() async {
  if (defaultTargetPlatform == TargetPlatform.iOS) {
    await HapticFeedback.lightImpact();
  }
}

Future<void> hapticNotify(HapticFeedbackType type) async {
  if (defaultTargetPlatform != TargetPlatform.iOS) return;
  switch (type) {
    case HapticFeedbackType.success:
      await HapticFeedback.mediumImpact();
      break;
    case HapticFeedbackType.warning:
    case HapticFeedbackType.error:
      await HapticFeedback.heavyImpact();
      break;
  }
}

enum HapticFeedbackType { success, warning, error }
