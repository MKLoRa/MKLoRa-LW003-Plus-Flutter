import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../../../ble/lw003.dart';
import '../../../../ble/lw003_decoder_export.dart';
import '../../../../dfu/lw003_dfu_coordinator.dart';
import '../../../../dfu/lw003_dfu_service.dart';
import '../../../../dfu/lw003_dfu_utils.dart';
import '../../../../ui/theme/device_detail_theme.dart';
import '../../../../ui/widgets/ble_loading_overlay.dart';
import '../../../../ui/widgets/common_confirm_dialog.dart';
import '../../../../ui/widgets/device_detail/settings_widgets.dart';
import '../../../../ui/widgets/dfu_progress_dialog.dart';
import '../../../../ui/utils/lw003_email_share.dart';
import '../../../../viewmodels/ble_scan_view_model.dart';
import '../../../../ui/widgets/triple_tap_detector.dart';
import 'battery_consume_page.dart';
import 'log_data_page.dart';
import 'self_test_page.dart';

enum SystemInfoDfuResult {
  success,
  failed,
}

class SystemInfoPage extends StatefulWidget {
  const SystemInfoPage({super.key, required this.session});

  final Lw003DeviceSession session;

  @override
  State<SystemInfoPage> createState() => _SystemInfoPageState();
}

class _SystemInfoPageState extends State<SystemInfoPage> {
  String _software = '-';
  String _firmware = '-';
  String _hardware = '-';
  String _manufacturer = '-';
  String _productModel = '-';
  String _mac = '-';
  String _battery = '-';
  String _advName = '';
  var _dfuRunning = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<String> _safeRevision(Future<String> Function() read) async {
    try {
      final value = (await read()).trim();
      return value.isEmpty ? '-' : value;
    } catch (_) {
      return '-';
    }
  }

  Future<void> _load() async {
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final info = widget.session.deviceInfoApi;
      final software = await _safeRevision(info.readSoftwareRevision);
      final firmware = await _safeRevision(info.readFirmwareRevision);
      final hardware = await _safeRevision(info.readHardwareRevision);
      final manufacturer = await _safeRevision(info.readManufacturerName);
      final productModel = await _safeRevision(info.readModelNumber);
      final chipMac = await api.readChipMac();
      final battery = await api.readBatteryPower();
      final advName = await api.readAdvName();
      if (!mounted) return;
      final mac = Lw003ParamHelpers.formatMac(chipMac.data);
      setState(() {
        _software = software;
        _firmware = firmware;
        _hardware = hardware;
        _manufacturer = manufacturer;
        _productModel = productModel;
        _mac = mac.isEmpty ? '-' : mac;
        _battery = Lw003ParamHelpers.formatBatteryVoltage(battery.data);
        _advName = Lw003ParamHelpers.bytesToString(advName.data);
      });
    });
  }

  Future<void> _decoderExport() async {
    try {
      final flags = await runWithBleLoading(
        context,
        () => Lw003PayloadFlags.load(widget.session.protocol),
      );
      if (!mounted) return;
      final file = await Lw003DecoderExport.createFile(flags);
      await Lw003EmailShare.send(
        attachmentPaths: [file.path],
        subject: 'LW003 Plus Decoder',
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e')),
      );
    }
  }

  Future<void> _updateFirmware() async {
    if (_dfuRunning || _mac == '-' || _advName.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Para error!')),
        );
      }
      return;
    }

    final picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['zip'],
      withData: true,
    );
    if (!mounted || picked == null) return;

    late final String firmwarePath;
    try {
      firmwarePath = await lw003PrepareDfuFirmwarePath(picked.files.single);
    } on Lw003DfuFileException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.message)),
        );
      }
      return;
    }

    final dfuAddress = lw003DfuDeviceAddress(
      deviceInfo: widget.session.deviceInfo,
      chipMac: _mac,
    );

    setState(() => _dfuRunning = true);
    DfuProgressHandle? progress;
    try {
      Lw003DfuCoordinator.begin(mac: _mac);
      await widget.session.disconnect();
      if (!mounted) return;

      progress = await showDfuProgressDialog(context);
      await Lw003DfuService.start(
        address: dfuAddress,
        filePath: firmwarePath,
        onStatus: progress.update,
      );

      if (!mounted) return;
      closeDfuProgressDialog(context);
      await showCommonConfirmDialog(
        context: context,
        message: 'Update firmware successfully!\nPlease reconnect the device.',
        confirmText: 'OK',
        actionColor: BleScanViewModel.titleBarColor,
        barrierDismissible: false,
        showCancel: false,
      );
      if (mounted) {
        Navigator.of(context).pop(SystemInfoDfuResult.success);
      }
    } on Lw003DfuException catch (error) {
      if (mounted) {
        closeDfuProgressDialog(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.message)),
        );
        Navigator.of(context).pop(SystemInfoDfuResult.failed);
      }
    } catch (error) {
      if (mounted) {
        closeDfuProgressDialog(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error is Lw003DfuException
                  ? error.message
                  : 'Opps!DFU Failed. Please try again!',
            ),
          ),
        );
        Navigator.of(context).pop(SystemInfoDfuResult.failed);
      }
    } finally {
      Lw003DfuCoordinator.end();
      if (mounted) {
        setState(() => _dfuRunning = false);
      }
    }
  }

  Widget _infoLine(String label, String value, {Widget? trailing}) {
    return Column(
      children: [
        SettingsLabelRow(
          label: label,
          child: trailing ??
              Text(
                value,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: DeviceDetailTheme.textPrimary,
                ),
              ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'Device Information',
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          SettingsCard(
            child: Column(
              children: [
                _infoLine('Software Version', _software),
                const SettingsDivider(),
                _infoLine(
                  'Firmware Version',
                  _firmware,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          _firmware,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.end,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 70,
                        height: 40,
                        child: ElevatedButton(
                          onPressed: _dfuRunning ? null : _updateFirmware,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: DeviceDetailTheme.primary,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          child: const Text('DFU', style: TextStyle(fontSize: 15)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SettingsDivider(),
                _infoLine('Hardware Version', _hardware),
              ],
            ),
          ),
          SettingsCard(
            child: _infoLine('Battery Voltage', _battery),
          ),
          SettingsCard(
            child: Column(
              children: [
                _infoLine('Mac Address', _mac),
                const SettingsDivider(),
                _infoLine('Product Model', _productModel),
                const SettingsDivider(),
                _infoLine('Manufacturer', _manufacturer),
              ],
            ),
          ),
          SettingsCard(
            child: SettingsNavRow(
              title: 'Battery Consumption Information',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => BatteryConsumePage(session: widget.session),
                ),
              ),
            ),
          ),
          SettingsCard(
            child: SettingsNavRow(
              title: 'Debugger Mode',
              onTap: () async {
                if (_mac == '-') return;
                final disconnected = await Navigator.of(context).push<bool>(
                  MaterialPageRoute(
                    builder: (_) => LogDataPage(
                      session: widget.session,
                      deviceMac: _mac,
                    ),
                  ),
                );
                if (disconnected == true && context.mounted) {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                }
              },
            ),
          ),
          SettingsCard(
            child: SettingsNavRow(
              title: 'Decoder Export',
              onTap: _decoderExport,
            ),
          ),
          TripleTapDetector(
            onTriggered: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => SelfTestPage(session: widget.session),
                ),
              );
            },
            child: const SizedBox(height: 200),
          ),
        ],
      ),
    );
  }
}
