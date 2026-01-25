import 'package:flutter_app/features/vitals/data/network/network_info.dart';

import '../../domain/entities/vital_entity.dart';
import '../../domain/entities/vitals_analytics_entity.dart';
import '../../domain/repositories/vitals_repository.dart';
import '../datasources/vitals_remote_datasource.dart';
import '../models/vital_model.dart'; // Update this import to the correct path of NetworkInfo

class VitalsRepositoryImpl implements VitalsRepository {
  final VitalsRemoteDataSource remoteDataSource;
  VitalsRepositoryImpl(this.remoteDataSource, this.networkInfo);
  final NetworkInfo networkInfo;

  /// Submits vitals to the remote data source.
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

  // Fetches vitals from the remote data source.
  @override
  Future<List<VitalEntity>> fetchVitals({
    required String deviceId,
    int limit = VitalsRepository.defaultLimit,
  }) async {
    if (!await networkInfo.isConnected) {
      throw Exception('No internet connection');
    }
    final models = await remoteDataSource.fetchVitals(
      deviceId: deviceId,
      limit: limit,
    );
    return models
        .map(
          (model) => VitalEntity(
            deviceId: model.deviceId,
            timestamp: model.timestamp,
            thermalValue: model.thermalValue,
            batteryLevel: model.batteryLevel,
            memoryUsage: model.memoryUsage,
          ),
        )
        .toList();
  }

  @override
  Future<VitalsAnalyticsEntity?> fetchVitalsAnalytics({
    required String deviceId,
    int window = VitalsRepository.defaultAnalyticsWindow,
  }) async {
    if (!await networkInfo.isConnected) {
      throw Exception('No internet connection');
    }
    final analyticsModel = await remoteDataSource.fetchVitalsAnalytics(
      deviceId: deviceId,
      window: window,
    );

    if (analyticsModel == null) {
      return null;
    }

    return VitalsAnalyticsEntity(
      deviceId: analyticsModel.deviceId,
      window: analyticsModel.window,
      countUsed: analyticsModel.countUsed,
      rollingThermalValue: analyticsModel.rollingThermalValue,
      rollingBatteryLevel: analyticsModel.rollingBatteryLevel,
      rollingMemoryUsage: analyticsModel.rollingMemoryUsage,
    );
  }
}
