/// Seconds as `m:ss` (`185` → `3:05`).
String formatSeconds(int seconds) {
  final m = seconds ~/ 60;
  final s = (seconds % 60).toString().padLeft(2, '0');
  return '$m:$s';
}

/// Reads `3:05`, `3.05` is not a time, plain `185` is seconds.
int? parseSeconds(String input) {
  final text = input.trim();
  final colon = RegExp(r'^(\d+):(\d{1,2})$').firstMatch(text);
  if (colon != null) {
    final s = int.parse(colon.group(2)!);
    if (s >= 60) return null;
    return int.parse(colon.group(1)!) * 60 + s;
  }
  return int.tryParse(text);
}
