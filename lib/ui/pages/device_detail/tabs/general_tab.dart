import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../ble/lw003.dart';
import '../../../../ui/widgets/ble_loading_overlay.dart';
import '../../../../ui/widgets/device_detail/settings_widgets.dart';
import '../general/axis_setting_page.dart';
import '../general/ble_settings_page.dart';
import '../general/gps_fix_settings_page.dart';
import '../general/th_settings_page.dart';

class GeneralTab extends StatefulWidget {
  const GeneralTab({super.key, required this.session, required this.onSaveReady});

  final Lw003DeviceSession session;
  final void Function(Future<bool> Function() save) onSaveReady;

  @override
  State<GeneralTab> createState() => GeneralTabState();
}

class GeneralTabState extends State<GeneralTab> {
  final _heartbeatController = TextEditingController();
  bool _continuityTransfer = false;

  static const _continuityTransferTips =
      '*When the device encounters network disconnection or power failure, '
      'whether continue to transfer the data that hadn\'t been uploaded before '
      'when it is connected to the network or powered up again';

  @override
  void initState() {
    super.initState();
    widget.onSaveReady(_save);
  }

  Future<void> load({bool showOverlay = true}) async {
    await runWithBleLoading(
      context,
      () async {
        final api = widget.session.protocol;
        final results = await Future.wait([
          api.readHeartbeatInterval(),
          api.readContinuityTransferEnable(),
        ]);
        if (!mounted) return;
        _heartbeatController.text =
            Lw003ParamHelpers.bytesToInt(results[0].data).toString();
        _continuityTransfer = Lw003ParamHelpers.uint8(results[1].data) == 1;
        setState(() {});
      },
      showOverlay: showOverlay,
    );
  }

  bool _isValid() {
    final text = _heartbeatController.text.trim();
    if (text.isEmpty) return false;
    final interval = int.tryParse(text);
    if (interval == null || interval < 1 || interval > 14400) {
      return false;
    }
    return true;
  }

  Future<bool> _save() async {
    if (!_isValid()) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Parameter Error')),
        );
      }
      return false;
    }
    final interval = int.parse(_heartbeatController.text.trim());
    final api = widget.session.protocol;
    final results = await Future.wait([
      api.writeHeartbeatInterval(interval),
      api.writeContinuityTransferEnable([_continuityTransfer ? 1 : 0]),
    ]);
    return results.every((r) => r);
  }

  @override
  void dispose() {
    _heartbeatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(10),
      children: [
        SettingsCard(
          child: SettingsNavRow(
            title: 'GPS Fix Settings',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => GpsFixSettingsPage(session: widget.session),
              ),
            ),
          ),
        ),
        SettingsCard(
          child: SettingsNavRow(
            title: 'Bluetooth Broadcast Settings',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => BleSettingsPage(session: widget.session),
              ),
            ),
          ),
        ),
        SettingsCard(
          child: SettingsNavRow(
            title: 'T&H Settings',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => THSettingsPage(session: widget.session),
              ),
            ),
          ),
        ),
        SettingsCard(
          child: SettingsNavRow(
            title: '3-Axis Settings',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => AxisSettingPage(session: widget.session),
              ),
            ),
          ),
        ),
        SettingsCard(
          child: SettingsLabelRow(
            label: 'Heartbeat Interval',
            child: SettingsTextField(
              controller: _heartbeatController,
              hint: '1~14400',
              maxLength: 5,
              width: 100,
              suffix: 'Mins',
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            ),
          ),
        ),
        SettingsCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SettingsSwitchRow(
                label: 'Continuity Transfer Function',
                value: _continuityTransfer,
                onChanged: (value) => setState(() => _continuityTransfer = value),
              ),
              const SizedBox(height: 10),
              const SettingsTipText(text: _continuityTransferTips),
            ],
          ),
        ),
      ],
    );
  }
}
