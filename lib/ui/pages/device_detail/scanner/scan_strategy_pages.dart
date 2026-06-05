import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../ble/lw003.dart';
import '../../../widgets/ble_loading_overlay.dart';
import '../../../widgets/device_detail/settings_widgets.dart';
import '../device_detail_utils.dart';
import 'widgets/strategy_time_point_list.dart';

/// Bluetooth scan/report interval fields — native suffix `s`, maxLength 5.
SettingsTextField _scanStrategySecondsField(TextEditingController controller) {
  return SettingsTextField(
    controller: controller,
    hint: '3~65535',
    maxLength: 5,
    suffix: 's',
    width: 100,
  );
}

Future<void> _syncTimeAfterStrategySave(Lw003ProtocolApi api) async {
  for (var i = 0; i < 3; i++) {
    await Future<void>.delayed(const Duration(seconds: 150));
    await api.syncTime();
  }
}

mixin _StrategySaveMixin<T extends StatefulWidget> on State<T> {
  Lw003DeviceSession get strategySession;

  Future<bool> saveTasks(List<Future<bool>> tasks, {bool scheduleTimeSync = false}) async {
    final results = await Future.wait(tasks);
    final ok = results.every((r) => r);
    if (ok && scheduleTimeSync) {
      unawaited(_syncTimeAfterStrategySave(strategySession.protocol));
    }
    return ok;
  }
}

/// Timing Scan & Immediately Report — 0x0710, 0x0711
class TimingScanImmediatelyReportPage extends StatefulWidget {
  const TimingScanImmediatelyReportPage({super.key, required this.session});
  final Lw003DeviceSession session;
  @override
  State<TimingScanImmediatelyReportPage> createState() =>
      _TimingScanImmediatelyReportPageState();
}

class _TimingScanImmediatelyReportPageState extends State<TimingScanImmediatelyReportPage>
    with _StrategySaveMixin {
  @override
  Lw003DeviceSession get strategySession => widget.session;

  final _duration = TextEditingController();
  var _points = <Lw003TimePoint>[];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final results = await Future.wait([
        api.readParam(Lw003ParamKey.timingScanImmediatelyReportDuration),
        api.readParam(Lw003ParamKey.timingScanImmediatelyReportTimePoint),
      ]);
      if (!mounted) return;
      _duration.text = Lw003ParamHelpers.bytesToInt(results[0].data).toString();
      _points = Lw003DataCodec.decodeStrategyTimeSlots(results[1].data);
      setState(() {});
    });
  }

  Future<void> _save() async {
    final duration = int.tryParse(_duration.text.trim());
    if (duration == null || duration < 3 || duration > 65535) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Para error!')));
      return;
    }
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final ok = await saveTasks([
        api.writeParam(
          Lw003ParamKey.timingScanImmediatelyReportDuration,
          Lw003ParamHelpers.uint16Bytes(duration),
        ),
        api.writeParam(
          Lw003ParamKey.timingScanImmediatelyReportTimePoint,
          Lw003DataCodec.encodeStrategyTimeSlots(_points),
        ),
      ], scheduleTimeSync: true);
      if (mounted) await saveWithToast(context, () async => ok);
      if (ok && mounted) {
        final timePoint = await api.readParam(
          Lw003ParamKey.timingScanImmediatelyReportTimePoint,
        );
        setState(() => _points = Lw003DataCodec.decodeStrategyTimeSlots(timePoint.data));
      }
    });
  }

  @override
  void dispose() {
    _duration.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'Timing Scan & Immediately Report',
      showSave: true,
      onSave: _save,
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          SettingsCard(
            child: SettingsLabelRow(
              label: 'Bluetooth Scan Duration',
              child: _scanStrategySecondsField(_duration),
            ),
          ),
          StrategyTimePointList(
            points: _points,
            maxPoints: 48,
            onChanged: (p) => setState(() => _points = p),
          ),
        ],
      ),
    );
  }
}

/// Periodic scan & Immediately Report — 0x0718
class PeriodicScanImmediatelyReportPage extends StatefulWidget {
  const PeriodicScanImmediatelyReportPage({super.key, required this.session});
  final Lw003DeviceSession session;
  @override
  State<PeriodicScanImmediatelyReportPage> createState() =>
      _PeriodicScanImmediatelyReportPageState();
}

