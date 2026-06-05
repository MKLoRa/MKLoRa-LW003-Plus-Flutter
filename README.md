# MKLoRa LW003 Plus Flutter

Flutter client for **LW003 Plus** (variants A / B). Supports BLE scanning, connection, parameter read/write, disconnect notifications, local storage data sync, debugger log sync, decoder export, and Nordic DFU firmware updates on Android and iOS physical devices.

Native Android reference project: `LW003_Plus_Android`.

## Requirements

- Flutter SDK `^3.12.0`
- Android / iOS **physical device** (simulators do not support BLE)
- iOS: grant Bluetooth permission on first launch; run `pod install` in `ios/` when using CocoaPods

## Quick Start

```bash
flutter pub get
flutter run
```

The app opens on the scan page. Tap **CONNECT** on a device to connect and open the detail page.

---

## Project Structure

```
lib/
├── ble/                    # BLE connection and LW003 protocol layer
│   ├── lw003_ble_client.dart       # Connect, read/write frames, Notify handling
│   ├── lw003_protocol_api.dart     # Generic readParam / writeParam
│   ├── lw003_protocol_named_api.dart  # Named helpers (readLoraMode, etc.)
│   ├── lw003_device_session.dart   # Session wrapper (connection + API entry)
│   ├── lw003_protocol_logger.dart  # Debug protocol logging
│   ├── lw003_data_codec.dart       # Payload encode/decode (filters, storage notify)
│   ├── lw003_export_data_store.dart # In-memory tracked log cache
│   ├── lw003_tracked_file.dart     # tracked.txt persistence (Local Data Sync)
│   ├── lw003_log_paths.dart        # Debugger log file paths
│   ├── lw003_decoder_export.dart   # TTN decoder / HTML templates (export & Decode UI)
│   ├── lw003_payload_flags.dart    # Payload flags for decoder export
│   └── lw003_disconnect_event.dart # Disconnect notify parsing
├── dfu/                    # Nordic DFU upgrade
├── models/                 # Scan result models
├── viewmodels/             # Scan page ViewModel
└── ui/                     # Pages and widgets
    ├── pages/
    │   ├── ble_scan_page.dart
    │   ├── about_page.dart       # About → **Decode** opens decoder tool
    │   ├── decoder_page.dart     # Raw hex + port → JSON decode (WebView)
    │   └── device_detail/        # LoRa / Scanner / General / Device tabs
    └── utils/
        └── lw003_email_share.dart  # Email share (decoder export, debugger logs)
```

Bundled assets (copied to app documents on first use, aligned with native `DecoderModule`):

- `assets/decoder/LW003_Plus_Decoder_TTN.js`
- `assets/html/decoder.html`

---

## 1. Scanning for Devices

Scanning is handled by `BleScanViewModel` via `flutter_blue_plus`, filtering LW003 advertisements by:

- Service Data UUID: `0000aa19-0000-1000-8000-00805f9b34fb`
- Parsed fields (16-byte payload, aligned with native `AdvInfoAnalysisImpl`):
  - `deviceType` at byte 0 (`0x00` PRO-A, `0x10` PRO-B, `0x20` PRO-C)
  - `macAddress` at bytes 1–6 (used on scan list for iOS compatibility)
  - `lowPowerState` at byte 7
  - `batteryPercent` at byte 8
  - `batteryVoltageMv` at bytes 9–10 (mV, 0.001V precision)
  - `passwordEnabled` at byte 11
  - `temperature` / `humidity` at bytes 12–15 when not `0xFFFF`
  - Scan interval derived from successive advertisement timestamps

### Usage in UI Code

```dart
final vm = BleScanViewModel();
await vm.init(context);                    // Start scanning
await vm.startScan(context: context, clearDevices: true);
vm.stopScan();

final devices = vm.filteredDevices;        // Sorted by RSSI
await vm.applyFilter(context: context, keyword: 'LW003', rssiDbm: -80);
```

### Scan Result Model

```dart
for (final device in vm.filteredDevices) {
  print(device.name);
  print(device.macAddress);       // From advertisement Service Data
  print('${device.rssi}dBm');
  print(device.scanIntervalLabel);  // "<->N/A" or "<->1234ms"
  print(device.passwordEnabled);    // Whether a password is required
  print(device.deviceType);         // 0x00 / 0x10 / 0x20
}
```

---

## 2. Connecting to a Device

Scanning stops before connecting. A GATT connection is established and the password is verified when required. Returns a `Lw003DeviceSession`.

```dart
import 'package:lw003plus_flutter/ble/lw003.dart';

// Pick a device from the scan list
final device = vm.filteredDevices.first;

// If device.passwordEnabled == true, prompt the user for a password first
final session = await vm.connectDevice(
  context: context,
  device: device,
  password: device.passwordEnabled ? '123456' : null,
);

// Or use the lower-level API directly
final session = await Lw003DeviceSession.connect(
  deviceInfo: device,
  password: '123456',
);
```

