/// A device that was seen during a scan.
class FoundDevice {
  const FoundDevice({required this.id, required this.name, required this.rssi});

  /// The MAC address on Android, or an identifier made by the system on iOS.
  final String id;

  /// Empty when the device does not share its name.
  final String name;

  /// Signal strength in dBm. Values closer to zero are stronger.
  final int rssi;

  String get displayName => name.isEmpty ? 'Unknown device' : name;
}
