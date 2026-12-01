import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Platform behaviour helpers. Layout and look stay identical on both OSes;
/// only feel (haptics, dialogs, pickers) adapts.
extension DialPlatform on BuildContext {
  bool get isCupertino {
    final p = Theme.of(this).platform;
    return p == TargetPlatform.iOS || p == TargetPlatform.macOS;
  }
}

abstract final class DialHaptics {
  /// Each stepper/click change.
  static Future<void> tick() => HapticFeedback.selectionClick();

  /// Saving a cup.
  static Future<void> confirm() => HapticFeedback.lightImpact();
}

/// Bottom sheet used for number entry, pickers and "more" panels.
Future<T?> showDialSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: builder,
  );
}
