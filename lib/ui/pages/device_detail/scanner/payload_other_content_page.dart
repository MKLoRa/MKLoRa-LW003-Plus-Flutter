import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../ble/lw003_device_session.dart';
import '../../../../ble/lw003_param_helpers.dart';
import '../../../../ble/lw003_param_key.dart';
import '../../../widgets/ble_loading_overlay.dart';
import '../../../widgets/device_detail/settings_widgets.dart';
import '../device_detail_utils.dart';

class PayloadDataBlock {
  PayloadDataBlock({this.dataType = '', this.start = 1, this.end = 1, int? id})
      : id = id ?? ++_nextId;

  static int _nextId = 0;

  final int id;
  String dataType;
  int start;
  int end;

  /// Native: 3 bytes = hex(type) + hex(start) + hex(end), each 2 chars.
  static PayloadDataBlock decodeBytes(List<int> chunk) {
    final hex = Lw003ParamHelpers.bytesToHex(chunk);
    if (hex.length < 6) {
      return PayloadDataBlock();
    }
    final typeHex = hex.substring(0, 2);
    return PayloadDataBlock(
      dataType: typeHex == '00' ? '' : typeHex,
      start: int.parse(hex.substring(2, 4), radix: 16),
      end: int.parse(hex.substring(4, 6), radix: 16),
    );
  }

  List<int> encodeBytes() {
    final typeText = dataType.trim();
    final type = typeText.isEmpty ? 0 : int.parse(typeText, radix: 16);
    final hex =
        '${type.toRadixString(16).padLeft(2, '0')}'
        '${start.toRadixString(16).padLeft(2, '0')}'
        '${end.toRadixString(16).padLeft(2, '0')}';
    return Lw003ParamHelpers.hexToBytes(hex);
  }
}

class _DataBlockEditor extends StatefulWidget {
  const _DataBlockEditor({
    super.key,
    required this.index,
    required this.block,
    required this.onChanged,
    required this.onDelete,
  });

  final int index;
  final PayloadDataBlock block;
  final VoidCallback onChanged;
  final VoidCallback onDelete;

  @override
  State<_DataBlockEditor> createState() => _DataBlockEditorState();
}

class _DataBlockEditorState extends State<_DataBlockEditor> {
  late final TextEditingController _type;
  late final TextEditingController _start;
  late final TextEditingController _end;

  @override
  void initState() {
    super.initState();
    _type = TextEditingController(text: widget.block.dataType);
    _start = TextEditingController(text: '${widget.block.start}');
    _end = TextEditingController(text: '${widget.block.end}');
  }

