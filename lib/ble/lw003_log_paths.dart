import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Native `LoRaLW003PlusMainActivity.PATH_LOGCAT` + MAC (no colons).
class Lw003LogPaths {
  Lw003LogPaths._();

  static const _rootFolder = 'LW003Plus';

  static String macFolderName(String macWithColons) =>
      macWithColons.replaceAll(':', '').toUpperCase();

  static Future<Directory> debuggerLogDir(String macWithColons) async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(
      '${docs.path}/$_rootFolder/${macFolderName(macWithColons)}',
    );
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }
}
