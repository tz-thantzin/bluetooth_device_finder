import 'package:bluetooth_device_finder/app.dart';
import 'package:bluetooth_device_finder/data/flutter_blue_plus_repository.dart';
import 'package:bluetooth_device_finder/presentation/bluetooth_view_model.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => BluetoothViewModel(FlutterBluePlusRepository()),
      child: const App(),
    ),
  );
}
