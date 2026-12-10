import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle;

import 'catalog_item.dart';
import 'localized_text.dart';

/// The seed files, by name, as found in `assets/seed/`.
const seedFiles = [
  'countries',
  'varieties',
  'processing_and_roast',
  'flavours',
  'tasting',
  'gear',
  'drinks',
  'methods',
  'recipes',
];

class Country extends CatalogItem {
  Country.fromJson(Map<String, dynamic> json)
    : regions = [...?(json['regions'] as List?)?.cast<String>()],
      super(
        code: json['code'] as String,
        label: LocalizedText.fromJson(json['label']),
        group: json['continent'] as String?,
        popular: json['popular'] as bool? ?? false,
      );

  /// Well-known regions, offered before the learned ones.
  final List<String> regions;
}

class RoastStep extends CatalogItem {
  RoastStep.fromJson(Map<String, dynamic> json)
    : value = json['value'] as int,
      agtronMin = json['agtronMin'] as int?,
      agtronMax = json['agtronMax'] as int?,
      super(
        code: json['code'] as String,
        label: LocalizedText.fromJson(json['label']),
        hint: json['hint'] == null
            ? null
            : LocalizedText.fromJson(json['hint']),
      );

  /// 1 (very light) to 6 (dark), stored in `beans.roastStep`.
  final int value;
  final int? agtronMin;
  final int? agtronMax;

  bool containsAgtron(int agtron) =>
      (agtronMin == null || agtron >= agtronMin!) &&
      (agtronMax == null || agtron <= agtronMax!);
}

class TastingAttribute extends CatalogItem {
  TastingAttribute.fromJson(Map<String, dynamic> json)
    : column = json['column'] as String,
      anchors = {
        for (final e in (json['anchors'] as Map<String, dynamic>).entries)
          int.parse(e.key): LocalizedText.fromJson(e.value),
      },
      inverted = json['inverted'] as bool? ?? false,
      super(
        code: json['code'] as String,
        label: LocalizedText.fromJson(json['label']),
        hint: json['hint'] == null
            ? null
            : LocalizedText.fromJson(json['hint']),
      );

  /// Column in `cups`.
  final String column;

  /// Lower is better (astringency).
  final bool inverted;

  /// Descriptions of scale points 1, 3 and 5.
  final Map<int, LocalizedText> anchors;
}

class QuickFlagDef extends CatalogItem {
  QuickFlagDef.fromJson(Map<String, dynamic> json)
    : bit = json['bit'] as int,
      direction = json['direction'] as String,
      super(
        code: json['code'] as String,
        label: LocalizedText.fromJson(json['label']),
        hint: LocalizedText.fromJson(json['hint']),
      );

  final int bit;

  /// What the suggestion engine reads, e.g. `under_extracted`.
  final String direction;
}

class DrinkType extends CatalogItem {
  DrinkType.fromJson(Map<String, dynamic> json)
    : milk = json['milk'] as bool? ?? false,
      super(
        code: json['code'] as String,
        label: LocalizedText.fromJson(json['label']),
      );

  final bool milk;
}

/// A gear template. The add-gear flow copies it into the `gear` table.
class GearPreset {
  GearPreset.fromJson(this.json)
    : code = json['code'] as String,
      type = json['type'] as String,
      name = switch (json['name']) {
        final String brand => LocalizedText.same(brand),
        final generic => LocalizedText.fromJson(generic),
      },
      clicksPerRotation = json['clicksPerRotation'] as int?,
      method = json['method'] as String?;

  final String code;

  /// A `GearType` code.
  final String type;

  /// Brand names are the same in both languages; generic gear is translated.
  final LocalizedText name;
  final int? clicksPerRotation;

  /// Method this brewer belongs to, e.g. `switch`.
  final String? method;

  /// Everything else (capabilities, defaults, ranges), as in `gear.json`.
  final Map<String, dynamic> json;
}

/// A built-in brew method with its variables already resolved: every
/// `{"ref": ...}` is replaced by the shared variable it names.
class MethodSeed {
  MethodSeed({
    required this.code,
    required this.kind,
    required this.label,
    required this.heatSource,
    required this.variables,
  });

  final String code;

  /// A `MethodKind` code.
  final String kind;
  final LocalizedText label;
  final String? heatSource;
  final List<Map<String, dynamic>> variables;
}

