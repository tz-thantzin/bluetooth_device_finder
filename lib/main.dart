import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'view/bluetooth_init_screen.dart';
import 'viewmodel/bluetooth_view_model.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => BluetoothViewModel(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Bluetooth Demo',
      home: const BluetoothInitScreen(),
    );
  }
}
