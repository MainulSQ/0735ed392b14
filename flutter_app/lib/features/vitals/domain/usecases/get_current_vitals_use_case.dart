import '../entities/device_vitals_entity.dart';
import '../repositories/device_vitals_repository.dart';

class GetCurrentVitalsUseCase {
  final DeviceVitalsRepository repository;

  GetCurrentVitalsUseCase(this.repository);
  /// Fetches the current vitals for the device.
  Future<DeviceVitalsEntity> call() {
    return repository.getCurrentVitals();
  }
}
