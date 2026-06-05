import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import 'lw003_payload_flags.dart';

/// Native `DecoderModule` — patch decoder templates and store under `LW003Plus/`.
class Lw003DecoderExport {
  Lw003DecoderExport._();

  static const _jsTemplateAsset = 'assets/decoder/LW003_Plus_Decoder_TTN.js';
  static const _htmlTemplateAsset = 'assets/html/decoder.html';
  static const jsFileName = 'LW003_Plus_Decoder_TTN.js';
  static const htmlTemplateName = 'decoder.html';
  static const htmlFinalName = 'LW003_Plus_Decoder_Final.html';
  static const _rootFolder = 'LW003Plus';

  static const _decoderBridge = '''
function hexStringToBytes(hex) {
    hex = hex.replace(/\\s/g, '');
    var bytes = [];
    for (var i = 0; i < hex.length; i += 2) {
        bytes.push(parseInt(hex.substr(i, 2), 16));
    }
    return bytes;
}

function Decoder(hexStr, fPort) {
    var bytes = hexStringToBytes(hexStr);
    return JSON.stringify(decodeUplink({ bytes: bytes, fPort: parseInt(fPort, 10) }));
}
''';

  static String _hex(int value, int width) =>
      value.toRadixString(16).toUpperCase().padLeft(width, '0');

  static String patchTemplate(String template, Lw003PayloadFlags flags) {
    final buffer = StringBuffer();
    var pastTofFlag = false;

    for (final line in template.split('\n')) {
      if (pastTofFlag) {
        buffer.writeln(line);
        continue;
      }

      String? patched;
      if (line.contains('var iBeaconFlag')) {
        patched = 'var iBeaconFlag = 0x${_hex(flags.iBeacon, 4)};';
      } else if (line.contains('var EddystoneUIDFlag')) {
        patched = 'var EddystoneUIDFlag = 0x${_hex(flags.eddystoneUid, 2)};';
      } else if (line.contains('var EddystoneURLFlag')) {
        patched = 'var EddystoneURLFlag = 0x${_hex(flags.eddystoneUrl, 2)};';
      } else if (line.contains('var EddystoneTLMFlag')) {
        patched = 'var EddystoneTLMFlag = 0x${_hex(flags.eddystoneTlm, 4)};';
      } else if (line.contains('var BXPiBeaconFlag')) {
        patched = 'var BXPiBeaconFlag = 0x${_hex(flags.bxpIBeacon, 4)};';
      } else if (line.contains('var BXPDeviceInfoFlag')) {
        patched = 'var BXPDeviceInfoFlag = 0x${_hex(flags.bxpDeviceInfo, 4)};';
      } else if (line.contains('var BXPACCFlag')) {
        patched = 'var BXPACCFlag = 0x${_hex(flags.bxpAcc, 4)};';
      } else if (line.contains('var BXPTHFlag')) {
        patched = 'var BXPTHFlag = 0x${_hex(flags.bxpTh, 4)};';
      } else if (line.contains('var BXPButtonFlag')) {
        patched = 'var BXPButtonFlag = 0x${_hex(flags.bxpButton, 6)};';
      } else if (line.contains('var OtherTypeFlag')) {
        patched = 'var OtherTypeFlag = 0x${_hex(flags.otherType, 2)};';
      } else if (line.contains('var BXPPirFlag')) {
        patched = 'var BXPPirFlag = 0x${_hex(flags.bxpPir, 4)};';
      } else if (line.contains('var BXPTofFlag')) {
        patched = 'var BXPTofFlag = 0x${_hex(flags.bxpTof, 4)};';
        pastTofFlag = true;
      }

      buffer.writeln(patched ?? line);
    }

    return '${buffer.toString()}\n$_decoderBridge';
  }

  static Future<Directory> _htmlDir() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}/$_rootFolder/html');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  static Future<Directory> _decoderDir() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}/$_rootFolder/decoder');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// Native `DecoderModule.copyAssets2SD`.
  static Future<void> ensureInstalled() async {
    final htmlDir = await _htmlDir();
    final templateFile = File('${htmlDir.path}/$htmlTemplateName');
    if (!await templateFile.exists()) {
      final asset = await rootBundle.loadString(_htmlTemplateAsset);
      await templateFile.writeAsString('$asset\n$_decoderBridge');
    }

    final finalFile = File('${htmlDir.path}/$htmlFinalName');
    if (!await finalFile.exists()) {
      await finalFile.writeAsString(await templateFile.readAsString());
    }
  }

  /// Native `getNewHtmlFilePath()` for [DecoderActivity].
  static Future<File> decoderHtmlFile() async {
    await ensureInstalled();
    final htmlDir = await _htmlDir();
    final finalFile = File('${htmlDir.path}/$htmlFinalName');
    if (await finalFile.exists()) {
      return finalFile;
    }
    return File('${htmlDir.path}/$htmlTemplateName');
  }

  static Future<File> createJsFile(Lw003PayloadFlags flags) async {
    final template = await rootBundle.loadString(_jsTemplateAsset);
    final dir = await _decoderDir();
    final file = File('${dir.path}/$jsFileName');
    await file.writeAsString(patchTemplate(template, flags));
    return file;
  }

  static Future<File> createHtmlFile(Lw003PayloadFlags flags) async {
    final template = await rootBundle.loadString(_htmlTemplateAsset);
    final dir = await _htmlDir();
    final file = File('${dir.path}/$htmlFinalName');
    await file.writeAsString(patchTemplate(template, flags));
    return file;
  }

  /// Email attachment + update on-disk decoder (native export flow).
  static Future<File> exportForEmail(Lw003PayloadFlags flags) async {
    await ensureInstalled();
    await createHtmlFile(flags);
    return createJsFile(flags);
  }

  /// Back-compat alias.
  static Future<File> createFile(Lw003PayloadFlags flags) => exportForEmail(flags);
}
