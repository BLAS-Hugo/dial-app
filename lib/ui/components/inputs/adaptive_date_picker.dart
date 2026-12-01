import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoDatePicker, CupertinoDatePickerMode;
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../../theme/adaptive.dart';
import '../../../theme/dial_tokens.dart';

/// Date only (roast dates, bag dates). iOS: wheel in a sheet; Android: M3
/// calendar dialog. Returns null when dismissed.
Future<DateTime?> showAdaptiveDatePicker(
  BuildContext context, {
  required DateTime initial,
  required DateTime first,
  required DateTime last,
}) {
  final start = DateUtils.dateOnly(
    initial.isBefore(first)
        ? first
        : initial.isAfter(last)
        ? last
        : initial,
  );
  if (!context.isCupertino) {
    return showDatePicker(
      context: context,
      initialDate: start,
      firstDate: first,
      lastDate: last,
    );
  }
  var picked = start;
  return showDialSheet<DateTime>(
    context,
    builder: (context) => Padding(
      padding: const EdgeInsets.all(DialSpace.l),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 216,
            child: CupertinoDatePicker(
              mode: CupertinoDatePickerMode.date,
              initialDateTime: start,
              minimumDate: DateUtils.dateOnly(first),
              maximumDate: last,
              onDateTimeChanged: (d) => picked = DateUtils.dateOnly(d),
            ),
          ),
          const SizedBox(height: DialSpace.s),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(picked),
            child: Text(AppLocalizations.of(context).done),
          ),
        ],
      ),
    ),
  );
}

/// A tappable date row that opens [showAdaptiveDatePicker].
class AdaptiveDateField extends StatelessWidget {
  const AdaptiveDateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.first,
    required this.last,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;
  final DateTime first;
  final DateTime last;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final text = value == null
        ? l10n.pickDate
        : DateFormat.yMMMd(locale.toLanguageTag()).format(value!);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      subtitle: Text(text),
      trailing: const Icon(Icons.calendar_today_outlined),
      onTap: () async {
        final picked = await showAdaptiveDatePicker(
          context,
          initial: value ?? DateTime.now(),
          first: first,
          last: last,
        );
        if (picked != null) onChanged(picked);
      },
    );
  }
}
