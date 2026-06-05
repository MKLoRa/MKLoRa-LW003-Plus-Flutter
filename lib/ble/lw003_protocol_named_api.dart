import 'lw003_ble_client.dart';
import 'lw003_param_helpers.dart';
import 'lw003_param_key.dart';
import 'lw003_protocol_api.dart';

extension Lw003ProtocolNamedReadApi on Lw003ProtocolApi {
  Future<Lw003ParamResult> readManufacturer() => readParam(Lw003ParamKey.manufacturer);
  Future<Lw003ParamResult> readFirmwareVersion() => readParam(Lw003ParamKey.firmwareVersion);
  Future<Lw003ParamResult> readHardwareVersion() => readParam(Lw003ParamKey.hardwareVersion);
  Future<Lw003ParamResult> readDemandVersion() => readParam(Lw003ParamKey.demandVersion);
  Future<Lw003ParamResult> readProductModel() => readParam(Lw003ParamKey.productModel);
  Future<Lw003ParamResult> readChipMac() => readParam(Lw003ParamKey.chipMac);
  Future<Lw003ParamResult> readLowPowerStatus() => readParam(Lw003ParamKey.lowPowerStatus);
  Future<Lw003ParamResult> readTimeZone() => readParam(Lw003ParamKey.timeZone);
  Future<Lw003ParamResult> readHeartbeatInterval() => readParam(Lw003ParamKey.heartbeatInterval);
  Future<Lw003ParamResult> readIndicatorStatus() => readParam(Lw003ParamKey.indicatorStatus);
  Future<Lw003ParamResult> readOffByMagnetic() => readParam(Lw003ParamKey.offByMagnetic);
  Future<Lw003ParamResult> readOffByButton() => readParam(Lw003ParamKey.offByButton);
  Future<Lw003ParamResult> readShutdownPayloadEnable() =>
      readParam(Lw003ParamKey.shutdownPayloadEnable);
  Future<Lw003ParamResult> readContinuityTransferEnable() =>
      readParam(Lw003ParamKey.continuityTransferEnable);
  Future<Lw003ParamResult> readAccWakeupCondition() =>
      readParam(Lw003ParamKey.accWakeupCondition);
  Future<Lw003ParamResult> readAccMotionCondition() =>
      readParam(Lw003ParamKey.accMotionCondition);
  Future<Lw003ParamResult> readBatteryPower() => readParam(Lw003ParamKey.batteryPower);
  Future<Lw003ParamResult> readPcbaStatus() => readParam(Lw003ParamKey.pcbaStatus);
  Future<Lw003ParamResult> readSelftestStatus() => readParam(Lw003ParamKey.selftestStatus);
  Future<Lw003ParamResult> readTempCurrent() => readParam(Lw003ParamKey.tempCurrent);
  Future<Lw003ParamResult> readHumidityCurrent() => readParam(Lw003ParamKey.humidityCurrent);
  Future<Lw003ParamResult> readBatteryInfo() => readParam(Lw003ParamKey.batteryInfo);
  Future<Lw003ParamResult> readBatteryInfoAll() => readParam(Lw003ParamKey.batteryInfoAll);
  Future<Lw003ParamResult> readBatteryInfoLast() => readParam(Lw003ParamKey.batteryInfoLast);
  Future<Lw003ParamResult> readLowPowerPercent() => readParam(Lw003ParamKey.lowPowerPercent);
  Future<Lw003ParamResult> readLowPowerPayloadEnable() =>
      readParam(Lw003ParamKey.lowPowerPayloadEnable);
  Future<Lw003ParamResult> readLowPowerReportInterval() =>
      readParam(Lw003ParamKey.lowPowerReportInterval);
  Future<Lw003ParamResult> readLowPowerVoltageThreshold() =>
      readParam(Lw003ParamKey.lowPowerVoltageThreshold);
  Future<Lw003ParamResult> readLowPowerMinSampleInterval() =>
      readParam(Lw003ParamKey.lowPowerMinSampleInterval);
  Future<Lw003ParamResult> readLowPowerSampleTimes() =>
      readParam(Lw003ParamKey.lowPowerSampleTimes);
  Future<Lw003ParamResult> readGpsLowPowerVoltageThreshold() =>
      readParam(Lw003ParamKey.gpsLowPowerVoltageThreshold);
  Future<Lw003ParamResult> readGpsLowPowerMinSampleInterval() =>
      readParam(Lw003ParamKey.gpsLowPowerMinSampleInterval);
  Future<Lw003ParamResult> readGpsLowPowerSampleTimes() =>
      readParam(Lw003ParamKey.gpsLowPowerSampleTimes);
  Future<Lw003ParamResult> readAutoPowerOnEnable() => readParam(Lw003ParamKey.autoPowerOnEnable);
  Future<Lw003ParamResult> readPasswordVerifyEnable() =>
      readParam(Lw003ParamKey.passwordVerifyEnable);
  Future<Lw003ParamResult> readPassword() => readParam(Lw003ParamKey.password);
  Future<Lw003ParamResult> readAdvTimeout() => readParam(Lw003ParamKey.advTimeout);
  Future<Lw003ParamResult> readBeaconMode() => readParam(Lw003ParamKey.beaconMode);
  Future<Lw003ParamResult> readAdvInterval() => readParam(Lw003ParamKey.advInterval);
  Future<Lw003ParamResult> readAdvTxPower() => readParam(Lw003ParamKey.advTxPower);
  Future<Lw003ParamResult> readAdvName() => readParam(Lw003ParamKey.advName);
  Future<Lw003ParamResult> readDeviceMode() => readParam(Lw003ParamKey.deviceMode);
  Future<Lw003ParamResult> readPeriodicModeReportInterval() =>
      readParam(Lw003ParamKey.periodicModeReportInterval);
  Future<Lw003ParamResult> readTimeModeReportTimePoint() =>
      readParam(Lw003ParamKey.timeModeReportTimePoint);
  Future<Lw003ParamResult> readMotionModeStartEnable() =>
      readParam(Lw003ParamKey.motionModeStartEnable);
  Future<Lw003ParamResult> readMotionModeStartFixEnable() =>
      readParam(Lw003ParamKey.motionModeStartFixEnable);
  Future<Lw003ParamResult> readMotionModeStartNumber() =>
      readParam(Lw003ParamKey.motionModeStartNumber);
  Future<Lw003ParamResult> readMotionModeTripEnable() =>
      readParam(Lw003ParamKey.motionModeTripEnable);
  Future<Lw003ParamResult> readMotionModeTripFixEnable() =>
      readParam(Lw003ParamKey.motionModeTripFixEnable);
  Future<Lw003ParamResult> readMotionModeTripReportInterval() =>
      readParam(Lw003ParamKey.motionModeTripReportInterval);
  Future<Lw003ParamResult> readMotionModeEndEnable() =>
      readParam(Lw003ParamKey.motionModeEndEnable);
  Future<Lw003ParamResult> readMotionModeEndFixEnable() =>
      readParam(Lw003ParamKey.motionModeEndFixEnable);
  Future<Lw003ParamResult> readMotionModeEndReportInterval() =>
      readParam(Lw003ParamKey.motionModeEndReportInterval);
  Future<Lw003ParamResult> readMotionModeEndNumber() =>
      readParam(Lw003ParamKey.motionModeEndNumber);
  Future<Lw003ParamResult> readMotionModeEndTimeout() =>
      readParam(Lw003ParamKey.motionModeEndTimeout);
  Future<Lw003ParamResult> readMotionModeStationaryFixEnable() =>
      readParam(Lw003ParamKey.motionModeStationaryFixEnable);
  Future<Lw003ParamResult> readMotionModeStationaryReportInterval() =>
      readParam(Lw003ParamKey.motionModeStationaryReportInterval);
  Future<Lw003ParamResult> readFilterPhy() => readParam(Lw003ParamKey.filterPhy);
  Future<Lw003ParamResult> readFilterRssi() => readParam(Lw003ParamKey.filterRssi);
  Future<Lw003ParamResult> readFilterRelationship() =>
      readParam(Lw003ParamKey.filterRelationship);
  Future<Lw003ParamResult> readFilterRawData() => readParam(Lw003ParamKey.filterRawData);
  Future<Lw003ParamResult> readFilterMacPrecise() => readParam(Lw003ParamKey.filterMacPrecise);
  Future<Lw003ParamResult> readFilterMacReverse() => readParam(Lw003ParamKey.filterMacReverse);
  Future<Lw003ParamResult> readFilterMacRules() => readParam(Lw003ParamKey.filterMacRules);
  Future<Lw003ParamResult> readFilterNamePrecise() => readParam(Lw003ParamKey.filterNamePrecise);
  Future<Lw003ParamResult> readFilterNameReverse() => readParam(Lw003ParamKey.filterNameReverse);
  Future<Lw003ParamResult> readFilterNameRules() => readParam(Lw003ParamKey.filterNameRules);
  Future<Lw003ParamResult> readFilterIbeaconEnable() =>
      readParam(Lw003ParamKey.filterIbeaconEnable);
  Future<Lw003ParamResult> readFilterIbeaconMajorRange() =>
      readParam(Lw003ParamKey.filterIbeaconMajorRange);
  Future<Lw003ParamResult> readFilterIbeaconMinorRange() =>
      readParam(Lw003ParamKey.filterIbeaconMinorRange);
  Future<Lw003ParamResult> readFilterIbeaconUuid() => readParam(Lw003ParamKey.filterIbeaconUuid);
  Future<Lw003ParamResult> readFilterEddystoneUidEnable() =>
      readParam(Lw003ParamKey.filterEddystoneUidEnable);
  Future<Lw003ParamResult> readFilterEddystoneUidNamespace() =>
      readParam(Lw003ParamKey.filterEddystoneUidNamespace);
  Future<Lw003ParamResult> readFilterEddystoneUidInstance() =>
      readParam(Lw003ParamKey.filterEddystoneUidInstance);
  Future<Lw003ParamResult> readFilterEddystoneUrlEnable() =>
      readParam(Lw003ParamKey.filterEddystoneUrlEnable);
  Future<Lw003ParamResult> readFilterEddystoneUrl() => readParam(Lw003ParamKey.filterEddystoneUrl);
  Future<Lw003ParamResult> readFilterEddystoneTlmEnable() =>
      readParam(Lw003ParamKey.filterEddystoneTlmEnable);
  Future<Lw003ParamResult> readFilterEddystoneTlmVersion() =>
      readParam(Lw003ParamKey.filterEddystoneTlmVersion);
  Future<Lw003ParamResult> readFilterBxpIbeaconEnable() =>
      readParam(Lw003ParamKey.filterBxpIbeaconEnable);
  Future<Lw003ParamResult> readFilterBxpIbeaconMajorRange() =>
      readParam(Lw003ParamKey.filterBxpIbeaconMajorRange);
  Future<Lw003ParamResult> readFilterBxpIbeaconMinorRange() =>
      readParam(Lw003ParamKey.filterBxpIbeaconMinorRange);
  Future<Lw003ParamResult> readFilterBxpIbeaconUuid() =>
      readParam(Lw003ParamKey.filterBxpIbeaconUuid);
  Future<Lw003ParamResult> readFilterBxpAcc() => readParam(Lw003ParamKey.filterBxpAcc);
  Future<Lw003ParamResult> readFilterBxpTh() => readParam(Lw003ParamKey.filterBxpTh);
  Future<Lw003ParamResult> readFilterBxpDevice() => readParam(Lw003ParamKey.filterBxpDevice);
  Future<Lw003ParamResult> readFilterBxpButtonEnable() =>
      readParam(Lw003ParamKey.filterBxpButtonEnable);
  Future<Lw003ParamResult> readFilterBxpButtonRules() =>
      readParam(Lw003ParamKey.filterBxpButtonRules);
  Future<Lw003ParamResult> readFilterBxpTagEnable() => readParam(Lw003ParamKey.filterBxpTagEnable);
  Future<Lw003ParamResult> readFilterBxpTagPrecise() =>
      readParam(Lw003ParamKey.filterBxpTagPrecise);
  Future<Lw003ParamResult> readFilterBxpTagReverse() =>
      readParam(Lw003ParamKey.filterBxpTagReverse);
  Future<Lw003ParamResult> readFilterBxpTagRules() => readParam(Lw003ParamKey.filterBxpTagRules);
  Future<Lw003ParamResult> readFilterMkTofEnable() => readParam(Lw003ParamKey.filterMkTofEnable);
  Future<Lw003ParamResult> readFilterMkTofMfgCode() => readParam(Lw003ParamKey.filterMkTofMfgCode);
  Future<Lw003ParamResult> readFilterMkPirEnable() => readParam(Lw003ParamKey.filterMkPirEnable);
  Future<Lw003ParamResult> readFilterMkPirDetectionStatus() =>
      readParam(Lw003ParamKey.filterMkPirDetectionStatus);
  Future<Lw003ParamResult> readFilterMkPirSensorSensitivity() =>
      readParam(Lw003ParamKey.filterMkPirSensorSensitivity);
  Future<Lw003ParamResult> readFilterMkPirDoorStatus() =>
      readParam(Lw003ParamKey.filterMkPirDoorStatus);
  Future<Lw003ParamResult> readFilterMkPirDelayResStatus() =>
      readParam(Lw003ParamKey.filterMkPirDelayResStatus);
  Future<Lw003ParamResult> readFilterMkPirMajor() => readParam(Lw003ParamKey.filterMkPirMajor);
  Future<Lw003ParamResult> readFilterMkPirMinor() => readParam(Lw003ParamKey.filterMkPirMinor);
  Future<Lw003ParamResult> readFilterNanoEnable() => readParam(Lw003ParamKey.filterNanoEnable);
  Future<Lw003ParamResult> readFilterNanoAdvType() => readParam(Lw003ParamKey.filterNanoAdvType);
  Future<Lw003ParamResult> readFilterNanoTriggerStatus() =>
      readParam(Lw003ParamKey.filterNanoTriggerStatus);
  Future<Lw003ParamResult> readFilterOtherEnable() => readParam(Lw003ParamKey.filterOtherEnable);
  Future<Lw003ParamResult> readFilterOtherRelationship() =>
      readParam(Lw003ParamKey.filterOtherRelationship);
  Future<Lw003ParamResult> readFilterOtherRules() => readParam(Lw003ParamKey.filterOtherRules);
  Future<Lw003ParamResult> readLoraNetworkStatus() => readParam(Lw003ParamKey.loraNetworkStatus);
  Future<Lw003ParamResult> readLoraRegion() => readParam(Lw003ParamKey.loraRegion);
  Future<Lw003ParamResult> readLoraMode() => readParam(Lw003ParamKey.loraMode);
  Future<Lw003ParamResult> readLoraDevEui() => readParam(Lw003ParamKey.loraDevEui);
  Future<Lw003ParamResult> readLoraAppEui() => readParam(Lw003ParamKey.loraAppEui);
  Future<Lw003ParamResult> readLoraAppKey() => readParam(Lw003ParamKey.loraAppKey);
  Future<Lw003ParamResult> readLoraDevAddr() => readParam(Lw003ParamKey.loraDevAddr);
  Future<Lw003ParamResult> readLoraAppSkey() => readParam(Lw003ParamKey.loraAppSkey);
  Future<Lw003ParamResult> readLoraNwkSkey() => readParam(Lw003ParamKey.loraNwkSkey);
  Future<Lw003ParamResult> readLoraClassType() => readParam(Lw003ParamKey.loraClassType);
  Future<Lw003ParamResult> readLoraAdrAckLimit() => readParam(Lw003ParamKey.loraAdrAckLimit);
  Future<Lw003ParamResult> readLoraAdrAckDelay() => readParam(Lw003ParamKey.loraAdrAckDelay);
  Future<Lw003ParamResult> readLoraDevNonce() => readParam(Lw003ParamKey.loraDevNonce);
  Future<Lw003ParamResult> readLoraCh() => readParam(Lw003ParamKey.loraCh);
  Future<Lw003ParamResult> readLoraDr() => readParam(Lw003ParamKey.loraDr);
  Future<Lw003ParamResult> readLoraUplinkStrategy() =>
      readParam(Lw003ParamKey.loraUplinkStrategy);
  Future<Lw003ParamResult> readLoraDutycycle() => readParam(Lw003ParamKey.loraDutycycle);
  Future<Lw003ParamResult> readMulticastGroupEnable() =>
      readParam(Lw003ParamKey.multicastGroupEnable);
  Future<Lw003ParamResult> readMulticastGroupAddr() =>
      readParam(Lw003ParamKey.multicastGroupAddr);
  Future<Lw003ParamResult> readMulticastAppSkey() => readParam(Lw003ParamKey.multicastAppSkey);
  Future<Lw003ParamResult> readMulticastNwkSkey() => readParam(Lw003ParamKey.multicastNwkSkey);
  Future<Lw003ParamResult> readLoraTimeSyncInterval() =>
      readParam(Lw003ParamKey.loraTimeSyncInterval);
  Future<Lw003ParamResult> readLoraNetworkCheckInterval() =>
      readParam(Lw003ParamKey.loraNetworkCheckInterval);
  Future<Lw003ParamResult> readDeviceInfoPayload() => readParam(Lw003ParamKey.deviceInfoPayload);
  Future<Lw003ParamResult> readHeartbeatPayload() => readParam(Lw003ParamKey.heartbeatPayload);
  Future<Lw003ParamResult> readLowPowerPayload() => readParam(Lw003ParamKey.lowPowerPayload);
  Future<Lw003ParamResult> readEventPayload() => readParam(Lw003ParamKey.eventPayload);
  Future<Lw003ParamResult> readPosPayload() => readParam(Lw003ParamKey.posPayload);
  Future<Lw003ParamResult> readGpsPayload() => readParam(Lw003ParamKey.gpsPayload);
  Future<Lw003ParamResult> readBeaconPayload() => readParam(Lw003ParamKey.beaconPayload);
  Future<Lw003ParamResult> readAlarmPayload() => readParam(Lw003ParamKey.alarmPayload);
  Future<Lw003ParamResult> readConnectPayload() => readParam(Lw003ParamKey.connectPayload);
  Future<Lw003ParamResult> readTempMonitorEnable() => readParam(Lw003ParamKey.tempMonitorEnable);
  Future<Lw003ParamResult> readTempSampleRate() => readParam(Lw003ParamKey.tempSampleRate);
  Future<Lw003ParamResult> readScanReportStrategies() =>
      readParam(Lw003ParamKey.scanReportStrategies);
  Future<Lw003ParamResult> readDuplicateDataFilter() =>
      readParam(Lw003ParamKey.duplicateDataFilter);
  Future<Lw003ParamResult> readDataRetentionStrategy() =>
      readParam(Lw003ParamKey.dataRetentionStrategy);
  Future<Lw003ParamResult> readReportDataMaxLength() =>
      readParam(Lw003ParamKey.reportDataMaxLength);
  Future<Lw003ParamResult> readAdvReportOnlyEnable() =>
      readParam(Lw003ParamKey.advReportOnlyEnable);
  Future<Lw003ParamResult> readAlarmDataEnable() => readParam(Lw003ParamKey.alarmDataEnable);
  Future<Lw003ParamResult> readDuplicateAlarmDataFilter() =>
      readParam(Lw003ParamKey.duplicateAlarmDataFilter);
  Future<Lw003ParamResult> readAlarmDataFilterPeriod() =>
      readParam(Lw003ParamKey.alarmDataFilterPeriod);
  Future<Lw003ParamResult> readGpsPosTimeoutL76K() => readParam(Lw003ParamKey.gpsPosTimeoutL76K);
  Future<Lw003ParamResult> readGpsPdopLimitL76K() => readParam(Lw003ParamKey.gpsPdopLimitL76K);
  Future<Lw003ParamResult> readGpsExtremeMode() => readParam(Lw003ParamKey.gpsExtremeMode);
  Future<Lw003ParamResult> readReadStorageData() => readParam(Lw003ParamKey.readStorageData);
  Future<Lw003ParamResult> readSyncEnable() => readParam(Lw003ParamKey.syncEnable);
}

