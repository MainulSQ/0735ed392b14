// lib/features/vitals/presentation/history/vitals_history_cubit.dart
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/vitals_analytics_entity.dart';
import '../../domain/repositories/vitals_repository.dart';
import 'vitals_history_state.dart';
import '../../../../core/errors/app_exceptions.dart';

class VitalsHistoryCubit extends Cubit<VitalsHistoryState> {
  final VitalsRepository repository;

  VitalsHistoryCubit(this.repository) : super(const VitalsHistoryInitial());
  /// Loads the vitals history for a specific device.
  Future<void> loadVitals({
    required String deviceId,
    int limit = VitalsRepository.defaultLimit,
    int window = VitalsRepository.defaultAnalyticsWindow,
  }) async {
    emit(const VitalsHistoryLoading());
    try {
      final items = await repository.fetchVitals(
        deviceId: deviceId,
        limit: limit,
      );
      VitalsAnalyticsEntity? analytics;
      try {
        analytics = await repository.fetchVitalsAnalytics(
          deviceId: deviceId,
          window: window,
        );
      } catch (error) {
        analytics = null;
      }
      if (items.isEmpty) {
        emit(VitalsHistoryEmpty(analytics: analytics));
      } else {
        emit(VitalsHistoryLoaded(items, analytics: analytics));
      }
    } catch (e) {
      if (e is AppException) {
        emit(VitalsHistoryError(e.message));
      } else {
        emit(const VitalsHistoryError('Failed to load vitals.'));
      }
    }
  }
}