class _PeriodicScanImmediatelyReportPageState extends State<PeriodicScanImmediatelyReportPage> {
  final _duration = TextEditingController();
  final _interval = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    await runWithBleLoading(context, () async {
      final result = await widget.session.protocol.readParam(
        Lw003ParamKey.periodicScanImmediatelyReportParams,
      );
      if (!mounted || result.data.length < 4) return;
      _duration.text = Lw003ParamHelpers.uint16(result.data).toString();
      _interval.text = Lw003ParamHelpers.uint16(result.data, offset: 2).toString();
      setState(() {});
    });
  }

  Future<void> _save() async {
    final duration = int.tryParse(_duration.text.trim());
    final interval = int.tryParse(_interval.text.trim());
    if (duration == null ||
        interval == null ||
        duration < 3 ||
        duration > 65535 ||
        interval < 3 ||
        interval > 65535 ||
        interval < duration) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Para error!')));
      return;
    }
    await runWithBleLoading(context, () async {
      final ok = await widget.session.protocol.writeParam(
        Lw003ParamKey.periodicScanImmediatelyReportParams,
        [
          ...Lw003ParamHelpers.uint16Bytes(duration),
          ...Lw003ParamHelpers.uint16Bytes(interval),
        ],
      );
      if (mounted) await saveWithToast(context, () async => ok);
    });
  }

  @override
  void dispose() {
    _duration.dispose();
    _interval.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'Periodic scan & Immediately Report',
      showSave: true,
      onSave: _save,
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          SettingsCard(
            child: Column(
              children: [
                SettingsLabelRow(
                  label: 'Bluetooth Scan Duration',
                  child: _scanStrategySecondsField(_duration),
                ),
                const SettingsDivider(),
                SettingsLabelRow(
                  label: 'Bluetooth Scan Interval',
                  child: _scanStrategySecondsField(_interval),
                ),
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text(
                    '*The Bluetooth Scan Interval shouldn\'t be less than Bluetooth Scan Duration.',
                    style: TextStyle(fontSize: 12),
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

/// Scan Always On & Periodic Report — 0x0720
class ScanAlwaysPeriodicReportPage extends StatefulWidget {
  const ScanAlwaysPeriodicReportPage({super.key, required this.session});
  final Lw003DeviceSession session;
  @override
  State<ScanAlwaysPeriodicReportPage> createState() => _ScanAlwaysPeriodicReportPageState();
}

class _ScanAlwaysPeriodicReportPageState extends State<ScanAlwaysPeriodicReportPage> {
  final _interval = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    await runWithBleLoading(context, () async {
      final result =
          await widget.session.protocol.readParam(Lw003ParamKey.scanAlwaysPeriodicReportParams);
      if (!mounted) return;
      _interval.text = Lw003ParamHelpers.uint16(result.data).toString();
      setState(() {});
    });
  }

  Future<void> _save() async {
    final interval = int.tryParse(_interval.text.trim());
    if (interval == null || interval < 3 || interval > 65535) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Para error!')));
      return;
    }
    await runWithBleLoading(context, () async {
      final ok = await widget.session.protocol.writeParam(
        Lw003ParamKey.scanAlwaysPeriodicReportParams,
        Lw003ParamHelpers.uint16Bytes(interval),
      );
      if (mounted) await saveWithToast(context, () async => ok);
    });
  }

  @override
  void dispose() {
    _interval.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'Scan Always On & Periodic Report',
      showSave: true,
      onSave: _save,
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          SettingsCard(
            child: SettingsLabelRow(
              label: 'Report Interval',
              child: _scanStrategySecondsField(_interval),
            ),
          ),
        ],
      ),
    );
  }
}

/// Periodic Scan & Periodic Report — 0x0728
class PeriodicScanPeriodicReportPage extends StatefulWidget {
  const PeriodicScanPeriodicReportPage({super.key, required this.session});
  final Lw003DeviceSession session;
  @override
  State<PeriodicScanPeriodicReportPage> createState() =>
      _PeriodicScanPeriodicReportPageState();
}

