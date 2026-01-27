import '../entities/vital_entity.dart';
import '../repositories/vitals_repository.dart';

class EnqueueVitalUseCase {
  final VitalsRepository repository;

  EnqueueVitalUseCase(this.repository);
  /// Enqueues a vital reading for later submission.
  Future<void> call(VitalEntity vital) {
    return repository.enqueuePendingVital(vital);
  }
}
