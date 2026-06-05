import 'package:flutter/material.dart';

import '../../../../ble/lw003_device_session.dart';
import '../../../../ble/lw003_param_helpers.dart';
import '../../../../ble/lw003_payload_content_config.dart';
import '../../../widgets/ble_loading_overlay.dart';
import '../../../widgets/device_detail/settings_widgets.dart';
import '../device_detail_utils.dart';

class PayloadBitmaskPage extends StatefulWidget {
  const PayloadBitmaskPage({
    super.key,
    required this.session,
    required this.definition,
  });

  final Lw003DeviceSession session;
  final Lw003PayloadContentDef definition;

  @override
  State<PayloadBitmaskPage> createState() => _PayloadBitmaskPageState();
}

class _PayloadBitmaskPageState extends State<PayloadBitmaskPage> {
  final _selected = <int>{};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  int get _flagValue {
    var value = 0;
    for (final mask in _selected) {
      value |= mask;
    }
    return value;
  }

  void _applyFlag(int flag) {
    _selected.clear();
    for (final item in widget.definition.checkboxes) {
      if ((flag & item.mask) == item.mask) {
        _selected.add(item.mask);
      }
    }
  }

  Future<void> _load() async {
    await runWithBleLoading(context, () async {
      final result = await widget.session.protocol.readParam(widget.definition.paramKey);
      if (!mounted) return;
      setState(() {
        _applyFlag(Lw003ParamHelpers.bytesToInt(result.data));
      });
    });
  }

  Future<void> _save() async {
    if (_flagValue > widget.definition.maxFlag) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid flag selection')),
      );
      return;
    }
    await runWithBleLoading(context, () async {
      final ok = await widget.session.protocol.writeParam(
        widget.definition.paramKey,
        Lw003ParamHelpers.flagBytes(_flagValue, widget.definition.flagByteLength),
      );
      if (mounted) await saveWithToast(context, () async => ok);
    });
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: widget.definition.title,
      showSave: true,
      onSave: _save,
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          SettingsCard(
            child: Column(
              children: [
                for (var i = 0; i < widget.definition.checkboxes.length; i++) ...[
                  if (i > 0) const SettingsDivider(),
                  SettingsSwitchRow(
                    label: widget.definition.checkboxes[i].label,
                    value: _selected.contains(widget.definition.checkboxes[i].mask),
                    onChanged: (v) {
                      setState(() {
                        final mask = widget.definition.checkboxes[i].mask;
                        if (v) {
                          _selected.add(mask);
                        } else {
                          _selected.remove(mask);
                        }
                      });
                    },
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
