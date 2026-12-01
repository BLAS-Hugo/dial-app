import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Files in and out of the app: the share sheet and the file picker.
/// Tests register a fake.
class FileGateway {
  /// Writes [content] to a temporary file called [name] and opens the
  /// share sheet with it.
  Future<void> share(
    String name,
    String content, {
    required String mime,
  }) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$name');
    await file.writeAsString(content, encoding: utf8);
    await SharePlus.instance.share(
      ShareParams(files: [XFile(file.path, mimeType: mime)]),
    );
  }

  /// Lets the user pick a JSON file; null when cancelled.
  Future<String?> pickJson() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['json'],
    );
    if (file == null) return null;
    return utf8.decode(await file.readAsBytes());
  }
}
