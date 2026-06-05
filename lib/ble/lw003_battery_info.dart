import 'lw003_param_helpers.dart';

/// Parsed battery consumption block (52 bytes), native `BatteryConsumeActivity`.
class Lw003BatteryInfo {
  const Lw003BatteryInfo({
    required this.runtimeSec,
    required this.advTimes,
    required this.scanDurationSec,
    required this.gpsFixDurationSec,
    required this.axisAwakeDurationSec,
    required this.powerLightDurationSec,
    required this.bleLightDurationSec,
    required this.loraLightDurationSec,
    required this.gpsLightDurationSec,
    required this.wifiLightDurationSec,
    required this.loraTransmissionTimes,
    required this.loraPowerMas,
    required this.batteryConsumeMah,
  });

  final int runtimeSec;
  final int advTimes;
  final int scanDurationSec;
  final int gpsFixDurationSec;
  final int axisAwakeDurationSec;
  final int powerLightDurationSec;
  final int bleLightDurationSec;
  final int loraLightDurationSec;
  final int gpsLightDurationSec;
  final int wifiLightDurationSec;
  final int loraTransmissionTimes;
  final int loraPowerMas;
  final double batteryConsumeMah;

  static Lw003BatteryInfo? fromBytes(List<int> data) {
    if (data.length < 52) return null;
    final consumeRaw = Lw003ParamHelpers.bytesToInt(data.sublist(48, 52));
    return Lw003BatteryInfo(
      runtimeSec: Lw003ParamHelpers.bytesToInt(data.sublist(0, 4)),
      advTimes: Lw003ParamHelpers.bytesToInt(data.sublist(4, 8)),
      scanDurationSec: Lw003ParamHelpers.bytesToInt(data.sublist(8, 12)),
      gpsFixDurationSec: Lw003ParamHelpers.bytesToInt(data.sublist(12, 16)),
      axisAwakeDurationSec: Lw003ParamHelpers.bytesToInt(data.sublist(16, 20)),
      powerLightDurationSec: Lw003ParamHelpers.bytesToInt(data.sublist(20, 24)),
      bleLightDurationSec: Lw003ParamHelpers.bytesToInt(data.sublist(24, 28)),
      loraLightDurationSec: Lw003ParamHelpers.bytesToInt(data.sublist(28, 32)),
      gpsLightDurationSec: Lw003ParamHelpers.bytesToInt(data.sublist(32, 36)),
      wifiLightDurationSec: Lw003ParamHelpers.bytesToInt(data.sublist(36, 40)),
      loraTransmissionTimes: Lw003ParamHelpers.bytesToInt(data.sublist(40, 44)),
      loraPowerMas: Lw003ParamHelpers.bytesToInt(data.sublist(44, 48)),
      batteryConsumeMah: consumeRaw * 0.001,
    );
  }

  List<String> get displayLines => [
        '$runtimeSec s',
        '$advTimes times',
        '$scanDurationSec s',
        '$gpsFixDurationSec s',
        '$axisAwakeDurationSec s',
        '$powerLightDurationSec s',
        '$bleLightDurationSec s',
        '$loraLightDurationSec s',
        '$gpsLightDurationSec s',
        '$wifiLightDurationSec s',
        '$loraTransmissionTimes times',
        '$loraPowerMas mAS',
        '${_formatMah(batteryConsumeMah)} mAH',
      ];

  static String _formatMah(double value) {
    final text = value.toStringAsFixed(3);
    return text.replaceAll(RegExp(r'\.?0+$'), '');
  }
}
