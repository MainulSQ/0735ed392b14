import '../entities/vital_entity.dart';
import '../repositories/vitals_repository.dart';

class EnqueueVitalUseCase {
  final VitalsRepository repository;

  EnqueueVitalUseCase(this.repository);

  Future<void> call(VitalEntity vital) {
    return repository.enqueuePendingVital(vital);
  }
}
