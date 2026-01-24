import '../entities/vital_entity.dart';

abstract class VitalsRepository {
  Future<void> submitVitals(VitalEntity vital);
}
