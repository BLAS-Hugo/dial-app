import 'package:coffee_engine/coffee_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format/duration.dart';
import '../../domain/catalog/seed_catalog.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../theme/dial_tokens.dart';

/// How to show the values of an option for the cup it follows.
class OptionFormat {
  const OptionFormat({
    this.grind,
    this.level,
    this.agitation,
    this.doseG,
    this.tempUnit = '°C',
  });

  /// Grind setting as shown in the form (`1.36` on a K6).
  final String Function(int setting)? grind;

  /// Label of a temperature level code.
  final String Function(String code)? level;

  /// Label of an agitation code.
  final String Function(String code)? agitation;

  /// Dose of the cup, to show a filter ratio.
  final double? doseG;
  final String tempUnit;
}

/// A stored option (`suggestions.payloadJson`) back as an engine option,
/// to show it again.
EngineOption optionFromPayload(Map<String, dynamic> p, String ruleId) =>
    EngineOption(
      variable: Variable.values.byName(p['variable'] as String),
      direction: p['direction'] as int? ?? 0,
      towards: p['towards'] as String?,
      from: p['from'],
      to: p['to'],
      cupId: p['cupId'] as String?,
      hitRate: switch (p['hitRate']) {
        {'followed': final int f, 'better': final int b} => HitRate(
          followed: f,
          better: b,
        ),
        _ => null,
      },
      reason: Reason(ruleId: ruleId),
      confidence: Confidence.values.byName(
        p['confidence'] as String? ?? 'tentative',
      ),
    );

String _g(num v) =>
    v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(1);

/// The option in one line: what to change and to what.
String optionTitle(AppLocalizations l10n, EngineOption o, OptionFormat f) {
  final up = o.direction > 0;
  switch (o.variable) {
    case Variable.grind:
      final to = o.to! as int;
      final value = f.grind?.call(to) ?? '$to';
      return o.towards == 'finer'
          ? l10n.suggestGrindFiner(value)
          : l10n.suggestGrindCoarser(value);
    case Variable.ratio:
      final water = (o.to! as num).toDouble();
      final ratio = f.doseG == null || f.doseG == 0
          ? '?'
          : (water / f.doseG!).toStringAsFixed(1);
      return up
          ? l10n.suggestRatioWider(ratio, _g(water))
          : l10n.suggestRatioTighter(ratio, _g(water));
    case Variable.dose:
      final g = _g(o.to! as num);
      return up ? l10n.suggestDoseHigher(g) : l10n.suggestDoseLower(g);
    case Variable.yieldG:
      final g = _g(o.to! as num);
      if (o.towards == 'target') return l10n.suggestYieldTarget(g);
      return up ? l10n.suggestYieldLonger(g) : l10n.suggestYieldShorter(g);
    case Variable.temperature:
      final to = o.to;
      final value = to is String
          ? (f.level?.call(to) ?? to)
          : '${_g(to! as num)} ${f.tempUnit}';
      return up ? l10n.suggestTempHotter(value) : l10n.suggestTempCooler(value);
    case Variable.agitation:
      final to = o.to! as String;
      return l10n.suggestAgitationLess(f.agitation?.call(to) ?? to);
    case Variable.rest:
      return l10n.suggestRest;
    case Variable.backToBest:
      return l10n.suggestBackToBest;
    case Variable.keep:
      return l10n.suggestKeep;
  }
}

/// Why: the recipe it missed, the cups behind it, the age, a past worse
/// direction.
String optionReason(
  AppLocalizations l10n,
  EngineOption o,
  SeedCatalog catalog,
  Locale locale,
) {
  final r = o.reason;
  final d = r.deviation;
  final parts = <String>[
    switch (r.ruleId) {
      'yield_over_target' || 'yield_under_target' when d != null =>
        l10n.reasonYieldOff(_g(d.actualOutG ?? 0), _g(d.targetOutG ?? 0)),
      'slow_flow' || 'fast_flow' when d != null => l10n.reasonFlowOff(
        formatSeconds(d.actualTimeS ?? 0),
        formatSeconds(d.expectedTimeS ?? 0),
      ),
      'keep' => l10n.reasonKeep(r.cups),
      'rest' => l10n.reasonRest(r.ageDays ?? 0),
      'back_to_best' => l10n.reasonBackToBest,
      final id => l10n.reasonCups(r.cups, _signal(l10n, id, catalog, locale)),
    },
    if (r.taste case final t?)
      l10n.reasonTasteAgrees(_signal(l10n, t, catalog, locale)),
    if (r.ageDays != null && r.ruleId != 'rest')
      o.variable == Variable.rest
          ? l10n.reasonRest(r.ageDays!)
          : l10n.reasonStale(r.ageDays!),
    if (r.multiChange) l10n.reasonMultiChange,
  ];
  return parts.join('. ');
}

/// `sour+light` → "Sour + Light", with the seed's flag labels.
String _signal(
  AppLocalizations l10n,
  String ruleId,
  SeedCatalog catalog,
  Locale locale,
) => [
  for (final part in ruleId.split('+'))
    if (part == 'balanced')
      l10n.tasteBalanced
    else
      catalog.quickFlags
              .where((f) => f.code == part)
              .firstOrNull
              ?.label
              .of(locale) ??
          part,
].join(' + ');

String confidenceLabel(AppLocalizations l10n, Confidence c) => switch (c) {
  Confidence.tentative => l10n.confidenceTentative,
  Confidence.likely => l10n.confidenceLikely,
  Confidence.consistent => l10n.confidenceConsistent,
};

/// How sure, and what this kind of option has done for you once enough
/// outcomes are known: `Likely · worked 4 of 5 times`.
String optionConfidence(AppLocalizations l10n, EngineOption o) {
  final label = confidenceLabel(l10n, o.confidence);
  final hit = o.hitRate;
  if (hit == null || hit.followed < minHitRateOutcomes) return label;
  return '$label · ${l10n.hitRateLine(hit.better, hit.followed)}';
}

/// One option of the engine: what to change, why, and how sure. Tap to
/// make it the start of the next cup.
class SuggestionCard extends StatelessWidget {
  const SuggestionCard({
    super.key,
    required this.title,
    required this.reason,
    required this.confidence,
    this.selected = false,
    this.onTap,
  });

  final String title;
  final String reason;
  final String confidence;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(DialRadius.card),
      side: BorderSide(
        color: selected ? scheme.secondary : scheme.outlineVariant,
        width: selected ? 2 : 1,
      ),
    );
    return Semantics(
      selected: selected,
      button: onTap != null,
      child: Material(
        color: selected
            ? scheme.secondaryContainer
            : scheme.surfaceContainerLow,
        shape: shape,
        child: InkWell(
          customBorder: shape,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(DialSpace.l),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  selected
                      ? Icons.check_circle
                      : Icons.tips_and_updates_outlined,
                  color: scheme.secondary,
                ),
                const SizedBox(width: DialSpace.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: theme.textTheme.titleMedium),
                      const SizedBox(height: DialSpace.xs),
                      Text(
                        reason,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: DialSpace.s),
                      Text(
                        confidence,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.secondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
