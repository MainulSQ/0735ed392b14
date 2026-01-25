import '../entities/device_vitals_entity.dart';

abstract class DeviceVitalsRepository {
  Future<DeviceVitalsEntity> getCurrentVitals();
}
