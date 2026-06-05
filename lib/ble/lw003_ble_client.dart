import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import 'lw003_constants.dart';
import 'lw003_data_codec.dart';
import 'lw003_disconnect_event.dart';
import 'lw003_protocol_codec.dart';
import 'lw003_protocol_logger.dart';

class Lw003BleClient {
  BluetoothDevice? _device;
  BluetoothCharacteristic? _passwordChar;
  BluetoothCharacteristic? _disconnectChar;
  BluetoothCharacteristic? _paramsChar;
  BluetoothCharacteristic? _storageDataNotifyChar;
  BluetoothCharacteristic? _logNotifyChar;
  BluetoothCharacteristic? _modelNumberChar;
  BluetoothCharacteristic? _serialNumberChar;
  BluetoothCharacteristic? _firmwareRevisionChar;
  BluetoothCharacteristic? _hardwareRevisionChar;
  BluetoothCharacteristic? _softwareRevisionChar;
  BluetoothCharacteristic? _manufacturerNameChar;

  final Map<String, StreamSubscription<List<int>>> _notifySubscriptions = {};
  final Map<String, Completer<List<int>>> _pendingRequests = {};
  final Map<String, List<List<int>>> _packetBuffers = {};
  final _disconnectController = StreamController<Lw003DisconnectEvent>.broadcast();
  final _storageNotifyController =
      StreamController<Lw003StorageNotifyParseResult>.broadcast();
  final _logNotifyController = StreamController<String>.broadcast();
  var _logNotifyEnabled = false;
  StreamSubscription<BluetoothConnectionState>? _connectionStateSubscription;
  Future<void> _requestChain = Future<void>.value();
  Lw003DisconnectEvent? _pendingDisconnectEvent;
  var _disconnectEventEmitted = false;
  Timer? _disconnectEmitTimer;

  Stream<Lw003DisconnectEvent> get disconnectEvents => _disconnectController.stream;

  Stream<Lw003StorageNotifyParseResult> get storageNotifyEvents =>
      _storageNotifyController.stream;

  Stream<String> get logNotifyEvents => _logNotifyController.stream;

  bool get isLogNotifyEnabled => _logNotifyEnabled;

  BluetoothDevice? get device => _device;
  bool get isConnected => _device?.isConnected ?? false;

  /// Call after a successful reboot write so the disconnect dialog still shows
  /// type 0x04 when the firmware does not send aa01 notify before link loss.
  void stageRebootDisconnect() {
    if (_disconnectEventEmitted) {
      return;
    }
    _pendingDisconnectEvent = Lw003DisconnectEvent.reboot;
  }

  Future<void> connectWithRetry(BluetoothDevice device) async {
    _device = device;
    _resetDisconnectEventState();
    final deadline = DateTime.now().add(Lw003ProtocolConstants.connectTotalTimeout);
    Object? lastError;

    for (var attempt = 0; attempt < Lw003ProtocolConstants.connectMaxAttempts; attempt++) {
      final remaining = deadline.difference(DateTime.now());
      if (remaining <= Duration.zero) {
        throw TimeoutException(
          'Connection timed out after ${Lw003ProtocolConstants.connectTotalTimeout.inSeconds}s',
        );
      }

      try {
        if (device.isConnected) {
          await device.disconnect();
        }
      await device.connect(
          timeout: remaining,
          autoConnect: false,
        );
        if (Platform.isAndroid) {
          await device.requestMtu(247);
        }
        await _discoverServices(device);
        await _enableNotifications();
        // Match Android: wait briefly after connect before sending protocol frames.
        await Future<void>.delayed(const Duration(milliseconds: 500));
        _listenConnectionState(device);
        return;
      } catch (error) {
        lastError = error;
        debugPrint('LW003 connect attempt ${attempt + 1} failed: $error');
        if (attempt < Lw003ProtocolConstants.connectMaxAttempts - 1) {
          await Future<void>.delayed(
            const Duration(milliseconds: Lw003ProtocolConstants.connectRetryDelayMs),
          );
        }
      }
    }

    throw lastError ?? Exception('Connection failed');
  }

