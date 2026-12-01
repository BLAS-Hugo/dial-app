import 'dart:convert';

import 'package:dial/core/db/app_database.dart';
import 'package:dial/domain/catalog/seed_catalog.dart';
import 'package:dial/domain/gear/gear_capabilities.dart';
import 'package:dial/domain/methods/method_form.dart';
import 'package:dial/domain/methods/variable_def.dart';

/// A stored gear row made from a seed preset.
GearItem gearFromPreset(SeedCatalog catalog, String code, {String? id}) {
  final preset = catalog.gearPresets.firstWhere((p) => p.code == code);
  final c = GearDraft.fromPreset(preset, french: false).toCompanion();
  return GearItem(
    id: id ?? code,
    createdAt: DateTime(2026),
    updatedAt: DateTime(2026),
    type: c.type.value,
    name: c.name.value,
    presetCode: c.presetCode.value,
    capabilitiesJson: c.capabilitiesJson.value,
    clicksPerRotation: c.clicksPerRotation.value,
    maxSetting: c.maxSetting.value,
  );
}

/// Form for a seed method, as the app builds it from the stored row.
MethodForm formFor(
  SeedCatalog catalog,
  String code, {
  List<GearItem> gear = const [],
  List<Map<String, dynamic>>? variables,
}) {
  final seed = catalog.methods.firstWhere((m) => m.code == code);
  final row = MethodDefinition(
    id: code,
    createdAt: DateTime(2026),
    updatedAt: DateTime(2026),
    code: code,
    kind: const CodeConverter(MethodKind.values).fromSql(seed.kind),
    variablesJson: jsonEncode(variables ?? seed.variables),
    builtIn: true,
    version: 1,
  );
  return MethodForm.fromDefinition(row, catalog: catalog, gear: gear);
}

Set<String> keys(List<VariableDef> vars) => {for (final v in vars) v.key};
