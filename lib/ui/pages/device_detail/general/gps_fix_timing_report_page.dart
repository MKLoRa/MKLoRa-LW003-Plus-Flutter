import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../ble/lw003.dart';
import '../../../../ui/widgets/ble_loading_overlay.dart';
import '../../../../ui/widgets/device_detail/settings_widgets.dart';
import '../device_detail_utils.dart';
import 'gps_fix_time_point_list.dart';

/// Native `GpsFixTimingReportActivity`.
class GpsFixTimingReportPage extends StatefulWidget {
  const GpsFixTimingReportPage({super.key, required this.session});

  final Lw003DeviceSession session;

  @override
  State<GpsFixTimingReportPage> createState() => _GpsFixTimingReportPageState();
}

class _GpsFixTimingReportPageState extends State<GpsFixTimingReportPage> {
  StreamSubscription<Lw003DisconnectEvent>? _disconnectSub;
  var _points = <Lw003TimePoint>[];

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
    super.dispose();
  }

  Future<void> _load() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    await runWithBleLoading(context, () async {
      final result = await widget.session.protocol.readTimeModeReportTimePoint();
      if (!mounted) return;
      setState(() {
        _points = Lw003DataCodec.decodeTimePoints(result.data);
      });
    });
  }

  Future<void> _save() async {
    await runWithBleLoading(context, () async {
      final data = Lw003DataCodec.encodeGpsFixTimePoints(_points);
      final ok = await widget.session.protocol.writeTimeModeReportTimePoint(data);
      if (mounted) {
        showProtocolResultToast(context, ok: ok);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'Timing Report Settings',
      showSave: true,
      onSave: _save,
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          GpsFixTimePointList(
            points: _points,
            maxPoints: 10,
            onChanged: (points) => setState(() => _points = points),
          ),
        ],
      ),
    );
  }
}
