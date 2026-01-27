import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app/features/vitals/domain/entities/submit_result.dart';
import 'package:flutter_app/features/vitals/domain/entities/vital_entity.dart';
import 'package:flutter_app/features/vitals/domain/entities/vitals_analytics_entity.dart';
import 'package:flutter_app/features/vitals/presentation/bloc/vitals_history_cubit.dart';
import 'package:flutter_app/features/vitals/presentation/bloc/vitals_history_state.dart';
import 'package:flutter_app/features/vitals/presentation/bloc/vitals_submit_cubit.dart';
import 'package:mockito/mockito.dart';

import '../../../../test_helpers.mocks.dart';

void main() {
  group('VitalsHistoryCubit', () {
    late MockVitalsRepository repository;
    late VitalsHistoryCubit cubit;

    setUp(() {
      repository = MockVitalsRepository();
      cubit = VitalsHistoryCubit(repository);
    });

    test('initial state is VitalsHistoryInitial', () {
      expect(cubit.state, isA<VitalsHistoryInitial>());
    });

    blocTest<VitalsHistoryCubit, VitalsHistoryState>(
      'emits [Loading, Loaded] when data is returned',
      build: () {
        when(
          repository.fetchVitals(deviceId: 'dev-1', limit: 100),
        ).thenAnswer(
          (_) async => [
            VitalEntity(
              deviceId: 'dev-1',
              timestamp: '2026-01-25T12:00:00.000Z',
              thermalValue: 1,
              batteryLevel: 50,
              memoryUsage: 20.0,
            ),
          ],
        );
        when(
          repository.fetchVitalsAnalytics(deviceId: 'dev-1', window: 10),
        ).thenAnswer(
          (_) async => VitalsAnalyticsEntity(
            deviceId: 'dev-1',
            window: 10,
            countUsed: 1,
            rollingThermalValue: 1.0,
            rollingBatteryLevel: 50.0,
            rollingMemoryUsage: 20.0,
          ),
        );
        return cubit;
      },
      act: (cubit) => cubit.loadVitals(deviceId: 'dev-1'),
      expect: () => [
        isA<VitalsHistoryLoading>(),
        isA<VitalsHistoryLoaded>(),
      ],
    );

    blocTest<VitalsHistoryCubit, VitalsHistoryState>(
      'emits [Loading, Empty] when no data is returned',
      build: () {
        when(
          repository.fetchVitals(deviceId: 'dev-2', limit: 100),
        ).thenAnswer((_) async => []);
        when(
          repository.fetchVitalsAnalytics(deviceId: 'dev-2', window: 10),
        ).thenAnswer((_) async => null);
        return cubit;
      },
      act: (cubit) => cubit.loadVitals(deviceId: 'dev-2'),
      expect: () => [
        isA<VitalsHistoryLoading>(),
        isA<VitalsHistoryEmpty>(),
      ],
    );

    blocTest<VitalsHistoryCubit, VitalsHistoryState>(
      'emits [Loading, Error] when repository throws',
      build: () {
        when(
          repository.fetchVitals(deviceId: 'dev-3', limit: 100),
        ).thenThrow(Exception('failure'));
        return cubit;
      },
      act: (cubit) => cubit.loadVitals(deviceId: 'dev-3'),
      expect: () => [
        isA<VitalsHistoryLoading>(),
        isA<VitalsHistoryError>(),
      ],
    );
  });

  group('VitalsSubmitCubit', () {
    late MockSubmitOrQueueVitalUseCase submitUseCase;
    late MockSyncPendingVitalsUseCase syncUseCase;
    late VitalsSubmitCubit cubit;

    setUp(() {
      submitUseCase = MockSubmitOrQueueVitalUseCase();
      syncUseCase = MockSyncPendingVitalsUseCase();
      cubit = VitalsSubmitCubit(submitUseCase, syncUseCase);
    });

    test('initial state is VitalsSubmitInitial', () {
      expect(cubit.state, isA<VitalsSubmitInitial>());
    });

    blocTest<VitalsSubmitCubit, VitalsSubmitState>(
      'emits [Loading, Success] on submit success',
      build: () {
        when(submitUseCase(any)).thenAnswer(
          (_) async => SubmitResult.submitted,
        );
        return cubit;
      },
      act: (cubit) => cubit.submit(
        VitalEntity(
          deviceId: 'dev-1',
          timestamp: '2026-01-25T12:00:00.000Z',
          thermalValue: 1,
          batteryLevel: 50,
          memoryUsage: 20.0,
        ),
      ),
      expect: () => [
        isA<VitalsSubmitLoading>(),
        isA<VitalsSubmitSuccess>(),
      ],
    );

    blocTest<VitalsSubmitCubit, VitalsSubmitState>(
      'emits [Loading, Failure] on submit error',
      build: () {
        when(submitUseCase(any)).thenThrow(Exception('boom'));
        return cubit;
      },
      act: (cubit) => cubit.submit(
        VitalEntity(
          deviceId: 'dev-1',
          timestamp: '2026-01-25T12:00:00.000Z',
          thermalValue: 1,
          batteryLevel: 50,
          memoryUsage: 20.0,
        ),
      ),
      expect: () => [
        isA<VitalsSubmitLoading>(),
        isA<VitalsSubmitFailure>(),
      ],
    );
  });
}
