import 'dart:convert';

import 'package:drift/drift.dart' show Value;

import '../../core/db/app_database.dart';
import '../../core/format/grind.dart';
import '../catalog/localized_text.dart';
import '../catalog/seed_catalog.dart';

/// How a kettle or machine sets water temperature.
enum TempControl implements Coded {
  none('none'),
  levels('levels'),
  precise('precise');

  const TempControl(this.code);
  @override
  final String code;

  static TempControl fromCode(String? code) =>
      values.firstWhere((v) => v.code == code, orElse: () => none);
}

/// How a grinder (or a machine's built-in grinder) is set.
enum GrinderAdjustment implements Coded {
  stepped('stepped'),
  stepless('stepless'),
  numbered('numbered');

  const GrinderAdjustment(this.code);
  @override
  final String code;

  static GrinderAdjustment fromCode(String? code) =>
      values.firstWhere((v) => v.code == code, orElse: () => stepped);
}

/// A level of a level-based machine (low, medium, high).
class TempLevel {
  const TempLevel(this.code, this.label);

  factory TempLevel.fromJson(Map<String, dynamic> json) =>
      TempLevel(json['code'] as String, LocalizedText.fromJson(json['label']));

  final String code;
  final LocalizedText label;

  Map<String, dynamic> toJson() => {
    'code': code,
    'label': {'en': label.en, 'fr': label.fr},
  };
}

/// A grinder inside a machine (Ninja Luxe Café): numbered settings.
class BuiltInGrinder {
  const BuiltInGrinder({
    this.adjustment = GrinderAdjustment.numbered,
    required this.min,
    required this.max,
    this.suggestionStep = 1,
  });

  factory BuiltInGrinder.fromJson(Map<String, dynamic> json) => BuiltInGrinder(
    adjustment: GrinderAdjustment.fromCode(
      json['grinderAdjustment'] as String?,
    ),
    min: json['min'] as int? ?? 1,
    max: json['max'] as int? ?? 25,
    suggestionStep: json['suggestionStep'] as int? ?? 1,
  );

  final GrinderAdjustment adjustment;
  final int min;
  final int max;
  final int suggestionStep;

  Map<String, dynamic> toJson() => {
    'grinderAdjustment': adjustment.code,
    'min': min,
    'max': max,
    'suggestionStep': suggestionStep,
  };
}

/// What a piece of gear can do, stored as `gear.capabilitiesJson` in the
/// same vocabulary as `gear.json`. Forms and the suggestion engine read
/// these flags; unknown keys from a preset are kept untouched.
class GearCapabilities {
  GearCapabilities({
    this.tempControl = TempControl.none,
    this.tempLevels = const [],
    this.tempRange,
    this.grinderAdjustment,
    this.builtInGrinder,
    this.frother = false,
    this.preinfusionControl = false,
    this.pressureControl = false,
    this.autoTimer = false,
    this.method,
    Map<String, dynamic>? extra,
  }) : extra = extra ?? const {};

  factory GearCapabilities.fromJson(Map<String, dynamic> json) {
    final known = {
      'tempControl',
      'tempLevels',
      'tempRange',
      'grinderAdjustment',
      'builtInGrinder',
      'frother',
      'preinfusionControl',
      'pressureControl',
      'autoTimer',
      'method',
    };
    final range = json['tempRange'] as List?;
    return GearCapabilities(
      tempControl: TempControl.fromCode(json['tempControl'] as String?),
      tempLevels: [
        for (final l in (json['tempLevels'] as List? ?? const []))
          TempLevel.fromJson(l as Map<String, dynamic>),
      ],
      tempRange: range == null
          ? null
          : (min: range[0] as int, max: range[1] as int),
      grinderAdjustment: json['grinderAdjustment'] == null
          ? null
          : GrinderAdjustment.fromCode(json['grinderAdjustment'] as String),
      builtInGrinder: json['builtInGrinder'] == null
          ? null
          : BuiltInGrinder.fromJson(
              json['builtInGrinder'] as Map<String, dynamic>,
            ),
      frother: json['frother'] == true,
      preinfusionControl: json['preinfusionControl'] == true,
      pressureControl: json['pressureControl'] == true,
      autoTimer: json['autoTimer'] == true,
      method: json['method'] as String?,
      extra: {
        for (final e in json.entries)
          if (!known.contains(e.key)) e.key: e.value,
      },
    );
  }

