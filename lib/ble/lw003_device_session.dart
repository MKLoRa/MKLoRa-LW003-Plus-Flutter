import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import '../models/ble_device_info.dart';
import 'lw003_ble_client.dart';
import 'lw003_export_data_store.dart';
import 'lw003_protocol_api.dart';

class Lw003DeviceSession {
  Lw003DeviceSession._({
    required this.deviceInfo,
    required this.client,
    required this.protocol,
    required this.deviceInfoApi,
  });

  final BleDeviceInfo deviceInfo;
  final Lw003BleClient client;
  final Lw003ProtocolApi protocol;
  final Lw003DeviceInfoApi deviceInfoApi;
  final Lw003ExportDataStore exportData = Lw003ExportDataStore();

  static Lw003DeviceSession? _active;

  static Lw003DeviceSession? get active => _active;

  static Future<Lw003DeviceSession> connect({
    required BleDeviceInfo deviceInfo,
    String? password,
  }) async {
    final bluetoothDevice = BluetoothDevice.fromId(deviceInfo.id.str);
    final client = Lw003BleClient();

    await client.connectWithRetry(bluetoothDevice);

    if (password != null && password.isNotEmpty) {
      final verified = await client.verifyPassword(password);
      if (!verified) {
        await client.disconnect();
        throw Lw003ProtocolException('Password verification failed');
      }
    }

    final session = Lw003DeviceSession._(
      deviceInfo: deviceInfo,
      client: client,
      protocol: Lw003ProtocolApi(client),
      deviceInfoApi: Lw003DeviceInfoApi(client),
    );
    _active = session;
    return session;
  }

  Future<void> disconnect() async {
    await client.disconnect();
    clearActiveIfMatches(this);
  }

  static void clearActiveIfMatches(Lw003DeviceSession session) {
    if (_active == session) {
      _active = null;
    }
  }
}