  Future<void> disconnect() async {
    await _clearSubscriptions();
    final device = _device;
    _device = null;
    if (device != null && device.isConnected) {
      await device.disconnect();
    }
  }

  Future<bool> verifyPassword(String password) async {
    final characteristic = _requireCharacteristic(_passwordChar, 'password');
    final response = await _sendFrame(
      characteristic: characteristic,
      payload: Lw003ProtocolCodec.buildPasswordFrame(password),
      cmd: Lw003ProtocolConstants.passwordCmd,
      subCmd: Lw003ProtocolConstants.passwordSubCmd,
      matcher: Lw003ProtocolCodec.isPasswordSuccess,
    );
    return Lw003ProtocolCodec.isPasswordSuccess(response);
  }

  Future<Lw003ParamResult> readParam({
    required int cmd,
    required int subCmd,
    Lw003ParamChannel channel = Lw003ParamChannel.runtime,
    bool packet = false,
  }) async {
    final characteristic = _characteristicForChannel(channel);
    final response = await _sendFrame(
      characteristic: characteristic,
      payload: Lw003ProtocolCodec.buildReadFrame(
        cmd: cmd,
        subCmd: subCmd,
        packet: packet,
      ),
      cmd: cmd,
      subCmd: subCmd,
    );
    final parsed = Lw003ProtocolCodec.parseReadResponse(response);
    if (parsed == null) {
      throw Lw003ProtocolException('Invalid read response for 0x${cmd.toRadixString(16)}${subCmd.toRadixString(16)}');
    }
    return Lw003ParamResult(
      cmd: parsed.cmd,
      subCmd: parsed.subCmd,
      data: parsed.data,
      raw: response,
    );
  }

  Future<bool> writeParam({
    required int cmd,
    required int subCmd,
    required List<int> data,
    Lw003ParamChannel channel = Lw003ParamChannel.runtime,
    bool packet = false,
  }) async {
    final characteristic = _characteristicForChannel(channel);
    final response = await _sendFrame(
      characteristic: characteristic,
      payload: Lw003ProtocolCodec.buildWriteFrame(
        cmd: cmd,
        subCmd: subCmd,
        data: data,
        packet: packet,
      ),
      cmd: cmd,
      subCmd: subCmd,
      matcher: (value) => Lw003ProtocolCodec.isWriteSuccess(value, cmd, subCmd),
    );
    return Lw003ProtocolCodec.isWriteSuccess(response, cmd, subCmd);
  }

  Future<String> readDeviceInfoString(
    BluetoothCharacteristic characteristic, {
    required String name,
  }) async {
    final value = await characteristic.read();
    Lw003ProtocolLogger.logGattRead(name: name, value: value);
    return String.fromCharCodes(value.where((b) => b != 0)).trim();
  }

  Future<String> readModelNumber() => readDeviceInfoString(
        _requireCharacteristic(_modelNumberChar, 'model number'),
        name: 'modelNumber',
      );
  Future<String> readSerialNumber() => readDeviceInfoString(
        _requireCharacteristic(_serialNumberChar, 'serial number'),
        name: 'serialNumber',
      );
  Future<String> readFirmwareRevision() => readDeviceInfoString(
        _requireCharacteristic(_firmwareRevisionChar, 'firmware revision'),
        name: 'firmwareRevision',
      );
  Future<String> readHardwareRevision() => readDeviceInfoString(
        _requireCharacteristic(_hardwareRevisionChar, 'hardware revision'),
        name: 'hardwareRevision',
      );
  Future<String> readSoftwareRevision() => readDeviceInfoString(
        _requireCharacteristic(_softwareRevisionChar, 'software revision'),
        name: 'softwareRevision',
      );
  Future<String> readManufacturerName() => readDeviceInfoString(
        _requireCharacteristic(_manufacturerNameChar, 'manufacturer name'),
        name: 'manufacturerName',
      );

