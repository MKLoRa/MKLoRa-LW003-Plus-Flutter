import 'lw003_param_helpers.dart';

class Lw003PayloadConfig {
  const Lw003PayloadConfig({required this.confirmed, required this.retransIndex});

  final bool confirmed;
  final int retransIndex;

  static Lw003PayloadConfig fromBytes(List<int> data) {
    if (data.length < 2) {
      return const Lw003PayloadConfig(confirmed: false, retransIndex: 0);
    }
    return Lw003PayloadConfig(
      confirmed: data[0] == 1,
      retransIndex: (data[1] - 1).clamp(0, 3),
    );
  }

  List<int> toBytes() => [confirmed ? 1 : 0, retransIndex + 1];
}

class Lw003TimePoint {
  Lw003TimePoint({required this.hour, required this.minute, int? id})
      : id = id ?? ++_nextId;

  static int _nextId = 0;

  final int id;
  int hour;
  int minute;

  int toMinutes() => hour * 60 + minute;

  static Lw003TimePoint fromMinutes(int value) {
    if (value == 0) {
      return Lw003TimePoint(hour: 0, minute: 0);
    }
    final hour = value ~/ 60;
    final minute = value % 60;
    return Lw003TimePoint(hour: hour == 24 ? 0 : hour, minute: minute);
  }
}

class Lw003TimeSegment {
  Lw003TimeSegment({
    required this.startHour,
    required this.startMinute,
    required this.endHour,
    required this.endMinute,
    required this.reportInterval,
  });

  int startHour;
  int startMinute;
  int endHour;
  int endMinute;
  int reportInterval;

  List<int> encode() {
    final start = startHour * 60 + startMinute;
    final end = endHour * 60 + endMinute;
    return [
      ...Lw003ParamHelpers.uint16Bytes(start),
      ...Lw003ParamHelpers.uint16Bytes(end),
      ...Lw003ParamHelpers.int32Bytes(reportInterval),
    ];
  }
}

class Lw003ExportRecord {
  Lw003ExportRecord({required this.rawData, DateTime? time}) : time = time ?? DateTime.now();

  final DateTime time;
  final String rawData;
}

class Lw003StorageNotifyParseResult {
  const Lw003StorageNotifyParseResult({this.records, this.totalSum});

  final List<Lw003ExportRecord>? records;
  final int? totalSum;
}

class Lw003DataCodec {
  Lw003DataCodec._();

  /// Scan strategy time slots: (hour*60+min)/10, midnight → 144.
  static int encodeStrategyTimeSlot(Lw003TimePoint point) {
    if (point.hour == 0 && point.minute == 0) {
      return 144;
    }
    return (point.hour * 60 + point.minute) ~/ 10;
  }

  static Lw003TimePoint decodeStrategyTimeSlot(int slot) {
    final totalMin = slot * 10;
    final hour = totalMin ~/ 60;
    return Lw003TimePoint(
      hour: hour == 24 ? 0 : hour,
      minute: totalMin % 60,
    );
  }

  static List<int> encodeStrategyTimeSlots(List<Lw003TimePoint> points) {
    return points.map(encodeStrategyTimeSlot).toList();
  }

  static List<Lw003TimePoint> decodeStrategyTimeSlots(List<int> data) {
    return data.map((b) => decodeStrategyTimeSlot(b & 0xFF)).toList();
  }

  static List<int> encodeTimePoints(List<Lw003TimePoint> points) {
    final bytes = <int>[];
    for (final point in points) {
      bytes.addAll(Lw003ParamHelpers.uint16Bytes(point.toMinutes()));
    }
    return bytes;
  }

  static List<Lw003TimePoint> decodeTimePoints(List<int> data) {
    final points = <Lw003TimePoint>[];
    for (var i = 0; i + 1 < data.length; i += 2) {
      final minutes = Lw003ParamHelpers.uint16(data.sublist(i, i + 2));
      points.add(Lw003TimePoint.fromMinutes(minutes));
    }
    return points;
  }

  /// GPS fix timing points: midnight is encoded as 1440.
  static List<int> encodeGpsFixTimePoints(List<Lw003TimePoint> points) {
    final bytes = <int>[];
    for (final point in points) {
      final minutes =
          point.hour == 0 && point.minute == 0 ? 1440 : point.toMinutes();
      bytes.addAll(Lw003ParamHelpers.uint16Bytes(minutes));
    }
    return bytes;
  }

  static List<int> encodeTimeSegments(List<Lw003TimeSegment> segments) {
    final bytes = <int>[];
    for (final segment in segments) {
      bytes.addAll(segment.encode());
    }
    return bytes;
  }

