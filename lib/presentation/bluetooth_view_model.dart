import 'dart:async';

import 'package:bluetooth_device_finder/domain/bluetooth_repository.dart';
import 'package:bluetooth_device_finder/domain/bluetooth_status.dart';
import 'package:bluetooth_device_finder/domain/found_device.dart';
import 'package:flutter/foundation.dart';

class BluetoothViewModel extends ChangeNotifier {
  BluetoothViewModel(this._repository) {
    _subscriptions = [
      _repository.watchStatus().listen((status) {
        _status = status;
        notifyListeners();
      }),
      _repository.watchScanning().listen((isScanning) {
        _isScanning = isScanning;
        notifyListeners();
      }),
      _repository.watchDevices().listen((devices) {
        _devices = devices;
        notifyListeners();
      }),
    ];
  }

  final BluetoothRepository _repository;
  late final List<StreamSubscription<void>> _subscriptions;
  StreamSubscription<bool>? _connectionSubscription;

  BluetoothStatus _status = BluetoothStatus.checking;
  BluetoothStatus get status => _status;

  bool _isScanning = false;
  bool get isScanning => _isScanning;

  /// The devices of the last scan. They stay available after it ends.
  List<FoundDevice> _devices = const [];
  List<FoundDevice> get devices => _devices;

  String? _connectingId;
  String? get connectingId => _connectingId;

  String? _connectedId;
  String? get connectedId => _connectedId;

  /// Explains why the last action failed, or null if it did not.
  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> turnOnBluetooth() => _run(
    _repository.turnOn,
    onError: 'Bluetooth is still off. Turn it on in your phone settings.',
  );

  Future<void> startScan() => _run(
    _repository.startScan,
    onError:
        'Could not start the scan. Check that this app may use Bluetooth in '
        'your phone settings.',
  );

  Future<void> stopScan() =>
      _run(_repository.stopScan, onError: 'Could not stop the scan.');

  /// Connects to [device]. An open connection to another device is closed.
  Future<void> connect(FoundDevice device) async {
    if (_connectingId != null) return;
    _connectingId = device.id;

    await _run(() async {
      if (_connectedId case final previousId?) {
        await _repository.disconnect(previousId);
      }
      await _repository.connect(device.id);
      await _followConnection(device.id);
    }, onError: 'Could not connect to ${device.displayName}.');

    _connectingId = null;
    notifyListeners();
  }

  Future<void> disconnect() async {
    if (_connectedId case final deviceId?) {
      await _run(
        () => _repository.disconnect(deviceId),
        onError: 'Could not disconnect.',
      );
    }
  }

  /// Keeps [connectedId] correct when the device goes out of range.
  Future<void> _followConnection(String deviceId) async {
    await _connectionSubscription?.cancel();
    _connectionSubscription = _repository.watchConnection(deviceId).listen((
      isConnected,
    ) {
      _connectedId = isConnected ? deviceId : null;
      notifyListeners();
    });
  }

  Future<void> _run(
    Future<void> Function() action, {
    required String onError,
  }) async {
    _errorMessage = null;
    notifyListeners();
    try {
      await action();
    } on Exception catch (error) {
      debugPrint('$error');
      _errorMessage = onError;
      notifyListeners();
    }
  }

  @override
  void notifyListeners() {
    // A connection attempt can finish after the page is gone.
    if (!_isDisposed) super.notifyListeners();
  }

  bool _isDisposed = false;

  @override
  void dispose() {
    _isDisposed = true;
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    unawaited(_connectionSubscription?.cancel());
    super.dispose();
  }
}
