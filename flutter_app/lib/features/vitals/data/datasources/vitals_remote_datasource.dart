import '../../../../core/network/api_client.dart';
import '../models/vital_model.dart';
import '../models/vitals_analytics_model.dart';

class VitalsRemoteDataSource {
  final ApiClient apiClient;

  VitalsRemoteDataSource(this.apiClient);

  Future<void> submitVitals(VitalModel model) async {
    await apiClient.dio.post('/api/vitals', data: model.toJson());
  }

  Future<List<VitalModel>> fetchVitals({
    required String deviceId,
    int limit = 100,
  }) async {
    final response = await apiClient.dio.get(
      '/api/vitals',
      queryParameters: {'device_id': deviceId, 'limit': limit},
    );

    final dynamic payload = response.data;
    List<dynamic> rawList = const [];

    if (payload is List) {
      rawList = payload;
    } else if (payload is Map<String, dynamic>) {
      final dynamic dataList = payload['data'];
      final dynamic itemsList = payload['items'];
      if (dataList is List) {
        rawList = dataList;
      } else if (itemsList is List) {
        rawList = itemsList;
      }
    }

    final List<VitalModel> models = [];
    for (final item in rawList) {
      if (item is Map<String, dynamic>) {
        models.add(VitalModel.fromJson(item));
      }
    }

    return models;
  }

  Future<VitalsAnalyticsModel?> fetchVitalsAnalytics({
    required String deviceId,
    int window = 10,
  }) async {
    final response = await apiClient.dio.get(
      '/api/vitals/analytics',
      queryParameters: {'device_id': deviceId, 'window': window},
    );

    final dynamic payload = response.data;
    if (payload is Map<String, dynamic>) {
      return VitalsAnalyticsModel.fromJson(payload);
    }

    return null;
  }
}
