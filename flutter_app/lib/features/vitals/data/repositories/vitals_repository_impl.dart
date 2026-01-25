import 'package:flutter_app/features/vitals/data/network/network_info.dart';

import '../../domain/entities/vital_entity.dart';
import '../../domain/repositories/vitals_repository.dart';
import '../datasources/vitals_remote_datasource.dart';
import '../models/vital_model.dart'; // Update this import to the correct path of NetworkInfo

class VitalsRepositoryImpl implements VitalsRepository {
  final VitalsRemoteDataSource remoteDataSource;
  VitalsRepositoryImpl(this.remoteDataSource, this.networkInfo);
  final NetworkInfo networkInfo;
  @override
  Future<void> submitVitals(VitalEntity vital) async {
    if (!await networkInfo.isConnected) {
      throw Exception('No internet connection');
    }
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
