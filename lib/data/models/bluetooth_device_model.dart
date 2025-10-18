import 'package:freezed_annotation/freezed_annotation.dart';

part 'bluetooth_device_model.freezed.dart';
part 'bluetooth_device_model.g.dart';

@freezed
abstract class BluetoothDeviceModel with _$BluetoothDeviceModel {
  const factory BluetoothDeviceModel({
    required String name,
    required String id,
  }) = _BluetoothDeviceModel;
  factory BluetoothDeviceModel.fromJson(Map<String, dynamic> json) =>
      _$BluetoothDeviceModelFromJson(json);
}
