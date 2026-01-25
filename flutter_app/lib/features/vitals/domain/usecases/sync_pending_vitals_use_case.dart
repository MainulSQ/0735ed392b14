import '../repositories/vitals_repository.dart';

class SyncPendingVitalsUseCase {
  final VitalsRepository repository;

  SyncPendingVitalsUseCase(this.repository);

  Future<int> call() {
    return repository.syncPendingVitals();
  }
}