extension Lw003ProtocolNamedWriteApi on Lw003ProtocolApi {
  Future<bool> writeCloseEmpty() => writeParam(Lw003ParamKey.close, const []);
  Future<bool> writeRebootEmpty() async {
    try {
      final ok = await writeParam(Lw003ParamKey.reboot, const []);
      if (ok) {
        client.stageRebootDisconnect();
      }
      return ok;
    } on Lw003ProtocolTimeoutException {
      client.stageRebootDisconnect();
      return true;
    }
  }
  Future<bool> writeResetEmpty() => writeParam(Lw003ParamKey.reset, const []);
  Future<bool> writeManufacturer(List<int> data) => writeParam(Lw003ParamKey.manufacturer, data);
  Future<bool> writeTimeUtc(List<int> data) => writeParam(Lw003ParamKey.timeUtc, data);
  Future<bool> writeTimeZone(List<int> data) => writeParam(Lw003ParamKey.timeZone, data);
  /// Native: `MokoUtils.toByteArray(interval, 2)` — 2-byte big-endian minutes.
  Future<bool> writeHeartbeatInterval(int interval) =>
      writeParam(Lw003ParamKey.heartbeatInterval, Lw003ParamHelpers.uint16Bytes(interval));
  Future<bool> writeIndicatorStatus(List<int> data) =>
      writeParam(Lw003ParamKey.indicatorStatus, data);
  Future<bool> writeOffByMagnetic(List<int> data) =>
      writeParam(Lw003ParamKey.offByMagnetic, data);
  Future<bool> writeOffByButton(List<int> data) => writeParam(Lw003ParamKey.offByButton, data);
  Future<bool> writeShutdownPayloadEnable(List<int> data) =>
      writeParam(Lw003ParamKey.shutdownPayloadEnable, data);
  Future<bool> writeContinuityTransferEnable(List<int> data) =>
      writeParam(Lw003ParamKey.continuityTransferEnable, data);
  Future<bool> writeAccWakeupCondition(List<int> data) =>
      writeParam(Lw003ParamKey.accWakeupCondition, data);
  Future<bool> writeAccMotionCondition(List<int> data) =>
      writeParam(Lw003ParamKey.accMotionCondition, data);
  Future<bool> writePcbaStatus(List<int> data) => writeParam(Lw003ParamKey.pcbaStatus, data);
  Future<bool> writeBatteryResetEmpty() => writeParam(Lw003ParamKey.batteryReset, const []);
  Future<bool> writeLowPowerPercent(List<int> data) =>
      writeParam(Lw003ParamKey.lowPowerPercent, data);
  Future<bool> writeLowPowerPayloadEnable(List<int> data) =>
      writeParam(Lw003ParamKey.lowPowerPayloadEnable, data);
  Future<bool> writeLowPowerReportInterval(List<int> data) =>
      writeParam(Lw003ParamKey.lowPowerReportInterval, data);
  Future<bool> writeLowPowerVoltageThreshold(int threshold) =>
      writeParam(Lw003ParamKey.lowPowerVoltageThreshold, Lw003ParamHelpers.single(threshold));
  Future<bool> writeLowPowerMinSampleInterval(int interval) =>
      writeParam(
        Lw003ParamKey.lowPowerMinSampleInterval,
        Lw003ParamHelpers.uint16Bytes(interval),
      );
  Future<bool> writeLowPowerSampleTimes(int times) =>
      writeParam(Lw003ParamKey.lowPowerSampleTimes, Lw003ParamHelpers.single(times));
  Future<bool> writeGpsLowPowerVoltageThreshold(int threshold) =>
      writeParam(Lw003ParamKey.gpsLowPowerVoltageThreshold, Lw003ParamHelpers.single(threshold));
  Future<bool> writeGpsLowPowerMinSampleInterval(int interval) =>
      writeParam(
        Lw003ParamKey.gpsLowPowerMinSampleInterval,
        Lw003ParamHelpers.uint16Bytes(interval),
      );
  Future<bool> writeGpsLowPowerSampleTimes(int times) =>
      writeParam(Lw003ParamKey.gpsLowPowerSampleTimes, Lw003ParamHelpers.single(times));
  Future<bool> writeAutoPowerOnEnable(List<int> data) =>
      writeParam(Lw003ParamKey.autoPowerOnEnable, data);
  Future<bool> writePasswordVerifyEnable(List<int> data) =>
      writeParam(Lw003ParamKey.passwordVerifyEnable, data);
  Future<bool> writePassword(List<int> data) => writeParam(Lw003ParamKey.password, data);
  Future<bool> writeAdvTimeout(List<int> data) => writeParam(Lw003ParamKey.advTimeout, data);
  Future<bool> writeBeaconMode(List<int> data) => writeParam(Lw003ParamKey.beaconMode, data);
  Future<bool> writeAdvInterval(List<int> data) => writeParam(Lw003ParamKey.advInterval, data);
  Future<bool> writeAdvTxPower(List<int> data) => writeParam(Lw003ParamKey.advTxPower, data);
  Future<bool> writeAdvName(List<int> data) => writeParam(Lw003ParamKey.advName, data);
  Future<bool> writeDeviceMode(int mode) =>
      writeParam(Lw003ParamKey.deviceMode, Lw003ParamHelpers.single(mode));
  Future<bool> writePeriodicModeReportInterval(int interval) =>
      writeParam(
        Lw003ParamKey.periodicModeReportInterval,
        Lw003ParamHelpers.int32Bytes(interval),
      );
  Future<bool> writeTimeModeReportTimePoint(List<int> data) =>
      writeParam(Lw003ParamKey.timeModeReportTimePoint, data);
  Future<bool> writeMotionModeStartEnable(int enable) =>
      writeParam(Lw003ParamKey.motionModeStartEnable, Lw003ParamHelpers.single(enable));
  Future<bool> writeMotionModeStartFixEnable(int enable) =>
      writeParam(Lw003ParamKey.motionModeStartFixEnable, Lw003ParamHelpers.single(enable));
  Future<bool> writeMotionModeStartNumber(int number) =>
      writeParam(Lw003ParamKey.motionModeStartNumber, Lw003ParamHelpers.single(number));
  Future<bool> writeMotionModeTripEnable(int enable) =>
      writeParam(Lw003ParamKey.motionModeTripEnable, Lw003ParamHelpers.single(enable));
  Future<bool> writeMotionModeTripFixEnable(int enable) =>
      writeParam(Lw003ParamKey.motionModeTripFixEnable, Lw003ParamHelpers.single(enable));
  Future<bool> writeMotionModeTripReportInterval(int interval) =>
      writeParam(
        Lw003ParamKey.motionModeTripReportInterval,
        Lw003ParamHelpers.int32Bytes(interval),
      );
  Future<bool> writeMotionModeEndEnable(int enable) =>
      writeParam(Lw003ParamKey.motionModeEndEnable, Lw003ParamHelpers.single(enable));
  Future<bool> writeMotionModeEndFixEnable(int enable) =>
      writeParam(Lw003ParamKey.motionModeEndFixEnable, Lw003ParamHelpers.single(enable));
  Future<bool> writeMotionModeEndReportInterval(int interval) =>
      writeParam(
        Lw003ParamKey.motionModeEndReportInterval,
        Lw003ParamHelpers.uint16Bytes(interval),
      );
  Future<bool> writeMotionModeEndNumber(int number) =>
      writeParam(Lw003ParamKey.motionModeEndNumber, Lw003ParamHelpers.single(number));
  Future<bool> writeMotionModeEndTimeout(int timeout) =>
      writeParam(Lw003ParamKey.motionModeEndTimeout, Lw003ParamHelpers.single(timeout));
  Future<bool> writeMotionModeStationaryFixEnable(int enable) =>
      writeParam(
        Lw003ParamKey.motionModeStationaryFixEnable,
        Lw003ParamHelpers.single(enable),
      );
  Future<bool> writeMotionModeStationaryReportInterval(int interval) =>
      writeParam(
        Lw003ParamKey.motionModeStationaryReportInterval,
        Lw003ParamHelpers.uint16Bytes(interval),
      );
  Future<bool> writeGpsPosTimeout(int timeout) =>
      writeParam(Lw003ParamKey.gpsPosTimeoutL76K, Lw003ParamHelpers.uint16Bytes(timeout));
  Future<bool> writeGpsPdopLimit(int limit) =>
      writeParam(Lw003ParamKey.gpsPdopLimitL76K, Lw003ParamHelpers.single(limit));
  Future<bool> writeFilterPhy(List<int> data) => writeParam(Lw003ParamKey.filterPhy, data);
  Future<bool> writeFilterRssi(List<int> data) => writeParam(Lw003ParamKey.filterRssi, data);
  Future<bool> writeFilterRelationship(List<int> data) =>
      writeParam(Lw003ParamKey.filterRelationship, data);
  Future<bool> writeFilterRawData(List<int> data) => writeParam(Lw003ParamKey.filterRawData, data);
  Future<bool> writeFilterMacPrecise(List<int> data) =>
      writeParam(Lw003ParamKey.filterMacPrecise, data);
  Future<bool> writeFilterMacReverse(List<int> data) =>
      writeParam(Lw003ParamKey.filterMacReverse, data);
  Future<bool> writeFilterMacRules(List<int> data) => writeParam(Lw003ParamKey.filterMacRules, data);
  Future<bool> writeFilterNamePrecise(List<int> data) =>
      writeParam(Lw003ParamKey.filterNamePrecise, data);
  Future<bool> writeFilterNameReverse(List<int> data) =>
      writeParam(Lw003ParamKey.filterNameReverse, data);
  Future<bool> writeFilterNameRules(List<int> data) =>
      writeParam(Lw003ParamKey.filterNameRules, data);
  Future<bool> writeFilterIbeaconEnable(List<int> data) =>
      writeParam(Lw003ParamKey.filterIbeaconEnable, data);
  Future<bool> writeFilterIbeaconMajorRange(List<int> data) =>
      writeParam(Lw003ParamKey.filterIbeaconMajorRange, data);
  Future<bool> writeFilterIbeaconMinorRange(List<int> data) =>
      writeParam(Lw003ParamKey.filterIbeaconMinorRange, data);
  Future<bool> writeFilterIbeaconUuid(List<int> data) =>
      writeParam(Lw003ParamKey.filterIbeaconUuid, data);
  Future<bool> writeFilterEddystoneUidEnable(List<int> data) =>
      writeParam(Lw003ParamKey.filterEddystoneUidEnable, data);
  Future<bool> writeFilterEddystoneUidNamespace(List<int> data) =>
      writeParam(Lw003ParamKey.filterEddystoneUidNamespace, data);
  Future<bool> writeFilterEddystoneUidInstance(List<int> data) =>
      writeParam(Lw003ParamKey.filterEddystoneUidInstance, data);
  Future<bool> writeFilterEddystoneUrlEnable(List<int> data) =>
      writeParam(Lw003ParamKey.filterEddystoneUrlEnable, data);
  Future<bool> writeFilterEddystoneUrl(List<int> data) =>
      writeParam(Lw003ParamKey.filterEddystoneUrl, data);
  Future<bool> writeFilterEddystoneTlmEnable(List<int> data) =>
      writeParam(Lw003ParamKey.filterEddystoneTlmEnable, data);
  Future<bool> writeFilterEddystoneTlmVersion(List<int> data) =>
      writeParam(Lw003ParamKey.filterEddystoneTlmVersion, data);
  Future<bool> writeFilterBxpIbeaconEnable(List<int> data) =>
      writeParam(Lw003ParamKey.filterBxpIbeaconEnable, data);
  Future<bool> writeFilterBxpIbeaconMajorRange(List<int> data) =>
      writeParam(Lw003ParamKey.filterBxpIbeaconMajorRange, data);
  Future<bool> writeFilterBxpIbeaconMinorRange(List<int> data) =>
      writeParam(Lw003ParamKey.filterBxpIbeaconMinorRange, data);
  Future<bool> writeFilterBxpIbeaconUuid(List<int> data) =>
      writeParam(Lw003ParamKey.filterBxpIbeaconUuid, data);
  Future<bool> writeFilterBxpAcc(List<int> data) => writeParam(Lw003ParamKey.filterBxpAcc, data);
  Future<bool> writeFilterBxpTh(List<int> data) => writeParam(Lw003ParamKey.filterBxpTh, data);
  Future<bool> writeFilterBxpDevice(List<int> data) =>
      writeParam(Lw003ParamKey.filterBxpDevice, data);
  Future<bool> writeFilterBxpButtonEnable(List<int> data) =>
      writeParam(Lw003ParamKey.filterBxpButtonEnable, data);
  Future<bool> writeFilterBxpButtonRules(List<int> data) =>
      writeParam(Lw003ParamKey.filterBxpButtonRules, data);
  Future<bool> writeFilterBxpTagEnable(List<int> data) =>
      writeParam(Lw003ParamKey.filterBxpTagEnable, data);
  Future<bool> writeFilterBxpTagPrecise(List<int> data) =>
      writeParam(Lw003ParamKey.filterBxpTagPrecise, data);
  Future<bool> writeFilterBxpTagReverse(List<int> data) =>
      writeParam(Lw003ParamKey.filterBxpTagReverse, data);
  Future<bool> writeFilterBxpTagRules(List<int> data) =>
      writeParam(Lw003ParamKey.filterBxpTagRules, data);
  Future<bool> writeFilterMkTofEnable(List<int> data) =>
      writeParam(Lw003ParamKey.filterMkTofEnable, data);
  Future<bool> writeFilterMkTofMfgCode(List<int> data) =>
      writeParam(Lw003ParamKey.filterMkTofMfgCode, data);
  Future<bool> writeFilterMkPirEnable(List<int> data) =>
      writeParam(Lw003ParamKey.filterMkPirEnable, data);
  Future<bool> writeFilterMkPirDetectionStatus(List<int> data) =>
      writeParam(Lw003ParamKey.filterMkPirDetectionStatus, data);
  Future<bool> writeFilterMkPirSensorSensitivity(List<int> data) =>
      writeParam(Lw003ParamKey.filterMkPirSensorSensitivity, data);
  Future<bool> writeFilterMkPirDoorStatus(List<int> data) =>
      writeParam(Lw003ParamKey.filterMkPirDoorStatus, data);
  Future<bool> writeFilterMkPirDelayResStatus(List<int> data) =>
      writeParam(Lw003ParamKey.filterMkPirDelayResStatus, data);
  Future<bool> writeFilterMkPirMajor(List<int> data) =>
      writeParam(Lw003ParamKey.filterMkPirMajor, data);
  Future<bool> writeFilterMkPirMinor(List<int> data) =>
      writeParam(Lw003ParamKey.filterMkPirMinor, data);
  Future<bool> writeFilterNanoEnable(List<int> data) =>
      writeParam(Lw003ParamKey.filterNanoEnable, data);
  Future<bool> writeFilterNanoAdvType(List<int> data) =>
      writeParam(Lw003ParamKey.filterNanoAdvType, data);
  Future<bool> writeFilterNanoTriggerStatus(List<int> data) =>
      writeParam(Lw003ParamKey.filterNanoTriggerStatus, data);
  Future<bool> writeFilterOtherEnable(List<int> data) =>
      writeParam(Lw003ParamKey.filterOtherEnable, data);
  Future<bool> writeFilterOtherRelationship(List<int> data) =>
      writeParam(Lw003ParamKey.filterOtherRelationship, data);
  Future<bool> writeFilterOtherRules(List<int> data) =>
      writeParam(Lw003ParamKey.filterOtherRules, data);
  Future<bool> writeLoraRegion(List<int> data) => writeParam(Lw003ParamKey.loraRegion, data);
  Future<bool> writeLoraMode(List<int> data) => writeParam(Lw003ParamKey.loraMode, data);
  Future<bool> writeLoraDevEui(List<int> data) => writeParam(Lw003ParamKey.loraDevEui, data);
  Future<bool> writeLoraAppEui(List<int> data) => writeParam(Lw003ParamKey.loraAppEui, data);
  Future<bool> writeLoraAppKey(List<int> data) => writeParam(Lw003ParamKey.loraAppKey, data);
  Future<bool> writeLoraDevAddr(List<int> data) => writeParam(Lw003ParamKey.loraDevAddr, data);
  Future<bool> writeLoraAppSkey(List<int> data) => writeParam(Lw003ParamKey.loraAppSkey, data);
  Future<bool> writeLoraNwkSkey(List<int> data) => writeParam(Lw003ParamKey.loraNwkSkey, data);
  Future<bool> writeLoraClassType(List<int> data) => writeParam(Lw003ParamKey.loraClassType, data);
  Future<bool> writeLoraAdrAckLimit(List<int> data) =>
      writeParam(Lw003ParamKey.loraAdrAckLimit, data);
  Future<bool> writeLoraAdrAckDelay(List<int> data) =>
      writeParam(Lw003ParamKey.loraAdrAckDelay, data);
  Future<bool> writeLoraDevNonce(List<int> data) => writeParam(Lw003ParamKey.loraDevNonce, data);
  Future<bool> writeLoraCh(List<int> data) => writeParam(Lw003ParamKey.loraCh, data);
  Future<bool> writeLoraDr(List<int> data) => writeParam(Lw003ParamKey.loraDr, data);
  Future<bool> writeLoraUplinkStrategy(List<int> data) =>
      writeParam(Lw003ParamKey.loraUplinkStrategy, data);
  Future<bool> writeLoraDutycycle(List<int> data) => writeParam(Lw003ParamKey.loraDutycycle, data);
  Future<bool> writeMulticastGroupEnable(List<int> data) =>
      writeParam(Lw003ParamKey.multicastGroupEnable, data);
  Future<bool> writeMulticastGroupAddr(List<int> data) =>
      writeParam(Lw003ParamKey.multicastGroupAddr, data);
  Future<bool> writeMulticastAppSkey(List<int> data) =>
      writeParam(Lw003ParamKey.multicastAppSkey, data);
  Future<bool> writeMulticastNwkSkey(List<int> data) =>
      writeParam(Lw003ParamKey.multicastNwkSkey, data);
  Future<bool> writeLoraTimeSyncInterval(List<int> data) =>
      writeParam(Lw003ParamKey.loraTimeSyncInterval, data);
  Future<bool> writeLoraNetworkCheckInterval(List<int> data) =>
      writeParam(Lw003ParamKey.loraNetworkCheckInterval, data);
  Future<bool> writeDeviceInfoPayload(List<int> data) =>
      writeParam(Lw003ParamKey.deviceInfoPayload, data);
  Future<bool> writeHeartbeatPayload(List<int> data) =>
      writeParam(Lw003ParamKey.heartbeatPayload, data);
  Future<bool> writeLowPowerPayload(List<int> data) =>
      writeParam(Lw003ParamKey.lowPowerPayload, data);
  Future<bool> writeEventPayload(List<int> data) => writeParam(Lw003ParamKey.eventPayload, data);
  Future<bool> writePosPayload(List<int> data) => writeParam(Lw003ParamKey.posPayload, data);
  Future<bool> writeGpsPayload(List<int> data) => writeParam(Lw003ParamKey.gpsPayload, data);
  Future<bool> writeBeaconPayload(List<int> data) => writeParam(Lw003ParamKey.beaconPayload, data);
  Future<bool> writeAlarmPayload(List<int> data) => writeParam(Lw003ParamKey.alarmPayload, data);
  Future<bool> writeConnectPayload(List<int> data) =>
      writeParam(Lw003ParamKey.connectPayload, data);
  Future<bool> writeTempMonitorEnable(List<int> data) =>
      writeParam(Lw003ParamKey.tempMonitorEnable, data);
  Future<bool> writeTempSampleRate(List<int> data) =>
      writeParam(Lw003ParamKey.tempSampleRate, data);
  Future<bool> writeScanReportStrategies(List<int> data) =>
      writeParam(Lw003ParamKey.scanReportStrategies, data);
  Future<bool> writeDuplicateDataFilter(List<int> data) =>
      writeParam(Lw003ParamKey.duplicateDataFilter, data);
  Future<bool> writeDataRetentionStrategy(List<int> data) =>
      writeParam(Lw003ParamKey.dataRetentionStrategy, data);
  Future<bool> writeReportDataMaxLength(List<int> data) =>
      writeParam(Lw003ParamKey.reportDataMaxLength, data);
  Future<bool> writeAdvReportOnlyEnable(List<int> data) =>
      writeParam(Lw003ParamKey.advReportOnlyEnable, data);
  Future<bool> writeAlarmDataEnable(List<int> data) =>
      writeParam(Lw003ParamKey.alarmDataEnable, data);
  Future<bool> writeDuplicateAlarmDataFilter(List<int> data) =>
      writeParam(Lw003ParamKey.duplicateAlarmDataFilter, data);
  Future<bool> writeAlarmDataFilterPeriod(List<int> data) =>
      writeParam(Lw003ParamKey.alarmDataFilterPeriod, data);
  Future<bool> writeGpsPosTimeoutL76K(List<int> data) =>
      writeParam(Lw003ParamKey.gpsPosTimeoutL76K, data);
  Future<bool> writeGpsPdopLimitL76K(List<int> data) =>
      writeParam(Lw003ParamKey.gpsPdopLimitL76K, data);
  Future<bool> writeGpsExtremeMode(List<int> data) =>
      writeParam(Lw003ParamKey.gpsExtremeMode, data);
  Future<bool> writeReadStorageData(List<int> data) =>
      writeParam(Lw003ParamKey.readStorageData, data);
  Future<bool> writeClearStorageDataEmpty() =>
      writeParam(Lw003ParamKey.clearStorageData, const []);
  Future<bool> writeSyncEnable(List<int> data) => writeParam(Lw003ParamKey.syncEnable, data);

  Future<bool> startStorageDataRead(int days) =>
      writeReadStorageData(Lw003ParamHelpers.uint16Bytes(days));

  Future<bool> setStorageSyncEnabled(bool enabled) =>
      writeSyncEnable([enabled ? 1 : 0]);
}
