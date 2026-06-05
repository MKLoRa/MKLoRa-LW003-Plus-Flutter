import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../ble/lw003.dart';
import '../../../../ui/widgets/ble_loading_overlay.dart';
import '../../../../ui/widgets/device_detail/bottom_picker_dialog.dart';
import '../../../../ui/widgets/device_detail/settings_widgets.dart';
import '../device_detail_utils.dart';
import 'gps_fix_motion_report_page.dart';
import 'gps_fix_periodic_report_page.dart';
import 'gps_fix_timing_report_page.dart';

/// Native `GpsFixSettingsActivity`.
class GpsFixSettingsPage extends StatefulWidget {
  const GpsFixSettingsPage({super.key, required this.session});

  final Lw003DeviceSession session;

  @override
  State<GpsFixSettingsPage> createState() => _GpsFixSettingsPageState();
}

class _GpsFixSettingsPageState extends State<GpsFixSettingsPage> {
  final _timeoutController = TextEditingController();
  final _pdopController = TextEditingController();
  StreamSubscription<Lw003DisconnectEvent>? _disconnectSub;

  var _strategyIndex = 0;
  var _gpsExtremeMode = false;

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
    _timeoutController.dispose();
    _pdopController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final results = await Future.wait([
        api.readDeviceMode(),
        api.readGpsPosTimeoutL76K(),
        api.readGpsPdopLimitL76K(),
        api.readGpsExtremeMode(),
      ]);
      if (!mounted) return;
      setState(() {
        _strategyIndex = Lw003ParamHelpers.uint8(results[0].data)
            .clamp(0, Lw003OptionLists.gpsFixStrategies.length - 1);
        _timeoutController.text =
            Lw003ParamHelpers.bytesToInt(results[1].data).toString();
        _pdopController.text = Lw003ParamHelpers.uint8(results[2].data).toString();
        _gpsExtremeMode = Lw003ParamHelpers.uint8(results[3].data) == 1;
      });
    });
  }

  Future<void> _pickStrategy() async {
    final index = await showBottomPicker(
      context: context,
      options: Lw003OptionLists.gpsFixStrategies,
      selectedIndex: _strategyIndex,
    );
    if (index == null || !mounted) return;
    setState(() => _strategyIndex = index);
  }

  bool _isValid() {
    final timeoutText = _timeoutController.text.trim();
    final pdopText = _pdopController.text.trim();
    if (timeoutText.isEmpty || pdopText.isEmpty) return false;
    final timeout = int.tryParse(timeoutText);
    final pdop = int.tryParse(pdopText);
    if (timeout == null || timeout < 30 || timeout > 600) return false;
    if (pdop == null || pdop < 5 || pdop > 100) return false;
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
      final timeout = int.parse(_timeoutController.text.trim());
      final pdop = int.parse(_pdopController.text.trim());
      var error = false;
      error |= !(await api.writeDeviceMode(_strategyIndex));
      error |= !(await api.writeGpsPosTimeout(timeout));
      error |= !(await api.writeGpsPdopLimit(pdop));
      error |= !(await api.writeGpsExtremeMode([_gpsExtremeMode ? 1 : 0]));
      if (mounted) {
        showProtocolResultToast(context, ok: !error);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'GPS Fix Settings',
      showSave: true,
      onSave: _save,
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          SettingsCard(
            child: Column(
              children: [
                SettingsLabelRow(
                  label: 'GPS Fix Strategy',
                  child: BlueValueButton(
                    text: Lw003OptionLists.gpsFixStrategies[_strategyIndex],
                    onTap: _pickStrategy,
                  ),
                ),
                const SettingsDivider(),
                SettingsLabelRow(
                  label: 'Positioning Timeout',
                  child: SettingsTextField(
                    controller: _timeoutController,
                    hint: '30~600',
                    maxLength: 5,
                    width: 100,
                    suffix: 's',
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                ),
                const SettingsDivider(),
                SettingsLabelRow(
                  label: 'PDOP',
                  child: SettingsTextField(
                    controller: _pdopController,
                    hint: '5~100',
                    maxLength: 3,
                    width: 100,
                    suffix: 'x0.1',
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                ),
              ],
            ),
          ),
          SettingsCard(
            child: Column(
              children: [
                SettingsNavRow(
                  title: 'Periodic Report Settings',
                  onTap: () => pushDetailPage(
                    context,
                    GpsFixPeriodicReportPage(session: widget.session),
                  ),
                ),
                const SettingsDivider(),
                SettingsNavRow(
                  title: 'Timing Report Settings',
                  onTap: () => pushDetailPage(
                    context,
                    GpsFixTimingReportPage(session: widget.session),
                  ),
                ),
                const SettingsDivider(),
                SettingsNavRow(
                  title: 'Motion Report Settings',
                  onTap: () => pushDetailPage(
                    context,
                    GpsFixMotionReportPage(session: widget.session),
                  ),
                ),
              ],
            ),
          ),
          SettingsCard(
            child: SettingsSwitchRow(
              label: 'GPS Extreme Mode',
              value: _gpsExtremeMode,
              onChanged: (value) => setState(() => _gpsExtremeMode = value),
            ),
          ),
        ],
      ),
    );
  }
}
