import 'package:flutter/material.dart';

/// Native `SystemInfoActivity.isTriggerValid()` — 3 taps within 500ms intervals.
class TripleTapDetector extends StatefulWidget {
  const TripleTapDetector({
    super.key,
    required this.onTriggered,
    required this.child,
    this.maxInterval = const Duration(milliseconds: 500),
  });

  final VoidCallback onTriggered;
  final Widget child;
  final Duration maxInterval;

  @override
  State<TripleTapDetector> createState() => _TripleTapDetectorState();
}

class _TripleTapDetectorState extends State<TripleTapDetector> {
  var _triggerSum = 0;
  int _lastTapMs = 0;

  void _onTap() {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (now - _lastTapMs > widget.maxInterval.inMilliseconds) {
      _triggerSum = 0;
      _lastTapMs = now;
      return;
    }
    _triggerSum++;
    _lastTapMs = now;
    if (_triggerSum == 2) {
      _triggerSum = 0;
      widget.onTriggered();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _onTap,
      child: widget.child,
    );
  }
}