  Future<void> _discoverServices(BluetoothDevice device) async {
    final services = await device.discoverServices();
    final deviceInfo = _findService(services, Lw003Uuids.deviceInfoService);
    final custom = _findService(services, Lw003Uuids.customService);

    if (deviceInfo == null) {
      throw Lw003ProtocolException('Device Information Service not found');
    }
    if (custom == null) {
      throw Lw003ProtocolException('Custom service 0xAA00 not found');
    }

    _modelNumberChar = _findCharacteristic(deviceInfo, Lw003Uuids.modelNumber);
    _serialNumberChar = _findCharacteristic(deviceInfo, Lw003Uuids.serialNumber);
    _firmwareRevisionChar = _findCharacteristic(deviceInfo, Lw003Uuids.firmwareRevision);
    _hardwareRevisionChar = _findCharacteristic(deviceInfo, Lw003Uuids.hardwareRevision);
    _softwareRevisionChar = _findCharacteristic(deviceInfo, Lw003Uuids.softwareRevision);
    _manufacturerNameChar = _findCharacteristic(deviceInfo, Lw003Uuids.manufacturerName);

    _passwordChar = _findCharacteristic(custom, Lw003Uuids.password);
    _disconnectChar = _findCharacteristic(custom, Lw003Uuids.disconnectNotify);
    _paramsChar = _findCharacteristic(custom, Lw003Uuids.params);
    _storageDataNotifyChar = _findCharacteristic(custom, Lw003Uuids.storageDataNotify);
    _logNotifyChar = _findCharacteristic(custom, Lw003Uuids.logNotify);

    if (_passwordChar == null || _paramsChar == null || _disconnectChar == null) {
      throw Lw003ProtocolException('Required custom characteristics not found');
    }
  }

  Future<void> _enableNotifications() async {
    await _subscribeCharacteristic(_passwordChar!, 'password');
    await _subscribeCharacteristic(_disconnectChar!, 'disconnect');
    debugPrint('[LW003 BLE] disconnect notify enabled on ${Lw003Uuids.disconnectNotify}');
    await _subscribeCharacteristic(_paramsChar!, 'params');
    if (_storageDataNotifyChar != null) {
      await _subscribeCharacteristic(_storageDataNotifyChar!, 'storageData');
    }
  }

  Future<void> _subscribeCharacteristic(
    BluetoothCharacteristic characteristic,
    String key,
  ) async {
    await characteristic.setNotifyValue(true);
    await _notifySubscriptions[key]?.cancel();
    _notifySubscriptions[key] = characteristic.onValueReceived.listen(
      (value) => _handleNotification(key, value),
    );
  }

  void _handleNotification(String key, List<int> value) {
    if (value.isEmpty) {
      return;
    }

    if (key == 'log') {
      if (_logNotifyEnabled) {
        _logNotifyController.add(utf8.decode(value, allowMalformed: true));
      }
      return;
    }

    if (key == 'disconnect') {
      Lw003ProtocolLogger.logDisconnectNotify(value);
      final event = Lw003DisconnectEvent.fromNotificationBytes(value);
      if (event != null) {
        _pendingDisconnectEvent = event;
        if (!_disconnectEventEmitted) {
          _disconnectEmitTimer?.cancel();
          _disconnectEmitTimer = null;
          _emitDisconnectEvent();
        }
      }
      return;
    }

    if (key == 'storageData') {
      Lw003ProtocolLogger.logRx(channel: key, payload: value);
      final parsed = Lw003DataCodec.parseStorageNotify(value);
      if (parsed != null) {
        _storageNotifyController.add(parsed);
      }
      return;
    }

    if (value[0] == Lw003ProtocolConstants.headPacket) {
      Lw003ProtocolLogger.logRx(channel: key, payload: value, partialPacket: true);
      final requestKey = _requestKeyFromPacket(value);
      _packetBuffers.putIfAbsent(requestKey, () => []).add(value);
      final packets = _packetBuffers[requestKey]!;
      final expectedCount = value[4];
      if (packets.length >= expectedCount) {
        final merged = Lw003ProtocolCodec.reassemblePacketResponses(packets);
        _packetBuffers.remove(requestKey);
        Lw003ProtocolLogger.logRx(channel: key, payload: merged);
        _completeRequest(requestKey, merged);
      }
      return;
    }

    Lw003ProtocolLogger.logRx(channel: key, payload: value);
    final requestKey = _requestKeyFromFrame(value);
    _completeRequest(requestKey, value);
  }

