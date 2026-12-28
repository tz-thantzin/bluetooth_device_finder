import 'package:bluetooth_device_finder/domain/bluetooth_status.dart';
import 'package:bluetooth_device_finder/presentation/bluetooth_view_model.dart';
import 'package:bluetooth_device_finder/presentation/device_list.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class BluetoothPage extends StatelessWidget {
  const BluetoothPage({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<BluetoothViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Bluetooth Device Finder')),
      body: Column(
        children: [
          if (viewModel.errorMessage case final message?)
            _ErrorBanner(message: message),
          Expanded(
            child: switch (viewModel.status) {
              BluetoothStatus.checking => const Center(
                child: CircularProgressIndicator(),
              ),
              BluetoothStatus.unsupported => const _Notice(
                text: 'This device does not support Bluetooth.',
              ),
              BluetoothStatus.unauthorized => const _Notice(
                text: 'Allow this app to use Bluetooth in your phone settings.',
              ),
              BluetoothStatus.off => _BluetoothOff(
                onTurnOn: viewModel.turnOnBluetooth,
              ),
              BluetoothStatus.on => const DeviceList(),
            },
          ),
        ],
      ),
      floatingActionButton: viewModel.status == BluetoothStatus.on
          ? FloatingActionButton.extended(
              onPressed: viewModel.isScanning
                  ? viewModel.stopScan
                  : viewModel.startScan,
              icon: Icon(viewModel.isScanning ? Icons.stop : Icons.search),
              label: Text(viewModel.isScanning ? 'Stop' : 'Search'),
            )
          : null,
    );
  }
}

class _BluetoothOff extends StatelessWidget {
  const _BluetoothOff({required this.onTurnOn});

  final VoidCallback onTurnOn;

  @override
  Widget build(BuildContext context) {
    // Other platforms do not let an app turn Bluetooth on.
    final canTurnOn = defaultTargetPlatform == TargetPlatform.android;

    return _Notice(
      text: canTurnOn
          ? 'Bluetooth is off.'
          : 'Bluetooth is off. Turn it on in Settings or Control Center.',
      action: canTurnOn
          ? FilledButton(
              onPressed: onTurnOn,
              child: const Text('Turn on Bluetooth'),
            )
          : null,
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text, this.action});

  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.bluetooth_disabled, size: 64),
            const SizedBox(height: 16),
            Text(text, textAlign: TextAlign.center),
            if (action case final action?) ...[
              const SizedBox(height: 16),
              action,
            ],
          ],
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ColoredBox(
      color: colors.errorContainer,
      child: ListTile(
        leading: Icon(Icons.error_outline, color: colors.onErrorContainer),
        title: Text(message, style: TextStyle(color: colors.onErrorContainer)),
      ),
    );
  }
}
