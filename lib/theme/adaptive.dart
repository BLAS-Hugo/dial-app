import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'dial_tokens.dart';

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
///
/// `useSafeArea` only keeps the sheet below the status bar; the content is
/// also wrapped in [DialSheetSafeArea] so its last button stays above the
/// Android navigation bar (the app runs edge-to-edge) and the iOS home
/// indicator.
Future<T?> showDialSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => DialSheetSafeArea(child: builder(context)),
  );
}

/// Pads a sheet's content by the system bottom inset, while the sheet's
/// background still runs to the screen edge.
///
/// The keyboard covers the navigation bar, and sheets already lift their
/// content by `viewInsets`, so only the part of the inset the keyboard does
/// not cover is added: nothing is counted twice.
class DialSheetSafeArea extends StatelessWidget {
  const DialSheetSafeArea({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bottom = math.max(
      0.0,
<<<<<<< HEAD
      MediaQuery.paddingOf(context).bottom - keyboardInset(context),
=======
      MediaQuery.paddingOf(context).bottom -
          MediaQuery.viewInsetsOf(context).bottom,
>>>>>>> origin/claude/project-thread-tw3g9j
    );
    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: MediaQuery.removePadding(
        context: context,
        removeBottom: true,
        child: child,
      ),
    );
  }
}

/// Padding for a scrolling page body: [DialSpace.l] on every side, plus
/// the system bottom inset so the last field or button can scroll clear of
/// the Android navigation bar (edge-to-edge) and the iOS home indicator.
///
/// Inside a scaffold with a bottom bar the inset is already taken, so this
/// adds nothing there.
EdgeInsets pagePadding(BuildContext context, {double bottom = DialSpace.l}) =>
    EdgeInsets.fromLTRB(
      DialSpace.l,
      DialSpace.l,
      DialSpace.l,
      bottom + MediaQuery.paddingOf(context).bottom,
    );
<<<<<<< HEAD

/// Height the keyboard covers at the bottom, never negative.
///
/// The iOS simulator can report a negative bottom inset for a frame while
/// the keyboard hides; fed to a `Padding`, that trips its non-negative
/// assertion.
double keyboardInset(BuildContext context) =>
    math.max(0.0, MediaQuery.viewInsetsOf(context).bottom);
=======
>>>>>>> origin/claude/project-thread-tw3g9j
