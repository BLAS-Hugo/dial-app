import 'package:flutter/services.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Keeps the screen on while a brew is guided, behind a seam so tests can
/// check it.
class ScreenAwakeGateway {
  ScreenAwakeGateway({Future<void> Function(bool on)? toggle})
    : _toggle = toggle ?? ((on) => WakelockPlus.toggle(enable: on));

  final Future<void> Function(bool on) _toggle;

  Future<void> keepOn() => _guard(() => _toggle(true));

  Future<void> release() => _guard(() => _toggle(false));

  /// Platforms without the plugin (widget tests, desktop) keep their
  /// usual screen timeout: the brew guide works the same.
  static Future<void> _guard(Future<void> Function() call) async {
    try {
      await call();
    } on MissingPluginException {
      // No wakelock here.
    } on PlatformException catch (e) {
      if (e.code != 'channel-error') rethrow;
    }
  }
}
