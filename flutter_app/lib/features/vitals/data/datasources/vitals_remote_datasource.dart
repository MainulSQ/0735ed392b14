import 'package:dio/dio.dart';

import '../../../../core/errors/app_exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../models/vital_model.dart';
import '../models/vitals_analytics_model.dart';

class VitalsRemoteDataSource {
  final ApiClient apiClient;

  VitalsRemoteDataSource(this.apiClient);

  Future<void> submitVitals(VitalModel model) async {
    try {
      await apiClient.dio.post('/api/vitals', data: model.toJson());
    } on DioException catch (error) {
      if (_isNetworkError(error)) {
        throw const NetworkException();
      }
      rethrow;
    }
  }

  /// Fetches vitals for a specific device.
  Future<List<VitalModel>> fetchVitals({
    required String deviceId,
    int limit = 100,
  }) async {
    final response = await _safeGet('/api/vitals', {
      'device_id': deviceId,
      'limit': limit,
    });

    final dynamic payload = response.data;
    List<dynamic> rawList = const [];

    if (payload is List) {
      rawList = payload;
    } else if (payload is Map<String, dynamic>) {
      final dynamic itemsList = payload['items'];
      if (itemsList is List) {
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

  /// Fetches vitals analytics for a specific device.
  Future<VitalsAnalyticsModel?> fetchVitalsAnalytics({
    required String deviceId,
    int window = 10,
  }) async {
    final response = await _safeGet('/api/vitals/analytics', {
      'device_id': deviceId,
      'window': window,
    });

    final dynamic payload = response.data;
    if (payload is Map<String, dynamic>) {
      return VitalsAnalyticsModel.fromJson(payload);
    }

    return null;
  }

  /// Helper method to perform safe GET requests with error handling.
  Future<Response<dynamic>> _safeGet(
    String path,
    Map<String, dynamic> queryParameters,
  ) async {
    try {
      return await apiClient.dio.get(path, queryParameters: queryParameters);
    } on DioException catch (error) {
      if (_isNetworkError(error)) {
        throw const NetworkException();
      }
      rethrow;
    }
  }

  /// Determines if the DioException is related to network issues.
  bool _isNetworkError(DioException error) {
    return error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.connectionError;
  }
}
