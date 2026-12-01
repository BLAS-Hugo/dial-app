import 'package:drift/drift.dart';

import '../../core/db/app_database.dart';

/// Key/value device preferences. Values are strings; callers encode.
class SettingsRepository {
  SettingsRepository(this.db);

  final AppDatabase db;

  SingleOrNullSelectable<Setting> _byKey(String key) =>
      db.select(db.settings)..where((t) => t.key.equals(key));

  Future<String?> get(String key) async =>
      (await _byKey(key).getSingleOrNull())?.value;

  Stream<String?> watch(String key) =>
      _byKey(key).watchSingleOrNull().map((s) => s?.value);

  Future<void> set(String key, String value) => db
      .into(db.settings)
      .insertOnConflictUpdate(
        SettingsCompanion.insert(
          key: key,
          value: value,
          updatedAt: Value(DateTime.now()),
        ),
      );

  Future<void> remove(String key) =>
      (db.delete(db.settings)..where((t) => t.key.equals(key))).go();
}
