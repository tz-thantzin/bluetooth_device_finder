# Bluetooth Device Finder

A Flutter app that finds nearby Bluetooth Low Energy devices and connects to them. It uses [flutter_blue_plus](https://pub.dev/packages/flutter_blue_plus), [Provider](https://pub.dev/packages/provider) and MVVM.

## Features

- Search for devices for 15 seconds, or stop earlier
- See the name, ID and signal strength of each device
- Connect to a device and disconnect from it
- Clear messages when Bluetooth is off, not allowed or not supported

## Getting started

You need:

- Flutter 3.47 or later
- A real Android or iOS device. Emulators and simulators have no Bluetooth.

```bash
git clone https://github.com/tz-thantzin/bluetooth_device_finder.git
cd bluetooth_device_finder
flutter pub get
flutter run
```

Allow Bluetooth access when the app asks for it. Android 11 and earlier ask for location access instead, because those versions need it for Bluetooth scans.

## Project structure

```text
lib
├── main.dart          Creates the view model and starts the app
├── app.dart           Root widget and theme
├── domain             Device, Bluetooth status and repository interface
├── data               Repository that uses flutter_blue_plus
└── presentation       Page, device list and view model
```

Only the `data` folder uses the Bluetooth plugin. The view model depends on the repository interface, so the tests run without Bluetooth hardware.

## Permissions

| Platform | Setting | File |
| --- | --- | --- |
| Android 12 and later | `BLUETOOTH_SCAN`, `BLUETOOTH_CONNECT` | `android/app/src/main/AndroidManifest.xml` |
| Android 11 and earlier | `BLUETOOTH`, `BLUETOOTH_ADMIN`, `ACCESS_FINE_LOCATION` | `android/app/src/main/AndroidManifest.xml` |
| iOS | `NSBluetoothAlwaysUsageDescription` | `ios/Runner/Info.plist` |

iOS closes an app that uses Bluetooth without this text.

## Tests

```bash
flutter analyze
flutter test
```

## Troubleshooting

| Problem | Solution |
| --- | --- |
| No devices appear | Check that the other device is discoverable. Headphones that are already connected to a phone are often hidden. |
| No devices appear on Android 11 or earlier | Turn on location services. |
| The search does not start | Allow Bluetooth for this app in your phone settings. |

## License of flutter_blue_plus

This app uses the free license option of flutter_blue_plus. Read the [plugin's license](https://pub.dev/packages/flutter_blue_plus/license) before you use it in a commercial app.

## Support

If this project helps you, you can [buy me a coffee](https://buymeacoffee.com/devthantziq) to support my work.