After a successful connection:

- `session.protocol` — parameter read/write API
- `session.deviceInfoApi` — standard Device Information characteristics (model, firmware version, etc.)
- `session.client.disconnectEvents` — device-initiated disconnect notifications
- `session.client.storageNotifyEvents` — local storage data sync (AA05 notify)
- `session.client.logNotifyEvents` — debugger log text chunks (AA04 notify)
- `session.exportData` — in-memory cache for Local Data Sync UI

Connection details (`Lw003BleClient.connectWithRetry`):

- Up to 5 retries, 50s total timeout
- Android requests MTU 247; iOS negotiates MTU automatically
- Waits 500ms after connect before sending protocol frames

---

## 3. Reading and Writing Protocol Parameters

Frame format: `ED [flag] [cmd] [subCmd] [len] [data...]`

- `flag=0x00` read, `flag=0x01` write, `flag=0x02` notify
- Responses arrive asynchronously via Notify characteristics
- Multi-packet responses use head `0xEE` and are reassembled automatically

Parameter keys follow native `ParamsKeyEnum` in `LW003_B_Pro_Android` (`lib/ble/lw003_param_key.dart`).

### 3.1 Named API (Recommended)

`Lw003ProtocolNamedReadApi` / `Lw003ProtocolNamedWriteApi` provide semantic methods for each parameter:

```dart
final api = session.protocol;

// Read LoRa mode (OTAA=2, ABP=1)
final mode = await api.readLoraMode();
print(Lw003ParamHelpers.uint8(mode.data));   // Payload bytes
print(mode.raw);                             // Full response frame

// Read LoRa region
final region = await api.readLoraRegion();

// Read advertisement name
final advName = await api.readAdvName();
print(Lw003ParamHelpers.bytesToString(advName.data));

// Write time zone (picker index → device byte, see timeZoneBytesFromIndex)
final ok = await api.writeTimeZone(Lw003ParamHelpers.timeZoneBytesFromIndex(32));
if (ok) print('write success');

// Write LoRa OTAA mode
await api.writeLoraMode([2]);

// Write heartbeat interval (2-byte big-endian minutes, native setHeartBeatInterval)
await api.writeHeartbeatInterval(10);

// Sync UTC time (called automatically when entering the detail page)
await api.syncTime();

// Trigger reboot (some writes require reboot to take effect)
await api.writeRebootEmpty();
```

Integer payloads use **big-endian** byte order (`Lw003ParamHelpers.uint16Bytes`, `int32Bytes`, `bytesToInt`), matching native `MokoUtils.toInt` / `toByteArray`.

### 3.2 Generic API

Read and write any parameter via `Lw003ParamKey`:

```dart
// Read
final result = await api.readParam(Lw003ParamKey.advTxPower);
final txPower = Lw003ParamHelpers.byte0(result.data);

// Write via named helper when available
await api.writeHeartbeatInterval(5);
```

### 3.3 GATT Device Information

```dart
final info = session.deviceInfoApi;
final model = await info.readModelNumber();
final firmware = await info.readFirmwareRevision();
final software = await info.readSoftwareRevision();
```

### 3.4 Return Values

| Type | Field | Description |
|------|-------|-------------|
| `Lw003ParamResult` | `data` | Parsed payload bytes |
| | `raw` | Full frame returned by the device |
| | `cmd` / `subCmd` | Parameter command bytes |
| `writeParam` | returns `bool` | `true` when write ACK byte is `0x01` |

Common parsing helpers are in `Lw003ParamHelpers`: `uint8`, `uint16`, `int32`, `bytesToInt`, `bytesToString`, `hexToBytes`, etc.

---

## 4. Receiving Data (Notify)

Device responses and push data are delivered via BLE Notify. `Lw003BleClient` matches incoming frames to pending requests and completes the corresponding `Future`.

### 4.1 Protocol Responses (AA02 params)

Each `readParam` / `writeParam` call:

1. Writes a request frame to the params characteristic (TX)
2. Waits for a Notify response with the same `cmd/subCmd` (RX)
3. Reassembles multi-packet responses when `head=0xEE`

You do not need to subscribe to the params characteristic manually — use the API directly.

### 4.2 Disconnect Notifications (AA01)

Listen for device-initiated disconnects via `session.client.disconnectEvents`:

```dart
session.client.disconnectEvents.listen((event) {
  print('type=${event.type}');
  print(event.message);
  // type: 1=password timeout 2=password changed 3=3-min idle 4=reboot 5=factory reset
});
```

Example raw Notify frame:

```
ED 02 00 01 01 04   → type=4, device rebooted
```

The detail page handles this globally: on any sub-page, a dialog is shown and the user is returned to the scan page to rescan after confirming.

### 4.3 Local Data Sync (AA05 storage)

