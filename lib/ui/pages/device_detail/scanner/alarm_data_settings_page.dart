import 'package:flutter/material.dart';

import '../../../../ble/lw003_device_session.dart';
import '../../../../ble/lw003_param_helpers.dart';
import '../../../../ble/lw003_protocol_named_api.dart';
import '../../../widgets/ble_loading_overlay.dart';
import '../../../widgets/device_detail/bottom_picker_dialog.dart';
import '../../../widgets/device_detail/settings_widgets.dart';
import '../device_detail_utils.dart';

class AlarmDataSettingsPage extends StatefulWidget {
  const AlarmDataSettingsPage({super.key, required this.session});

  final Lw003DeviceSession session;

  static const duplicateFilterOptions = ['No', 'MAC', 'MAC+Data Type', 'MAC+Raw Data'];

  @override
  State<AlarmDataSettingsPage> createState() => _AlarmDataSettingsPageState();
}

class _AlarmDataSettingsPageState extends State<AlarmDataSettingsPage> {
  bool _enabled = false;
  int _duplicateFilterIndex = 0;
  final _periodController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final results = await Future.wait([
        api.readAlarmDataEnable(),
        api.readDuplicateAlarmDataFilter(),
        api.readAlarmDataFilterPeriod(),
      ]);
      if (!mounted) return;
      setState(() {
        _enabled = Lw003ParamHelpers.uint8(results[0].data) == 1;
        _duplicateFilterIndex = Lw003ParamHelpers.uint8(results[1].data)
            .clamp(0, AlarmDataSettingsPage.duplicateFilterOptions.length - 1);
        _periodController.text = Lw003ParamHelpers.uint8(results[2].data).toString();
      });
    });
  }

  Future<void> _save() async {
    final period = int.tryParse(_periodController.text.trim());
    if (period == null || period < 1 || period > 5) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Alarm Data Filter Period must be 1~5')),
      );
      return;
    }
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final ok = (await Future.wait([
        api.writeAlarmDataEnable([_enabled ? 1 : 0]),
        api.writeDuplicateAlarmDataFilter([_duplicateFilterIndex]),
        api.writeAlarmDataFilterPeriod([period]),
      ])).every((r) => r);
      if (mounted) await saveWithToast(context, () async => ok);
    });
  }

  @override
  void dispose() {
    _periodController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'Alarm Payload Settings',
      showSave: true,
      onSave: _save,
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          SettingsCard(
            child: SettingsSwitchRow(
              label: 'Function Switch',
              value: _enabled,
              onChanged: (v) => setState(() => _enabled = v),
            ),
          ),
          SettingsCard(
            child: Column(
              children: [
                SettingsLabelRow(
                  label: 'Duplicate Alarm Data Filter',
                  child: BlueValueButton(
                    text: AlarmDataSettingsPage.duplicateFilterOptions[_duplicateFilterIndex],
                    onTap: () async {
                      final index = await showBottomPicker(
                        context: context,
                        options: AlarmDataSettingsPage.duplicateFilterOptions,
                        selectedIndex: _duplicateFilterIndex,
                      );
                      if (index != null) setState(() => _duplicateFilterIndex = index);
                    },
                  ),
                ),
                const SettingsDivider(),
                SettingsLabelRow(
                  label: 'Alarm Data Filter Period',
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SettingsTextField(
                        controller: _periodController,
                        hint: '1~5',
                        maxLength: 1,
                        width: 80,
                      ),
                      const SizedBox(width: 5),
                      const Text('s', style: TextStyle(fontSize: 15)),
                    ],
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
