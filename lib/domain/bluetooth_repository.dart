import 'package:bluetooth_device_finder/domain/bluetooth_status.dart';
import 'package:bluetooth_device_finder/domain/found_device.dart';

/// Access to the Bluetooth hardware.
///
/// The methods throw an [Exception] when the system refuses a request, for
/// example because the user did not allow Bluetooth access.
abstract interface class BluetoothRepository {
  Stream<BluetoothStatus> watchStatus();

  Stream<bool> watchScanning();

  Stream<List<FoundDevice>> watchDevices();

  /// Emits whether this app is connected to the device.
  Stream<bool> watchConnection(String deviceId);

  /// Asks the user to turn Bluetooth on. Only Android allows this.
  Future<void> turnOn();

  Future<void> startScan();

  Future<void> stopScan();

  Future<void> connect(String deviceId);

  Future<void> disconnect(String deviceId);
}
