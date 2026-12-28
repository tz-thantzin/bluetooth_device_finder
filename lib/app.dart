import 'package:bluetooth_device_finder/presentation/bluetooth_page.dart';
import 'package:material_ui/material_ui.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bluetooth Device Finder',
      theme: ThemeData(colorSchemeSeed: Colors.blue),
      home: const BluetoothPage(),
    );
  }
}