class RecipeSeed {
  RecipeSeed.fromJson(Map<String, dynamic> json)
    : code = json['code'] as String,
      method = json['method'] as String,
      label = LocalizedText.fromJson(json['label']),
      description = json['description'] == null
          ? null
          : LocalizedText.fromJson(json['description']),
      ratio = (json['ratio'] as num).toDouble(),
      doseG = (json['doseG'] as num?)?.toDouble(),
      targetTime = switch (json['targetTotalS'] ?? json['targetTimeS']) {
        final int s => (min: s, max: s),
        [final int lo, final int hi] => (min: lo, max: hi),
        null => null,
        final other => throw FormatException('Bad target time: $other'),
      },
      agitation = json['agitation'] as String?,
      source = json['source'] == null
          ? null
          : RecipeSource.fromJson(json['source'] as Map<String, dynamic>),
      original = json['original'] == null
          ? null
          : RecipeOriginal.fromJson(json['original'] as Map<String, dynamic>),
      phases = [...?(json['phases'] as List?)?.cast<Map<String, dynamic>>()];

  final String code;

  /// Method code, e.g. `v60`.
  final String method;
  final LocalizedText label;
  final LocalizedText? description;
  final double ratio;

  /// Fixed dose (espresso templates); filter templates scale with the dose.
  final double? doseG;

  /// `targetTotalS` for filter (min = max), `targetTimeS` window for
  /// espresso.
  final ({int min, int max})? targetTime;
  final String? agitation;

  /// Who published the recipe and where; null for generic templates.
  final RecipeSource? source;

  /// The recipe as published: dose, water, temperature.
  final RecipeOriginal? original;

  /// Empty for espresso templates.
  final List<Map<String, dynamic>> phases;
}

/// Who published a named recipe, and where.
class RecipeSource {
  RecipeSource.fromJson(Map<String, dynamic> json)
    : author = json['author'] as String,
      title = json['title'] as String,
      url = Uri.parse(json['url'] as String),
      via = json['via'] == null ? null : Uri.parse(json['via'] as String);

  final String author;
  final String title;

  /// The original publication (often a video).
  final Uri url;

  /// The page the steps were transcribed from, when it isn't [url].
  final Uri? via;
}

/// A named recipe as published, before any rescaling.
class RecipeOriginal {
  RecipeOriginal.fromJson(Map<String, dynamic> json)
    : doseG = (json['doseG'] as num).toDouble(),
      waterG = (json['waterG'] as num).toDouble(),
      tempsC = [for (final t in json['tempC'] as List) (t as num).toDouble()],
      grind = json['grind'] == null
          ? null
          : LocalizedText.fromJson(json['grind']);

  final double doseG;
  final double waterG;

  /// Water temperature of each stage, in pour order; one value when it
  /// stays the same.
  final List<double> tempsC;
  final LocalizedText? grind;

  /// True when the recipe changes water temperature mid-brew, which a
  /// basic kettle can't do.
  bool get needsTempControl => tempsC.toSet().length > 1;
}

/// The flavour taxonomy: family → group → note.
class FlavourTaxonomy {
  FlavourTaxonomy(this.families, this.groups, this.notes);

  /// Families in seed order.
  final List<CatalogItem> families;

  /// Groups, each with its family code in [CatalogItem.group].
  final List<CatalogItem> groups;

  /// Notes, each with its group code in [CatalogItem.group].
  final List<CatalogItem> notes;

  List<CatalogItem> groupsOf(String family) => [
    for (final g in groups)
      if (g.group == family) g,
  ];

  List<CatalogItem> notesOf(String group) => [
    for (final n in notes)
      if (n.group == group) n,
  ];

  /// Family, group and note of a stored flavour code. A cup can carry a
  /// family or a group alone, so the deeper parts may be null. Codes are
  /// unique across the three levels, so the bare code is what is stored.
  FlavourPath? pathOf(String code) {
    CatalogItem? find(List<CatalogItem> list) {
      for (final i in list) {
        if (i.code == code) return i;
      }
      return null;
    }

    if (find(families) case final f?) return FlavourPath(f);
    if (find(groups) case final g?) {
      return FlavourPath(byCode(families, g.group!)!, group: g);
    }
    if (find(notes) case final n?) {
      final g = byCode(groups, n.group!)!;
      return FlavourPath(byCode(families, g.group!)!, group: g, note: n);
    }
    return null;
  }

  static CatalogItem? byCode(List<CatalogItem> list, String code) {
    for (final i in list) {
      if (i.code == code) return i;
    }
    return null;
  }
}

/// Where a flavour sits in the taxonomy.
class FlavourPath {
  const FlavourPath(this.family, {this.group, this.note});

  final CatalogItem family;
  final CatalogItem? group;
  final CatalogItem? note;

  /// The most precise level: note, else group, else family.
  CatalogItem get leaf => note ?? group ?? family;

  /// Dotted path, e.g. `fruity.berry.blueberry`.
  String get dotted => [family.code, ?group?.code, ?note?.code].join('.');
}

