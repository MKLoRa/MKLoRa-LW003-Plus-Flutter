import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../ble/lw003.dart';
import '../../../../ui/widgets/ble_loading_overlay.dart';
import '../../../../ui/widgets/device_detail/settings_widgets.dart';
import '../device_detail_utils.dart';

class AxisSettingPage extends StatefulWidget {
  const AxisSettingPage({super.key, required this.session});

  final Lw003DeviceSession session;

  @override
  State<AxisSettingPage> createState() => _AxisSettingPageState();
}

class _AxisSettingPageState extends State<AxisSettingPage> {
  final _wakeupThresholdController = TextEditingController();
  final _wakeupDurationController = TextEditingController();
  final _motionThresholdController = TextEditingController();
  final _motionDurationController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _wakeupThresholdController.dispose();
    _wakeupDurationController.dispose();
    _motionThresholdController.dispose();
    _motionDurationController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final results = await Future.wait([
        api.readAccWakeupCondition(),
        api.readAccMotionCondition(),
      ]);
      if (!mounted) return;
      final wakeup = results[0].data;
      final motion = results[1].data;
      setState(() {
        if (wakeup.length >= 2) {
          _wakeupThresholdController.text = '${wakeup[0]}';
          _wakeupDurationController.text = '${wakeup[1]}';
        }
        if (motion.length >= 2) {
          _motionThresholdController.text = '${motion[0]}';
          _motionDurationController.text = '${motion[1]}';
        }
      });
    });
  }

  bool _isValid() {
    final wakeupThreshold = int.tryParse(_wakeupThresholdController.text.trim());
    final wakeupDuration = int.tryParse(_wakeupDurationController.text.trim());
    final motionThreshold = int.tryParse(_motionThresholdController.text.trim());
    final motionDuration = int.tryParse(_motionDurationController.text.trim());
    if (wakeupThreshold == null || wakeupThreshold < 1 || wakeupThreshold > 20) {
      return false;
    }
    if (wakeupDuration == null || wakeupDuration < 1 || wakeupDuration > 10) {
      return false;
    }
    if (motionThreshold == null || motionThreshold < 10 || motionThreshold > 250) {
      return false;
    }
    if (motionDuration == null || motionDuration < 1 || motionDuration > 50) {
      return false;
    }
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
      final wakeupThreshold = int.parse(_wakeupThresholdController.text.trim());
      final wakeupDuration = int.parse(_wakeupDurationController.text.trim());
      final motionThreshold = int.parse(_motionThresholdController.text.trim());
      final motionDuration = int.parse(_motionDurationController.text.trim());
      final results = await Future.wait([
        api.writeAccWakeupCondition([wakeupThreshold, wakeupDuration]),
        api.writeAccMotionCondition([motionThreshold, motionDuration]),
      ]);
      if (mounted) {
        await saveWithToast(context, () async => results.every((r) => r));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: '3-Axis Settings',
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
                  label: 'Wakeup Threshold',
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SettingsTextField(
                        controller: _wakeupThresholdController,
                        hint: '1~20',
                        maxLength: 2,
                        width: 72,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      ),
                      const SizedBox(width: 8),
                      const Text('x16mg', style: TextStyle(fontSize: 15)),
                    ],
                  ),
                ),
                const SettingsDivider(),
                SettingsLabelRow(
                  label: 'Wakeup Duration',
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SettingsTextField(
                        controller: _wakeupDurationController,
                        hint: '1~10',
                        maxLength: 2,
                        width: 72,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      ),
                      const SizedBox(width: 8),
                      const Text('x10ms', style: TextStyle(fontSize: 15)),
                    ],
                  ),
                ),
                const SettingsDivider(),
                SettingsLabelRow(
                  label: 'Motion Threshold',
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SettingsTextField(
                        controller: _motionThresholdController,
                        hint: '10~250',
                        maxLength: 3,
                        width: 72,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      ),
                      const SizedBox(width: 8),
                      const Text('x2mg', style: TextStyle(fontSize: 15)),
                    ],
                  ),
                ),
                const SettingsDivider(),
                SettingsLabelRow(
                  label: 'Motion Duration',
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SettingsTextField(
                        controller: _motionDurationController,
                        hint: '1~50',
                        maxLength: 2,
                        width: 72,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      ),
                      const SizedBox(width: 8),
                      const Text('x5ms', style: TextStyle(fontSize: 15)),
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
