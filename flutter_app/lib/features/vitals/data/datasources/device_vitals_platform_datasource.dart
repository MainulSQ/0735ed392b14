import 'package:flutter/services.dart';

import '../models/device_vitals_model.dart';

class DeviceVitalsPlatformDataSource {
  final MethodChannel channel;

  DeviceVitalsPlatformDataSource({MethodChannel? channel})
    : channel = channel ?? const MethodChannel('device_vitals');
  /// Retrieves the current device vitals from the native platform.Using a MethodChannel to invoke native code.
  Future<DeviceVitalsModel> getVitals() async {
    try {
      final result = await channel.invokeMapMethod<String, dynamic>(
        'getVitals',
      );

      if (result == null) {
        throw PlatformException(
          code: 'UNAVAILABLE',
          message: 'Native vitals unavailable',
        );
      }

      final Map<String, dynamic> data = Map<String, dynamic>.from(result);
      final String deviceId =
          data['device_id'] is String ? data['device_id'] as String : '';
      if (deviceId.isEmpty) {
        throw PlatformException(
          code: 'UNAVAILABLE',
          message: 'Device ID unavailable',
        );
      }
      return DeviceVitalsModel.fromMap(data);
    } on PlatformException {
      rethrow;
    } catch (error) {
      throw PlatformException(code: 'UNAVAILABLE', message: error.toString());
    }
  }
}
