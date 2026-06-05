import 'package:flutter/material.dart';

import '../../../../ble/lw003.dart';
import '../../../../ui/theme/device_detail_theme.dart';
import '../../../../ui/widgets/ble_loading_overlay.dart';
import '../../../../ui/widgets/common_confirm_dialog.dart';
import '../../../../ui/widgets/device_detail/settings_widgets.dart';
import '../../../../viewmodels/ble_scan_view_model.dart';
import '../device_detail_utils.dart';

class BatteryConsumePage extends StatefulWidget {
  const BatteryConsumePage({super.key, required this.session});

  final Lw003DeviceSession session;

  @override
  State<BatteryConsumePage> createState() => _BatteryConsumePageState();
}

class _BatteryConsumePageState extends State<BatteryConsumePage> {
  static const _batteryResetTips =
      '*After replace with the new battery, need to click "Reset", '
      'otherwise the low power prompt will be unnormal.';

  Lw003BatteryInfo? _current;
  Lw003BatteryInfo? _all;
  Lw003BatteryInfo? _last;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final results = await Future.wait([
        api.readBatteryInfo(),
        api.readBatteryInfoAll(),
        api.readBatteryInfoLast(),
      ]);
      if (!mounted) return;
      setState(() {
        _current = Lw003BatteryInfo.fromBytes(results[0].data);
        _all = Lw003BatteryInfo.fromBytes(results[1].data);
        _last = Lw003BatteryInfo.fromBytes(results[2].data);
      });
    });
  }

  Future<void> _batteryReset() async {
    await runWithBleLoading(context, () async {
      final ok = await widget.session.protocol.writeBatteryResetEmpty();
      if (!mounted) return;
      if (ok) {
        await showCommonConfirmDialog(
          context: context,
          message: 'Reset Successfully！',
          confirmText: 'OK',
          actionColor: BleScanViewModel.titleBarColor,
          barrierDismissible: false,
          showCancel: false,
        );
        if (mounted) await _load();
      } else {
        showProtocolResultToast(context, ok: false);
      }
    });
  }

  Widget _section(String title, Lw003BatteryInfo? info) {
    return SettingsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: DeviceDetailTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          if (info == null)
            const Text('—', style: TextStyle(fontSize: 13))
          else
            ...info.displayLines.map(
              (line) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Text(line, style: const TextStyle(fontSize: 13)),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'Battery Consumption Information',
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          _section('Current Cycle Battery Information:', _current),
          SettingsCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SettingsLabelRow(
                  label: 'Battery Reset',
                  child: BlueValueButton(text: 'Reset', onTap: _batteryReset),
                ),
                const SizedBox(height: 6),
                const SettingsTipText(text: _batteryResetTips),
              ],
            ),
          ),
          _section('All Cycles Battery Information:', _all),
          _section('Last Cycles Battery Information:', _last),
        ],
      ),
    );
  }
}
