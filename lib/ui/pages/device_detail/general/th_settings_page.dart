import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../ble/lw003.dart';
import '../../../../ui/widgets/ble_loading_overlay.dart';
import '../../../../ui/widgets/device_detail/settings_widgets.dart';
import '../device_detail_utils.dart';

class THSettingsPage extends StatefulWidget {
  const THSettingsPage({super.key, required this.session});

  final Lw003DeviceSession session;

  @override
  State<THSettingsPage> createState() => _THSettingsPageState();
}

class _THSettingsPageState extends State<THSettingsPage> {
  final _sampleRateController = TextEditingController();
  bool _functionEnabled = false;
  String _tempDisplay = '--';
  String _humidityDisplay = '--';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final results = await Future.wait([
        api.readTempMonitorEnable(),
        api.readTempSampleRate(),
        api.readTempCurrent(),
        api.readHumidityCurrent(),
      ]);
      if (!mounted) return;
      _functionEnabled = Lw003ParamHelpers.uint8(results[0].data) == 1;
      _sampleRateController.text = Lw003ParamHelpers.uint8(results[1].data).toString();
      _tempDisplay = _formatReading(results[2].data, '℃');
      _humidityDisplay = _formatReading(results[3].data, '%');
      setState(() {});
    });
  }

  String _formatReading(List<int> data, String suffix) {
    if (data.length < 2) return '--';
    final raw = ((data[0] & 0xFF) << 8) | (data[1] & 0xFF);
    if (raw == 0xFFFF) return '--';
    final signed = raw >= 0x8000 ? raw - 0x10000 : raw;
    final value = (signed * 0.01).toStringAsFixed(2);
    return suffix == '%' ? '$value%' : '$value$suffix';
  }

  bool _isValid() {
    final text = _sampleRateController.text.trim();
    if (text.isEmpty) return false;
    final rate = int.tryParse(text);
    return rate != null && rate >= 1 && rate <= 10;
  }

  Future<void> _save() async {
    if (!_isValid()) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Para error!')),
        );
      }
      return;
    }
    final rate = int.parse(_sampleRateController.text.trim());
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final ok = (await Future.wait([
        api.writeTempSampleRate([rate]),
        api.writeTempMonitorEnable([_functionEnabled ? 1 : 0]),
      ])).every((r) => r);
      if (mounted) await saveWithToast(context, () async => ok);
    });
  }

  @override
  void dispose() {
    _sampleRateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'T&H Settings',
      showSave: true,
      onSave: _save,
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          SettingsCard(
            child: Column(
              children: [
                SettingsSwitchRow(
                  label: 'Function Switch',
                  value: _functionEnabled,
                  onChanged: (v) => setState(() => _functionEnabled = v),
                ),
                const SettingsDivider(),
                SettingsLabelRow(
                  label: 'Sample Rate',
                  child: SettingsTextField(
                    controller: _sampleRateController,
                    hint: '1~10',
                    maxLength: 2,
                    width: 80,
                    suffix: 'Mins',
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                ),
              ],
            ),
          ),
          SettingsCard(
            child: Column(
              children: [
                SettingsLabelRow(label: 'Temperature', child: Text(_tempDisplay)),
                const SettingsDivider(),
                SettingsLabelRow(label: 'Humidity', child: Text(_humidityDisplay)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
