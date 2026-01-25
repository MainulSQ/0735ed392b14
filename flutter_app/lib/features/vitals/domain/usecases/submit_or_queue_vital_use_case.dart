import '../entities/submit_result.dart';
import '../entities/vital_entity.dart';
import '../repositories/vitals_repository.dart';

class SubmitOrQueueVitalUseCase {
  final VitalsRepository repository;

  SubmitOrQueueVitalUseCase(this.repository);

  Future<SubmitResult> call(VitalEntity vital) {
    return repository.submitOrQueueVitals(vital);
  }
}
