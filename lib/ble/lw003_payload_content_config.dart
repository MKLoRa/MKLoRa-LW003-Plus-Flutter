import 'lw003_param_key.dart';

class Lw003PayloadCheckbox {
  const Lw003PayloadCheckbox(this.label, this.mask);

  final String label;
  final int mask;
}

class Lw003PayloadContentDef {
  const Lw003PayloadContentDef({
    required this.title,
    required this.paramKey,
    required this.maxFlag,
    required this.flagByteLength,
    required this.checkboxes,
  });

  final String title;
  final Lw003ParamKey paramKey;
  final int maxFlag;
  final int flagByteLength;
  final List<Lw003PayloadCheckbox> checkboxes;
}

class Lw003PayloadContentCatalog {
  Lw003PayloadContentCatalog._();

  static const rawAdv = Lw003PayloadCheckbox('Raw data - Advertising', 0x80);
  static const rawResp = Lw003PayloadCheckbox('Raw data - Response', 0x100);
  static const mac = Lw003PayloadCheckbox('MAC Address', 0x01);
  static const rssi = Lw003PayloadCheckbox('RSSI', 0x02);
  static const timestamp = Lw003PayloadCheckbox('Timestamp', 0x04);

  static final List<Lw003PayloadContentDef> all = [
    Lw003PayloadContentDef(
      title: 'iBeacon Content',
      paramKey: Lw003ParamKey.payloadIBeaconContent,
      maxFlag: 0x01FF,
      flagByteLength: 2,
      checkboxes: [
        mac,
        rssi,
        timestamp,
        Lw003PayloadCheckbox('UUID', 0x08),
        Lw003PayloadCheckbox('Major', 0x10),
        Lw003PayloadCheckbox('Minor', 0x20),
        Lw003PayloadCheckbox('Measured RSSI@1M', 0x40),
        rawAdv,
        Lw003PayloadCheckbox('Raw data - Response', 0x0100),
      ],
    ),
    Lw003PayloadContentDef(
      title: 'Eddystone-UID Content',
      paramKey: Lw003ParamKey.payloadEddystoneUidContent,
      maxFlag: 0xFF,
      flagByteLength: 2,
      checkboxes: [
        mac,
        rssi,
        timestamp,
        Lw003PayloadCheckbox('RSSI@0M', 0x08),
        Lw003PayloadCheckbox('Namespace', 0x10),
        Lw003PayloadCheckbox('Instance', 0x20),
        Lw003PayloadCheckbox('Raw data - Advertising', 0x40),
        Lw003PayloadCheckbox('Raw data - Response', 0x80),
      ],
    ),
    Lw003PayloadContentDef(
      title: 'Eddystone-URL Content',
      paramKey: Lw003ParamKey.payloadEddystoneUrlContent,
      maxFlag: 0x7F,
      flagByteLength: 2,
      checkboxes: [
        mac,
        rssi,
        timestamp,
        Lw003PayloadCheckbox('RSSI@0M', 0x08),
        Lw003PayloadCheckbox('URL', 0x10),
        Lw003PayloadCheckbox('Raw data - Advertising', 0x20),
        Lw003PayloadCheckbox('Raw data - Response', 0x40),
      ],
    ),
    Lw003PayloadContentDef(
      title: 'Eddystone-TLM Content',
      paramKey: Lw003ParamKey.payloadEddystoneTlmContent,
      maxFlag: 0x03FF,
      flagByteLength: 2,
      checkboxes: [
        mac,
        rssi,
        timestamp,
        Lw003PayloadCheckbox('TLM Version', 0x08),
        Lw003PayloadCheckbox('Battery Voltage', 0x10),
        Lw003PayloadCheckbox('Temperature', 0x20),
        Lw003PayloadCheckbox('Adv Count', 0x40),
        Lw003PayloadCheckbox('Sec Count', 0x80),
        Lw003PayloadCheckbox('Raw data - Advertising', 0x0100),
        Lw003PayloadCheckbox('Raw data - Response', 0x0200),
      ],
    ),
    Lw003PayloadContentDef(
      title: 'BXP-iBeacon Content',
      paramKey: Lw003ParamKey.payloadBxpIBeaconContent,
      maxFlag: 0x07FF,
      flagByteLength: 2,
      checkboxes: [
        mac,
        rssi,
        timestamp,
        Lw003PayloadCheckbox('UUID', 0x08),
        Lw003PayloadCheckbox('Major', 0x10),
        Lw003PayloadCheckbox('Minor', 0x20),
        Lw003PayloadCheckbox('Measured RSSI@1M', 0x40),
        Lw003PayloadCheckbox('TX Power', 0x80),
        Lw003PayloadCheckbox('Adv Interval', 0x100),
        rawAdv,
        rawResp,
      ],
    ),
    Lw003PayloadContentDef(
      title: 'BXP-Device Info Content',
      paramKey: Lw003ParamKey.payloadBxpDeviceInfoContent,
      maxFlag: 0x1FFF,
      flagByteLength: 2,
      checkboxes: [
        mac,
        rssi,
        timestamp,
        Lw003PayloadCheckbox('TX Power', 0x08),
        Lw003PayloadCheckbox('Ranging Data', 0x10),
        Lw003PayloadCheckbox('Adv Interval', 0x20),
        Lw003PayloadCheckbox('Battery', 0x40),
        Lw003PayloadCheckbox('Device Property', 0x80),
        Lw003PayloadCheckbox('Switch Status', 0x100),
        Lw003PayloadCheckbox('Firmware Version', 0x200),
        Lw003PayloadCheckbox('Device Name', 0x400),
        Lw003PayloadCheckbox('Raw data - Advertising', 0x800),
        Lw003PayloadCheckbox('Raw data - Response', 0x1000),
      ],
    ),
    Lw003PayloadContentDef(
      title: 'BXP-ACC Content',
      paramKey: Lw003ParamKey.payloadBxpAccContent,
      maxFlag: 0x1FFF,
      flagByteLength: 2,
      checkboxes: [
        mac,
        rssi,
        timestamp,
        Lw003PayloadCheckbox('TX Power', 0x08),
        Lw003PayloadCheckbox('Ranging Data', 0x10),
        Lw003PayloadCheckbox('Adv Interval', 0x20),
        Lw003PayloadCheckbox('Battery', 0x40),
        Lw003PayloadCheckbox('Sample Rate', 0x80),
        Lw003PayloadCheckbox('Full Scale', 0x100),
        Lw003PayloadCheckbox('Motion Threshold', 0x200),
        Lw003PayloadCheckbox('3-axis Data', 0x400),
        Lw003PayloadCheckbox('Raw data - Advertising', 0x800),
        Lw003PayloadCheckbox('Raw data - Response', 0x1000),
      ],
    ),
    Lw003PayloadContentDef(
      title: 'BXP-T&H Content',
      paramKey: Lw003ParamKey.payloadBxpThContent,
      maxFlag: 0x07FF,
      flagByteLength: 2,
      checkboxes: [
        mac,
        rssi,
        timestamp,
        Lw003PayloadCheckbox('TX Power', 0x08),
        Lw003PayloadCheckbox('Ranging Data', 0x10),
        Lw003PayloadCheckbox('Adv Interval', 0x20),
        Lw003PayloadCheckbox('Battery', 0x40),
        Lw003PayloadCheckbox('Temperature', 0x80),
        Lw003PayloadCheckbox('Humidity', 0x100),
        rawAdv,
        rawResp,
      ],
    ),
    Lw003PayloadContentDef(
      title: 'BXP-Button Content',
      paramKey: Lw003ParamKey.payloadBxpButtonContent,
      maxFlag: 0x03FFFF,
      flagByteLength: 3,
      checkboxes: [
        mac,
        rssi,
        timestamp,
        Lw003PayloadCheckbox('Frame Type', 0x08),
        Lw003PayloadCheckbox('Status Flag', 0x10),
        Lw003PayloadCheckbox('Trigger Count', 0x20),
        Lw003PayloadCheckbox('Device ID', 0x40),
        Lw003PayloadCheckbox('Firmware Type', 0x80),
        Lw003PayloadCheckbox('Device Name', 0x100),
        Lw003PayloadCheckbox('Full Scale', 0x200),
        Lw003PayloadCheckbox('Motion Threshold', 0x400),
        Lw003PayloadCheckbox('3-axis Data', 0x800),
        Lw003PayloadCheckbox('Temperature', 0x1000),
        Lw003PayloadCheckbox('Ranging Data', 0x2000),
        Lw003PayloadCheckbox('Battery Voltage', 0x4000),
        Lw003PayloadCheckbox('TX Power', 0x8000),
        Lw003PayloadCheckbox('Raw data - Advertising', 0x10000),
        Lw003PayloadCheckbox('Raw data - Response', 0x20000),
      ],
    ),
    Lw003PayloadContentDef(
      title: 'BXP-T&S Content',
      paramKey: Lw003ParamKey.payloadBxpTagContent,
      maxFlag: 0x3FFF,
      flagByteLength: 2,
      checkboxes: [
        mac,
        rssi,
        timestamp,
        Lw003PayloadCheckbox('Sensor Status', 0x08),
        Lw003PayloadCheckbox('Hall Trigger Event Count', 0x10),
        Lw003PayloadCheckbox('Motion Trigger Event Count', 0x20),
        Lw003PayloadCheckbox('3-axis Data', 0x40),
        Lw003PayloadCheckbox('Temperature', 0x80),
        Lw003PayloadCheckbox('Humidity', 0x100),
        Lw003PayloadCheckbox('Battery Voltage', 0x200),
        Lw003PayloadCheckbox('Tag ID', 0x400),
        Lw003PayloadCheckbox('Device Name', 0x800),
        Lw003PayloadCheckbox('Raw data - Advertising', 0x1000),
        Lw003PayloadCheckbox('Raw data - Response', 0x2000),
      ],
    ),
    Lw003PayloadContentDef(
      title: 'MK-TOF Content',
      paramKey: Lw003ParamKey.payloadBxpTofContent,
      maxFlag: 0x0FFF,
      flagByteLength: 2,
      checkboxes: [
        mac,
        rssi,
        timestamp,
        Lw003PayloadCheckbox('Mfg Code', 0x08),
        Lw003PayloadCheckbox('Beacon Code', 0x10),
        Lw003PayloadCheckbox('Battery', 0x20),
        Lw003PayloadCheckbox('Ranging Distance', 0x40),
        Lw003PayloadCheckbox('User Data', 0x80),
        Lw003PayloadCheckbox('Sub Type', 0x100),
        Lw003PayloadCheckbox('Device Name', 0x200),
        Lw003PayloadCheckbox('Raw data - Advertising', 0x400),
        Lw003PayloadCheckbox('Raw data - Response', 0x800),
      ],
    ),
    Lw003PayloadContentDef(
      title: 'MK-PIR Content',
      paramKey: Lw003ParamKey.payloadBxpPirContent,
      maxFlag: 0x3FFF,
      flagByteLength: 2,
      checkboxes: [
        mac,
        rssi,
        timestamp,
        Lw003PayloadCheckbox('Delay Response Status', 0x08),
        Lw003PayloadCheckbox('Door Status', 0x10),
        Lw003PayloadCheckbox('Sensor Sensitivity', 0x20),
        Lw003PayloadCheckbox('Detection Status', 0x40),
        Lw003PayloadCheckbox('Battery Voltage', 0x80),
        Lw003PayloadCheckbox('Major', 0x100),
        Lw003PayloadCheckbox('Minor', 0x200),
        Lw003PayloadCheckbox('Measured RSSI@1M', 0x400),
        Lw003PayloadCheckbox('Device Name', 0x800),
        Lw003PayloadCheckbox('Raw data - Advertising', 0x1000),
        Lw003PayloadCheckbox('Raw data - Response', 0x2000),
      ],
    ),
    Lw003PayloadContentDef(
      title: 'NanoBeacon Info Content',
      paramKey: Lw003ParamKey.payloadNanoContent,
      maxFlag: 0x03FF,
      flagByteLength: 2,
      checkboxes: [
        mac,
        rssi,
        timestamp,
        Lw003PayloadCheckbox('MFG ID', 0x08),
        Lw003PayloadCheckbox('ADV Type', 0x10),
        Lw003PayloadCheckbox('Battery Voltage', 0x20),
        Lw003PayloadCheckbox('Beacon Temperature', 0x40),
        Lw003PayloadCheckbox('SEC_CNT', 0x80),
        Lw003PayloadCheckbox('Trigger Status', 0x0100),
        Lw003PayloadCheckbox('Raw data - Advertising', 0x0200),
      ],
    ),
  ];
}