  factory GearCapabilities.decode(String json) =>
      GearCapabilities.fromJson(jsonDecode(json) as Map<String, dynamic>);

  final TempControl tempControl;
  final List<TempLevel> tempLevels;
  final ({int min, int max})? tempRange;
  final GrinderAdjustment? grinderAdjustment;
  final BuiltInGrinder? builtInGrinder;
  final bool frother;
  final bool preinfusionControl;
  final bool pressureControl;
  final bool autoTimer;

  /// Brewers: the method they belong to (`v60`, `switch`).
  final String? method;

  /// Preset keys the app does not interpret yet (defaults, ranges...).
  final Map<String, dynamic> extra;

  GearCapabilities copyWith({
    TempControl? tempControl,
    List<TempLevel>? tempLevels,
    GrinderAdjustment? grinderAdjustment,
    bool? frother,
    bool? preinfusionControl,
    bool? pressureControl,
    bool? autoTimer,
  }) => GearCapabilities(
    tempControl: tempControl ?? this.tempControl,
    tempLevels: tempLevels ?? this.tempLevels,
    tempRange: tempRange,
    grinderAdjustment: grinderAdjustment ?? this.grinderAdjustment,
    builtInGrinder: builtInGrinder,
    frother: frother ?? this.frother,
    preinfusionControl: preinfusionControl ?? this.preinfusionControl,
    pressureControl: pressureControl ?? this.pressureControl,
    autoTimer: autoTimer ?? this.autoTimer,
    method: method,
    extra: extra,
  );

  Map<String, dynamic> toJson() => {
    ...extra,
    if (tempControl != TempControl.none) 'tempControl': tempControl.code,
    if (tempLevels.isNotEmpty)
      'tempLevels': [for (final l in tempLevels) l.toJson()],
    if (tempRange != null) 'tempRange': [tempRange!.min, tempRange!.max],
    if (grinderAdjustment != null) 'grinderAdjustment': grinderAdjustment!.code,
    if (builtInGrinder != null) 'builtInGrinder': builtInGrinder!.toJson(),
    if (frother) 'frother': true,
    if (preinfusionControl) 'preinfusionControl': true,
    if (pressureControl) 'pressureControl': true,
    if (autoTimer) 'autoTimer': true,
    if (method != null) 'method': method,
  };

  String encode() => jsonEncode(toJson());
}

/// Which gear types each capability applies to (from `gear.json`).
abstract final class CapabilityRules {
  static bool hasTempControl(GearType t) =>
      t == GearType.kettle || t == GearType.espressoMachine;

  static bool hasGrinderAdjustment(GearType t) => t == GearType.grinder;

  static bool hasMachineFlags(GearType t) => t == GearType.espressoMachine;

  static bool hasAutoTimer(GearType t) => t == GearType.scale;

  /// Temperature field to show in a cup form for this heat source:
  /// nothing for basic kettles, a level picker, or °C.
  static TempControl temperatureField(GearType t, GearCapabilities c) =>
      hasTempControl(t) ? c.tempControl : TempControl.none;

  /// True for a grinder or a machine with a built-in grinder.
  static bool grinds(GearType t, GearCapabilities c) =>
      t == GearType.grinder ||
      (t == GearType.espressoMachine && c.builtInGrinder != null);
}

/// Everything needed to insert or edit one gear row.
class GearDraft {
  GearDraft({
    required this.type,
    this.name = '',
    this.presetCode,
    GearCapabilities? capabilities,
    this.clicksPerRotation,
    this.maxSetting,
  }) : capabilities = capabilities ?? GearCapabilities();

