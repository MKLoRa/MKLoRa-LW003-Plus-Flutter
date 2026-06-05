import 'lw003_ble_client.dart';
import 'lw003_param_key.dart';

class Lw003ProtocolApi {
  Lw003ProtocolApi(this._client);

  final Lw003BleClient _client;

  Lw003BleClient get client => _client;

  Future<bool> verifyPassword(String password) {
    return _client.verifyPassword(password);
  }

  Future<Lw003ParamResult> readParam(
    Lw003ParamKey key, {
    Lw003ParamChannel channel = Lw003ParamChannel.runtime,
    bool packet = false,
  }) {
    if (!key.canRead) {
      throw Lw003ProtocolException('Parameter ${key.name} is write-only');
    }
    return _client.readParam(
      cmd: key.cmd,
      subCmd: key.subCmd,
      channel: channel,
      packet: packet,
    );
  }

  Future<bool> writeParam(
    Lw003ParamKey key,
    List<int> data, {
    Lw003ParamChannel channel = Lw003ParamChannel.runtime,
    bool packet = false,
  }) {
    if (!key.canWrite) {
      throw Lw003ProtocolException('Parameter ${key.name} is read-only');
    }
    return _client.writeParam(
      cmd: key.cmd,
      subCmd: key.subCmd,
      data: data,
      channel: channel,
      packet: packet,
    );
  }

}

class Lw003DeviceInfoApi {
  Lw003DeviceInfoApi(this._client);

  final Lw003BleClient _client;

  Future<String> readModelNumber() => _client.readModelNumber();
  Future<String> readSerialNumber() => _client.readSerialNumber();
  Future<String> readFirmwareRevision() => _client.readFirmwareRevision();
  Future<String> readHardwareRevision() => _client.readHardwareRevision();
  Future<String> readSoftwareRevision() => _client.readSoftwareRevision();
  Future<String> readManufacturerName() => _client.readManufacturerName();
}
