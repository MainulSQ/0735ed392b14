import 'package:flutter_app/features/vitals/data/network/network_info.dart';

import '../../../../core/errors/app_exceptions.dart';

import '../../domain/entities/submit_result.dart';
import '../../domain/entities/vital_entity.dart';
import '../../domain/entities/vitals_analytics_entity.dart';
import '../../domain/repositories/vitals_repository.dart';
import '../datasources/pending_vitals_local_datasource.dart';
import '../datasources/vitals_remote_datasource.dart';
import '../models/vital_model.dart';

class VitalsRepositoryImpl implements VitalsRepository {
  final VitalsRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;
  final PendingVitalsLocalDataSource pendingVitalsLocalDataSource;
  VitalsRepositoryImpl(
    this.remoteDataSource,
    this.networkInfo,
    this.pendingVitalsLocalDataSource,
  );

  /// Submits vitals to the remote data source.
  @override
  Future<void> submitVitals(VitalEntity vital) async {
    if (!await networkInfo.isConnected) {
      throw const NetworkException();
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
      throw const NetworkException();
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

  /// Enqueues a vital reading for later submission.
  @override
  Future<void> enqueuePendingVital(VitalEntity vital) async {
    final model = VitalModel(
      deviceId: vital.deviceId,
      timestamp: vital.timestamp,
      thermalValue: vital.thermalValue,
      batteryLevel: vital.batteryLevel,
      memoryUsage: vital.memoryUsage,
    );
    await pendingVitalsLocalDataSource.enqueue(model);
  }

  /// Submits a vital reading or queues it if submission fails.
  @override
  Future<SubmitResult> submitOrQueueVitals(VitalEntity vital) async {
    final model = VitalModel(
      deviceId: vital.deviceId,
      timestamp: vital.timestamp,
      thermalValue: vital.thermalValue,
      batteryLevel: vital.batteryLevel,
      memoryUsage: vital.memoryUsage,
    );

    final bool connected = await networkInfo.isConnected;
    if (!connected) {
      await pendingVitalsLocalDataSource.enqueue(model);
      return SubmitResult.queued;
    }

    try {
      await remoteDataSource.submitVitals(model);
      return SubmitResult.submitted;
    } catch (error) {
      await pendingVitalsLocalDataSource.enqueue(model);
      return SubmitResult.queued;
    }
  }

  /// Synchronizes all pending vital readings with the backend.
  @override
  Future<int> syncPendingVitals() async {
    final bool connected = await networkInfo.isConnected;
    if (!connected) {
      return 0;
    }

    final pending = await pendingVitalsLocalDataSource.readAll();
    if (pending.isEmpty) {
      return 0;
    }

    const int maxBatch = 50;
    int synced = 0;

    for (final item in pending) {
      if (synced >= maxBatch) {
        break;
      }
      try {
        await remoteDataSource.submitVitals(item.vital);
        synced += 1;
      } catch (error) {
        break;
      }
    }

    if (synced > 0) {
      final remaining = pending.skip(synced).toList();
      await pendingVitalsLocalDataSource.replaceAll(remaining);
    }

    return synced;
  }

  /// Fetches vitals analytics from the remote data source.
  @override
  Future<VitalsAnalyticsEntity?> fetchVitalsAnalytics({
    required String deviceId,
    int window = VitalsRepository.defaultAnalyticsWindow,
  }) async {
    if (!await networkInfo.isConnected) {
      throw const NetworkException();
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
