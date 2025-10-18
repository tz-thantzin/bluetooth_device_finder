import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodel/bluetooth_view_model.dart';
import 'bluetooth_screen.dart';

class BluetoothInitScreen extends StatefulWidget {
  const BluetoothInitScreen({super.key});

  @override
  State<BluetoothInitScreen> createState() => _BluetoothInitScreenState();
}

class _BluetoothInitScreenState extends State<BluetoothInitScreen> {
  bool _isSupported = true;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _checkSupportAndInit();
  }

  Future<void> _checkSupportAndInit() async {
    final viewModel = context.read<BluetoothViewModel>();

    // Check if Bluetooth supported
    _isSupported = await viewModel.isBluetoothSupported();

    if (_isSupported) {
      viewModel.initAdapterListener();
    }

    setState(() {
      _initialized = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<BluetoothViewModel>();

    if (!_initialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (!_isSupported) {
      return const Scaffold(
        body: Center(
          child: Text(
            'Bluetooth is not supported on this device',
            style: TextStyle(fontSize: 18),
          ),
        ),
      );
    }

    // Listen to adapter state
    if (viewModel.isBluetoothOff) {
      return _buildBluetoothOffScreen(context);
    }

    if (viewModel.isBluetoothOn) {
      return const BluetoothScreen();
    }

    return const Scaffold(
      body: Center(child: Text('Checking Bluetooth state...')),
    );
  }

  Widget _buildBluetoothOffScreen(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.bluetooth_disabled, size: 80, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              'Bluetooth is turned off',
              style: TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: context.read<BluetoothViewModel>().turnOnBluetooth,
              child: const Text('Turn On Bluetooth'),
            ),
          ],
        ),
      ),
    );
  }
}
