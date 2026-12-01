import 'package:dial/core/links.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const id = '0193e5a1-7c2b-7d4e-9f00-1234567890ab';

  test('routes: /log and /log/<bagId>', () {
    expect(LogLink.parse('/log'), const LogLink());
    expect(LogLink.parse('/log/'), const LogLink());
    expect(LogLink.parse('/log/$id'), const LogLink(id));
    expect(LogLink.parse('/log/$id?from=widget#x'), const LogLink(id));
  });

  test('links: the whole URI at launch, the path once running', () {
    expect(LogLink.parse('dial://app/log'), const LogLink());
    expect(LogLink.parse('dial://app/log/$id'), const LogLink(id));
    // What a running app receives for the same link.
    expect(
      LogLink.parse(Uri.parse('dial://app/log/$id').path),
      const LogLink(id),
    );
  });

  test('anything else is not ours', () {
    for (final s in [
      null,
      '',
      '/',
      '/journal',
      '/log/$id/extra',
      'log',
      'dial://other/log/$id',
      'https://example.com/log/$id',
      '::not a uri',
    ]) {
      expect(LogLink.parse(s), isNull, reason: '$s');
    }
  });

  test('route, URI and shortcut round-trip', () {
    for (final link in const [LogLink(), LogLink(id)]) {
      expect(LogLink.parse(link.route), link);
      expect(LogLink.parse(link.uri.toString()), link);
      expect(LogLink.fromShortcut(link.shortcut), link);
    }
    expect(const LogLink(id).route, '/log/$id');
    expect(const LogLink(id).uri.toString(), 'dial://app/log/$id');
    expect(const LogLink(id).shortcut, 'log:$id');
    expect(const LogLink('a b').route, '/log/a%20b');
    expect(LogLink.parse(const LogLink('a b').route), const LogLink('a b'));
  });

  test('unknown quick action types are ignored', () {
    expect(LogLink.fromShortcut('log:'), isNull);
    expect(LogLink.fromShortcut('brew'), isNull);
    expect(LogLink.fromShortcut('log:a:b'), isNull);
  });
}
