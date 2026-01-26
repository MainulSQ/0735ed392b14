import '../../domain/entities/device_vitals_entity.dart';
import '../../domain/repositories/device_vitals_repository.dart';
import '../datasources/device_vitals_platform_datasource.dart';

class DeviceVitalsRepositoryImpl implements DeviceVitalsRepository {
  final DeviceVitalsPlatformDataSource dataSource;

  DeviceVitalsRepositoryImpl({required this.dataSource});
  /// Fetches the current vitals for the device.
  @override
  Future<DeviceVitalsEntity> getCurrentVitals() async {
    final model = await dataSource.getVitals();
    return model.toEntity();
  }
}
