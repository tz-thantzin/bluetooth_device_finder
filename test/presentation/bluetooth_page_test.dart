import 'dart:async';

import 'package:bluetooth_device_finder/app.dart';
import 'package:bluetooth_device_finder/domain/bluetooth_repository.dart';
import 'package:bluetooth_device_finder/domain/bluetooth_status.dart';
import 'package:bluetooth_device_finder/domain/found_device.dart';
import 'package:bluetooth_device_finder/presentation/bluetooth_view_model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

const _speaker = FoundDevice(id: 'AA:01', name: 'Speaker', rssi: -40);
const _unnamed = FoundDevice(id: 'AA:02', name: '', rssi: -80);

void main() {
  late _FakeBluetoothRepository repository;

  setUp(() => repository = _FakeBluetoothRepository());

  Future<void> pumpApp(WidgetTester tester, BluetoothStatus status) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => BluetoothViewModel(repository),
        child: const App(),
      ),
    );
    repository.status.add(status);
    await tester.pump();
    // Lets the search button finish its entrance animation.
    await tester.pump(const Duration(seconds: 1));
  }

  /// The first pump delivers the stream event, the second one draws the result.
  Future<void> showUpdate(WidgetTester tester) async {
    await tester.pump();
    await tester.pump();
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await showUpdate(tester);
  }

  testWidgets('keeps the devices on screen after the scan ends', (
    tester,
  ) async {
    await pumpApp(tester, BluetoothStatus.on);
    expect(find.text('Tap Search to find nearby devices.'), findsOneWidget);

    await tap(tester, 'Search');
    repository.devices.add([_speaker, _unnamed]);
    await showUpdate(tester);
    await tap(tester, 'Stop');

    expect(find.text('Search'), findsOneWidget);
    expect(find.text('Speaker'), findsOneWidget);
    expect(find.text('Unknown device'), findsOneWidget);
  });

  testWidgets('explains a scan that could not start', (tester) async {
    repository.error = Exception('permission denied');
    await pumpApp(tester, BluetoothStatus.on);

    await tap(tester, 'Search');

    expect(find.textContaining('Could not start the scan'), findsOneWidget);
  });

  testWidgets('connects, and notices when the device goes away', (
    tester,
  ) async {
    await pumpApp(tester, BluetoothStatus.on);
    repository.devices.add([_speaker]);
    await showUpdate(tester);

    await tap(tester, 'Connect');
    expect(find.text('Disconnect'), findsOneWidget);

    repository.connection.add(false);
    await showUpdate(tester);
    expect(find.text('Connect'), findsOneWidget);
  });

  testWidgets('closes the open connection before it opens another', (
    tester,
  ) async {
    await pumpApp(tester, BluetoothStatus.on);
    repository.devices.add([_speaker]);
    await showUpdate(tester);
    await tap(tester, 'Connect');

    // The speaker now shows Disconnect, so only one Connect button is left.
    repository.devices.add([_speaker, _unnamed]);
    await showUpdate(tester);
    await tap(tester, 'Connect');

    expect(repository.calls, [
      'connect AA:01',
      'disconnect AA:01',
      'connect AA:02',
    ]);
    expect(find.text('Disconnect'), findsOneWidget);
  });

  testWidgets('explains a failed connection', (tester) async {
    await pumpApp(tester, BluetoothStatus.on);
    repository.devices.add([_speaker]);
    await showUpdate(tester);

    repository.error = Exception('timeout');
    await tap(tester, 'Connect');

    expect(find.text('Could not connect to Speaker.'), findsOneWidget);
    expect(find.text('Connect'), findsOneWidget);
  });

  testWidgets('offers to turn Bluetooth on only on Android', (tester) async {
    await pumpApp(tester, BluetoothStatus.off);

    final isAndroid = defaultTargetPlatform == TargetPlatform.android;
    expect(
      find.text('Turn on Bluetooth'),
      isAndroid ? findsOneWidget : findsNothing,
    );
  }, variant: const TargetPlatformVariant({.android, .iOS}));

  for (final (status, message) in [
    (BluetoothStatus.unsupported, 'This device does not support Bluetooth.'),
    (
      BluetoothStatus.unauthorized,
      'Allow this app to use Bluetooth in your phone settings.',
    ),
  ]) {
    testWidgets('shows a notice when Bluetooth is ${status.name}', (
      tester,
    ) async {
      await pumpApp(tester, status);

      expect(find.text(message), findsOneWidget);
      expect(find.text('Search'), findsNothing);
    });
  }
}

class _FakeBluetoothRepository implements BluetoothRepository {
  final status = StreamController<BluetoothStatus>.broadcast();
  final scanning = StreamController<bool>.broadcast();
  final devices = StreamController<List<FoundDevice>>.broadcast();
  final connection = StreamController<bool>.broadcast();

  /// The connections that were opened and closed, in order.
  final calls = <String>[];

  /// Thrown by the next actions when set.
  Exception? error;

  @override
  Stream<BluetoothStatus> watchStatus() => status.stream;

  @override
  Stream<bool> watchScanning() => scanning.stream;

  @override
  Stream<List<FoundDevice>> watchDevices() => devices.stream;

  @override
  Stream<bool> watchConnection(String deviceId) async* {
    yield true;
    yield* connection.stream;
  }

  @override
  Future<void> turnOn() => _act(() {});

  @override
  Future<void> startScan() => _act(() => scanning.add(true));

  @override
  Future<void> stopScan() => _act(() => scanning.add(false));

  @override
  Future<void> connect(String deviceId) =>
      _act(() => calls.add('connect $deviceId'));

  @override
  Future<void> disconnect(String deviceId) => _act(() {
    calls.add('disconnect $deviceId');
    connection.add(false);
  });

  Future<void> _act(void Function() action) async {
    if (error case final error?) throw error;
    action();
  }
}
