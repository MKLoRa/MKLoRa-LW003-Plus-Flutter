import 'package:flutter/material.dart';

import '../../../../../ble/lw003.dart';
import '../../../../../ui/theme/device_detail_theme.dart';
import '../../../../../ui/widgets/ble_loading_overlay.dart';
import '../../../../../ui/widgets/device_detail/bottom_picker_dialog.dart';
import '../../../../../ui/widgets/device_detail/settings_widgets.dart';
import '../lora/lora_app_setting_page.dart';
import '../lora/lora_conn_setting_page.dart';
import '../scanner/alarm_data_settings_page.dart';
import '../scanner/bluetooth_filter_settings_page.dart';
import '../scanner/payload_content_selection_page.dart';
import '../scanner/scan_report_strategies_page.dart';

class LoRaTab extends StatefulWidget {
  const LoRaTab({super.key, required this.session});

  final Lw003DeviceSession session;

  @override
  State<LoRaTab> createState() => LoRaTabState();
}

class LoRaTabState extends State<LoRaTab> {
  String _status = '-';
  String _summary = '-';

  Future<void> load({bool showOverlay = true}) async {
    if (!widget.session.client.isConnected) {
      return;
    }
    await runWithBleLoading(
      context,
      () async {
        final api = widget.session.protocol;
        final region = await api.readLoraRegion();
        final mode = await api.readLoraMode();
        final status = await api.readLoraNetworkStatus();
        if (!mounted) return;
        setState(() {
          _status = Lw003ParamHelpers.uint8(status.data) == 1 ? 'Connected' : 'Connecting';
          final regionIndex =
              Lw003OptionLists.regionDeviceToPicker(Lw003ParamHelpers.uint8(region.data));
          final modeIndex = Lw003ParamHelpers.uint8(mode.data) - 1;
          final regionLabel = regionIndex >= 0 && regionIndex < Lw003OptionLists.loraRegions.length
              ? Lw003OptionLists.loraRegions[regionIndex]
              : 'EU868';
          final modeLabel = modeIndex >= 0 && modeIndex < Lw003OptionLists.loraUploadMode.length
              ? Lw003OptionLists.loraUploadMode[modeIndex]
              : 'OTAA';
          _summary = '$modeLabel/$regionLabel/ClassA';
        });
      },
      showOverlay: showOverlay,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(10),
      children: [
        SettingsCard(
          margin: EdgeInsets.zero,
          child: SettingsLabelRow(
            label: 'LoRaWAN Status',
            child: Text(
              _status,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: DeviceDetailTheme.textPrimary,
              ),
            ),
          ),
        ),
        const SettingsDivider(),
        SettingsCard(
          child: SettingsNavRow(
            title: 'Connection Setting',
            trailing: _summary,
            onTap: () async {
              final reload = await Navigator.of(context).push<bool>(
                MaterialPageRoute(
                  builder: (_) => LoRaConnSettingPage(session: widget.session),
                ),
              );
              if (!mounted || reload != true || !widget.session.client.isConnected) {
                return;
              }
              await load();
            },
          ),
        ),
        SettingsCard(
          child: SettingsNavRow(
            title: 'Application Settings',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => LoRaAppSettingPage(session: widget.session),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class ScannerTab extends StatefulWidget {
  const ScannerTab({super.key, required this.session});

  final Lw003DeviceSession session;

  @override
  State<ScannerTab> createState() => ScannerTabState();
}

class ScannerTabState extends State<ScannerTab> {
  static const _duplicateDataFilterOptions = ['No', 'MAC', 'MAC+Data Type', 'MAC+Raw Data'];
  static const _dataRetentionOptions = ['Current Cycle Priority', 'Next Cycle Priority'];
  static const _maxLengthOptions = ['Level 1', 'Level 2'];
  static const _advReportOnlyTips =
      '* If set to OFF, if no response packet is detected, the broadcast packet alone will not be considered to meet the filter conditions.(Only broadcast formats defined by MOKO are valid.)';
  static const _dataRetentionStrategyTips =
      '*Data retention strategy when the report interval isn\'t enough to upload all the data for the current reporting cycle';

  int _duplicateDataFilterIndex = 0;
  int _dataRetentionIndex = 0;
  int _maxLengthIndex = 0;
  bool _advReportOnly = false;

  Future<void> load({bool showOverlay = true}) async {
    await runWithBleLoading(
      context,
      () async {
        final api = widget.session.protocol;
        final results = await Future.wait([
          api.readDuplicateDataFilter(),
          api.readDataRetentionStrategy(),
          api.readReportDataMaxLength(),
          api.readAdvReportOnlyEnable(),
        ]);
        if (!mounted) return;
        setState(() {
          _duplicateDataFilterIndex =
              Lw003ParamHelpers.uint8(results[0].data).clamp(0, _duplicateDataFilterOptions.length - 1);
          _dataRetentionIndex =
              Lw003ParamHelpers.uint8(results[1].data).clamp(0, _dataRetentionOptions.length - 1);
          _maxLengthIndex =
              Lw003ParamHelpers.uint8(results[2].data).clamp(0, _maxLengthOptions.length - 1);
          _advReportOnly = Lw003ParamHelpers.uint8(results[3].data) == 1;
        });
      },
      showOverlay: showOverlay,
    );
  }

  Future<void> _saveScannerParams() async {
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final ok = (await Future.wait([
        api.writeDuplicateDataFilter([_duplicateDataFilterIndex]),
        api.writeDataRetentionStrategy([_dataRetentionIndex]),
        api.writeReportDataMaxLength([_maxLengthIndex]),
        api.writeAdvReportOnlyEnable([_advReportOnly ? 1 : 0]),
      ])).every((r) => r);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(ok ? 'Save Successfully！' : 'Save failed')),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(10),
      children: [
        SettingsCard(
          child: SettingsNavRow(
            title: 'Scan Report Strategies',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ScanReportStrategiesPage(session: widget.session),
              ),
            ),
          ),
        ),
        SettingsCard(
          child: SettingsNavRow(
            title: 'Bluetooth Filter Settings',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => BluetoothFilterSettingsPage(session: widget.session),
              ),
            ),
          ),
        ),
        SettingsCard(
          child: SettingsNavRow(
            title: 'Payload Contents Selection',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => PayloadContentSelectionPage(session: widget.session),
              ),
            ),
          ),
        ),
        SettingsCard(
          child: SettingsNavRow(
            title: 'Alarm Payload Settings',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => AlarmDataSettingsPage(session: widget.session),
              ),
            ),
          ),
        ),
        SettingsCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SettingsSwitchRow(
                label: 'Advertising Packet Report Only',
                value: _advReportOnly,
                onChanged: (value) async {
                  setState(() => _advReportOnly = value);
                  await _saveScannerParams();
                },
              ),
              const SettingsTipText(text: _advReportOnlyTips),
            ],
          ),
        ),
        SettingsCard(
          child: SettingsNavRow(
            title: 'Duplicate Data Filter',
            trailing: _duplicateDataFilterOptions[_duplicateDataFilterIndex],
            onTap: () async {
              final index = await showBottomPicker(
                context: context,
                options: _duplicateDataFilterOptions,
                selectedIndex: _duplicateDataFilterIndex,
              );
              if (index == null) return;
              setState(() => _duplicateDataFilterIndex = index);
              await _saveScannerParams();
            },
          ),
        ),
        SettingsCard(
          child: SettingsNavRow(
            title: 'Report Data Max Length',
            trailing: _maxLengthOptions[_maxLengthIndex],
            onTap: () async {
              final index = await showBottomPicker(
                context: context,
                options: _maxLengthOptions,
                selectedIndex: _maxLengthIndex,
              );
              if (index == null) return;
              setState(() => _maxLengthIndex = index);
              await _saveScannerParams();
            },
          ),
        ),
        SettingsCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SettingsNavRow(
                title: 'Data Retention Strategy',
                trailing: _dataRetentionOptions[_dataRetentionIndex],
                onTap: () async {
                  final index = await showBottomPicker(
                    context: context,
                    options: _dataRetentionOptions,
                    selectedIndex: _dataRetentionIndex,
                  );
                  if (index == null) return;
                  setState(() => _dataRetentionIndex = index);
                  await _saveScannerParams();
                },
              ),
              const SizedBox(height: 10),
              const SettingsTipText(text: _dataRetentionStrategyTips),
            ],
          ),
        ),
      ],
    );
  }
}
