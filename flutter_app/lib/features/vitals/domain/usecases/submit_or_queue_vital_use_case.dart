import '../entities/submit_result.dart';
import '../entities/vital_entity.dart';
import '../repositories/vitals_repository.dart';

class SubmitOrQueueVitalUseCase {
  final VitalsRepository repository;

  SubmitOrQueueVitalUseCase(this.repository);
  /// Submits a vital reading or queues it if submission fails.
  Future<SubmitResult> call(VitalEntity vital) {
    return repository.submitOrQueueVitals(vital);
  }
}