Storage notify frames are parsed by `Lw003DataCodec.parseStorageNotify` and exposed on `session.client.storageNotifyEvents`:

```dart
session.client.storageNotifyEvents.listen((event) {
  if (event.records != null) {
    session.exportData.appendRecords(event.records!, insertAtHead: false);
  }
  if (event.totalSum != null) {
    session.exportData.totalSum = event.totalSum;
  }
});
```

UI flow (Device tab → **Local Data Sync**, aligned with native `ExportDataActivity`):

1. **Start** — `readStorageData(days)`; list shows parsed `Time` / `Raw Data`; **Sync** becomes **Stop**; **Start** disabled
2. **Stop** — `setStorageSyncEnabled(false)`; **Start** enabled again; user may change **Time** and restart
3. **Export** — writes cache to `{appDocuments}/LW003Plus/tracked.txt`, then opens the system share sheet

### 4.4 Debugger Log (AA04)

Enable log notify on `CHAR_LOG` (`0xAA04`), append UTF-8 chunks, save under `{appDocuments}/LW003Plus/{MAC}/`:

```dart
await session.client.enableLogNotify();
session.client.logNotifyEvents.listen((chunk) => buffer.write(chunk));
await session.client.disableLogNotify();
```

UI: **Device tab → System Information → Debugger Mode** (`LogDataActivity`). Start/Stop sync, up to 10 local `.txt` files, delete/export selected logs.

---

## 5. Disconnecting

### Manual Disconnect

```dart
await session.disconnect();
// or
await vm.disconnectDevice();
await vm.onReturnedFromDetail(context);  // Disconnect + clear list and rescan
```

### Unexpected Disconnect

When the device sends a disconnect Notify or the BLE link drops, `disconnectEvents` emits an event. The detail page flow:

1. Show a dialog (OK only)
2. Call `session.disconnect()`
3. `popUntil` back to the scan page
4. Scan page `onReturnedFromDetail` restarts scanning

Disconnect events are ignored during DFU to avoid false dialogs.

---

## 6. DFU Firmware Update

UI entry: **Device tab → System Information → DFU**

Flow (`Lw003DfuService` + `nordic_dfu`):

1. User selects a `.zip` firmware package
2. MAC address is saved; current GATT connection is closed
3. DFU progress dialog is shown
4. Nordic DFU starts using the MAC address
5. Success: shows *Update firmware successfully! Please reconnect the device.* and returns to the scan page
6. Failure: error shown via SnackBar

### Code Example

```dart
import 'package:lw003plus_flutter/dfu/lw003_dfu_coordinator.dart';
import 'package:lw003plus_flutter/dfu/lw003_dfu_service.dart';

Lw003DfuCoordinator.begin(mac: device.macAddress);
await session.disconnect();

await Lw003DfuService.start(
  address: device.macAddress,
  filePath: '/path/to/firmware.zip',
  onStatus: (status) => print(status),    // Connecting..., Progress:45%
  onProgress: (percent) => print('$percent%'),
);

Lw003DfuCoordinator.end();
// Rescan and reconnect after the update completes
```

Notes:

- Firmware package must be a **ZIP** file
- Do not rely on the original GATT session during DFU; the device reboots when done
- On iOS, disable Swift Package Manager in `pubspec.yaml` to use the CocoaPods NordicDFU build

---

## 7. Debug Protocol Logging

In debug builds, the console prints all TX/RX frames for protocol inspection:

```
[LW003 TX] params | READ loraMode (0x0502) | frame=ED 00 05 02 00
[LW003 RX] params | loraMode (0x0502) | frame=ED 00 05 02 01 02 | data=02
```

Disable logging:

```dart
Lw003ProtocolLogger.enabled = false;
```

---

## 8. Permissions

| Platform | Permissions |
|----------|-------------|
| Android | `BLUETOOTH_SCAN`, `BLUETOOTH_CONNECT`, location (required for scanning) |
| iOS | `NSBluetoothAlwaysUsageDescription` (configured in Info.plist) |

---

## 9. Typical Flow

```
Scan page
  └─ startScan → device list (Service Data AA1E)
  └─ connectDevice → Lw003DeviceSession
       └─ Detail page (LoRa / Scanner / General Settings / Device Settings)
            ├─ protocol.readXxx / writeXxx
            ├─ storageNotifyEvents → Local Data Sync list
            ├─ logNotifyEvents → Debugger Mode files
            ├─ disconnectEvents → dialog → back to scan page
            ├─ System Information → DFU / Decoder Export / Battery / Selftest (hidden)
            └─ DFU → pick zip → upgrade → back to scan page and reconnect

About page (from scan toolbar)
  └─ **Decode** → Decoder page (raw hex + fPort → JSON via bundled HTML decoder)
```


## Repository

- GitHub: [MKLoRa/MKLoRa-LW003-Pro-Flutter](https://github.com/MKLoRa/MKLoRa-LW003-Pro-Flutter)
