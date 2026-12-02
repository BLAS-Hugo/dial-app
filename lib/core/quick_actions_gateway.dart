import 'package:flutter/services.dart';
import 'package:quick_actions/quick_actions.dart';

/// One action on the app icon's long-press menu.
typedef QuickAction = ({String type, String title});

/// The app icon's quick actions (Android shortcuts, iOS home screen
/// quick actions), behind a seam so tests can fire them.
class QuickActionsGateway {
  QuickActionsGateway([QuickActions? plugin])
    : _plugin = plugin ?? const QuickActions();

  final QuickActions _plugin;

  /// Calls [onAction] with the type of the action the app was launched or
  /// resumed with.
  Future<void> start(void Function(String type) onAction) =>
      _guard(() => _plugin.initialize(onAction));

  /// Replaces the actions, first shown on top.
  Future<void> setActions(List<QuickAction> actions) => _guard(
    () => _plugin.setShortcutItems([
      for (final a in actions)
        ShortcutItem(type: a.type, localizedTitle: a.title),
    ]),
  );

  /// Platforms without quick actions (desktop, web, widget tests) have no
  /// plugin behind the channel: the app works the same without them.
  static Future<void> _guard(Future<void> Function() call) async {
    try {
      await call();
    } on MissingPluginException {
      // No quick actions here.
    } on PlatformException catch (e) {
      if (e.code != 'channel-error') rethrow;
    }
  }
}
