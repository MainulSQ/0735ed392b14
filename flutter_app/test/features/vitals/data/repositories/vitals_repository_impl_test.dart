import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app/features/vitals/data/models/vital_model.dart';
import 'package:flutter_app/features/vitals/data/models/vitals_analytics_model.dart';
import 'package:flutter_app/features/vitals/data/repositories/vitals_repository_impl.dart';
import 'package:flutter_app/features/vitals/domain/entities/vital_entity.dart';
import 'package:mockito/mockito.dart';

import '../../../../test_helpers.mocks.dart';

void main() {
  group('VitalsRepositoryImpl', () {
    late MockVitalsRemoteDataSource remoteDataSource;
    late MockNetworkInfo networkInfo;
    late MockPendingVitalsLocalDataSource pendingDataSource;
    late VitalsRepositoryImpl repository;

    setUp(() {
      remoteDataSource = MockVitalsRemoteDataSource();
      networkInfo = MockNetworkInfo();
      pendingDataSource = MockPendingVitalsLocalDataSource();
      repository = VitalsRepositoryImpl(
        remoteDataSource,
        networkInfo,
        pendingDataSource,
      );
    });

    test('submitVitals calls data source with converted model', () async {
      when(networkInfo.isConnected).thenAnswer((_) async => true);
      when(remoteDataSource.submitVitals(any)).thenAnswer((_) async {});

      final entity = VitalEntity(
        deviceId: 'dev-1',
        timestamp: '2026-01-25T12:00:00.000Z',
        thermalValue: 2,
        batteryLevel: 70,
        memoryUsage: 12.3,
      );

      await repository.submitVitals(entity);

      final captured = verify(remoteDataSource.submitVitals(captureAny))
          .captured
          .single as VitalModel;

      expect(captured.deviceId, 'dev-1');
      expect(captured.timestamp, '2026-01-25T12:00:00.000Z');
      expect(captured.thermalValue, 2);
      expect(captured.batteryLevel, 70);
      expect(captured.memoryUsage, 12.3);
    });

    test('submitVitals throws when offline', () async {
      when(networkInfo.isConnected).thenAnswer((_) async => false);

      final entity = VitalEntity(
        deviceId: 'dev-1',
        timestamp: '2026-01-25T12:00:00.000Z',
        thermalValue: 2,
        batteryLevel: 70,
        memoryUsage: 12.3,
      );

      expect(
        () => repository.submitVitals(entity),
        throwsA(isA<Exception>()),
      );
    });

    test('fetchVitals converts models to entities', () async {
      when(networkInfo.isConnected).thenAnswer((_) async => true);
      when(
        remoteDataSource.fetchVitals(deviceId: 'dev-9', limit: 3),
      ).thenAnswer(
        (_) async => [
          VitalModel(
            deviceId: 'dev-9',
            timestamp: '2026-01-25T12:01:00.000Z',
            thermalValue: 1,
            batteryLevel: 80,
            memoryUsage: 30.0,
          ),
        ],
      );

      final entities = await repository.fetchVitals(deviceId: 'dev-9', limit: 3);

      expect(entities.length, 1);
      expect(entities.first.deviceId, 'dev-9');
      expect(entities.first.thermalValue, 1);
    });

    test('fetchVitals returns empty list when data source returns none', () async {
      when(networkInfo.isConnected).thenAnswer((_) async => true);
      when(remoteDataSource.fetchVitals(deviceId: 'dev-0', limit: 2))
          .thenAnswer((_) async => []);

      final entities = await repository.fetchVitals(deviceId: 'dev-0', limit: 2);

      expect(entities, isEmpty);
    });

    test('fetchVitals throws when data source errors', () async {
      when(networkInfo.isConnected).thenAnswer((_) async => true);
      when(remoteDataSource.fetchVitals(deviceId: 'dev-0', limit: 2))
          .thenThrow(Exception('remote failed'));

      expect(
        () => repository.fetchVitals(deviceId: 'dev-0', limit: 2),
        throwsA(isA<Exception>()),
      );
    });

    test('fetchVitalsAnalytics converts analytics model to entity', () async {
      when(networkInfo.isConnected).thenAnswer((_) async => true);
      when(
        remoteDataSource.fetchVitalsAnalytics(deviceId: 'dev-5', window: 10),
      ).thenAnswer(
        (_) async => VitalsAnalyticsModel(
          deviceId: 'dev-5',
          window: 10,
          countUsed: 3,
          rollingThermalValue: 1.0,
          rollingBatteryLevel: 60.0,
          rollingMemoryUsage: 20.0,
        ),
      );

      final analytics =
          await repository.fetchVitalsAnalytics(deviceId: 'dev-5', window: 10);

      expect(analytics?.deviceId, 'dev-5');
      expect(analytics?.countUsed, 3);
      expect(analytics?.rollingThermalValue, 1.0);
    });

    test('fetchVitalsAnalytics returns null when remote returns null', () async {
      when(networkInfo.isConnected).thenAnswer((_) async => true);
      when(
        remoteDataSource.fetchVitalsAnalytics(deviceId: 'dev-5', window: 10),
      ).thenAnswer((_) async => null);

      final analytics =
          await repository.fetchVitalsAnalytics(deviceId: 'dev-5', window: 10);

      expect(analytics, isNull);
    });
  });
}
