import 'dart:convert';
import 'dart:io';

import 'package:dial/domain/catalog/seed_catalog.dart';

/// Decoded `assets/seed/*.json`, read from disk (no asset bundle in tests).
Map<String, Map<String, dynamic>> seedJson() => {
  for (final name in seedFiles)
    name: jsonDecode(
      File('assets/seed/$name.json').readAsStringSync(),
    ) as Map<String, dynamic>,
};

SeedCatalog seedCatalog() => SeedCatalog.fromJson(seedJson());
