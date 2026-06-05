import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../ble/lw003.dart';
import '../../../../ui/widgets/ble_loading_overlay.dart';
import '../../../../ui/widgets/ble_change_password_dialog.dart';
import '../../../../ui/widgets/device_detail/settings_widgets.dart';
import '../device_detail_utils.dart';

class BleSettingsPage extends StatefulWidget {
  const BleSettingsPage({super.key, required this.session});
  final Lw003DeviceSession session;

  @override
  State<BleSettingsPage> createState() => _BleSettingsPageState();
}

class _BleSettingsPageState extends State<BleSettingsPage> {
  final _advName = TextEditingController();
  final _interval = TextEditingController();
  final _timeout = TextEditingController();
  bool _beaconMode = false;
  bool _passwordVerify = false;
  int _txPowerIndex = 6;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final results = await Future.wait([
        api.readAdvName(),
        api.readAdvInterval(),
        api.readAdvTxPower(),
        api.readAdvTimeout(),
        api.readBeaconMode(),
        api.readPasswordVerifyEnable(),
      ]);
      if (!mounted) return;
      _advName.text = Lw003ParamHelpers.bytesToString(results[0].data);
      _interval.text = Lw003ParamHelpers.uint8(results[1].data).toString();
      final txPower = Lw003ParamHelpers.byte0(results[2].data);
      _txPowerIndex = Lw003OptionLists.txPowerLevels.indexOf(txPower);
      if (_txPowerIndex < 0) _txPowerIndex = 6;
      _timeout.text = Lw003ParamHelpers.uint8(results[3].data).toString();
      _beaconMode = Lw003ParamHelpers.uint8(results[4].data) == 1;
      _passwordVerify = Lw003ParamHelpers.uint8(results[5].data) == 1;
      setState(() {});
    });
  }

  bool _validate() {
    final interval = int.tryParse(_interval.text.trim());
    if (interval == null || interval < 1 || interval > 100) return false;
    if (!_beaconMode) {
      final timeout = int.tryParse(_timeout.text.trim());
      if (timeout == null || timeout < 1 || timeout > 60) return false;
    }
    return true;
  }

  Future<void> _save() async {
    if (!_validate()) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Para error!')),
        );
      }
      return;
    }
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final interval = int.parse(_interval.text.trim());
      final writes = <Future<bool>>[
        api.writeAdvName(utf8.encode(_advName.text)),
        api.writeAdvInterval([interval]),
        api.writeAdvTxPower([Lw003OptionLists.txPowerLevels[_txPowerIndex]]),
        api.writeBeaconMode([_beaconMode ? 1 : 0]),
        api.writePasswordVerifyEnable([_passwordVerify ? 1 : 0]),
      ];
      if (!_beaconMode) {
        writes.add(api.writeAdvTimeout([int.parse(_timeout.text.trim())]));
      }
      final ok = (await Future.wait(writes)).every((r) => r);
      if (mounted) await saveWithToast(context, () async => ok);
    });
  }

  Future<void> _changePassword() async {
    if (!_passwordVerify) return;
    final password = await showBleChangePasswordDialog(context: context);
    if (password == null || !mounted) return;
    await runWithBleLoading(context, () async {
      final ok = await widget.session.protocol.writePassword(utf8.encode(password));
      if (mounted) await saveWithToast(context, () async => ok);
    });
  }

  @override
  void dispose() {
    _advName.dispose();
    _interval.dispose();
    _timeout.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final txPower = Lw003OptionLists.txPowerLevels[_txPowerIndex];
    return DetailScaffold(
      title: 'Bluetooth Broadcast Settings',
      showSave: true,
      onSave: _save,
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          SettingsCard(
            child: Column(
              children: [
                SettingsLabelRow(
                  label: 'ADV Name',
                  child: Expanded(
                    child: TextField(
                      controller: _advName,
                      maxLength: 20,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[ -~]')),
                      ],
                      decoration: const InputDecoration(
                        hintText: '0 ~ 20Characters',
                        counterText: '',
                        border: UnderlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ),
                ),
                const SettingsDivider(),
                SettingsLabelRow(
                  label: 'ADV Interval',
                  child: SettingsTextField(
                    controller: _interval,
                    hint: '1 ~ 100',
                    maxLength: 3,
                    width: 80,
                    suffix: 'x 100ms',
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                ),
                const SettingsDivider(),
                SettingsSliderRow(
                  label: 'Tx Power',
                  tip: Lw003OptionLists.txPowerRangeHint,
                  value: _txPowerIndex.toDouble(),
                  min: 0,
                  max: (Lw003OptionLists.txPowerLevels.length - 1).toDouble(),
                  suffix: '${txPower}dBm',
                  onChanged: (v) => setState(() => _txPowerIndex = v.round()),
                ),
                const SettingsDivider(),
                SettingsSwitchRow(
                  label: 'Beacon Mode',
                  value: _beaconMode,
                  onChanged: (v) => setState(() => _beaconMode = v),
                ),
                if (!_beaconMode) ...[
                  const SettingsDivider(),
                  SettingsLabelRow(
                    label: 'Broadcast Timeout',
                    child: SettingsTextField(
                      controller: _timeout,
                      hint: '1~60',
                      maxLength: 2,
                      width: 80,
                      suffix: 'Mins',
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    ),
                  ),
                ],
              ],
            ),
          ),
          SettingsCard(
            child: Column(
              children: [
                SettingsSwitchRow(
                  label: 'Login Password',
                  value: _passwordVerify,
                  onChanged: (v) => setState(() => _passwordVerify = v),
                ),
                if (_passwordVerify) ...[
                  const SettingsDivider(),
                  SettingsNavRow(
                    title: 'Change Password',
                    onTap: _changePassword,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
