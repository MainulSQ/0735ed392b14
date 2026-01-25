import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app/core/network/api_client.dart';
import 'package:flutter_app/features/vitals/data/datasources/pending_vitals_local_datasource.dart';
import 'package:flutter_app/features/vitals/data/datasources/vitals_remote_datasource.dart';
import 'package:flutter_app/features/vitals/data/models/vital_model.dart';
import 'package:flutter_app/features/vitals/data/network/network_info.dart';
import 'package:flutter_app/features/vitals/data/repositories/vitals_repository_impl.dart';
import 'package:flutter_app/features/vitals/domain/entities/vital_entity.dart';
import 'package:flutter_app/features/vitals/domain/entities/submit_result.dart';

class FakeNetworkInfo implements NetworkInfo {
  bool connected;

  FakeNetworkInfo(this.connected);

  @override
  Future<bool> get isConnected async => connected;
}

class FakeVitalsRemoteDataSource extends VitalsRemoteDataSource {
  bool shouldFail = false;
  int submitCount = 0;
  int failAfter = -1;

  FakeVitalsRemoteDataSource() : super(ApiClient());

  @override
  Future<void> submitVitals(VitalModel model) async {
    if (shouldFail || (failAfter >= 0 && submitCount >= failAfter)) {
      throw Exception('submit failed');
    }
    submitCount += 1;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  VitalsRepositoryImpl buildRepository({
    required NetworkInfo networkInfo,
    required PendingVitalsLocalDataSource localDataSource,
    required FakeVitalsRemoteDataSource remoteDataSource,
  }) {
    return VitalsRepositoryImpl(remoteDataSource, networkInfo, localDataSource);
  }

  VitalEntity makeEntity(String id) {
    return VitalEntity(
      deviceId: id,
      timestamp: '2026-01-25T10:00:00.000Z',
      thermalValue: 1,
      batteryLevel: 50,
      memoryUsage: 40,
    );
  }

  test('submitOrQueue enqueues when offline', () async {
    final Directory tempDir =
        await Directory.systemTemp.createTemp('vitals_queue_test');
    final localDataSource = PendingVitalsLocalDataSource(
      directoryProvider: () async => tempDir,
    );
    final networkInfo = FakeNetworkInfo(false);
    final remoteDataSource = FakeVitalsRemoteDataSource();
    final repo = buildRepository(
      networkInfo: networkInfo,
      localDataSource: localDataSource,
      remoteDataSource: remoteDataSource,
    );

    final result = await repo.submitOrQueueVitals(makeEntity('dev-1'));
    final count = await localDataSource.count();

    expect(result, SubmitResult.queued);
    expect(count, 1);
  });

  test('syncPending removes items after successful submit', () async {
    final Directory tempDir =
        await Directory.systemTemp.createTemp('vitals_sync_test');
    final localDataSource = PendingVitalsLocalDataSource(
      directoryProvider: () async => tempDir,
    );
    final networkInfo = FakeNetworkInfo(true);
    final remoteDataSource = FakeVitalsRemoteDataSource();
    final repo = buildRepository(
      networkInfo: networkInfo,
      localDataSource: localDataSource,
      remoteDataSource: remoteDataSource,
    );

    await repo.enqueuePendingVital(makeEntity('dev-1'));
    await repo.enqueuePendingVital(makeEntity('dev-2'));

    final synced = await repo.syncPendingVitals();
    final remaining = await localDataSource.count();

    expect(synced, 2);
    expect(remaining, 0);
    expect(remoteDataSource.submitCount, 2);
  });

  test('syncPending stops on first failure and keeps remaining', () async {
    final Directory tempDir =
        await Directory.systemTemp.createTemp('vitals_sync_fail_test');
    final localDataSource = PendingVitalsLocalDataSource(
      directoryProvider: () async => tempDir,
    );
    final networkInfo = FakeNetworkInfo(true);
    final remoteDataSource = FakeVitalsRemoteDataSource();
    remoteDataSource.failAfter = 1;
    final repo = buildRepository(
      networkInfo: networkInfo,
      localDataSource: localDataSource,
      remoteDataSource: remoteDataSource,
    );

    await repo.enqueuePendingVital(makeEntity('dev-1'));
    await repo.enqueuePendingVital(makeEntity('dev-2'));

    final synced = await repo.syncPendingVitals();
    final remaining = await localDataSource.count();

    expect(synced, 1);
    expect(remaining, 1);
  });
}
