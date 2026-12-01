import 'package:drift/drift.dart' show Value;

import '../../core/db/app_database.dart';
import '../catalog/seed_catalog.dart';

/// Which roaster a bean belongs to: an existing row, or a new name to
/// create on save (inline create from the picker).
sealed class RoasterChoice {
  const RoasterChoice();
  String get name;
}

class ExistingRoaster extends RoasterChoice {
  const ExistingRoaster(this.id, this.name);
  final String id;
  @override
  final String name;
}

class NewRoaster extends RoasterChoice {
  const NewRoaster(this.name);
  @override
  final String name;
}

enum BeanField { roaster, name, agtron, roastStep }

/// Everything the bean form edits. Only [roaster] and [name] are required.
class BeanDraft {
  const BeanDraft({
    this.roaster,
    this.name = '',
    this.countries = const {},
    this.region,
    this.farm,
    this.varieties = const {},
    this.process,
    this.roastIntent,
    this.roastStep,
    this.agtron,
    this.decaf = false,
    this.decafMethod,
    this.staple = false,
    this.roasterNotes = const {},
  });

  factory BeanDraft.fromRow(
    Bean bean, {
    required Roaster roaster,
    required Set<String> countries,
    required Set<String> varieties,
    required Set<String> roasterNotes,
  }) => BeanDraft(
    roaster: ExistingRoaster(roaster.id, roaster.name),
    name: bean.name,
    countries: countries,
    region: bean.region,
    farm: bean.farm,
    varieties: varieties,
    process: bean.process,
    roastIntent: bean.roastIntent,
    roastStep: bean.roastStep,
    agtron: bean.agtron,
    decaf: bean.decaf,
    decafMethod: bean.decafMethod,
    staple: bean.staple,
    roasterNotes: roasterNotes,
  );

  final RoasterChoice? roaster;
  final String name;
  final Set<String> countries;
  final String? region;
  final String? farm;
  final Set<String> varieties;
  final String? process;
  final RoastIntent? roastIntent;
  final int? roastStep;
  final int? agtron;
  final bool decaf;
  final String? decafMethod;
  final bool staple;
  final Set<String> roasterNotes;

  /// Optional fields that hold a value (for the "More (n set)" header).
  int get detailCount => [
    countries.isNotEmpty,
    region != null,
    farm != null,
    varieties.isNotEmpty,
    process != null,
    roastIntent != null,
    roastStep != null,
    agtron != null,
    decaf,
    staple,
    roasterNotes.isNotEmpty,
  ].where((set) => set).length;

  BeanDraft copyWith({
    RoasterChoice? roaster,
    String? name,
    Set<String>? countries,
    Value<String?>? region,
    Value<String?>? farm,
    Set<String>? varieties,
    Value<String?>? process,
    Value<RoastIntent?>? roastIntent,
    Value<int?>? roastStep,
    Value<int?>? agtron,
    bool? decaf,
    Value<String?>? decafMethod,
    bool? staple,
    Set<String>? roasterNotes,
  }) => BeanDraft(
    roaster: roaster ?? this.roaster,
    name: name ?? this.name,
    countries: countries ?? this.countries,
    region: region == null ? this.region : region.value,
    farm: farm == null ? this.farm : farm.value,
    varieties: varieties ?? this.varieties,
    process: process == null ? this.process : process.value,
    roastIntent: roastIntent == null ? this.roastIntent : roastIntent.value,
    roastStep: roastStep == null ? this.roastStep : roastStep.value,
    agtron: agtron == null ? this.agtron : agtron.value,
    decaf: decaf ?? this.decaf,
    decafMethod: decafMethod == null ? this.decafMethod : decafMethod.value,
    staple: staple ?? this.staple,
    roasterNotes: roasterNotes ?? this.roasterNotes,
  );

  /// Sets the Agtron reading and picks the matching roast step, unless the
  /// user already chose a step by hand ([keepStep]).
  BeanDraft withAgtron(
    int? value,
    SeedCatalog catalog, {
    bool keepStep = false,
  }) {
    final step = value == null
        ? null
        : catalog.roastStepForAgtron(value)?.value;
    return copyWith(
      agtron: Value(value),
      roastStep: keepStep || step == null ? null : Value(step),
    );
  }

  /// Fields that block saving, in form order.
  List<BeanField> validate() => [
    if (roaster == null || roaster!.name.trim().isEmpty) BeanField.roaster,
    if (name.trim().isEmpty) BeanField.name,
    if (agtron != null && (agtron! < 0 || agtron! > 150)) BeanField.agtron,
    if (roastStep != null && (roastStep! < 1 || roastStep! > 6))
      BeanField.roastStep,
  ];

  /// Bean columns, for a given roaster id. Blank text becomes null.
  BeansCompanion toCompanion(String roasterId) {
    String? clean(String? s) => s == null || s.trim().isEmpty ? null : s.trim();
    return BeansCompanion.insert(
      roasterId: roasterId,
      name: name.trim(),
      region: Value(clean(region)),
      farm: Value(clean(farm)),
      process: Value(process),
      roastIntent: Value(roastIntent),
      roastStep: Value(roastStep),
      agtron: Value(agtron),
      decaf: Value(decaf),
      decafMethod: Value(decaf ? decafMethod : null),
      staple: Value(staple),
    );
  }
}
