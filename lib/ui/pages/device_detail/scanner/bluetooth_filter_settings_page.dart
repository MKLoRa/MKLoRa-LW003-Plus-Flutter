import 'package:flutter/material.dart';

import '../../../../ble/lw003.dart';
import '../../../widgets/ble_loading_overlay.dart';
import '../../../widgets/device_detail/bottom_picker_dialog.dart';
import '../../../widgets/device_detail/settings_widgets.dart';
import '../device_detail_utils.dart';
import '../pos/filter/filter_adv_name_page.dart';
import '../pos/filter/filter_mac_page.dart';
import '../pos/filter/filter_raw_data_page.dart';

class BluetoothFilterSettingsPage extends StatefulWidget {
  const BluetoothFilterSettingsPage({super.key, required this.session});

  final Lw003DeviceSession session;

  @override
  State<BluetoothFilterSettingsPage> createState() =>
      _BluetoothFilterSettingsPageState();
}

class _BluetoothFilterSettingsPageState extends State<BluetoothFilterSettingsPage> {
  static const _relationshipOptions = [
    'Null',
    'Only MAC',
    'Only ADV Name',
    'Only Raw Data',
    'ADV Name&Raw Data',
    'MAC&ADV Name&Raw Data',
    'ADV Name | Raw Data',
  ];

  static const _phyOptions = [
    '1M PHY(BLE 4.x)',
    '1M PHY(BLE 5)',
    '1M PHY(BLE 4.x + BLE 5)',
    'Coded PHY(BLE 5)',
  ];

  int _relationshipIndex = 0;
  int _phyIndex = 0;
  double _rssi = -127;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final results = await Future.wait([
        api.readFilterRssi(),
        api.readFilterPhy(),
        api.readFilterRelationship(),
      ]);
      if (!mounted) return;
      setState(() {
        _rssi = Lw003ParamHelpers.byte0(results[0].data, defaultValue: -127).toDouble();
        _phyIndex = Lw003ParamHelpers.uint8(results[1].data).clamp(0, _phyOptions.length - 1);
        _relationshipIndex =
            Lw003ParamHelpers.uint8(results[2].data).clamp(0, _relationshipOptions.length - 1);
      });
    });
  }

  Future<void> _save() async {
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final ok = (await Future.wait([
        api.writeFilterRssi([_rssi.round()]),
        api.writeFilterPhy([_phyIndex]),
        api.writeFilterRelationship([_relationshipIndex]),
      ])).every((r) => r);
      if (mounted) await saveWithToast(context, () async => ok);
    });
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    return DetailScaffold(
      title: 'Bluetooth Filter Settings',
      showSave: true,
      onSave: _save,
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          SettingsCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('RSSI Filter', style: TextStyle(fontWeight: FontWeight.w600)),
                Slider(
                  min: -127,
                  max: -20,
                  divisions: 107,
                  value: _rssi.clamp(-127, -20),
                  label: '${_rssi.round()}dBm',
                  onChanged: (v) => setState(() => _rssi = v),
                ),
              ],
            ),
          ),
          SettingsCard(
            child: SettingsNavRow(
              title: 'BLE Scan PHY',
              trailing: _phyOptions[_phyIndex],
              onTap: () async {
                final index = await showBottomPicker(
                  context: context,
                  options: _phyOptions,
                  selectedIndex: _phyIndex,
                );
                if (index != null) setState(() => _phyIndex = index);
              },
            ),
          ),
          SettingsCard(
            child: SettingsNavRow(
              title: 'Filter Relationship',
              trailing: _relationshipOptions[_relationshipIndex],
              onTap: () async {
                final index = await showBottomPicker(
                  context: context,
                  options: _relationshipOptions,
                  selectedIndex: _relationshipIndex,
                );
                if (index != null) setState(() => _relationshipIndex = index);
              },
            ),
          ),
          SettingsCard(
            margin: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SettingsNavRow(
                  title: 'Filter by MAC',
                  onTap: () => pushDetailPage(
                    context,
                    FilterMacPage(session: session),
                  ),
                ),
                const SettingsDivider(),
                SettingsNavRow(
                  title: 'Filter by ADV Name',
                  onTap: () => pushDetailPage(
                    context,
                    FilterAdvNamePage(session: session),
                  ),
                ),
                const SettingsDivider(),
                SettingsNavRow(
                  title: 'Filter by Raw Data',
                  onTap: () => pushDetailPage(
                    context,
                    FilterRawDataPage(session: session),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
