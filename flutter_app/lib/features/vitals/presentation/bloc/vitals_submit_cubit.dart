import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

import '../../domain/entities/submit_result.dart';
import '../../domain/entities/vital_entity.dart';
import '../../domain/usecases/submit_or_queue_vital_use_case.dart';
import '../../domain/usecases/sync_pending_vitals_use_case.dart';

part 'vitals_submit_state.dart';

class VitalsSubmitCubit extends Cubit<VitalsSubmitState> {
  final SubmitOrQueueVitalUseCase submitOrQueueVitalUseCase;
  final SyncPendingVitalsUseCase syncPendingVitalsUseCase;

  VitalsSubmitCubit(
    this.submitOrQueueVitalUseCase,
    this.syncPendingVitalsUseCase,
  ) : super(VitalsSubmitInitial());
  /// Submits a vital reading or queues it if submission fails.
  Future<void> submit(VitalEntity vital) async {
    emit(VitalsSubmitLoading());

    try {
      final SubmitResult result = await submitOrQueueVitalUseCase(vital);
      if (result.isSubmitted) {
        emit(VitalsSubmitSuccess());
      } else {
        emit(VitalsSubmitQueued('No internet / failed - queued for sync'));
      }
    } catch (e) {
      emit(VitalsSubmitFailure('Failed to submit vitals'));
    }
  }
  /// Synchronizes all pending vital readings with the backend.
  Future<void> syncPending() async {
    emit(VitalsSubmitLoading());

    try {
      final int syncedCount = await syncPendingVitalsUseCase();
      emit(VitalsSyncSuccess(syncedCount));
    } catch (e) {
      emit(VitalsSyncFailure('Failed to sync pending vitals'));
    }
  }
}
