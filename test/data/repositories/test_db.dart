import 'package:dial/core/db/app_database.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';

/// Fresh in-memory database for one test.
AppDatabase testDb() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase(NativeDatabase.memory());
}