/// Typed, in-memory view of `assets/seed/*.json`: every picklist by code,
/// with FR and EN labels. Loaded once at startup.
class SeedCatalog {
  SeedCatalog._({
    required this.versions,
    required this.continents,
    required this.countries,
    required this.varietyGroups,
    required this.varieties,
    required this.processFamilies,
    required this.processes,
    required this.decafMethods,
    required this.roastIntents,
    required this.roastSteps,
    required this.flavours,
    required this.grade,
    required this.attributes,
    required this.quickFlags,
    required this.gearTypes,
    required this.gearPresets,
    required this.tempControls,
    required this.grinderAdjustments,
    required this.drinkTypes,
    required this.milkTypes,
    required this.frotherSettings,
    required this.methods,
    required this.recipes,
  }) {
    for (final list in <List<CatalogItem>>[
      continents,
      countries,
      varietyGroups,
      varieties,
      processFamilies,
      processes,
      decafMethods,
      roastIntents,
      roastSteps,
      flavours.families,
      flavours.groups,
      flavours.notes,
      attributes,
      quickFlags,
      gearTypes,
      tempControls,
      grinderAdjustments,
      drinkTypes,
      milkTypes,
      frotherSettings,
    ]) {
      for (final item in list) {
        _labels.putIfAbsent(item.code, () => item.label);
      }
    }
  }

  /// Parses the decoded files. Throws [FormatException] naming the file
  /// when one is missing or malformed.
  factory SeedCatalog.fromJson(Map<String, Map<String, dynamic>> files) {
    Map<String, dynamic> file(String name) =>
        files[name] ??
        (throw FormatException('Missing seed file "$name.json"'));
    T parse<T>(String name, T Function(Map<String, dynamic>) f) {
      try {
        return f(file(name));
      } on FormatException {
        rethrow;
      } catch (e) {
        throw FormatException('Malformed seed file "$name.json": $e');
      }
    }

    List<Map<String, dynamic>> items(Object? list) =>
        (list! as List).cast<Map<String, dynamic>>();
    List<CatalogItem> plain(Object? list) => [
      for (final j in items(list)) CatalogItem.fromJson(j),
    ];

    final countries = parse('countries', (j) => j);
    final varieties = parse('varieties', (j) => j);
    final process = parse('processing_and_roast', (j) => j);
    final tasting = parse('tasting', (j) => j);
    final gear = parse('gear', (j) => j);
    final drinks = parse('drinks', (j) => j);

    return SeedCatalog._(
      versions: {
        for (final name in seedFiles) name: file(name)['version'] as int,
      },
      continents: parse('countries', (_) => plain(countries['continents'])),
      countries: parse(
        'countries',
        (_) => [for (final j in items(countries['items'])) Country.fromJson(j)],
      ),
      varietyGroups: parse('varieties', (_) => plain(varieties['groups'])),
      varieties: parse('varieties', (_) => plain(varieties['items'])),
      processFamilies: parse(
        'processing_and_roast',
        (_) => plain(process['processFamilies']),
      ),
      processes: parse(
        'processing_and_roast',
        (_) => plain(process['processes']),
      ),
      decafMethods: parse(
        'processing_and_roast',
        (_) => plain(process['decafMethods']),
      ),
      roastIntents: parse(
        'processing_and_roast',
        (_) => plain(process['roastIntents']),
      ),
      roastSteps: parse(
        'processing_and_roast',
        (_) => [
          for (final j in items(
            (process['roastSteps'] as Map<String, dynamic>)['items'],
          ))
            RoastStep.fromJson(j),
        ],
      ),
      flavours: parse('flavours', _parseFlavours),
      grade: parse(
        'tasting',
        (_) => GradeScale.fromJson(tasting['grade'] as Map<String, dynamic>),
      ),
      attributes: parse(
        'tasting',
        (_) => [
          for (final j in items(tasting['attributes']))
            TastingAttribute.fromJson(j),
        ],
      ),
      quickFlags: parse(
        'tasting',
        (_) => [
          for (final j in items(
            (tasting['quickFlags'] as Map<String, dynamic>)['items'],
          ))
            QuickFlagDef.fromJson(j),
        ],
      ),
      gearTypes: parse('gear', (_) => plain(gear['gearTypes'])),
      gearPresets: parse(
        'gear',
        (_) => [for (final j in items(gear['presets'])) GearPreset.fromJson(j)],
      ),
      tempControls: parse(
        'gear',
        (_) => plain(
          ((gear['capabilities'] as Map<String, dynamic>)['tempControl']
              as Map<String, dynamic>)['values'],
        ),
      ),
      grinderAdjustments: parse(
        'gear',
        (_) => plain(
          ((gear['capabilities'] as Map<String, dynamic>)['grinderAdjustment']
              as Map<String, dynamic>)['values'],
        ),
      ),
      drinkTypes: parse(
        'drinks',
        (_) => [
          for (final j in items(drinks['drinkTypes'])) DrinkType.fromJson(j),
        ],
      ),
      milkTypes: parse('drinks', (_) => plain(drinks['milkTypes'])),
      frotherSettings: parse('drinks', (_) => plain(drinks['frotherSettings'])),
      methods: parse('methods', _parseMethods),
      recipes: parse(
        'recipes',
        (j) => [for (final r in items(j['items'])) RecipeSeed.fromJson(r)],
      ),
    );
  }

