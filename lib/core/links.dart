/// "Log a cup", optionally of one bag: what the `/log` and `/log/:bagId`
/// routes, the `dial://app/log/:bagId` link and the app icon's quick
/// actions open.
///
/// The link keeps `log` in its path because a running Flutter app only
/// receives a link's path (`WidgetsApp.didPushRouteInformation`), while a
/// launch passes the whole link as the initial route: both parse here.
class LogLink {
  const LogLink([this.bagId]);

  /// Null: the newest open bag, as the log button does.
  final String? bagId;

  /// The app route: `/log` or `/log/<bagId>`.
  String get route =>
      bagId == null ? '/log' : '/log/${Uri.encodeComponent(bagId!)}';

  /// The link that opens it from outside the app.
  Uri get uri => Uri.parse('dial://app$route');

  /// The quick action type: `log` or `log:<bagId>`.
  String get shortcut => bagId == null ? 'log' : 'log:$bagId';

  /// Reads a route or a link: `/log`, `/log/<bagId>`, `dial://app/log`,
  /// `dial://app/log/<bagId>` (query and fragment ignored). Null for
  /// anything else.
  static LogLink? parse(String? location) {
    if (location == null || location.isEmpty) return null;
    final uri = Uri.tryParse(location);
    if (uri == null) return null;
    if (uri.scheme.isNotEmpty && uri.scheme != 'dial') return null;
    if (uri.scheme == 'dial' && uri.host != 'app') return null;
    if (uri.scheme.isEmpty && !uri.path.startsWith('/')) return null;
    final segments = [...uri.pathSegments.where((s) => s.isNotEmpty)];
    return switch (segments) {
      ['log'] => const LogLink(),
      ['log', final id] => LogLink(id),
      _ => null,
    };
  }

  /// Reads a quick action type written by [shortcut].
  static LogLink? fromShortcut(String type) => switch (type.split(':')) {
    ['log'] => const LogLink(),
    ['log', final id] when id.isNotEmpty => LogLink(id),
    _ => null,
  };

  @override
  bool operator ==(Object other) => other is LogLink && other.bagId == bagId;

  @override
  int get hashCode => bagId.hashCode;

  @override
  String toString() => 'LogLink($bagId)';
}