class _PeriodicScanPeriodicReportPageState extends State<PeriodicScanPeriodicReportPage> {
  final _duration = TextEditingController();
  final _scanInterval = TextEditingController();
  final _reportInterval = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    await runWithBleLoading(context, () async {
      final result = await widget.session.protocol.readParam(
        Lw003ParamKey.periodicScanPeriodicReportParams,
      );
      if (!mounted || result.data.length < 6) return;
      _duration.text = Lw003ParamHelpers.uint16(result.data).toString();
      _scanInterval.text = Lw003ParamHelpers.uint16(result.data, offset: 2).toString();
      _reportInterval.text = Lw003ParamHelpers.uint16(result.data, offset: 4).toString();
      setState(() {});
    });
  }

  Future<void> _save() async {
    final duration = int.tryParse(_duration.text.trim());
    final scanInterval = int.tryParse(_scanInterval.text.trim());
    final reportInterval = int.tryParse(_reportInterval.text.trim());
    if (duration == null ||
        scanInterval == null ||
        reportInterval == null ||
        duration < 3 ||
        duration > 65535 ||
        scanInterval < duration ||
        reportInterval < scanInterval) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Para error!')));
      return;
    }
    await runWithBleLoading(context, () async {
      final ok = await widget.session.protocol.writeParam(
        Lw003ParamKey.periodicScanPeriodicReportParams,
        [
          ...Lw003ParamHelpers.uint16Bytes(duration),
          ...Lw003ParamHelpers.uint16Bytes(scanInterval),
          ...Lw003ParamHelpers.uint16Bytes(reportInterval),
        ],
      );
      if (mounted) await saveWithToast(context, () async => ok);
    });
  }

  @override
  void dispose() {
    _duration.dispose();
    _scanInterval.dispose();
    _reportInterval.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'Periodic Scan & Periodic Report',
      showSave: true,
      onSave: _save,
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          SettingsCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SettingsLabelRow(
                  label: 'Bluetooth Scan Duration',
                  child: _scanStrategySecondsField(_duration),
                ),
                const SettingsDivider(),
                SettingsLabelRow(
                  label: 'Bluetooth Scan Interval',
                  child: _scanStrategySecondsField(_scanInterval),
                ),
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text(
                    '*The Bluetooth Scan Interval shouldn\'t be less than Bluetooth Scan Duration.',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
                const SettingsDivider(),
                SettingsLabelRow(
                  label: 'Report Interval',
                  child: _scanStrategySecondsField(_reportInterval),
                ),
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text(
                    '*The Report Interval shouldn\'t be less than Bluetooth Scan Interval.',
                    style: TextStyle(fontSize: 12),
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

/// Scan Always On & Timing Report — 0x0730
class ScanAlwaysTimingReportPage extends StatefulWidget {
  const ScanAlwaysTimingReportPage({super.key, required this.session});
  final Lw003DeviceSession session;
  @override
  State<ScanAlwaysTimingReportPage> createState() => _ScanAlwaysTimingReportPageState();
}

class _ScanAlwaysTimingReportPageState extends State<ScanAlwaysTimingReportPage>
    with _StrategySaveMixin {
  @override
  Lw003DeviceSession get strategySession => widget.session;

  var _points = <Lw003TimePoint>[];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    await runWithBleLoading(context, () async {
      final result = await widget.session.protocol.readParam(
        Lw003ParamKey.scanAlwaysTimingReportTimePoint,
      );
      if (!mounted) return;
      _points = Lw003DataCodec.decodeStrategyTimeSlots(result.data);
      setState(() {});
    });
  }

  Future<void> _save() async {
    await runWithBleLoading(context, () async {
      final ok = await saveTasks([
        widget.session.protocol.writeParam(
          Lw003ParamKey.scanAlwaysTimingReportTimePoint,
          Lw003DataCodec.encodeStrategyTimeSlots(_points),
        ),
      ], scheduleTimeSync: true);
      if (mounted) await saveWithToast(context, () async => ok);
    });
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'Scan Always On & Timing Report',
      showSave: true,
      onSave: _save,
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          StrategyTimePointList(
            points: _points,
            maxPoints: 24,
            onChanged: (p) => setState(() => _points = p),
          ),
        ],
      ),
    );
  }
}

/// Timing Scan & Timing Report — 0x0738, 0x0739, 0x073A
class TimingScanTimingReportPage extends StatefulWidget {
  const TimingScanTimingReportPage({super.key, required this.session});
  final Lw003DeviceSession session;
  @override
  State<TimingScanTimingReportPage> createState() => _TimingScanTimingReportPageState();
}

