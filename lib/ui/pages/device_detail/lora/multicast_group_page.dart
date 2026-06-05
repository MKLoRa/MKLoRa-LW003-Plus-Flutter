import 'package:flutter/material.dart';

import '../../../../ble/lw003.dart';
import '../../../widgets/ble_loading_overlay.dart';
import '../../../widgets/device_detail/settings_widgets.dart';
import '../device_detail_utils.dart';

class MulticastGroupPage extends StatefulWidget {
  const MulticastGroupPage({super.key, required this.session});

  final Lw003DeviceSession session;

  @override
  State<MulticastGroupPage> createState() => _MulticastGroupPageState();
}

class _MulticastGroupPageState extends State<MulticastGroupPage> {
  var _enabled = false;
  final _addr = TextEditingController();
  final _appSkey = TextEditingController();
  final _nwkSkey = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final results = await Future.wait([
        api.readMulticastGroupEnable(),
        api.readMulticastGroupAddr(),
        api.readMulticastAppSkey(),
        api.readMulticastNwkSkey(),
      ]);
      if (!mounted) return;
      setState(() {
        _enabled = Lw003ParamHelpers.uint8(results[0].data) == 1;
        _addr.text = Lw003ParamHelpers.bytesToHex(results[1].data);
        _appSkey.text = Lw003ParamHelpers.bytesToHex(results[2].data);
        _nwkSkey.text = Lw003ParamHelpers.bytesToHex(results[3].data);
      });
    });
  }

  bool _isValid() {
    if (!_enabled) return true;
    return _addr.text.length == 8 &&
        _appSkey.text.length == 32 &&
        _nwkSkey.text.length == 32;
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
      final api = widget.session.protocol;
      final List<Future<bool>> writes;
      if (_enabled) {
        writes = [
          api.writeMulticastGroupAddr(Lw003ParamHelpers.hexToBytes(_addr.text)),
          api.writeMulticastAppSkey(Lw003ParamHelpers.hexToBytes(_appSkey.text)),
          api.writeMulticastNwkSkey(Lw003ParamHelpers.hexToBytes(_nwkSkey.text)),
          api.writeMulticastGroupEnable([1]),
        ];
      } else {
        writes = [api.writeMulticastGroupEnable([0])];
      }
      final ok = (await Future.wait(writes)).every((r) => r);
      if (mounted) await saveWithToast(context, () async => ok);
    });
  }

  @override
  void dispose() {
    _addr.dispose();
    _appSkey.dispose();
    _nwkSkey.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'Multicast Group',
      showSave: true,
      onSave: _save,
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          SettingsCard(
            child: SettingsSwitchRow(
              label: 'Multicast Group',
              value: _enabled,
              onChanged: (v) => setState(() => _enabled = v),
            ),
          ),
          if (_enabled)
            SettingsCard(
              child: Column(
                children: [
                  SettingsLabelRow(
                    label: 'McAddr',
                    child: Expanded(
                      child: SettingsHexField(
                        controller: _addr,
                        hint: '4 Bytes',
                        maxLength: 8,
                      ),
                    ),
                  ),
                  const SettingsDivider(),
                  SettingsLabelRow(
                    label: 'McAppSkey',
                    child: Expanded(
                      child: SettingsHexField(
                        controller: _appSkey,
                        hint: '16 Bytes',
                        maxLength: 32,
                      ),
                    ),
                  ),
                  const SettingsDivider(),
                  SettingsLabelRow(
                    label: 'McNwkSkey',
                    child: Expanded(
                      child: SettingsHexField(
                        controller: _nwkSkey,
                        hint: '16 Bytes',
                        maxLength: 32,
                      ),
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
