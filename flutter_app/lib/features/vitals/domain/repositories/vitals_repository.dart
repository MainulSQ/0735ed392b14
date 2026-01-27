import '../entities/submit_result.dart';
import '../entities/vital_entity.dart';
import '../entities/vitals_analytics_entity.dart';

abstract class VitalsRepository {
  static const int defaultLimit = 100;
  static const int defaultAnalyticsWindow = 10;

  /// Submits a vital reading to the backend.
  Future<void> submitVitals(VitalEntity vital);

  /// Fetches a list of vital readings for a specific device.
  Future<List<VitalEntity>> fetchVitals({
    required String deviceId,
    int limit = defaultLimit,
  });

  /// Fetches vitals analytics for a specific device.
  Future<VitalsAnalyticsEntity?> fetchVitalsAnalytics({
    required String deviceId,
    int window = defaultAnalyticsWindow,
  });

  /// Enqueues a vital reading for later submission.
  Future<void> enqueuePendingVital(VitalEntity vital);

  /// Submits a vital reading or queues it if submission fails.
  Future<SubmitResult> submitOrQueueVitals(VitalEntity vital);

  /// Synchronizes all pending vital readings with the backend.
  Future<int> syncPendingVitals();
}
