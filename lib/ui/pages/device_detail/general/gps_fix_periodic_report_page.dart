import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../ble/lw003.dart';
import '../../../../ui/widgets/ble_loading_overlay.dart';
import '../../../../ui/widgets/device_detail/settings_widgets.dart';
import '../device_detail_utils.dart';

/// Native `GpsFixPeriodicReportActivity`.
class GpsFixPeriodicReportPage extends StatefulWidget {
  const GpsFixPeriodicReportPage({super.key, required this.session});

  final Lw003DeviceSession session;

  @override
  State<GpsFixPeriodicReportPage> createState() => _GpsFixPeriodicReportPageState();
}

class _GpsFixPeriodicReportPageState extends State<GpsFixPeriodicReportPage> {
  final _intervalController = TextEditingController();
  StreamSubscription<Lw003DisconnectEvent>? _disconnectSub;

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
    _intervalController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    await runWithBleLoading(context, () async {
      final result = await widget.session.protocol.readPeriodicModeReportInterval();
      if (!mounted) return;
      setState(() {
        _intervalController.text =
            Lw003ParamHelpers.bytesToInt(result.data).toString();
      });
    });
  }

  bool _isValid() {
    final text = _intervalController.text.trim();
    if (text.isEmpty) return false;
    final interval = int.tryParse(text);
    if (interval == null || interval < 30 || interval > 86400) return false;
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
      final interval = int.parse(_intervalController.text.trim());
      final ok = await widget.session.protocol.writePeriodicModeReportInterval(interval);
      if (mounted) {
        showProtocolResultToast(context, ok: ok);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'Periodic Report Settings',
      showSave: true,
      onSave: _save,
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          SettingsCard(
            child: SettingsLabelRow(
              label: 'Report Interval',
              child: SettingsTextField(
                controller: _intervalController,
                hint: '30~86400',
                maxLength: 5,
                width: 120,
                suffix: 's',
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
