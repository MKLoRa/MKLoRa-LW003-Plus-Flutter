import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../ble/lw003.dart';
import '../../../../ui/widgets/ble_loading_overlay.dart';
import '../../../../ui/widgets/device_detail/settings_widgets.dart';
import '../device_detail_utils.dart';

/// Native `GpsFixMotionReportActivity`.
class GpsFixMotionReportPage extends StatefulWidget {
  const GpsFixMotionReportPage({super.key, required this.session});

  final Lw003DeviceSession session;

  @override
  State<GpsFixMotionReportPage> createState() => _GpsFixMotionReportPageState();
}

class _GpsFixMotionReportPageState extends State<GpsFixMotionReportPage> {
  final _startNumberController = TextEditingController();
  final _tripIntervalController = TextEditingController();
  final _endTimeoutController = TextEditingController();
  final _endNumberController = TextEditingController();
  final _endIntervalController = TextEditingController();
  final _stationaryIntervalController = TextEditingController();
  StreamSubscription<Lw003DisconnectEvent>? _disconnectSub;

  var _fixOnStart = false;
  var _fixInTrip = false;
  var _fixOnEnd = false;
  var _fixOnStationary = false;
  var _notifyOnStart = false;
  var _notifyInTrip = false;
  var _notifyOnEnd = false;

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
    _startNumberController.dispose();
    _tripIntervalController.dispose();
    _endTimeoutController.dispose();
    _endNumberController.dispose();
    _endIntervalController.dispose();
    _stationaryIntervalController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final results = await Future.wait([
        api.readMotionModeStartEnable(),
        api.readMotionModeStartFixEnable(),
        api.readMotionModeStartNumber(),
        api.readMotionModeTripEnable(),
        api.readMotionModeTripFixEnable(),
        api.readMotionModeTripReportInterval(),
        api.readMotionModeEndEnable(),
        api.readMotionModeEndFixEnable(),
        api.readMotionModeEndTimeout(),
        api.readMotionModeEndNumber(),
        api.readMotionModeEndReportInterval(),
        api.readMotionModeStationaryFixEnable(),
        api.readMotionModeStationaryReportInterval(),
      ]);
      if (!mounted) return;
      setState(() {
        _notifyOnStart = Lw003ParamHelpers.uint8(results[0].data) == 1;
        _fixOnStart = Lw003ParamHelpers.uint8(results[1].data) == 1;
        _startNumberController.text = Lw003ParamHelpers.uint8(results[2].data).toString();
        _notifyInTrip = Lw003ParamHelpers.uint8(results[3].data) == 1;
        _fixInTrip = Lw003ParamHelpers.uint8(results[4].data) == 1;
        _tripIntervalController.text =
            Lw003ParamHelpers.bytesToInt(results[5].data).toString();
        _notifyOnEnd = Lw003ParamHelpers.uint8(results[6].data) == 1;
        _fixOnEnd = Lw003ParamHelpers.uint8(results[7].data) == 1;
        _endTimeoutController.text = Lw003ParamHelpers.uint8(results[8].data).toString();
        _endNumberController.text = Lw003ParamHelpers.uint8(results[9].data).toString();
        _endIntervalController.text =
            Lw003ParamHelpers.bytesToInt(results[10].data).toString();
        _fixOnStationary = Lw003ParamHelpers.uint8(results[11].data) == 1;
        _stationaryIntervalController.text =
            Lw003ParamHelpers.bytesToInt(results[12].data).toString();
      });
    });
  }

  bool _isValid() {
    final startNumber = int.tryParse(_startNumberController.text.trim());
    final tripInterval = int.tryParse(_tripIntervalController.text.trim());
    final endTimeout = int.tryParse(_endTimeoutController.text.trim());
    final endNumber = int.tryParse(_endNumberController.text.trim());
    final endInterval = int.tryParse(_endIntervalController.text.trim());
    final stationaryInterval = int.tryParse(_stationaryIntervalController.text.trim());
    if (startNumber == null || startNumber < 1 || startNumber > 10) return false;
    if (tripInterval == null || tripInterval < 10 || tripInterval > 86400) {
      return false;
    }
    if (endTimeout == null || endTimeout < 1 || endTimeout > 180) return false;
    if (endNumber == null || endNumber < 1 || endNumber > 10) return false;
    if (endInterval == null || endInterval < 10 || endInterval > 300) return false;
    if (stationaryInterval == null ||
        stationaryInterval < 1 ||
        stationaryInterval > 14400) {
      return false;
    }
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
      final api = widget.session.protocol;
      final startNumber = int.parse(_startNumberController.text.trim());
      final tripInterval = int.parse(_tripIntervalController.text.trim());
      final endTimeout = int.parse(_endTimeoutController.text.trim());
      final endNumber = int.parse(_endNumberController.text.trim());
      final endInterval = int.parse(_endIntervalController.text.trim());
      final stationaryInterval = int.parse(_stationaryIntervalController.text.trim());
      var error = false;
      error |= !(await api.writeMotionModeStartEnable(_notifyOnStart ? 1 : 0));
      error |= !(await api.writeMotionModeStartFixEnable(_fixOnStart ? 1 : 0));
      error |= !(await api.writeMotionModeStartNumber(startNumber));
      error |= !(await api.writeMotionModeTripEnable(_notifyInTrip ? 1 : 0));
      error |= !(await api.writeMotionModeTripFixEnable(_fixInTrip ? 1 : 0));
      error |= !(await api.writeMotionModeTripReportInterval(tripInterval));
      error |= !(await api.writeMotionModeEndEnable(_notifyOnEnd ? 1 : 0));
      error |= !(await api.writeMotionModeEndFixEnable(_fixOnEnd ? 1 : 0));
      error |= !(await api.writeMotionModeEndTimeout(endTimeout));
      error |= !(await api.writeMotionModeEndNumber(endNumber));
      error |= !(await api.writeMotionModeEndReportInterval(endInterval));
      error |= !(await api.writeMotionModeStationaryFixEnable(_fixOnStationary ? 1 : 0));
      error |= !(await api.writeMotionModeStationaryReportInterval(stationaryInterval));
      if (mounted) {
        showProtocolResultToast(context, ok: !error);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'Motion Report Settings',
      showSave: true,
      onSave: _save,
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          SettingsCard(
            child: Column(
              children: [
                SettingsSwitchRow(
                  label: 'Fix On Start',
                  value: _fixOnStart,
                  onChanged: (value) => setState(() => _fixOnStart = value),
                ),
                const SettingsDivider(),
                SettingsLabelRow(
                  label: 'Number Of Fix On Start',
                  child: SettingsTextField(
                    controller: _startNumberController,
                    hint: '1~10',
                    maxLength: 2,
                    width: 80,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                ),
              ],
            ),
          ),
          SettingsCard(
            child: Column(
              children: [
                SettingsSwitchRow(
                  label: 'Fix In Trip',
                  value: _fixInTrip,
                  onChanged: (value) => setState(() => _fixInTrip = value),
                ),
                const SettingsDivider(),
                SettingsLabelRow(
                  label: 'Report Interval In Trip',
                  child: SettingsTextField(
                    controller: _tripIntervalController,
                    hint: '10~86400',
                    maxLength: 5,
                    width: 100,
                    suffix: 's',
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                ),
              ],
            ),
          ),
          SettingsCard(
            child: Column(
              children: [
                SettingsSwitchRow(
                  label: 'Fix On End',
                  value: _fixOnEnd,
                  onChanged: (value) => setState(() => _fixOnEnd = value),
                ),
                const SettingsDivider(),
                SettingsLabelRow(
                  label: 'Trip End Timeout',
                  child: SettingsTextField(
                    controller: _endTimeoutController,
                    hint: '1~180',
                    maxLength: 3,
                    width: 80,
                    suffix: 'x10s',
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                ),
                const SettingsDivider(),
                SettingsLabelRow(
                  label: 'Number Of Fix On End',
                  child: SettingsTextField(
                    controller: _endNumberController,
                    hint: '1~10',
                    maxLength: 2,
                    width: 80,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                ),
                const SettingsDivider(),
                SettingsLabelRow(
                  label: 'Report Interval On End',
                  child: SettingsTextField(
                    controller: _endIntervalController,
                    hint: '10~300',
                    maxLength: 3,
                    width: 80,
                    suffix: 's',
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                ),
              ],
            ),
          ),
          SettingsCard(
            child: Column(
              children: [
                SettingsSwitchRow(
                  label: 'Fix On Stationary State',
                  value: _fixOnStationary,
                  onChanged: (value) => setState(() => _fixOnStationary = value),
                ),
                const SettingsDivider(),
                SettingsLabelRow(
                  label: 'Report Interval On Stationary',
                  child: SettingsTextField(
                    controller: _stationaryIntervalController,
                    hint: '1~14400',
                    maxLength: 5,
                    width: 100,
                    suffix: 'Mins',
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                ),
              ],
            ),
          ),
          SettingsCard(
            child: Column(
              children: [
                SettingsSwitchRow(
                  label: 'Notify Event On Start',
                  value: _notifyOnStart,
                  onChanged: (value) => setState(() => _notifyOnStart = value),
                ),
                const SettingsDivider(),
                SettingsSwitchRow(
                  label: 'Notify Event In Trip',
                  value: _notifyInTrip,
                  onChanged: (value) => setState(() => _notifyInTrip = value),
                ),
                const SettingsDivider(),
                SettingsSwitchRow(
                  label: 'Notify Event On End',
                  value: _notifyOnEnd,
                  onChanged: (value) => setState(() => _notifyOnEnd = value),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
