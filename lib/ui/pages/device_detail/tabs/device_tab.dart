import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../ble/lw003.dart';
import '../../../../../ui/widgets/ble_loading_overlay.dart';
import '../../../../../ui/widgets/common_confirm_dialog.dart';
import '../../../../../ui/widgets/device_detail/bottom_picker_dialog.dart';
import '../../../../../ui/widgets/device_detail/settings_widgets.dart';
import '../../../../../viewmodels/ble_scan_view_model.dart';
import '../device/export_data_page.dart';
import '../device/indicator_settings_page.dart';
import '../device/on_off_settings_page.dart';
import '../device/system_info_page.dart';

class DeviceTab extends StatefulWidget {
  const DeviceTab({super.key, required this.session, required this.onSaveReady});

  final Lw003DeviceSession session;
  final void Function(Future<bool> Function() save) onSaveReady;

  @override
  State<DeviceTab> createState() => DeviceTabState();
}

class DeviceTabState extends State<DeviceTab> {
  static const _lowPowerPromptTipsTemplate =
      '*When the battery is less than or equal to %s, '
      'the red LED will flash once every 30 seconds.';

  int _timeZoneIndex = 40;
  bool _lowPowerPayload = true;
  int _lowPowerPromptIndex = 0;
  final _reportIntervalController = TextEditingController();

  int get _deviceType => widget.session.deviceInfo.deviceType;

  /// Plus-A (0x00) hides low-power prompt; Plus-B (0x10) shows it.
  bool get _showLowPowerPrompt => _deviceType != 0x00;

  String get _lowPowerPromptTips {
    final percent = Lw003OptionLists.lowPowerPromptPercents[
        _lowPowerPromptIndex.clamp(0, Lw003OptionLists.lowPowerPromptPercents.length - 1)];
    return _lowPowerPromptTipsTemplate.replaceFirst('%s', percent);
  }

  @override
  void initState() {
    super.initState();
    widget.onSaveReady(_save);
  }

  Future<void> reload({bool showOverlay = true}) async {
    await runWithBleLoading(
      context,
      () async {
        final api = widget.session.protocol;
        final results = await Future.wait([
          api.readTimeZone(),
          api.readLowPowerPayloadEnable(),
          api.readLowPowerReportInterval(),
          api.readLowPowerPercent(),
        ]);
        if (!mounted) return;
        setState(() {
          _timeZoneIndex = Lw003ParamHelpers.timeZoneIndexFromBytes(results[0].data);
          _lowPowerPayload = Lw003ParamHelpers.uint8(results[1].data) == 1;
          _reportIntervalController.text =
              Lw003ParamHelpers.uint8(results[2].data).toString();
          final promptIndex = Lw003ParamHelpers.uint8(results[3].data);
          _lowPowerPromptIndex = promptIndex.clamp(
            0,
            Lw003OptionLists.lowPowerPromptPercents.length - 1,
          );
        });
      },
      showOverlay: showOverlay,
    );
  }

  bool _isValid() {
    final intervalText = _reportIntervalController.text.trim();
    if (intervalText.isEmpty) return false;
    final interval = int.tryParse(intervalText);
    return interval != null && interval >= 1 && interval <= 255;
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
    final interval = int.parse(_reportIntervalController.text.trim());
    final api = widget.session.protocol;
    final results = await Future.wait([
      api.writeTimeZone(Lw003ParamHelpers.timeZoneBytesFromIndex(_timeZoneIndex)),
      api.writeLowPowerPayloadEnable([_lowPowerPayload ? 1 : 0]),
      api.writeLowPowerReportInterval([interval]),
      api.writeLowPowerPercent([_lowPowerPromptIndex]),
    ]);
    return results.every((r) => r);
  }

  Future<void> _pickTimeZone() async {
    final zones = Lw003OptionLists.timeZones();
    final index = await showBottomPicker(
      context: context,
      options: zones,
      selectedIndex: _timeZoneIndex,
    );
    if (index != null) setState(() => _timeZoneIndex = index);
  }

  Future<void> _pickLowPowerPrompt() async {
    final options = Lw003OptionLists.lowPowerPromptPercents;
    final index = await showBottomPicker(
      context: context,
      options: options,
      selectedIndex: _lowPowerPromptIndex,
    );
    if (index != null) setState(() => _lowPowerPromptIndex = index);
  }

  Future<void> _factoryReset() async {
    final ok = await showCommonConfirmDialog(
      context: context,
      message: 'Are you sure you want to factory reset?',
      actionColor: BleScanViewModel.titleBarColor,
    );
    if (!ok || !mounted) return;
    await runWithBleLoading(context, () => widget.session.protocol.writeResetEmpty());
  }

  @override
  void dispose() {
    _reportIntervalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final zones = Lw003OptionLists.timeZones();
    final lowPowerPrompts = Lw003OptionLists.lowPowerPromptPercents;

    return ListView(
      padding: const EdgeInsets.all(10),
      children: [
        SettingsCard(
          child: SettingsNavRow(
            title: 'Local Data Sync',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ExportDataPage(session: widget.session),
              ),
            ),
          ),
        ),
        SettingsCard(
          child: SettingsNavRow(
            title: 'Indicator Settings',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => IndicatorSettingsPage(session: widget.session),
              ),
            ),
          ),
        ),
        SettingsCard(
          child: SettingsLabelRow(
            label: 'Current Time Zone',
            child: BlueValueButton(
              text: zones[_timeZoneIndex.clamp(0, zones.length - 1)],
              onTap: _pickTimeZone,
            ),
          ),
        ),
        SettingsCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SettingsSwitchRow(
                label: 'Low-power Payload',
                value: _lowPowerPayload,
                onChanged: (v) => setState(() => _lowPowerPayload = v),
              ),
              const SettingsDivider(),
              SettingsLabelRow(
                label: 'Low-power Report Interval',
                child: SettingsTextField(
                  controller: _reportIntervalController,
                  hint: '1~255',
                  maxLength: 3,
                  width: 80,
                  suffix: 'x30mins',
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                ),
              ),
              if (_showLowPowerPrompt) ...[
                const SettingsDivider(),
                SettingsLabelRow(
                  label: 'Low Power Prompt',
                  child: BlueValueButton(
                    text: lowPowerPrompts[
                        _lowPowerPromptIndex.clamp(0, lowPowerPrompts.length - 1)],
                    onTap: _pickLowPowerPrompt,
                  ),
                ),
                const SizedBox(height: 6),
                SettingsTipText(text: _lowPowerPromptTips),
              ],
            ],
          ),
        ),
        SettingsCard(
          child: SettingsNavRow(
            title: 'On/Off Settings',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => OnOffSettingsPage(session: widget.session),
              ),
            ),
          ),
        ),
        SettingsCard(
          child: SettingsNavRow(
            title: 'Device Information',
            onTap: () async {
              final result = await Navigator.of(context).push<SystemInfoDfuResult>(
                MaterialPageRoute(
                  builder: (_) => SystemInfoPage(session: widget.session),
                ),
              );
              if (!context.mounted) return;
              if (result == SystemInfoDfuResult.success ||
                  result == SystemInfoDfuResult.failed) {
                Navigator.of(context).pop(true);
              }
            },
          ),
        ),
        SettingsCard(
          child: SettingsNavRow(
            title: 'Factory Reset',
            onTap: _factoryReset,
          ),
        ),
      ],
    );
  }
}
