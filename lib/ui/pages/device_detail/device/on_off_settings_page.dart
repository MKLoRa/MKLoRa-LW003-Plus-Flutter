import 'package:flutter/material.dart';

import '../../../../ble/lw003.dart';
import '../../../../ui/widgets/ble_loading_overlay.dart';
import '../../../../ui/widgets/common_confirm_dialog.dart';
import '../../../../ui/widgets/device_detail/bottom_picker_dialog.dart';
import '../../../../ui/widgets/device_detail/settings_widgets.dart';
import '../../../../viewmodels/ble_scan_view_model.dart';
import '../device_detail_utils.dart';

class OnOffSettingsPage extends StatefulWidget {
  const OnOffSettingsPage({super.key, required this.session});
  final Lw003DeviceSession session;

  @override
  State<OnOffSettingsPage> createState() => _OnOffSettingsPageState();
}

class _OnOffSettingsPageState extends State<OnOffSettingsPage> {
  static const _autoPowerOnTips =
      '*When the battery run out, the device will be turned on when the device is in charged.';

  int _offByMagneticIndex = 0;
  bool _offByButton = false;
  bool _shutdownPayload = false;
  bool _autoPowerOn = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final results = await Future.wait([
        api.readOffByMagnetic(),
        api.readOffByButton(),
        api.readShutdownPayloadEnable(),
        api.readAutoPowerOnEnable(),
      ]);
      if (!mounted) return;
      setState(() {
        final magnetic = Lw003ParamHelpers.uint8(results[0].data);
        _offByMagneticIndex = magnetic.clamp(
          0,
          Lw003OptionLists.offByMagneticOptions.length - 1,
        );
        _offByButton = Lw003ParamHelpers.uint8(results[1].data) == 1;
        _shutdownPayload = Lw003ParamHelpers.uint8(results[2].data) == 1;
        _autoPowerOn = Lw003ParamHelpers.uint8(results[3].data) == 1;
      });
    });
  }

  Future<void> _pickOffByMagnetic() async {
    final index = await showBottomPicker(
      context: context,
      options: Lw003OptionLists.offByMagneticOptions,
      selectedIndex: _offByMagneticIndex,
    );
    if (index == null || !mounted) return;
    setState(() => _offByMagneticIndex = index);
  }

  Future<void> _save() async {
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final results = await Future.wait([
        api.writeOffByMagnetic([_offByMagneticIndex]),
        api.writeOffByButton([_offByButton ? 1 : 0]),
        api.writeShutdownPayloadEnable([_shutdownPayload ? 1 : 0]),
        api.writeAutoPowerOnEnable([_autoPowerOn ? 1 : 0]),
      ]);
      if (mounted) {
        await saveWithToast(context, () async => results.every((r) => r));
      }
    });
  }

  Future<void> _toggle({
    required bool current,
    required void Function(bool value) setLocal,
  }) async {
    setState(() => setLocal(!current));
  }

  Future<void> _powerOff() async {
    final ok = await showCommonConfirmDialog(
      context: context,
      title: 'Warning!',
      message:
          'Are you sure to turn off the device? Please make sure the device has a button to turn on!',
      confirmText: 'OK',
      actionColor: BleScanViewModel.titleBarColor,
    );
    if (!ok || !mounted) return;
    await runWithBleLoading(
      context,
      () => widget.session.protocol.writeCloseEmpty(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'ON/OFF Settings',
      showSave: true,
      onSave: _save,
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          SettingsCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SettingsLabelRow(
                  label: 'OFF By Magnet',
                  child: BlueValueButton(
                    text: Lw003OptionLists.offByMagneticOptions[_offByMagneticIndex],
                    onTap: _pickOffByMagnetic,
                  ),
                ),
                const SettingsDivider(),
                SettingsSwitchRow(
                  label: 'OFF By Button',
                  value: _offByButton,
                  onChanged: (_) => _toggle(
                    current: _offByButton,
                    setLocal: (v) => _offByButton = v,
                  ),
                ),
                const SettingsDivider(),
                SettingsSwitchRow(
                  label: 'Shut-Down Payload',
                  value: _shutdownPayload,
                  onChanged: (_) => _toggle(
                    current: _shutdownPayload,
                    setLocal: (v) => _shutdownPayload = v,
                  ),
                ),
                const SettingsDivider(),
                SettingsNavRow(
                  title: 'Power Off',
                  onTap: _powerOff,
                ),
                const SettingsDivider(),
                SettingsSwitchRow(
                  label: 'Auto Power On',
                  value: _autoPowerOn,
                  onChanged: (_) => _toggle(
                    current: _autoPowerOn,
                    setLocal: (v) => _autoPowerOn = v,
                  ),
                ),
                const SizedBox(height: 10),
                const SettingsTipText(text: _autoPowerOnTips),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