  @override
  void didUpdateWidget(_DataBlockEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.block.id != widget.block.id ||
        oldWidget.block.dataType != widget.block.dataType ||
        oldWidget.block.start != widget.block.start ||
        oldWidget.block.end != widget.block.end) {
      _syncControllersFromBlock();
    }
  }

  void _syncControllersFromBlock() {
    _type.text = widget.block.dataType;
    _start.text = '${widget.block.start}';
    _end.text = '${widget.block.end}';
  }

  @override
  void dispose() {
    _type.dispose();
    _start.dispose();
    _end.dispose();
    super.dispose();
  }

  void _sync() {
    widget.block.dataType = _type.text.toUpperCase();
    widget.block.start = int.tryParse(_start.text.trim()) ?? widget.block.start;
    widget.block.end = int.tryParse(_end.text.trim()) ?? widget.block.end;
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Data block ${widget.index + 1}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: widget.onDelete,
              ),
            ],
          ),
          Row(
            children: [
              const Text('Data Type'),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _type,
                  onChanged: (_) => _sync(),
                  maxLength: 2,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9A-Fa-f]')),
                  ],
                  decoration: const InputDecoration(hintText: 'hex', isDense: true),
                ),
              ),
            ],
          ),
          Row(
            children: [
              const Text('Start'),
              const SizedBox(width: 8),
              SizedBox(
                width: 60,
                child: TextField(
                  controller: _start,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => _sync(),
                  decoration: const InputDecoration(isDense: true),
                ),
              ),
              const SizedBox(width: 16),
              const Text('End'),
              const SizedBox(width: 8),
              SizedBox(
                width: 60,
                child: TextField(
                  controller: _end,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => _sync(),
                  decoration: const InputDecoration(isDense: true),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class PayloadOtherContentPage extends StatefulWidget {
  const PayloadOtherContentPage({super.key, required this.session});

  final Lw003DeviceSession session;

  @override
  State<PayloadOtherContentPage> createState() => _PayloadOtherContentPageState();
}

class _PayloadOtherContentPageState extends State<PayloadOtherContentPage> {
  final _selected = <int>{};
  final _blocks = <PayloadDataBlock>[];

  static const _flagItems = [
    ('MAC Address', 0x01),
    ('RSSI', 0x02),
    ('Timestamp', 0x04),
    ('Raw data - Advertising', 0x08),
    ('Raw data - Response', 0x10),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  int get _flagValue {
    var v = 0;
    for (final m in _selected) {
      v |= m;
    }
    return v;
  }

  Future<void> _load() async {
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final results = await Future.wait([
        api.readParam(Lw003ParamKey.payloadOtherContent),
        api.readParam(Lw003ParamKey.payloadOtherDataBlock),
      ]);
      if (!mounted) return;
      final flag = Lw003ParamHelpers.bytesToInt(results[0].data);
      _selected.clear();
      for (final item in _flagItems) {
        if ((flag & item.$2) == item.$2) {
          _selected.add(item.$2);
        }
      }
      _blocks
        ..clear()
        ..addAll(
          List.generate(
            results[1].data.length ~/ 3,
            (i) => PayloadDataBlock.decodeBytes(
              results[1].data.sublist(i * 3, i * 3 + 3),
            ),
          ),
        );
      setState(() {});
    });
  }

  bool _validate() {
    for (final block in _blocks) {
      final typeText = block.dataType.trim();
      if (typeText.isNotEmpty) {
        if (typeText.length != 2 || int.tryParse(typeText, radix: 16) == null) {
          return false;
        }
      }
      if (block.start < 1 || block.start > 29 || block.end < 1 || block.end > 29) {
        return false;
      }
      if (block.end < block.start) {
        return false;
      }
    }
    return true;
  }

  List<int> _encodeBlocks() {
    final bytes = <int>[];
    for (final block in _blocks) {
      bytes.addAll(block.encodeBytes());
    }
    return bytes;
  }

  Future<void> _save() async {
    if (!_validate()) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Para error!')));
      return;
    }
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final ok = (await Future.wait([
        api.writeParam(Lw003ParamKey.payloadOtherContent, [_flagValue & 0x1F]),
        api.writeParam(Lw003ParamKey.payloadOtherDataBlock, _encodeBlocks()),
      ])).every((r) => r);
      if (mounted) await saveWithToast(context, () async => ok);
      if (ok && mounted) await _load();
    });
  }

  void _addBlock() {
    if (_blocks.length >= 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You can set up to 10 data blocks!')),
      );
      return;
    }
    setState(() => _blocks.add(PayloadDataBlock()));
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'Unknown Content',
      showSave: true,
      onSave: _save,
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          SettingsCard(
            child: Column(
              children: [
                for (var i = 0; i < _flagItems.length; i++) ...[
                  if (i > 0) const SettingsDivider(),
                  SettingsSwitchRow(
                    label: _flagItems[i].$1,
                    value: _selected.contains(_flagItems[i].$2),
                    onChanged: (v) {
                      setState(() {
                        if (v) {
                          _selected.add(_flagItems[i].$2);
                        } else {
                          _selected.remove(_flagItems[i].$2);
                        }
                      });
                    },
                  ),
                ],
              ],
            ),
          ),
          SettingsCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Data Block',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                ),
                const SizedBox(height: 8),
                ...List.generate(_blocks.length, (index) {
                  return _DataBlockEditor(
                    key: ValueKey(_blocks[index].id),
                    index: index,
                    block: _blocks[index],
                    onChanged: () {},
                    onDelete: () => setState(() => _blocks.removeAt(index)),
                  );
                }),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: _addBlock,
                    icon: const Icon(Icons.add),
                    label: const Text('ADD'),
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