  Future<List<int>> _sendFrame({
    required BluetoothCharacteristic characteristic,
    required List<int> payload,
    required int cmd,
    required int subCmd,
    bool Function(List<int> value)? matcher,
  }) {
    return _enqueueRequest(() async {
      if (!isConnected) {
        throw Lw003ProtocolException('Device is not connected');
      }
      final requestKey = _requestKey(cmd, subCmd);
      final completer = Completer<List<int>>();
      _pendingRequests[requestKey] = completer;

      try {
        Lw003ProtocolLogger.logTx(
          channel: _channelNameForCharacteristic(characteristic),
          cmd: cmd,
          subCmd: subCmd,
          payload: payload,
        );
        final withoutResponse = _shouldWriteWithoutResponse(characteristic);
        await characteristic.write(payload, withoutResponse: withoutResponse);
        final response = await completer.future.timeout(
          Lw003ProtocolConstants.requestTimeout,
          onTimeout: () {
            Lw003ProtocolLogger.logError('Request timeout for $requestKey');
            throw Lw003ProtocolTimeoutException(requestKey);
          },
        );
        if (matcher != null && !matcher(response)) {
          Lw003ProtocolLogger.logError('Unexpected response for $requestKey');
          throw Lw003ProtocolException('Unexpected response for $requestKey');
        }
        return response;
      } finally {
        _pendingRequests.remove(requestKey);
        _packetBuffers.remove(requestKey);
      }
    });
  }

  Future<T> _enqueueRequest<T>(Future<T> Function() action) {
    final task = _requestChain.then((_) => action());
    _requestChain = task.then((_) {}, onError: (_) {});
    return task;
  }

  bool _shouldWriteWithoutResponse(BluetoothCharacteristic characteristic) {
    final properties = characteristic.properties;
    if (properties.write) {
      return false;
    }
    return properties.writeWithoutResponse;
  }

  void _completeRequest(String requestKey, List<int> value) {
    final completer = _pendingRequests[requestKey];
    if (completer != null && !completer.isCompleted) {
      completer.complete(value);
    }
  }

  BluetoothCharacteristic _characteristicForChannel(Lw003ParamChannel channel) {
    switch (channel) {
      case Lw003ParamChannel.runtime:
        return _requireCharacteristic(_paramsChar, 'params');
      case Lw003ParamChannel.storageData:
        return _requireCharacteristic(_storageDataNotifyChar, 'storage data');
    }
  }

  BluetoothService? _findService(List<BluetoothService> services, String uuid) {
    final target = Guid(uuid);
    for (final service in services) {
      if (service.uuid == target) {
        return service;
      }
    }
    return null;
  }

  BluetoothCharacteristic? _findCharacteristic(
    BluetoothService service,
    String uuid,
  ) {
    final target = Guid(uuid);
    for (final characteristic in service.characteristics) {
      if (characteristic.uuid == target) {
        return characteristic;
      }
    }
    return null;
  }

  BluetoothCharacteristic _requireCharacteristic(
    BluetoothCharacteristic? characteristic,
    String name,
  ) {
    if (characteristic == null) {
      throw Lw003ProtocolException('$name characteristic unavailable');
    }
    return characteristic;
  }

  String _channelNameForCharacteristic(BluetoothCharacteristic characteristic) {
    if (identical(characteristic, _passwordChar)) return 'password';
    if (identical(characteristic, _paramsChar)) return 'params';
    if (identical(characteristic, _storageDataNotifyChar)) return 'storageData';
    return characteristic.uuid.toString();
  }

  String _requestKey(int cmd, int subCmd) => '${cmd.toRadixString(16)}_${subCmd.toRadixString(16)}';

  String _requestKeyFromFrame(List<int> value) {
    if (value.length < 4) {
      return 'unknown';
    }
    return _requestKey(value[2], value[3]);
  }

