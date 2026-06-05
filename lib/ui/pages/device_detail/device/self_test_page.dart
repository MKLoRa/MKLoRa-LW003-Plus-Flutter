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

  final _condition1IntervalController = TextEditingController();
  final _condition1TimesController = TextEditingController();
  final _condition2IntervalController = TextEditingController();
  final _condition2TimesController = TextEditingController();
  StreamSubscription<Lw003DisconnectEvent>? _disconnectSub;

  var _condition1ThresholdIndex = 0;
  var _condition2ThresholdIndex = 0;
  var _showSelftestZero = false;
  var _showFlashStatus = false;
  var _showThStatus = false;
  var _showAxisStatus = false;
  var _showGpsStatus = false;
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
    _condition1IntervalController.dispose();
    _condition1TimesController.dispose();
    _condition2IntervalController.dispose();
    _condition2TimesController.dispose();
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
        api.readGpsLowPowerVoltageThreshold(),
        api.readGpsLowPowerMinSampleInterval(),
        api.readGpsLowPowerSampleTimes(),
      ]);
      if (!mounted) return;
      final selftest = Lw003ParamHelpers.uint8(results[0].data);
      final pcba = Lw003ParamHelpers.uint8(results[1].data);
      final threshold1 = Lw003ParamHelpers.uint8(results[2].data);
      final interval1 = Lw003ParamHelpers.bytesToInt(results[3].data);
      final times1 = Lw003ParamHelpers.uint8(results[4].data);
      final threshold2 = Lw003ParamHelpers.uint8(results[5].data);
      final interval2 = Lw003ParamHelpers.bytesToInt(results[6].data);
      final times2 = Lw003ParamHelpers.uint8(results[7].data);
      setState(() {
        _showSelftestZero = selftest == 0;
        _showFlashStatus = (selftest & 0x01) == 0x01;
        _showThStatus = (selftest & 0x02) == 0x02;
        _showAxisStatus = (selftest & 0x04) == 0x04;
        _showGpsStatus = (selftest & 0x08) == 0x08;
        _pcbaStatus = '$pcba';
        _condition1ThresholdIndex =
            (threshold1 - 44).clamp(0, _voltageLabels.length - 1);
        _condition2ThresholdIndex =
            (threshold2 - 44).clamp(0, _voltageLabels.length - 1);
        _condition1IntervalController.text = '$interval1';
        _condition1TimesController.text = '$times1';
        _condition2IntervalController.text = '$interval2';
        _condition2TimesController.text = '$times2';
      });
    });
  }

  Future<void> _pickThreshold({required bool condition1}) async {
    final currentIndex =
        condition1 ? _condition1ThresholdIndex : _condition2ThresholdIndex;
    final index = await showBottomPicker(
      context: context,
      options: _voltageLabels,
      selectedIndex: currentIndex,
    );
    if (index == null || !mounted) return;
    setState(() {
      if (condition1) {
        _condition1ThresholdIndex = index;
      } else {
        _condition2ThresholdIndex = index;
      }
    });
  }

  bool _isConditionValid(TextEditingController interval, TextEditingController times) {
    final intervalText = interval.text.trim();
    final timesText = times.text.trim();
    if (intervalText.isEmpty || timesText.isEmpty) return false;
    final intervalValue = int.tryParse(intervalText);
    final timesValue = int.tryParse(timesText);
    if (intervalValue == null || intervalValue < 1 || intervalValue > 1440) {
      return false;
    }
    if (timesValue == null || timesValue < 1 || timesValue > 100) return false;
    return true;
  }

  bool _isValid() =>
      _isConditionValid(_condition1IntervalController, _condition1TimesController) &&
      _isConditionValid(_condition2IntervalController, _condition2TimesController);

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
      final threshold1 = _condition1ThresholdIndex + 44;
      final threshold2 = _condition2ThresholdIndex + 44;
      final interval1 = int.parse(_condition1IntervalController.text.trim());
      final times1 = int.parse(_condition1TimesController.text.trim());
      final interval2 = int.parse(_condition2IntervalController.text.trim());
      final times2 = int.parse(_condition2TimesController.text.trim());
      var error = false;
      error |= !(await api.writeLowPowerVoltageThreshold(threshold1));
      error |= !(await api.writeLowPowerMinSampleInterval(interval1));
      error |= !(await api.writeLowPowerSampleTimes(times1));
      error |= !(await api.writeGpsLowPowerVoltageThreshold(threshold2));
      error |= !(await api.writeGpsLowPowerMinSampleInterval(interval2));
      error |= !(await api.writeGpsLowPowerSampleTimes(times2));
      if (mounted) {
        showProtocolResultToast(context, ok: !error);
      }
    });
  }

  Widget _buildConditionCard({
    required String title,
    required int thresholdIndex,
    required bool condition1,
    required TextEditingController intervalController,
    required TextEditingController timesController,
  }) {
    return SettingsCard(
      child: Column(
        children: [
          SettingsLabelRow(
            label: '$title Voltage Threshold',
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                BlueValueButton(
                  text: _voltageLabels[thresholdIndex],
                  minWidth: 50,
                  onTap: () => _pickThreshold(condition1: condition1),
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
              controller: intervalController,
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
              controller: timesController,
              hint: '1~100',
              maxLength: 3,
              width: 100,
              suffix: 'Times',
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            ),
          ),
        ],
      ),
    );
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
                        style: TextStyle(
                          fontSize: 15,
                          color: DeviceDetailTheme.textPrimary,
                        ),
                      ),
                  ],
                ),
                if (_showFlashStatus ||
                    _showThStatus ||
                    _showAxisStatus ||
                    _showGpsStatus)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(
                      children: [
                        if (_showFlashStatus)
                          const Text(
                            '1',
                            style: TextStyle(
                              fontSize: 15,
                              color: DeviceDetailTheme.textPrimary,
                            ),
                          ),
                        if (_showThStatus) ...[
                          const SizedBox(width: 40),
                          const Text(
                            '2',
                            style: TextStyle(
                              fontSize: 15,
                              color: DeviceDetailTheme.textPrimary,
                            ),
                          ),
                        ],
                        if (_showAxisStatus) ...[
                          const SizedBox(width: 40),
                          const Text(
                            '3',
                            style: TextStyle(
                              fontSize: 15,
                              color: DeviceDetailTheme.textPrimary,
                            ),
                          ),
                        ],
                        if (_showGpsStatus) ...[
                          const SizedBox(width: 40),
                          const Text(
                            '4',
                            style: TextStyle(
                              fontSize: 15,
                              color: DeviceDetailTheme.textPrimary,
                            ),
                          ),
                        ],
                      ],
                    ),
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
          _buildConditionCard(
            title: 'Condition 1',
            thresholdIndex: _condition1ThresholdIndex,
            condition1: true,
            intervalController: _condition1IntervalController,
            timesController: _condition1TimesController,
          ),
          _buildConditionCard(
            title: 'Condition 2',
            thresholdIndex: _condition2ThresholdIndex,
            condition1: false,
            intervalController: _condition2IntervalController,
            timesController: _condition2TimesController,
          ),
        ],
      ),
    );
  }
}
