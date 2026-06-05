import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../ble/lw003.dart';
import '../../../../ui/theme/device_detail_theme.dart';
import '../../../../ui/widgets/common_confirm_dialog.dart';
import '../../../../ui/widgets/device_detail/settings_widgets.dart';
import '../../../../viewmodels/ble_scan_view_model.dart';

class _LogEntry {
  _LogEntry({required this.name, required this.filePath});

  final String name;
  final String filePath;
  bool selected = false;
}

/// Native `LogDataActivity` — sync debugger logs over CHAR_LOG (0xAA04).
class LogDataPage extends StatefulWidget {
  const LogDataPage({super.key, required this.session, required this.deviceMac});

  final Lw003DeviceSession session;
  final String deviceMac;

  @override
  State<LogDataPage> createState() => _LogDataPageState();
}

class _LogDataPageState extends State<LogDataPage> {
  static const _maxLogFiles = 10;

  final _entries = <_LogEntry>[];
  final _buffer = StringBuffer();
  StreamSubscription<String>? _logSub;
  StreamSubscription<Lw003DisconnectEvent>? _disconnectSub;

  var _loading = true;
  var _syncing = false;
  var _syncEnabled = true;
  var _disconnectedDuringSync = false;
  var _popAfterStop = false;
  String? _syncTimeLabel;

  int get _selectedCount => _entries.where((e) => e.selected).length;

  @override
  void initState() {
    super.initState();
    _disconnectSub = widget.session.client.disconnectEvents.listen(_onDisconnect);
    _loadFiles();
  }

  void _onDisconnect(Lw003DisconnectEvent event) {
    if (!_syncing || !mounted) return;
    setState(() {
      _disconnectedDuringSync = true;
      _syncEnabled = false;
    });
    unawaited(_stopSync());
  }

  Future<void> _loadFiles() async {
    final dir = await Lw003LogPaths.debuggerLogDir(widget.deviceMac);
    final files = <File>[];
    await for (final entity in dir.list()) {
      if (entity is File && entity.path.toLowerCase().endsWith('.txt')) {
        files.add(entity);
      }
    }
    files.sort((a, b) => a.lastModifiedSync().compareTo(b.lastModifiedSync()));
    if (!mounted) return;
    setState(() {
      _entries
        ..clear()
        ..addAll(
          files.map(
            (f) => _LogEntry(
              name: _displayName(f),
              filePath: f.path,
            ),
          ),
        );
      _loading = false;
    });
  }

  String _displayName(File file) {
    final base = file.uri.pathSegments.last;
    return base.endsWith('.txt') ? base.substring(0, base.length - 4) : base;
  }

  String _newSyncFileName() {
    final now = DateTime.now();
    final two = (int n) => n.toString().padLeft(2, '0');
    return '${now.year}-${two(now.month)}-${two(now.day)} '
        '${two(now.hour)}-${two(now.minute)}-${two(now.second)}';
  }

