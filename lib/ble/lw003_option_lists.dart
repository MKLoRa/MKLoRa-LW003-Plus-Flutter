class Lw003OptionLists {
  Lw003OptionLists._();

  static const posStrategy4 = ['BLE', 'GPS', 'BLE+GPS', 'BLE*GPS'];
  static const posStrategy5 = [...posStrategy4, 'BLE&GPS'];

  static const loraUploadMode = ['ABP', 'OTAA'];
  static const loraDeviceTypes = ['Class A', 'Class C'];
  static const loraRegions = [
    'AS923',
    'AU915',
    'EU868',
    'KR920',
    'IN865',
    'US915',
    'RU864',
    'AS923-1',
    'AS923-2',
    'AS923-3',
    'AS923-4',
  ];

  static const deviceModes = [
    'Standby Mode',
    'Periodic Mode',
    'Timing Mode',
    'Motion Mode',
    'Time-Segmented Mode',
  ];

  /// Native `GpsFixSettingsActivity` GPS fix strategy picker.
  static const gpsFixStrategies = [
    'No Report',
    'Periodic Report',
    'Timing Report',
    'Motion Report',
    'Report with BLE Payload',
  ];

  static const buzzerSounds = ['No', 'Alarm', 'Normal'];
  static const lowPowerPercents = ['10%', '20%', '30%', '40%', '50%', '60%'];

  /// Native `DeviceFragment` low-power prompt picker (index 0~4).
  static const lowPowerPromptPercents = ['10%', '20%', '30%', '40%', '50%'];

  static const offByMagneticOptions = [
    'Continuous approach',
    'Multiple approaches',
  ];

  static const alarmTypes = ['NO', 'Alert', 'SOS'];
  static const payloadTypes = ['Unconfirmed', 'Confirmed'];
  static const retransmissionTimes = ['0', '1', '2', '3'];

  static const bleFixMechanism = ['Time Priority', 'RSSI Priority'];
  static const filterRelationship = [
    'Null',
    'Only MAC',
    'Only ADV Name',
    'Only Raw Data',
    'ADV Name&Raw Data',
    'MAC&ADV Name&Raw Data',
    'ADV Name | Raw Data',
  ];

  static const alertTriggerModes = [
    'Single Click',
    'Double Click',
    'Long Press 1s',
    'Long Press 2s',
    'Long Press 3s',
  ];

  static const sosTriggerModes = [
    'Double Click',
    'Triple Click',
    'Long Press 1s',
    'Long Press 2s',
    'Long Press 3s',
  ];

  /// Matches native [TxPowerEnum] / SeekBar max=13.
  static const txPowerLevels = [
    -40,
    -20,
    -16,
    -12,
    -8,
    -4,
    0,
    2,
    3,
    4,
    5,
    6,
    7,
    8,
  ];

  /// Native `lw003_plus_activity_ble_settings` / `tx_power_range`.
  static const txPowerRangeHint =
      '(-40,-20,-16,-12,-8,-4,0,+2,+3,+4,+5,+6,+7,+8)';

  static List<String> timeZones() {
    final zones = <String>[];
    for (var i = -24; i <= 28; i++) {
      if (i < 0) {
        if (i % 2 == 0) {
          zones.add('UTC${i ~/ 2}');
        } else {
          zones.add(i < -1 ? 'UTC${(i + 1) ~/ 2}:30' : 'UTC-0:30');
        }
      } else if (i == 0) {
        zones.add('UTC');
      } else if (i % 2 == 0) {
        zones.add('UTC+${i ~/ 2}');
      } else {
        zones.add('UTC+${(i - 1) ~/ 2}:30');
      }
    }
    return zones;
  }

  static int regionPickerToDevice(int index) {
    return index > 1 ? index + 3 : index;
  }

  static int regionDeviceToPicker(int value) {
    return value > 2 ? value - 3 : value;
  }
}
