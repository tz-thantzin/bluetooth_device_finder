import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';

enum PermissionStatusResult { granted, denied, bluetoothOff }

class PermissionUtil {
  static Future<PermissionStatusResult> checkBluetoothPermissions() async {
    Map<Permission, PermissionStatus> statuses = await [
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.location,
    ].request();

    bool allGranted = statuses.values.every(
      (status) => status.isGranted || status.isLimited,
    );

    if (!allGranted) return PermissionStatusResult.denied;

    final state = await FlutterBluePlus.adapterState.first;
    if (state != BluetoothAdapterState.on) {
      return PermissionStatusResult.bluetoothOff;
    }

    return PermissionStatusResult.granted;
  }

  /// Request Bluetooth and Location permissions
  static Future<bool> requestBluetoothPermissions(BuildContext context) async {
    Map<Permission, PermissionStatus> statuses = await [
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.location,
    ].request();

    bool allGranted = statuses.values.every(
      (status) => status.isGranted || status.isLimited,
    );

    if (!allGranted && context.mounted) {
      await showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("Permission Required"),
          content: const Text(
            "Bluetooth and Location permissions are required to scan nearby devices.",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("OK"),
            ),
          ],
        ),
      );
    }

    return allGranted;
  }

  /// Check if Bluetooth is on
  static Future<bool> ensureBluetoothOn(
    BuildContext context, {
    required bool mounted,
  }) async {
    final state = await FlutterBluePlus.adapterState.first;

    if (state != BluetoothAdapterState.on) {
      if (context.mounted) {
        await showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text("Bluetooth Off"),
            content: const Text("Please turn on Bluetooth to continue."),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("OK"),
              ),
            ],
          ),
        );
      }
      return false;
    }
    return true;
  }
}
