import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import '../core/utils/permission_util.dart';
import '../data/models/bluetooth_device_model.dart';
import '../data/repositories/bluetooth_repository.dart';

class BluetoothViewModel extends ChangeNotifier {
  final BluetoothRepository _bluetoothRepository = BluetoothRepository();
  StreamSubscription<List<ScanResult>>? _scanSubscription;
  StreamSubscription<BluetoothAdapterState>? _adapterStateSubscription;

  List<BluetoothDeviceModel> devices = [];
  bool isScanning = false;
  bool isConnected = false;
  BluetoothDevice? connectedDevice;

  BluetoothAdapterState adapterState = BluetoothAdapterState.unknown;

  bool get isBluetoothOn => adapterState == BluetoothAdapterState.on;
  bool get isBluetoothOff => adapterState == BluetoothAdapterState.off;

  @override
  void dispose() {
    _scanSubscription?.cancel();
    _adapterStateSubscription?.cancel();
    _bluetoothRepository.dispose();
    super.dispose();
  }

  void initAdapterListener() {
    _adapterStateSubscription = _bluetoothRepository
        .adapterStateStream()
        .listen((state) {
          adapterState = state;
          notifyListeners();
        });
  }

  void turnOnBluetooth() {
    FlutterBluePlus.turnOn();
  }

  Future<bool> isBluetoothSupported() async {
    return await _bluetoothRepository.isBluetoothSupport();
  }

  Future<PermissionStatusResult> startScan() async {
    final status = await PermissionUtil.checkBluetoothPermissions();
    if (status != PermissionStatusResult.granted) return status;

    isScanning = true;
    notifyListeners();

    _scanSubscription = _bluetoothRepository.scanDevices().listen((results) {
      debugPrint('Results ${results.length}');
      devices = results.map((r) {
        debugPrint(
          '${r.device.remoteId}: "${r.advertisementData.advName}" found!',
        );
        return BluetoothDeviceModel(
          name: r.device.platformName.isNotEmpty
              ? r.device.platformName
              : "Unknown",
          id: r.device.remoteId.toString(),
        );
      }).toList();
      notifyListeners();
    });

    return status;
  }

  Future<void> stopScan() async {
    isScanning = false;
    await _scanSubscription?.cancel();
    _scanSubscription = null;
    await _bluetoothRepository.stopScan();
    devices.clear();
    notifyListeners();
  }

  Future<void> connectToDevice(String deviceId) async {
    final selectedDevice = BluetoothDevice.fromId(deviceId);

    await _bluetoothRepository.connect(selectedDevice);
    connectedDevice = selectedDevice;
    isConnected = true;
    notifyListeners();
  }
}
