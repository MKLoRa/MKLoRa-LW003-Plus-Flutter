import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../ble/lw003.dart';
import '../../../../ui/theme/device_detail_theme.dart';
import '../../../../ui/widgets/ble_loading_overlay.dart';
import '../../../../ui/widgets/device_detail/bottom_picker_dialog.dart';
import '../../../../ui/widgets/device_detail/settings_widgets.dart';
import '../device_detail_utils.dart';

/// Native `SelfTestActivity`.
class SelfTestPage extends StatefulWidget {
  const SelfTestPage({super.key, required this.session});

  final Lw003DeviceSession session;

  @override
  State<SelfTestPage> createState() => _SelfTestPageState();
}

class _SelfTestPageState extends State<SelfTestPage> {
  static final _voltageLabels = [
    for (var i = 44; i <= 64; i++)
      _formatVoltage(i * 0.05),
  ];

  static String _formatVoltage(double value) {
    final text = value.toStringAsFixed(2);
    return text.endsWith('0') ? value.toStringAsFixed(1) : text;
  }

  final _intervalController = TextEditingController();
  final _timesController = TextEditingController();
  StreamSubscription<Lw003DisconnectEvent>? _disconnectSub;

  var _thresholdIndex = 0;
  var _showSelftestZero = false;
  var _showFlashStatus = false;
  var _showThStatus = false;
  var _pcbaStatus = '0';

  @override
  void initState() {
    super.initState();
    _disconnectSub = widget.session.client.disconnectEvents.listen((_) {
      if (mounted) Navigator.of(context).pop();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _disconnectSub?.cancel();
    _intervalController.dispose();
    _timesController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final results = await Future.wait([
        api.readSelftestStatus(),
        api.readPcbaStatus(),
        api.readLowPowerVoltageThreshold(),
        api.readLowPowerMinSampleInterval(),
        api.readLowPowerSampleTimes(),
      ]);
      if (!mounted) return;
      final selftest = Lw003ParamHelpers.uint8(results[0].data);
      final pcba = Lw003ParamHelpers.uint8(results[1].data);
      final threshold = Lw003ParamHelpers.uint8(results[2].data);
      final interval = Lw003ParamHelpers.bytesToInt(results[3].data);
      final times = Lw003ParamHelpers.uint8(results[4].data);
      setState(() {
        _showSelftestZero = selftest == 0;
        _showFlashStatus = (selftest & 0x01) == 0x01;
        _showThStatus = (selftest & 0x02) == 0x02;
        _pcbaStatus = '$pcba';
        _thresholdIndex = (threshold - 44).clamp(0, _voltageLabels.length - 1);
        _intervalController.text = '$interval';
        _timesController.text = '$times';
      });
    });
  }

  Future<void> _pickThreshold() async {
    final index = await showBottomPicker(
      context: context,
      options: _voltageLabels,
      selectedIndex: _thresholdIndex,
    );
    if (index == null || !mounted) return;
    setState(() => _thresholdIndex = index);
  }

  bool _isValid() {
    final intervalText = _intervalController.text.trim();
    final timesText = _timesController.text.trim();
    if (intervalText.isEmpty || timesText.isEmpty) return false;
    final interval = int.tryParse(intervalText);
    final times = int.tryParse(timesText);
    if (interval == null || interval < 1 || interval > 1440) return false;
    if (times == null || times < 1 || times > 100) return false;
    return true;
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
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final threshold = _thresholdIndex + 44;
      final interval = int.parse(_intervalController.text.trim());
      final times = int.parse(_timesController.text.trim());
      var error = false;
      error |= !(await api.writeLowPowerVoltageThreshold(threshold));
      error |= !(await api.writeLowPowerMinSampleInterval(interval));
      error |= !(await api.writeLowPowerSampleTimes(times));
      if (mounted) {
        showProtocolResultToast(context, ok: !error);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'Selftest Interface',
      showSave: true,
      onSave: _save,
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          SettingsCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Selftest Status:',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: DeviceDetailTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    if (_showSelftestZero)
                      const Text(
                        '0',
                        style: TextStyle(fontSize: 15, color: DeviceDetailTheme.textPrimary),
                      ),
                    if (_showFlashStatus) ...[
                      if (_showSelftestZero) const SizedBox(width: 20),
                      const Text(
                        '1',
                        style: TextStyle(fontSize: 15, color: DeviceDetailTheme.textPrimary),
                      ),
                    ],
                    if (_showThStatus) ...[
                      const SizedBox(width: 20),
                      const Text(
                        '2',
                        style: TextStyle(fontSize: 15, color: DeviceDetailTheme.textPrimary),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          SettingsCard(
            child: Row(
              children: [
                const Text(
                  'PCBA Status:',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: DeviceDetailTheme.textPrimary,
                  ),
                ),
                const SizedBox(width: 20),
                Text(
                  _pcbaStatus,
                  style: const TextStyle(
                    fontSize: 15,
                    color: DeviceDetailTheme.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          SettingsCard(
            child: Column(
              children: [
                SettingsLabelRow(
                  label: 'Low-Power Voltage Threshold',
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      BlueValueButton(
                        text: _voltageLabels[_thresholdIndex],
                        minWidth: 50,
                        onTap: _pickThreshold,
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'V',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: DeviceDetailTheme.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SettingsDivider(),
                SettingsLabelRow(
                  label: 'Min. Sample Interval',
                  child: SettingsTextField(
                    controller: _intervalController,
                    hint: '1~1440',
                    maxLength: 4,
                    width: 100,
                    suffix: 'Mins',
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                ),
                const SettingsDivider(),
                SettingsLabelRow(
                  label: 'Sample Times',
                  child: SettingsTextField(
                    controller: _timesController,
                    hint: '1~100',
                    maxLength: 3,
                    width: 100,
                    suffix: 'Times',
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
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