class _TimingScanTimingReportPageState extends State<TimingScanTimingReportPage>
    with _StrategySaveMixin {
  @override
  Lw003DeviceSession get strategySession => widget.session;

  final _duration = TextEditingController();
  var _scanPoints = <Lw003TimePoint>[];
  var _reportPoints = <Lw003TimePoint>[];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final results = await Future.wait([
        api.readParam(Lw003ParamKey.timingScanTimingReportParams),
        api.readParam(Lw003ParamKey.timingScanTimingReportScanTimePoint),
        api.readParam(Lw003ParamKey.timingScanTimingReportReportTimePoint),
      ]);
      if (!mounted) return;
      _duration.text = Lw003ParamHelpers.uint16(results[0].data).toString();
      _scanPoints = Lw003DataCodec.decodeStrategyTimeSlots(results[1].data);
      _reportPoints = Lw003DataCodec.decodeStrategyTimeSlots(results[2].data);
      setState(() {});
    });
  }

  Future<void> _save() async {
    final duration = int.tryParse(_duration.text.trim());
    if (duration == null || duration < 3 || duration > 65535) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Para error!')));
      return;
    }
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final ok = await saveTasks([
        api.writeParam(
          Lw003ParamKey.timingScanTimingReportParams,
          Lw003ParamHelpers.uint16Bytes(duration),
        ),
        api.writeParam(
          Lw003ParamKey.timingScanTimingReportScanTimePoint,
          Lw003DataCodec.encodeStrategyTimeSlots(_scanPoints),
        ),
        api.writeParam(
          Lw003ParamKey.timingScanTimingReportReportTimePoint,
          Lw003DataCodec.encodeStrategyTimeSlots(_reportPoints),
        ),
      ], scheduleTimeSync: true);
      if (mounted) await saveWithToast(context, () async => ok);
    });
  }

  @override
  void dispose() {
    _duration.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'Timing Scan & Timing Report',
      showSave: true,
      onSave: _save,
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          SettingsCard(
            child: SettingsLabelRow(
              label: 'Bluetooth Scan Duration',
              child: _scanStrategySecondsField(_duration),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(4, 12, 4, 4),
            child: Text('Scan Time Point', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
          StrategyTimePointList(
            points: _scanPoints,
            maxPoints: 48,
            onChanged: (p) => setState(() => _scanPoints = p),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(4, 12, 4, 4),
            child: Text('Report Time Point', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
          StrategyTimePointList(
            points: _reportPoints,
            maxPoints: 24,
            onChanged: (p) => setState(() => _reportPoints = p),
          ),
        ],
      ),
    );
  }
}

/// Periodic Scan & Timing Report — 0x0740, 0x0741
class PeriodicScanTimingReportPage extends StatefulWidget {
  const PeriodicScanTimingReportPage({super.key, required this.session});
  final Lw003DeviceSession session;
  @override
  State<PeriodicScanTimingReportPage> createState() => _PeriodicScanTimingReportPageState();
}

class _PeriodicScanTimingReportPageState extends State<PeriodicScanTimingReportPage>
    with _StrategySaveMixin {
  @override
  Lw003DeviceSession get strategySession => widget.session;

  final _duration = TextEditingController();
  final _interval = TextEditingController();
  var _reportPoints = <Lw003TimePoint>[];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final results = await Future.wait([
        api.readParam(Lw003ParamKey.periodicScanTimingReportParams),
        api.readParam(Lw003ParamKey.periodicScanTimingReportReportTimePoint),
      ]);
      if (!mounted) return;
      if (results[0].data.length >= 4) {
        _duration.text = Lw003ParamHelpers.uint16(results[0].data).toString();
        _interval.text = Lw003ParamHelpers.uint16(results[0].data, offset: 2).toString();
      }
      _reportPoints = Lw003DataCodec.decodeStrategyTimeSlots(results[1].data);
      setState(() {});
    });
  }

  Future<void> _save() async {
    final duration = int.tryParse(_duration.text.trim());
    final interval = int.tryParse(_interval.text.trim());
    if (duration == null ||
        interval == null ||
        duration < 3 ||
        duration > 65535 ||
        interval < duration) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Para error!')));
      return;
    }
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final ok = await saveTasks([
        api.writeParam(
          Lw003ParamKey.periodicScanTimingReportParams,
          [
            ...Lw003ParamHelpers.uint16Bytes(duration),
            ...Lw003ParamHelpers.uint16Bytes(interval),
          ],
        ),
        api.writeParam(
          Lw003ParamKey.periodicScanTimingReportReportTimePoint,
          Lw003DataCodec.encodeStrategyTimeSlots(_reportPoints),
        ),
      ], scheduleTimeSync: true);
      if (mounted) await saveWithToast(context, () async => ok);
    });
  }

  @override
  void dispose() {
    _duration.dispose();
    _interval.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'Periodic Scan & Timing Report',
      showSave: true,
      onSave: _save,
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          SettingsCard(
            child: Column(
              children: [
                SettingsLabelRow(
                  label: 'Bluetooth Scan Duration',
                  child: _scanStrategySecondsField(_duration),
                ),
                const SettingsDivider(),
                SettingsLabelRow(
                  label: 'Bluetooth Scan Interval',
                  child: _scanStrategySecondsField(_interval),
                ),
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text(
                    '*The Bluetooth Scan Interval shouldn\'t be less than Bluetooth Scan Duration.',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          StrategyTimePointList(
            points: _reportPoints,
            maxPoints: 24,
            onChanged: (p) => setState(() => _reportPoints = p),
          ),
        ],
      ),
    );
  }
}
