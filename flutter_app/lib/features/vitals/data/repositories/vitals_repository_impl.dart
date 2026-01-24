import '../../domain/entities/vital_entity.dart';
import '../../domain/repositories/vitals_repository.dart';
import '../datasources/vitals_remote_datasource.dart';
import '../models/vital_model.dart';

class VitalsRepositoryImpl implements VitalsRepository {
  final VitalsRemoteDataSource remoteDataSource;

  VitalsRepositoryImpl(this.remoteDataSource);

  @override
  Future<void> submitVitals(VitalEntity vital) {
    final model = VitalModel(
      deviceId: vital.deviceId,
      timestamp: vital.timestamp,
      thermalValue: vital.thermalValue,
      batteryLevel: vital.batteryLevel,
      memoryUsage: vital.memoryUsage,
    );

    return remoteDataSource.submitVitals(model);
  }
}
