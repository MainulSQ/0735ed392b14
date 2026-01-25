import '../entities/submit_result.dart';
import '../entities/vital_entity.dart';
import '../entities/vitals_analytics_entity.dart';

abstract class VitalsRepository {
  static const int defaultLimit = 100;
  static const int defaultAnalyticsWindow = 10;

  Future<void> submitVitals(VitalEntity vital);
  Future<List<VitalEntity>> fetchVitals({
    required String deviceId,
    int limit = defaultLimit,
  });
  Future<VitalsAnalyticsEntity?> fetchVitalsAnalytics({
    required String deviceId,
    int window = defaultAnalyticsWindow,
  });
  Future<void> enqueuePendingVital(VitalEntity vital);
  Future<SubmitResult> submitOrQueueVitals(VitalEntity vital);
  Future<int> syncPendingVitals();
}
