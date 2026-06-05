import 'package:flutter/material.dart';

import '../../../../../../ble/lw003_device_session.dart';
import '../../../../../../ble/lw003_param_helpers.dart';
import '../../../../../../ble/lw003_protocol_named_api.dart';
import '../../../../../../ui/widgets/ble_loading_overlay.dart';
import '../../../../../../ui/widgets/device_detail/bottom_picker_dialog.dart';
import '../../../../../../ui/widgets/device_detail/settings_widgets.dart';
import '../../device_detail_utils.dart';

/// Native `FilterNanoActivity`.
class FilterNanoPage extends StatefulWidget {
  const FilterNanoPage({super.key, required this.session});
  final Lw003DeviceSession session;

  @override
  State<FilterNanoPage> createState() => _FilterNanoPageState();
}

class _FilterNanoPageState extends State<FilterNanoPage> {
  static const _advTypes = ['Null', 'Normal Adv Type', 'Trigger Adv Type'];
  static const _triggerStatuses = [
    'Null',
    'No Alarm',
    'Cut-off Alarm',
    'Button Alarm',
    'Button Alarm and Cut-off Alarm',
  ];

  var _enable = false;
  var _advTypeIndex = 0;
  var _triggerStatusIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final results = await Future.wait([
        api.readFilterNanoEnable(),
        api.readFilterNanoAdvType(),
        api.readFilterNanoTriggerStatus(),
      ]);
      if (!mounted) return;
      setState(() {
        _enable = Lw003ParamHelpers.uint8(results[0].data) == 1;
        _advTypeIndex = Lw003ParamHelpers.uint8(results[1].data).clamp(0, 2);
        _triggerStatusIndex = Lw003ParamHelpers.uint8(results[2].data).clamp(0, 4);
      });
    });
  }

  Future<void> _pickAdvType() async {
    final picked = await showBottomPicker(
      context: context,
      options: _advTypes,
      selectedIndex: _advTypeIndex,
    );
    if (picked == null || !mounted) return;
    setState(() => _advTypeIndex = picked);
  }

  Future<void> _pickTriggerStatus() async {
    final picked = await showBottomPicker(
      context: context,
      options: _triggerStatuses,
      selectedIndex: _triggerStatusIndex,
    );
    if (picked == null || !mounted) return;
    setState(() => _triggerStatusIndex = picked);
  }

  Future<void> _save() async {
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final ok = (await Future.wait([
        api.writeFilterNanoAdvType([_advTypeIndex]),
        api.writeFilterNanoTriggerStatus([_triggerStatusIndex]),
        api.writeFilterNanoEnable([_enable ? 1 : 0]),
      ])).every((r) => r);
      if (mounted) await saveWithToast(context, () async => ok);
    });
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'NanoBeacon Info Filter',
      showSave: true,
      onSave: _save,
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          SettingsCard(
            child: Column(
              children: [
                SettingsSwitchRow(
                  label: 'NanoBeacon Info',
                  value: _enable,
                  onChanged: (value) => setState(() => _enable = value),
                ),
                const SettingsDivider(),
                SettingsLabelRow(
                  label: 'ADV Type',
                  child: BlueValueButton(
                    text: _advTypes[_advTypeIndex],
                    onTap: _pickAdvType,
                  ),
                ),
                const SettingsDivider(),
                SettingsLabelRow(
                  label: 'Trigger Status',
                  child: BlueValueButton(
                    text: _triggerStatuses[_triggerStatusIndex],
                    onTap: _pickTriggerStatus,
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
