import '../../../../core/network/api_client.dart';
import '../models/vital_model.dart';

class VitalsRemoteDataSource {
  final ApiClient _apiClient;

  VitalsRemoteDataSource(this._apiClient);

  Future<void> submitVitals(VitalModel model) async {
    await _apiClient.dio.post('/api/vitals', data: model.toJson());
  }
}
