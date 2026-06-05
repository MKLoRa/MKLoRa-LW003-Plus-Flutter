import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../../ble/lw003.dart';
import '../../../../../ui/widgets/ble_loading_overlay.dart';
import '../../../../../ui/widgets/device_detail/settings_widgets.dart';
import '../device_detail_utils.dart';
import 'message_type_settings_page.dart';
import 'multicast_group_page.dart';

class LoRaAppSettingPage extends StatefulWidget {
  const LoRaAppSettingPage({super.key, required this.session});
  final Lw003DeviceSession session;
  @override
  State<LoRaAppSettingPage> createState() => _LoRaAppSettingPageState();
}

class _LoRaAppSettingPageState extends State<LoRaAppSettingPage> {
  final _syncInterval = TextEditingController();
  final _networkCheck = TextEditingController();
  StreamSubscription<Lw003DisconnectEvent>? _disconnectSub;
  var _disconnectDialogShown = false;

  @override
  void initState() {
    super.initState();
    _disconnectSub = widget.session.client.disconnectEvents.listen(_onDisconnect);
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _disconnectSub?.cancel();
    _syncInterval.dispose();
    _networkCheck.dispose();
    super.dispose();
  }

  Future<void> _onDisconnect(Lw003DisconnectEvent event) async {
    if (_disconnectDialogShown || !mounted || event.type != 4) {
      return;
    }
    _disconnectDialogShown = true;
    _disconnectSub?.cancel();
    await showRebootDisconnectDialogAndPopToScan(
      context,
      widget.session,
      message: event.message,
    );
  }

  Future<void> _load() async {
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final sync = await api.readLoraTimeSyncInterval();
      final network = await api.readLoraNetworkCheckInterval();
      if (!mounted) return;
      _syncInterval.text = Lw003ParamHelpers.uint8(sync.data).toString();
      _networkCheck.text = Lw003ParamHelpers.uint8(network.data).toString();
    });
  }

  Future<void> _save() async {
    final syncStr = _syncInterval.text.trim();
    final networkStr = _networkCheck.text.trim();
    if (syncStr.isEmpty || networkStr.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Para error!')),
        );
      }
      return;
    }
    final sync = int.tryParse(syncStr);
    final network = int.tryParse(networkStr);
    if (sync == null || sync > 255 || network == null || network > 255) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Para error!')),
        );
      }
      return;
    }
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final ok = (await Future.wait([
        api.writeLoraTimeSyncInterval([sync]),
        api.writeLoraNetworkCheckInterval([network]),
      ])).every((r) => r);
      if (!ok) {
        if (mounted) {
          showProtocolResultToast(context, ok: false);
        }
        return;
      }
      if (mounted) {
        showProtocolResultToast(context, ok: true);
      }
      await api.writeRebootEmpty();
    });
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'Application Settings',
      showSave: true,
      onSave: _save,
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          SettingsCard(
            child: SettingsNavRow(
              title: 'Multicast Group',
              onTap: () => pushDetailPage(
                context,
                MulticastGroupPage(session: widget.session),
              ),
            ),
          ),
          SettingsCard(
            child: SettingsNavRow(
              title: 'Message Type Settings',
              onTap: () => pushDetailPage(
                context,
                MessageTypeSettingsPage(session: widget.session),
              ),
            ),
          ),
          SettingsCard(
            child: SettingsLabelRow(
              label: 'Time Sync Interval',
              child: SettingsTextField(
                controller: _syncInterval,
                hint: '0~255',
                maxLength: 3,
                suffix: 'H',
              ),
            ),
          ),
          SettingsCard(
            child: SettingsLabelRow(
              label: 'Network Interval',
              child: SettingsTextField(
                controller: _networkCheck,
                hint: '0~255',
                maxLength: 3,
                suffix: 'H',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