  /// Copies a preset into a draft: localised name, capability flags and
  /// the grinder calibration. The user can still change everything.
  factory GearDraft.fromPreset(GearPreset preset, {required bool french}) {
    final json = Map<String, dynamic>.of(preset.json)
      ..remove('code')
      ..remove('type')
      ..remove('name')
      ..remove('clicksPerRotation')
      ..remove('display');
    final caps = GearCapabilities.fromJson(json);
    final type = const CodeConverter(GearType.values).fromSql(preset.type);
    return GearDraft(
      type: type,
      name: french ? preset.name.fr : preset.name.en,
      presetCode: preset.code,
      capabilities: caps,
      clicksPerRotation:
          preset.clicksPerRotation ??
          (type == GearType.grinder &&
                  caps.grinderAdjustment == GrinderAdjustment.stepped
              ? defaultClicksPerRotation
              : null),
      maxSetting: caps.builtInGrinder?.max,
    );
  }

  factory GearDraft.fromRow(GearItem row) => GearDraft(
    type: row.type,
    name: row.name,
    presetCode: row.presetCode,
    capabilities: GearCapabilities.decode(row.capabilitiesJson),
    clicksPerRotation: row.clicksPerRotation,
    maxSetting: row.maxSetting,
  );

  /// Blank gear of [type] with sensible defaults (stepped grinder, 30
  /// clicks per rotation).
  factory GearDraft.blank(GearType type) => GearDraft(
    type: type,
    capabilities: GearCapabilities(
      grinderAdjustment: type == GearType.grinder
          ? GrinderAdjustment.stepped
          : null,
    ),
    clicksPerRotation: type == GearType.grinder
        ? defaultClicksPerRotation
        : null,
  );

  /// Typical for hand grinders when the model is unknown.
  static const defaultClicksPerRotation = 30;

  final GearType type;
  final String name;
  final String? presetCode;
  final GearCapabilities capabilities;
  final int? clicksPerRotation;
  final int? maxSetting;

  GearDraft copyWith({
    GearType? type,
    String? name,
    GearCapabilities? capabilities,
    int? clicksPerRotation,
    int? maxSetting,
  }) => GearDraft(
    type: type ?? this.type,
    name: name ?? this.name,
    presetCode: presetCode,
    capabilities: capabilities ?? this.capabilities,
    clicksPerRotation: clicksPerRotation ?? this.clicksPerRotation,
    maxSetting: maxSetting ?? this.maxSetting,
  );

  /// Null when valid, otherwise which field is wrong.
  String? validate() {
    if (name.trim().isEmpty) return 'name';
    if (type == GearType.grinder &&
        capabilities.grinderAdjustment == GrinderAdjustment.stepped &&
        (clicksPerRotation == null || clicksPerRotation! < 1)) {
      return 'clicksPerRotation';
    }
    return null;
  }

  /// `rotation.click` notation for stepped grinders, null otherwise.
  GrindNotation? get notation =>
      type == GearType.grinder &&
          capabilities.grinderAdjustment == GrinderAdjustment.stepped &&
          (clicksPerRotation ?? 0) > 0
      ? GrindNotation(clicksPerRotation: clicksPerRotation!)
      : null;

  GearCompanion toCompanion() => GearCompanion.insert(
    type: type,
    name: name.trim(),
    presetCode: Value(presetCode),
    capabilitiesJson: Value(capabilities.encode()),
    clicksPerRotation: Value(
      type == GearType.grinder &&
              capabilities.grinderAdjustment == GrinderAdjustment.stepped
          ? clicksPerRotation
          : null,
    ),
    maxSetting: Value(maxSetting),
  );
}

/// Seeded grind default for a grinder preset and method family
/// (`espresso` or `filter`), e.g. K6 → 30 / 100 clicks.
int? grinderDefault(GearCapabilities caps, String family) {
  final defaults = caps.extra['defaults'];
  final value = defaults is Map ? defaults[family] : null;
  return value is int ? value : null;
}
