import 'package:flutter/material.dart';

import '../../../../ble/lw003.dart';
import '../../../widgets/ble_loading_overlay.dart';
import '../../../widgets/device_detail/bottom_picker_dialog.dart';
import '../../../widgets/device_detail/settings_widgets.dart';
import 'scan_strategy_pages.dart';

class ScanReportStrategiesPage extends StatefulWidget {
  const ScanReportStrategiesPage({super.key, required this.session});

  final Lw003DeviceSession session;

  static const strategyLabels = [
    'No Scan & No report',
    'Timing Scan & Immediately Report',
    'Periodic scan & Immediately Report',
    'Scan Always On & Periodic Report',
    'Periodic Scan & Periodic Report',
    'Scan Always On & Timing Report',
    'Timing Scan & Timing Report',
    'Periodic Scan & Timing Report',
  ];

  @override
  State<ScanReportStrategiesPage> createState() => _ScanReportStrategiesPageState();
}

class _ScanReportStrategiesPageState extends State<ScanReportStrategiesPage> {
  int _strategyIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    await runWithBleLoading(context, () async {
      final result = await widget.session.protocol.readScanReportStrategies();
      if (!mounted) return;
      setState(() {
        _strategyIndex =
            Lw003ParamHelpers.uint8(result.data).clamp(0, ScanReportStrategiesPage.strategyLabels.length - 1);
      });
    });
  }

  Future<void> _pickStrategy() async {
    final index = await showBottomPicker(
      context: context,
      options: ScanReportStrategiesPage.strategyLabels,
      selectedIndex: _strategyIndex,
    );
    if (index == null || !mounted) return;
    await runWithBleLoading(context, () async {
      final ok = await widget.session.protocol.writeScanReportStrategies([index]);
      if (!mounted) return;
      if (ok) {
        setState(() => _strategyIndex = index);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Save Successfully！')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Opps！Save failed. Please check the input characters and try again.',
            ),
          ),
        );
      }
    });
  }

  void _openDetail(int strategyIndex) {
    final session = widget.session;
    Widget page;
    switch (strategyIndex) {
      case 1:
        page = TimingScanImmediatelyReportPage(session: session);
      case 2:
        page = PeriodicScanImmediatelyReportPage(session: session);
      case 3:
        page = ScanAlwaysPeriodicReportPage(session: session);
      case 4:
        page = PeriodicScanPeriodicReportPage(session: session);
      case 5:
        page = ScanAlwaysTimingReportPage(session: session);
      case 6:
        page = TimingScanTimingReportPage(session: session);
      case 7:
        page = PeriodicScanTimingReportPage(session: session);
      default:
        return;
    }
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'Scan Report Strategies',
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          SettingsCard(
            child: SettingsLabelRow(
              label: 'Strategies Selection',
              child: BlueValueButton(
                text: ScanReportStrategiesPage.strategyLabels[_strategyIndex],
                onTap: _pickStrategy,
              ),
            ),
          ),
          SettingsCard(
            child: Column(
              children: [
                for (var i = 1; i <= 7; i++) ...[
                  if (i > 1) const SettingsDivider(),
                  SettingsNavRow(
                    title: ScanReportStrategiesPage.strategyLabels[i],
                    onTap: () => _openDetail(i),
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
