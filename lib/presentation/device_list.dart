import 'package:bluetooth_device_finder/domain/found_device.dart';
import 'package:bluetooth_device_finder/presentation/bluetooth_view_model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class DeviceList extends StatelessWidget {
  const DeviceList({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<BluetoothViewModel>();
    final devices = viewModel.devices;

    return Column(
      children: [
        if (viewModel.isScanning) const LinearProgressIndicator(),
        Expanded(
          child: devices.isEmpty
              ? Center(
                  child: Text(
                    viewModel.isScanning
                        ? 'Searching for devices…'
                        : 'Tap Search to find nearby devices.',
                  ),
                )
              : ListView.builder(
                  // Keeps the last row clear of the search button.
                  padding: const EdgeInsets.only(bottom: 88),
                  itemCount: devices.length,
                  itemBuilder: (context, index) =>
                      _DeviceTile(device: devices[index]),
                ),
        ),
      ],
    );
  }
}

class _DeviceTile extends StatelessWidget {
  const _DeviceTile({required this.device});

  final FoundDevice device;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<BluetoothViewModel>();
    final isConnected = viewModel.connectedId == device.id;
    final isConnecting = viewModel.connectingId == device.id;

    return ListTile(
      leading: Icon(isConnected ? Icons.bluetooth_connected : Icons.bluetooth),
      title: Text(device.displayName),
      subtitle: Text('${device.id}\n${device.rssi} dBm'),
      isThreeLine: true,
      trailing: isConnected
          ? OutlinedButton(
              onPressed: viewModel.disconnect,
              child: const Text('Disconnect'),
            )
          : FilledButton.tonal(
              onPressed: viewModel.connectingId == null
                  ? () => viewModel.connect(device)
                  : null,
              child: Text(isConnecting ? 'Connecting…' : 'Connect'),
            ),
    );
  }
}
