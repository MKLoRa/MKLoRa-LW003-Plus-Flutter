import 'package:flutter/material.dart';

import '../../../../ble/lw003.dart';
import '../../../../ui/widgets/ble_loading_overlay.dart';
import '../../../../ui/widgets/device_detail/settings_widgets.dart';
import '../device_detail_utils.dart';

class IndicatorSettingsPage extends StatefulWidget {
  const IndicatorSettingsPage({super.key, required this.session});
  final Lw003DeviceSession session;

  @override
  State<IndicatorSettingsPage> createState() => _IndicatorSettingsPageState();
}

class _IndicatorSettingsPageState extends State<IndicatorSettingsPage> {
  bool _lowPower = false;
  bool _charging = false;
  bool _fullyCharged = false;
  bool _bluetoothBroadcast = false;
  bool _gpsFixing = false;
  bool _gpsFixSuccess = false;
  bool _gpsFixFail = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    await runWithBleLoading(context, () async {
      final result = await widget.session.protocol.readIndicatorStatus();
      if (!mounted || result.data.isEmpty) return;
      final decoded = Lw003DataCodec.decodeIndicatorStatus(result.data);
      setState(() {
        _lowPower = decoded.lowPower;
        _charging = decoded.charging;
        _fullyCharged = decoded.fullyCharged;
        _bluetoothBroadcast = decoded.bluetoothBroadcast;
        _gpsFixing = decoded.gpsFixing;
        _gpsFixSuccess = decoded.gpsFixSuccess;
        _gpsFixFail = decoded.gpsFixFail;
      });
    });
  }

  Future<void> _save() async {
    await runWithBleLoading(context, () async {
      final bytes = Lw003DataCodec.encodeIndicatorStatus(
        lowPower: _lowPower,
        charging: _charging,
        fullyCharged: _fullyCharged,
        bluetoothBroadcast: _bluetoothBroadcast,
        gpsFixing: _gpsFixing,
        gpsFixSuccess: _gpsFixSuccess,
        gpsFixFail: _gpsFixFail,
      );
      final ok = await widget.session.protocol.writeIndicatorStatus(bytes);
      if (mounted) await saveWithToast(context, () async => ok);
    });
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'Indicator Settings',
      showSave: true,
      onSave: _save,
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          SettingsCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SettingsSwitchRow(
                  label: 'Low-power',
                  value: _lowPower,
                  onChanged: (v) => setState(() => _lowPower = v),
                ),
                const SettingsDivider(),
                SettingsSwitchRow(
                  label: 'Charging',
                  value: _charging,
                  onChanged: (v) => setState(() => _charging = v),
                ),
                const SettingsDivider(),
                SettingsSwitchRow(
                  label: 'Fully charged',
                  value: _fullyCharged,
                  onChanged: (v) => setState(() => _fullyCharged = v),
                ),
                const SettingsDivider(),
                SettingsSwitchRow(
                  label: 'Bluetooth Broadcast',
                  value: _bluetoothBroadcast,
                  onChanged: (v) => setState(() => _bluetoothBroadcast = v),
                ),
                const SettingsDivider(),
                SettingsSwitchRow(
                  label: 'GPS Fixing',
                  value: _gpsFixing,
                  onChanged: (v) => setState(() => _gpsFixing = v),
                ),
                const SettingsDivider(),
                SettingsSwitchRow(
                  label: 'GPS Fix Success',
                  value: _gpsFixSuccess,
                  onChanged: (v) => setState(() => _gpsFixSuccess = v),
                ),
                const SettingsDivider(),
                SettingsSwitchRow(
                  label: 'GPS Fix Fail',
                  value: _gpsFixFail,
                  onChanged: (v) => setState(() => _gpsFixFail = v),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
