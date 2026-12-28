import 'package:bluetooth_device_finder/domain/bluetooth_repository.dart';
import 'package:bluetooth_device_finder/domain/bluetooth_status.dart';
import 'package:bluetooth_device_finder/domain/found_device.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

/// Talks to the hardware with the flutter_blue_plus plugin, which also asks for
/// the Bluetooth permissions when they are needed.
class FlutterBluePlusRepository implements BluetoothRepository {
  static const _scanDuration = Duration(seconds: 15);

  @override
  Stream<BluetoothStatus> watchStatus() async* {
    if (!await FlutterBluePlus.isSupported) {
      yield BluetoothStatus.unsupported;
      return;
    }

    yield* FlutterBluePlus.adapterState.map(
      (state) => switch (state) {
        BluetoothAdapterState.on => BluetoothStatus.on,
        BluetoothAdapterState.off ||
        BluetoothAdapterState.turningOff => BluetoothStatus.off,
        BluetoothAdapterState.unauthorized => BluetoothStatus.unauthorized,
        BluetoothAdapterState.unavailable => BluetoothStatus.unsupported,
        BluetoothAdapterState.unknown ||
        BluetoothAdapterState.turningOn => BluetoothStatus.checking,
      },
    );
  }

  @override
  Stream<bool> watchScanning() => FlutterBluePlus.isScanning;

  @override
  Stream<List<FoundDevice>> watchDevices() => FlutterBluePlus.scanResults.map(
    (results) => [
      for (final result in results)
        FoundDevice(
          id: result.device.remoteId.str,
          name: _nameOf(result),
          rssi: result.rssi,
        ),
    ],
  );

  /// The system may not know the name of a device it sees for the first time.
  /// The device can still send its name during the scan.
  String _nameOf(ScanResult result) {
    final systemName = result.device.platformName;
    return systemName.isEmpty ? result.advertisementData.advName : systemName;
  }

  @override
  Stream<bool> watchConnection(String deviceId) => BluetoothDevice.fromId(
    deviceId,
  ).connectionState.map((state) => state == BluetoothConnectionState.connected);

  @override
  Future<void> turnOn() => FlutterBluePlus.turnOn();

  @override
  Future<void> startScan() => FlutterBluePlus.startScan(timeout: _scanDuration);

  @override
  Future<void> stopScan() => FlutterBluePlus.stopScan();

  // The plugin is free for personal and open source use. Commercial apps need
  // a paid license, see https://pub.dev/packages/flutter_blue_plus/license.
  @override
  Future<void> connect(String deviceId) =>
      BluetoothDevice.fromId(deviceId).connect(license: License.free);

  @override
  Future<void> disconnect(String deviceId) =>
      BluetoothDevice.fromId(deviceId).disconnect();
}
