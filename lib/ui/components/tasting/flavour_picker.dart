import 'package:material_ui/material_ui.dart';

import '../../../domain/catalog/catalog_item.dart';
import '../../../domain/catalog/seed_catalog.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../theme/dial_tokens.dart';
import '../catalog_picker.dart';
import 'flavour_chip.dart';

/// Picks flavours in a few taps: roaster notes to confirm, your recent
/// flavours, then family → group → note. A family or group can be tagged
/// alone when the note isn't clear. "More flavours" searches everything.
class FlavourPicker extends StatefulWidget {
  const FlavourPicker({
    super.key,
    required this.taxonomy,
    required this.selected,
    required this.onToggle,
    this.roasterNotes = const {},
    this.recent = const [],
  });

  final FlavourTaxonomy taxonomy;
  final Set<String> selected;
  final ValueChanged<String> onToggle;

  /// The bean's roaster notes: dashed until you confirm them.
  final Set<String> roasterNotes;

  /// Your most used flavours lately.
  final List<String> recent;

  @override
  State<FlavourPicker> createState() => _FlavourPickerState();
}

class _FlavourPickerState extends State<FlavourPicker> {
  String? _family;
  String? _group;

  FlavourTaxonomy get t => widget.taxonomy;

  String _label(BuildContext context, String code) =>
      t.pathOf(code)?.leaf.label.of(Localizations.localeOf(context)) ?? code;

  Widget _chip(BuildContext context, String code, {bool dashed = false}) =>
      FlavourChip(
        key: ValueKey('flavour-$code'),
        label: _label(context, code),
        colour: flavourColour(context, t, code),
        selected: widget.selected.contains(code),
        dashed: dashed && !widget.selected.contains(code),
        onTap: () => widget.onToggle(code),
      );

  Widget _nav(BuildContext context, CatalogItem item, {required bool open}) =>
      ActionChip(
        key: ValueKey('flavour-nav-${item.code}'),
        avatar: CircleAvatar(
          backgroundColor: flavourColour(context, t, item.code),
          radius: 6,
        ),
        label: Text(item.label.of(Localizations.localeOf(context))),
        side: open
            ? BorderSide(color: Theme.of(context).colorScheme.primary, width: 2)
            : null,
        onPressed: () => setState(() {
          if (t.pathOf(item.code)?.group == null) {
            _family = open ? null : item.code;
            _group = null;
          } else {
            _group = open ? null : item.code;
          }
        }),
      );

  Widget _wrap(List<Widget> children) =>
      Wrap(spacing: DialSpace.s, runSpacing: DialSpace.s, children: children);

  Widget _caption(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.only(top: DialSpace.m, bottom: DialSpace.xs),
    child: Text(
      text,
      style: Theme.of(context).textTheme.labelMedium
          ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
    ),
  );

  Future<void> _more(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final picked = await showCatalogPicker(
      context,
      title: l10n.moreFlavours,
      multi: true,
      selected: widget.selected,
      items: [...t.notes, ...t.groups, ...t.families],
    );
    if (picked == null) return;
    for (final code in {...picked}.difference(widget.selected)) {
      widget.onToggle(code);
    }
    for (final code in widget.selected.difference(picked)) {
      widget.onToggle(code);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final shortcuts = {...widget.roasterNotes, ...widget.recent};
    final picked = [
      for (final code in widget.selected)
        if (!shortcuts.contains(code)) code,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.roasterNotes.isNotEmpty) ...[
          _caption(context, l10n.roasterNotes),
          _wrap([
            for (final code in widget.roasterNotes)
              _chip(context, code, dashed: true),
          ]),
        ],
        if (widget.recent.any((c) => !widget.roasterNotes.contains(c))) ...[
          _caption(context, l10n.recentFlavours),
          _wrap([
            for (final code in widget.recent)
              if (!widget.roasterNotes.contains(code)) _chip(context, code),
          ]),
        ],
        if (picked.isNotEmpty) ...[
          _caption(context, l10n.yourFlavours),
          _wrap([for (final code in picked) _chip(context, code)]),
        ],
        _caption(context, l10n.flavourFamilies),
        _wrap([
          for (final f in t.families) _nav(context, f, open: _family == f.code),
        ]),
        if (_family case final family?) ...[
          const SizedBox(height: DialSpace.s),
          _wrap([
            _chip(context, family),
            for (final g in t.groupsOf(family))
              _nav(context, g, open: _group == g.code),
          ]),
        ],
        if (_group case final group?) ...[
          const SizedBox(height: DialSpace.s),
          _wrap([
            _chip(context, group),
            for (final n in t.notesOf(group)) _chip(context, n.code),
          ]),
        ],
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            key: const ValueKey('more-flavours'),
            icon: const Icon(Icons.search),
            label: Text(l10n.moreFlavours),
            onPressed: () => _more(context),
          ),
        ),
      ],
    );
  }
}
