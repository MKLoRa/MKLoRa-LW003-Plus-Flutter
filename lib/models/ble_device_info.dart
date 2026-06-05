import 'package:flutter_blue_plus/flutter_blue_plus.dart';

String hexString(List<int> data) {
  return data
      .map((b) => (b & 0xFF).toRadixString(16).padLeft(2, '0').toUpperCase())
      .join(' ');
}

class BleDeviceInfo {
  final DeviceIdentifier id;
  final String name;
  final String macAddress;
  final int rssi;
  final int? txPowerLevel;
  final int deviceType;
  final int lowPowerState;
  final int batteryPercent;
  final int batteryVoltageMv;
  final bool passwordEnabled;
  final String? temperatureLabel;
  final String? humidityLabel;
  final List<int> rawServiceData;
  final int lastScanMs;
  final int scanIntervalMs;

  BleDeviceInfo({
    required this.id,
    required this.name,
    required this.macAddress,
    required this.rssi,
    required this.txPowerLevel,
    required this.deviceType,
    required this.lowPowerState,
    required this.batteryPercent,
    required this.batteryVoltageMv,
    required this.passwordEnabled,
    this.temperatureLabel,
    this.humidityLabel,
    required this.rawServiceData,
    this.lastScanMs = 0,
    this.scanIntervalMs = 0,
  });

  String get scanIntervalLabel =>
      scanIntervalMs == 0 ? '<->N/A' : '<->${scanIntervalMs}ms';

  String get batteryVoltageLabel {
    if (batteryVoltageMv <= 0) return 'N/AV';
    return '${(batteryVoltageMv / 1000).toStringAsFixed(3)}V';
  }

  String get batteryPercentLabel {
    if (batteryPercent < 0) return 'N/A';
    return '$batteryPercent%';
  }

  BleDeviceInfo copyWith({
    DeviceIdentifier? id,
    String? name,
    String? macAddress,
    int? rssi,
    int? txPowerLevel,
    int? deviceType,
    int? lowPowerState,
    int? batteryPercent,
    int? batteryVoltageMv,
    bool? passwordEnabled,
    String? temperatureLabel,
    String? humidityLabel,
    List<int>? rawServiceData,
    int? lastScanMs,
    int? scanIntervalMs,
  }) {
    return BleDeviceInfo(
      id: id ?? this.id,
      name: name ?? this.name,
      macAddress: macAddress ?? this.macAddress,
      rssi: rssi ?? this.rssi,
      txPowerLevel: txPowerLevel ?? this.txPowerLevel,
      deviceType: deviceType ?? this.deviceType,
      lowPowerState: lowPowerState ?? this.lowPowerState,
      batteryPercent: batteryPercent ?? this.batteryPercent,
      batteryVoltageMv: batteryVoltageMv ?? this.batteryVoltageMv,
      passwordEnabled: passwordEnabled ?? this.passwordEnabled,
      temperatureLabel: temperatureLabel ?? this.temperatureLabel,
      humidityLabel: humidityLabel ?? this.humidityLabel,
      rawServiceData: rawServiceData ?? this.rawServiceData,
      lastScanMs: lastScanMs ?? this.lastScanMs,
      scanIntervalMs: scanIntervalMs ?? this.scanIntervalMs,
    );
  }

  static String _formatMac(List<int> bytes) {
    return bytes
        .map((b) => (b & 0xFF).toRadixString(16).padLeft(2, '0').toUpperCase())
        .join(':');
  }

  static int _signedInt16(List<int> bytes) {
    final value = ((bytes[0] & 0xFF) << 8) | (bytes[1] & 0xFF);
    return value >= 0x8000 ? value - 0x10000 : value;
  }

  static String? _formatScaledReading(List<int> bytes, String suffix) {
    final raw = ((bytes[0] & 0xFF) << 8) | (bytes[1] & 0xFF);
    if (raw == 0xFFFF) return null;
    final scaled = _signedInt16(bytes) * 0.01;
    return '${scaled.toStringAsFixed(2)}$suffix';
  }

  /// Service Data UUID 0xAA1E — 16-byte payload per LW003 Plus protocol.
  static BleDeviceInfo? fromScanResult(ScanResult result) {
    for (final entry in result.advertisementData.serviceData.entries) {
      if (!entry.key.str.toLowerCase().contains('aa1e')) {
        continue;
      }
      final data = entry.value;
      if (data.length != 16) {
        continue;
      }

      final deviceType = data[0] & 0xFF;
      // Bytes 1–6: device MAC (required for iOS where system MAC is unavailable).
      final macAddress = _formatMac(data.sublist(1, 7));
      final lowPowerState = data[7] & 0xFF;
      final batteryPercent = data[8] & 0xFF;
      final batteryVoltageMv =
          ((data[9] & 0xFF) << 8) | (data[10] & 0xFF);
      final passwordEnabled = (data[11] & 0xFF) == 1;
      final temperatureLabel =
          _formatScaledReading(data.sublist(12, 14), '℃');
      final humidityLabel =
          _formatScaledReading(data.sublist(14, 16), '%RH');

      return BleDeviceInfo(
        id: result.device.remoteId,
        name: result.advertisementData.advName.isNotEmpty
            ? result.advertisementData.advName
            : result.device.advName,
        macAddress: macAddress,
        rssi: result.rssi,
        txPowerLevel: result.advertisementData.txPowerLevel,
        deviceType: deviceType,
        lowPowerState: lowPowerState,
        batteryPercent: batteryPercent,
        batteryVoltageMv: batteryVoltageMv,
        passwordEnabled: passwordEnabled,
        temperatureLabel: temperatureLabel,
        humidityLabel: humidityLabel,
        rawServiceData: data,
      );
    }
    return null;
  }
}