  String _requestKeyFromPacket(List<int> value) {
    if (value.length < 4) {
      return 'unknown';
    }
    return _requestKey(value[2], value[3]);
  }

  void _listenConnectionState(BluetoothDevice device) {
    _connectionStateSubscription?.cancel();
    _connectionStateSubscription = device.connectionState.listen((state) {
      if (state == BluetoothConnectionState.disconnected) {
        _scheduleDisconnectEvent();
      }
    });
  }

  void _resetDisconnectEventState() {
    _disconnectEmitTimer?.cancel();
    _disconnectEmitTimer = null;
    _pendingDisconnectEvent = null;
    _disconnectEventEmitted = false;
  }

  /// Wait briefly so CHAR_DISCONNECTED_NOTIFY (e.g. reboot type 0x04) can arrive
  /// before emitting a generic disconnect — matches native DeviceInfoActivity flow.
  void _scheduleDisconnectEvent() {
    if (_disconnectEventEmitted) {
      return;
    }
    _disconnectEmitTimer?.cancel();
    _disconnectEmitTimer = Timer(
      const Duration(milliseconds: 500),
      () {
        _disconnectEmitTimer = null;
        _emitDisconnectEvent();
      },
    );
  }

  void _emitDisconnectEvent() {
    if (_disconnectEventEmitted) {
      return;
    }
    _disconnectEventEmitted = true;
    _disconnectEmitTimer?.cancel();
    _disconnectEmitTimer = null;
    final event = _pendingDisconnectEvent ?? Lw003DisconnectEvent.generic;
    _pendingDisconnectEvent = null;
    _disconnectController.add(event);
  }

  /// Native `enableLogNotify()` on CHAR_LOG (0xAA04).
  Future<void> enableLogNotify() async {
    final characteristic = _logNotifyChar;
    if (characteristic == null) {
      throw Lw003ProtocolException('Log notify characteristic unavailable');
    }
    await characteristic.setNotifyValue(true);
    if (!_notifySubscriptions.containsKey('log')) {
      await _subscribeCharacteristic(characteristic, 'log');
    }
    _logNotifyEnabled = true;
  }

  /// Native `disableLogNotify()`.
  Future<void> disableLogNotify() async {
    _logNotifyEnabled = false;
    final characteristic = _logNotifyChar;
    if (characteristic != null) {
      try {
        await characteristic.setNotifyValue(false);
      } catch (_) {}
    }
    await _notifySubscriptions['log']?.cancel();
    _notifySubscriptions.remove('log');
  }

  Future<void> _clearSubscriptions() async {
    _logNotifyEnabled = false;
    _resetDisconnectEventState();
    await _connectionStateSubscription?.cancel();
    _connectionStateSubscription = null;
    for (final subscription in _notifySubscriptions.values) {
      await subscription.cancel();
    }
    _notifySubscriptions.clear();
    for (final completer in _pendingRequests.values) {
      if (!completer.isCompleted) {
        completer.completeError(
          Lw003ProtocolException('Connection closed'),
        );
      }
    }
    _pendingRequests.clear();
    _packetBuffers.clear();
  }
}

enum Lw003ParamChannel {
  runtime,
  storageData,
}

class Lw003ParamResult {
  const Lw003ParamResult({
    required this.cmd,
    required this.subCmd,
    required this.data,
    required this.raw,
  });

  final int cmd;
  final int subCmd;
  final List<int> data;
  final List<int> raw;

  int get key => ((cmd & 0xFF) << 8) | (subCmd & 0xFF);
}

class Lw003ProtocolException implements Exception {
  Lw003ProtocolException(this.message);

  final String message;

  @override
  String toString() => 'Lw003ProtocolException: $message';
}

/// BLE param read/write did not receive a response in time (native export uses "Failed").
class Lw003ProtocolTimeoutException extends TimeoutException {
  Lw003ProtocolTimeoutException(String requestKey)
      : super(requestKey, Lw003ProtocolConstants.requestTimeout);

  static const userMessage = 'Failed';
}
