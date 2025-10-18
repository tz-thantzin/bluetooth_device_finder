import 'dart:async';
import 'dart:developer';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class BluetoothRepository {
  late StreamSubscription<BluetoothAdapterState> _adapterStateSubscription;
  final StreamController<BluetoothAdapterState> _adapterStateController =
      StreamController<BluetoothAdapterState>.broadcast();

  StreamSubscription<List<ScanResult>>? _scanSubscription;

  BluetoothRepository() {
    // Initialize subscription once in constructor
    _adapterStateSubscription = FlutterBluePlus.adapterState.listen((state) {
      _adapterStateController.add(state); // re-emit via controller
    });
  }

  Future<bool> isBluetoothSupport() async {
    return await FlutterBluePlus.isSupported;
  }

  Stream<BluetoothAdapterState> adapterStateStream() {
    return _adapterStateController.stream;
  }

  Stream<List<ScanResult>> scanDevices() {
    // Stop any previous scan before starting a new one
    _scanSubscription?.cancel();

    // Start scan
    FlutterBluePlus.startScan(androidScanMode: AndroidScanMode.lowLatency);

    // Create a stream controller to re-emit scan results
    final controller = StreamController<List<ScanResult>>();

    // Store the subscription for later cancellation
    _scanSubscription = FlutterBluePlus.onScanResults.listen((results) {
      controller.add(results);
    });

    // When the stream is closed, stop scanning automatically
    controller.onCancel = () async {
      await stopScan();
    };

    return controller.stream;
  }

  Future<void> stopScan() async {
    await FlutterBluePlus.stopScan();
    await _scanSubscription?.cancel();
    _scanSubscription = null;
  }

  Future<void> dispose() async {
    await _adapterStateSubscription.cancel();
    await _adapterStateController.close();
    await _scanSubscription?.cancel();
  }

  Future<BluetoothDevice> connect(BluetoothDevice device) async {
    await device.connect(autoConnect: false, license: License.free);
    return device;
  }

  Future<int?> getBatteryLevel(BluetoothDevice device) async {
    try {
      List<BluetoothService> services = await device.discoverServices();
      for (var service in services) {
        for (var char in service.characteristics) {
          // Battery characteristic UUID (0x2A19)
          if (char.uuid.toString().toLowerCase().contains("2a19")) {
            var value = await char.read();
            return value.isNotEmpty ? value.first : null;
          }
        }
      }
      return null;
    } catch (e, st) {
      log("Error reading battery", error: e, stackTrace: st);
      return null;
    }
  }
}
