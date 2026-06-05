import 'package:flutter/material.dart';

import '../../../../../ble/lw003_data_codec.dart';
import '../../../../../ui/widgets/device_detail/bottom_picker_dialog.dart';
import '../../../../../ui/widgets/device_detail/settings_widgets.dart';

class StrategyTimePointList extends StatefulWidget {
  const StrategyTimePointList({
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
  static const _minutes = ['00', '10', '20', '30', '40', '50'];

  @override
  State<StrategyTimePointList> createState() => _StrategyTimePointListState();
}

class _StrategyTimePointListState extends State<StrategyTimePointList> {
  late List<Lw003TimePoint> _points;

  @override
  void initState() {
    super.initState();
    _points = _copyPoints(widget.points);
  }

  @override
  void didUpdateWidget(StrategyTimePointList oldWidget) {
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
        SnackBar(content: Text('You can set up to ${widget.maxPoints} time points!')),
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
      options: StrategyTimePointList._hours,
      selectedIndex: _points[index].hour.clamp(0, 23),
    );
    if (picked == null) return;
    setState(() {
      _points[index].hour = picked;
      _notify();
    });
  }

  Future<void> _pickMinute(int index) async {
    final minuteIndex = (_points[index].minute ~/ 10).clamp(0, 5);
    final picked = await showBottomPicker(
      context: context,
      options: StrategyTimePointList._minutes,
      selectedIndex: minuteIndex,
    );
    if (picked == null) return;
    setState(() {
      _points[index].minute = picked * 10;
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
                  GestureDetector(
                    onTap: () => _pickHour(index),
                    child: BlueValueButton(
                      text: point.hour.toString().padLeft(2, '0'),
                      onTap: () => _pickHour(index),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 6),
                    child: Text(':', style: TextStyle(fontSize: 18)),
                  ),
                  GestureDetector(
                    onTap: () => _pickMinute(index),
                    child: BlueValueButton(
                      text: point.minute.toString().padLeft(2, '0'),
                      onTap: () => _pickMinute(index),
                    ),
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
