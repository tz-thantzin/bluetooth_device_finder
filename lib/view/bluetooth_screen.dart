import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodel/bluetooth_view_model.dart';

class BluetoothScreen extends StatelessWidget {
  const BluetoothScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<BluetoothViewModel>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Bluetooth Device Scanner')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton(
                  onPressed: viewModel.isScanning ? null : viewModel.startScan,
                  child: const Text("Search Devices"),
                ),
                SizedBox(width: 30),
                ElevatedButton(
                  onPressed: viewModel.isScanning ? viewModel.stopScan : null,
                  child: const Text("Stop Scan"),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: viewModel.devices.length,
              itemBuilder: (context, index) {
                final device = viewModel.devices[index];
                return ListTile(
                  title: Text(device.name),
                  subtitle: Text(device.id),
                  trailing: ElevatedButton(
                    onPressed: () async {
                      await viewModel.connectToDevice(device.id);
                    },
                    child: const Text("Connect"),
                  ),
                );
              },
            ),
          ),
          if (viewModel.isConnected && viewModel.connectedDevice != null)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Text(
                    "Connected to: ${viewModel.connectedDevice!.platformName}",
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