  /// Loads and parses every file from [bundle].
  static Future<SeedCatalog> load(AssetBundle bundle) async {
    final files = <String, Map<String, dynamic>>{};
    for (final name in seedFiles) {
      final text = await bundle.loadString('assets/seed/$name.json');
      files[name] = jsonDecode(text) as Map<String, dynamic>;
    }
    return SeedCatalog.fromJson(files);
  }

  static FlavourTaxonomy _parseFlavours(Map<String, dynamic> json) {
    final families = <CatalogItem>[];
    final groups = <CatalogItem>[];
    final notes = <CatalogItem>[];
    for (final f in (json['families'] as List).cast<Map<String, dynamic>>()) {
      families.add(CatalogItem.fromJson(f));
      for (final g in (f['groups'] as List).cast<Map<String, dynamic>>()) {
        groups.add(CatalogItem.fromJson(g, group: f['code'] as String));
        for (final n in (g['notes'] as List).cast<Map<String, dynamic>>()) {
          notes.add(CatalogItem.fromJson(n, group: g['code'] as String));
        }
      }
    }
    return FlavourTaxonomy(families, groups, notes);
  }

  static List<MethodSeed> _parseMethods(Map<String, dynamic> json) {
    final shared = json['sharedVariables'] as Map<String, dynamic>;
    return [
      for (final m in (json['methods'] as List).cast<Map<String, dynamic>>())
        MethodSeed(
          code: m['code'] as String,
          kind: m['kind'] as String,
          label: LocalizedText.fromJson(m['label']),
          heatSource: m['heatSource'] as String?,
          variables: [
            for (final v
                in (m['variables'] as List).cast<Map<String, dynamic>>())
              if (v['ref'] case final String ref)
                Map<String, dynamic>.of(
                  shared[ref] as Map<String, dynamic>? ??
                      (throw FormatException(
                        'Method "${m['code']}" refers to unknown shared '
                        'variable "$ref"',
                      )),
                )
              else
                v,
          ],
        ),
    ];
  }

  /// Seed `version` per file name.
  final Map<String, int> versions;

  final List<CatalogItem> continents;
  final List<Country> countries;
  final List<CatalogItem> varietyGroups;
  final List<CatalogItem> varieties;
  final List<CatalogItem> processFamilies;
  final List<CatalogItem> processes;
  final List<CatalogItem> decafMethods;
  final List<CatalogItem> roastIntents;
  final List<RoastStep> roastSteps;
  final FlavourTaxonomy flavours;
  final GradeScale grade;
  final List<TastingAttribute> attributes;
  final List<QuickFlagDef> quickFlags;
  final List<CatalogItem> gearTypes;
  final List<GearPreset> gearPresets;

  /// `none`, `levels`, `precise`, with labels.
  final List<CatalogItem> tempControls;

  /// `stepped`, `stepless`, `numbered`, with labels.
  final List<CatalogItem> grinderAdjustments;
  final List<DrinkType> drinkTypes;
  final List<CatalogItem> milkTypes;
  final List<CatalogItem> frotherSettings;
  final List<MethodSeed> methods;
  final List<RecipeSeed> recipes;

  final _labels = <String, LocalizedText>{};

  /// Label of any picklist code, or null when unknown. Codes are unique
  /// within a list; across lists the first one loaded wins, so prefer the
  /// typed lists when a code could be ambiguous.
  LocalizedText? labelOf(String code) => _labels[code];

  /// Label of [code] within one list, avoiding cross-list collisions.
  static LocalizedText? labelIn(List<CatalogItem> items, String code) {
    for (final i in items) {
      if (i.code == code) return i.label;
    }
    return null;
  }

  /// Roast step whose Agtron range contains [agtron].
  RoastStep? roastStepForAgtron(int agtron) {
    for (final s in roastSteps) {
      if (s.containsAgtron(agtron)) return s;
    }
    return null;
  }
}

/// Overall grade scale from `tasting.json`.
class GradeScale {
  GradeScale.fromJson(Map<String, dynamic> json)
    : min = (json['min'] as num).toDouble(),
      max = (json['max'] as num).toDouble(),
      step = (json['step'] as num).toDouble(),
      label = LocalizedText.fromJson(json['label']);

  final double min;
  final double max;
  final double step;
  final LocalizedText label;
}