  Future<void> _toggleSync() async {
    if (!_syncEnabled) return;
    if (_syncing) {
      await _stopSync();
      return;
    }
    if (_entries.length >= _maxLogFiles) {
      await showCommonConfirmDialog(
        context: context,
        title: 'Tips',
        message:
            'Up to 10 log files can be stored, please delete the useless logs first！',
        confirmText: 'OK',
        actionColor: BleScanViewModel.titleBarColor,
        barrierDismissible: false,
        showCancel: false,
      );
      return;
    }
    if (!widget.session.client.isConnected) {
      setState(() => _syncEnabled = false);
      return;
    }
    try {
      await widget.session.client.enableLogNotify();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e')),
        );
      }
      return;
    }
    _buffer.clear();
    _syncTimeLabel = _newSyncFileName();
    _logSub = widget.session.client.logNotifyEvents.listen((chunk) {
      _buffer.write(chunk);
    });
    setState(() => _syncing = true);
  }

  Future<void> _stopSync({bool popOnFinish = false}) async {
    if (!_syncing) {
      if (popOnFinish && mounted) Navigator.of(context).pop();
      return;
    }
    _popAfterStop = popOnFinish;
    setState(() => _syncing = false);
    await _logSub?.cancel();
    _logSub = null;
    try {
      await widget.session.client.disableLogNotify();
    } catch (_) {}

    if (_buffer.isEmpty) {
      if (!mounted) return;
      await showCommonConfirmDialog(
        context: context,
        title: 'Tips',
        message: 'No debug logs are sent during this process！',
        confirmText: 'OK',
        actionColor: BleScanViewModel.titleBarColor,
        barrierDismissible: false,
        showCancel: false,
      );
      if (!mounted) return;
      if (_popAfterStop || _disconnectedDuringSync) {
        Navigator.of(context).pop(_disconnectedDuringSync);
      }
      return;
    }

    final dir = await Lw003LogPaths.debuggerLogDir(widget.deviceMac);
    final label = _syncTimeLabel ?? _newSyncFileName();
    final file = File('${dir.path}/$label.txt');
    await file.writeAsString(_buffer.toString());
    if (!mounted) return;
    setState(() {
      _entries.add(_LogEntry(name: label, filePath: file.path));
    });
    if (_popAfterStop && mounted) {
      Navigator.of(context).pop(_disconnectedDuringSync);
    }
  }

  Future<void> _deleteSelected() async {
    if (_selectedCount == 0) return;
    final ok = await showCommonConfirmDialog(
      context: context,
      title: 'Warning!',
      message: 'Are you sure to empty the saved debugger log?',
      actionColor: BleScanViewModel.titleBarColor,
    );
    if (!ok || !mounted) return;
    final toRemove = _entries.where((e) => e.selected).toList();
    for (final entry in toRemove) {
      final file = File(entry.filePath);
      if (await file.exists()) {
        await file.delete();
      }
      _entries.remove(entry);
    }
    setState(() {});
  }

  Future<void> _export() async {
    final files = _entries.where((e) => e.selected).map((e) => XFile(e.filePath)).toList();
    if (files.isEmpty) return;
    await SharePlus.instance.share(
      ShareParams(files: files, subject: 'Debugger Log'),
    );
  }

  Future<bool> _handleBack() async {
    if (_syncing) {
      await _stopSync(popOnFinish: true);
      return false;
    }
    return true;
  }

  @override
  void dispose() {
    _logSub?.cancel();
    _disconnectSub?.cancel();
    if (widget.session.client.isLogNotifyEnabled) {
      unawaited(widget.session.client.disableLogNotify());
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_syncing,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        await _handleBack();
      },
      child: DetailScaffold(
        title: 'Debugger Mode',
        onBack: () async {
          if (await _handleBack() && mounted) {
            Navigator.of(context).pop(_disconnectedDuringSync);
          }
        },
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  SizedBox(
                    height: 44,
                    child: ElevatedButton(
                      onPressed: _syncEnabled ? _toggleSync : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: DeviceDetailTheme.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: Text(_syncing ? 'Stop' : 'Start'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (_syncing)
                    const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  const Spacer(),
                  _ActionButton(
                    label: 'Delete',
                    icon: Icons.delete_outline,
                    enabled: _selectedCount > 0,
                    onTap: _deleteSelected,
                  ),
                  const SizedBox(width: 16),
                  _ActionButton(
                    label: 'Export',
                    icon: Icons.upload_outlined,
                    enabled: _selectedCount > 0,
                    onTap: _export,
                  ),
                ],
              ),
            ),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _entries.isEmpty
                      ? const SizedBox()
                      : ListView(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          children: [
                            SettingsCard(
                              child: Column(
                                children: [
                                  for (var i = 0; i < _entries.length; i++) ...[
                                    if (i > 0) const SettingsDivider(),
                                    _LogListTile(
                                      entry: _entries[i],
                                      onTap: () => setState(
                                        () => _entries[i].selected = !_entries[i].selected,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LogListTile extends StatelessWidget {
  const _LogListTile({required this.entry, required this.onTap});

  final _LogEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Icon(
              entry.selected ? Icons.check_circle : Icons.radio_button_unchecked,
              color: entry.selected ? DeviceDetailTheme.primary : Colors.grey,
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Text(
                entry.name,
                style: const TextStyle(
                  fontSize: 15,
                  color: DeviceDetailTheme.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = enabled ? DeviceDetailTheme.textPrimary : Colors.grey;
    return InkWell(
      onTap: enabled ? onTap : null,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(fontSize: 15, color: color)),
        ],
      ),
    );
  }
}
