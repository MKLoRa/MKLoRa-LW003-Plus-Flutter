import 'package:flutter/material.dart';

import '../../../../ble/lw003_data_codec.dart';
import '../../../../ui/widgets/device_detail/bottom_picker_dialog.dart';
import '../../../../ui/widgets/device_detail/settings_widgets.dart';

/// Native `GpsFixTimingReportActivity` time point list (1-minute granularity).
class GpsFixTimePointList extends StatefulWidget {
  const GpsFixTimePointList({
    super.key,
    required this.points,
    required this.maxPoints,
    required this.onChanged,
  });

  final List<Lw003TimePoint> points;
  final int maxPoints;
  final ValueChanged<List<Lw003TimePoint>> onChanged;

  static const _hours = [
    '00', '01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11',
    '12', '13', '14', '15', '16', '17', '18', '19', '20', '21', '22', '23',
  ];

  @override
  State<GpsFixTimePointList> createState() => _GpsFixTimePointListState();
}

class _GpsFixTimePointListState extends State<GpsFixTimePointList> {
  late List<Lw003TimePoint> _points;

  @override
  void initState() {
    super.initState();
    _points = _copyPoints(widget.points);
  }

  @override
  void didUpdateWidget(GpsFixTimePointList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_samePoints(oldWidget.points, widget.points)) {
      setState(() => _points = _copyPoints(widget.points));
    }
  }

  static List<Lw003TimePoint> _copyPoints(List<Lw003TimePoint> source) {
    return source
        .map((p) => Lw003TimePoint(hour: p.hour, minute: p.minute, id: p.id))
        .toList();
  }

  static bool _samePoints(List<Lw003TimePoint> a, List<Lw003TimePoint> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].hour != b[i].hour || a[i].minute != b[i].minute) {
        return false;
      }
    }
    return true;
  }

  void _notify() => widget.onChanged(_copyPoints(_points));

  void _addPoint() {
    if (_points.length >= widget.maxPoints) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('You can set up to ${widget.maxPoints} time points!'),
        ),
      );
      return;
    }
    setState(() {
      _points.add(Lw003TimePoint(hour: 0, minute: 0));
      _notify();
    });
  }

  void _removeAt(int index) {
    setState(() => _points.removeAt(index));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _notify();
    });
  }

  Future<void> _pickHour(int index) async {
    final picked = await showBottomPicker(
      context: context,
      options: GpsFixTimePointList._hours,
      selectedIndex: _points[index].hour.clamp(0, 23),
    );
    if (picked == null) return;
    setState(() {
      _points[index].hour = picked;
      _notify();
    });
  }

  Future<void> _pickMinute(int index) async {
    final minuteOptions = [
      for (var i = 0; i < 60; i++) i.toString().padLeft(2, '0'),
    ];
    final picked = await showBottomPicker(
      context: context,
      options: minuteOptions,
      selectedIndex: _points[index].minute.clamp(0, 59),
    );
    if (picked == null) return;
    setState(() {
      _points[index].minute = picked;
      _notify();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ...List.generate(_points.length, (index) {
          final point = _points[index];
          return Dismissible(
            key: ValueKey(point.id),
            direction: DismissDirection.endToStart,
            onDismissed: (_) => _removeAt(index),
            background: Container(
              color: Colors.red.shade400,
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              child: const Icon(Icons.delete, color: Colors.white),
            ),
            child: SettingsCard(
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Time Point ${index + 1}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  BlueValueButton(
                    text: point.hour.toString().padLeft(2, '0'),
                    onTap: () => _pickHour(index),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 6),
                    child: Text(':', style: TextStyle(fontSize: 18)),
                  ),
                  BlueValueButton(
                    text: point.minute.toString().padLeft(2, '0'),
                    onTap: () => _pickMinute(index),
                  ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: _addPoint,
            icon: const Icon(Icons.add),
            label: const Text('ADD'),
          ),
        ),
      ],
    );
  }
}