  static List<Lw003TimeSegment> decodeTimeSegments(List<int> data) {
    final segments = <Lw003TimeSegment>[];
    for (var i = 0; i + 7 < data.length; i += 8) {
      final start = Lw003ParamHelpers.uint16(data.sublist(i, i + 2));
      final end = Lw003ParamHelpers.uint16(data.sublist(i + 2, i + 4));
      final interval = Lw003ParamHelpers.int32(data.sublist(i + 4, i + 8));
      final startPoint = Lw003TimePoint.fromMinutes(start);
      final endPoint = Lw003TimePoint.fromMinutes(end);
      segments.add(
        Lw003TimeSegment(
          startHour: startPoint.hour,
          startMinute: startPoint.minute,
          endHour: endPoint.hour,
          endMinute: endPoint.minute,
          reportInterval: interval,
        ),
      );
    }
    return segments;
  }

  static List<String> decodeMacRules(List<int> data) {
    final rules = <String>[];
    var index = 0;
    while (index < data.length) {
      final length = data[index];
      index++;
      if (index + length > data.length) break;
      rules.add(Lw003ParamHelpers.bytesToHex(data.sublist(index, index + length)));
      index += length;
    }
    return rules;
  }

  static List<int> encodeMacRules(List<String> macs) {
    final bytes = <int>[];
    for (final mac in macs) {
      final macBytes = Lw003ParamHelpers.hexToBytes(mac);
      if (macBytes.isEmpty) continue;
      bytes.add(macBytes.length);
      bytes.addAll(macBytes);
    }
    return bytes;
  }

  static List<String> decodeNameRules(List<int> data) {
    final rules = <String>[];
    var index = 0;
    while (index < data.length) {
      final length = data[index];
      index++;
      if (index + length > data.length) break;
      rules.add(String.fromCharCodes(data.sublist(index, index + length)));
      index += length;
    }
    return rules;
  }

  static List<int> encodeNameRules(List<String> names) {
    final bytes = <int>[];
    for (final name in names) {
      final nameBytes = name.codeUnits;
      if (nameBytes.isEmpty) continue;
      bytes.add(nameBytes.length);
      bytes.addAll(nameBytes);
    }
    return bytes;
  }

  /// Native `IndicatorSettingsActivity`: 7 bytes per LW003 Plus protocol.
  static List<int> encodeIndicatorStatus({
    required bool lowPower,
    required bool charging,
    required bool fullyCharged,
    required bool bluetoothBroadcast,
    required bool gpsFixing,
    required bool gpsFixSuccess,
    required bool gpsFixFail,
  }) =>
      [
        lowPower ? 1 : 0,
        charging ? 1 : 0,
        fullyCharged ? 1 : 0,
        bluetoothBroadcast ? 1 : 0,
        gpsFixing ? 1 : 0,
        gpsFixSuccess ? 1 : 0,
        gpsFixFail ? 1 : 0,
      ];

  static ({
    bool lowPower,
    bool charging,
    bool fullyCharged,
    bool bluetoothBroadcast,
    bool gpsFixing,
    bool gpsFixSuccess,
    bool gpsFixFail,
  }) decodeIndicatorStatus(List<int> data) {
    return (
      lowPower: data.isNotEmpty && data[0] == 1,
      charging: data.length > 1 && data[1] == 1,
      fullyCharged: data.length > 2 && data[2] == 1,
      bluetoothBroadcast: data.length > 3 && data[3] == 1,
      gpsFixing: data.length > 4 && data[4] == 1,
      gpsFixSuccess: data.length > 5 && data[5] == 1,
      gpsFixFail: data.length > 6 && data[6] == 1,
    );
  }

  static Lw003StorageNotifyParseResult? parseStorageNotify(List<int> value) {
    if (value.length < 6 || value[0] != 0xED || value[1] != 0x02) {
      return null;
    }
    // Native ExportDataActivity: MokoUtils.toInt(value[2..4]) == 0x01
    final cmd = Lw003ParamHelpers.uint16(value, offset: 2);
    if (cmd != 0x01) {
      return null;
    }
    final dataCount = value[5] & 0xFF;
    if (dataCount > 0) {
      final notifyTime = DateTime.now();
      final records = <Lw003ExportRecord>[];
      var index = 6;
      while (index < value.length) {
        final dataLength = value[index] & 0xFF;
        index++;
        var rawData = '';
        if (dataLength > 0 && index + dataLength <= value.length) {
          rawData = Lw003ParamHelpers.bytesToHex(
            value.sublist(index, index + dataLength),
          );
          index += dataLength;
        }
        records.add(Lw003ExportRecord(rawData: rawData, time: notifyTime));
      }
      return Lw003StorageNotifyParseResult(records: records);
    }
    if (value.length > 5) {
      var sum = 0;
      for (var i = 5; i < value.length; i++) {
        sum = (sum << 8) | (value[i] & 0xFF);
      }
      return Lw003StorageNotifyParseResult(totalSum: sum);
    }
    return null;
  }

  static List<int> encodeLoraUplinkStrategy({
    required bool adr,
    required int dr1,
    required int dr2,
  }) =>
      [adr ? 1 : 0, 1, dr1, dr2];

  static List<int> encodeAccCondition(int threshold, int duration) => [threshold, duration];
}
