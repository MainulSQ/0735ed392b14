import '../repositories/vitals_repository.dart';

class SyncPendingVitalsUseCase {
  final VitalsRepository repository;

  SyncPendingVitalsUseCase(this.repository);
  /// Synchronizes all pending vitals with the backend.
  Future<int> call() {
    return repository.syncPendingVitals();
  }
}
