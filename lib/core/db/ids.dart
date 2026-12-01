import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// Time-ordered UUID v7: sortable by creation, safe to generate offline on
/// several devices before sync exists.
String newId() => _uuid.v7();
