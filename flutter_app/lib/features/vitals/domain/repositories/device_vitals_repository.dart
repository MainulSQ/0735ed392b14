import '../entities/device_vitals_entity.dart';

abstract class DeviceVitalsRepository {
  /// Fetches the current vitals for the device.
  Future<DeviceVitalsEntity> getCurrentVitals();
}
