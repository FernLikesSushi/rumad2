import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Meaningful-action haptics. Fire-and-forget: an action never waits on one.
///
/// On iOS these go through the app's own `rumad/haptics` channel
/// (`AppDelegate.swift`): the engine's view-less feedback generators stay
/// silent there (https://github.com/flutter/flutter/issues/157442). Other
/// platforms use [HapticFeedback], a no-op where there's no haptic hardware.
const _channel = MethodChannel('rumad/haptics');

bool get _isIOS => defaultTargetPlatform == TargetPlatform.iOS;

void hapticLight() => _fire(
  _isIOS
      ? _channel.invokeMethod<void>('impact', 'light')
      : HapticFeedback.lightImpact(),
);

void hapticNotify(HapticFeedbackType type) => _fire(
  _isIOS
      ? _channel.invokeMethod<void>('notify', type.name)
      : switch (type) {
          HapticFeedbackType.success => HapticFeedback.mediumImpact(),
          HapticFeedbackType.warning ||
          HapticFeedbackType.error => HapticFeedback.heavyImpact(),
        },
);

// A haptic is never worth failing an action over, and tests and previews
// run without the native side.
void _fire(Future<void> haptic) => unawaited(haptic.catchError((_) {}));

enum HapticFeedbackType { success, warning, error }
